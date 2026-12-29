# Sunshine instance for zubin — headless, system-level, starts at boot
#
# Architecture:
#   - Xvfb :1 runs as a system service (virtual framebuffer, no physical display needed)
#   - Sunshine runs as zubin user, DISPLAY=:1, also a system service
#   - Both start at boot — no user login required (luna is a headless server)
#   - Moonlight connects to 192.168.1.199 and streams this virtual display
#
# Ports (base 48989, offset +1000 from moonblade's 47989):
#   moonblade: TCP 47984 47989 47990 48010 | UDP 47998–48010
#   zubin:     TCP 48984 48989 48990 49010 | UDP 48998 48999 49000 49002 49010
#
# Web UI:    https://192.168.1.199:48990  (credentials: zubin / zubin)
# Moonlight: add 192.168.1.199 as a second host (discovers both :47990 and :48990)

{ config, lib, pkgs, pkgsUnstable, ... }:

let
  sunshinePort = 48989;

  sunshineConf = pkgs.writeText "sunshine-zubin.conf" ''
    sunshine_name = luna-zubin
    min_bitrate = 20000
    fps = 60
    qp = 20
    adapter_name = NVIDIA GeForce RTX 5060 Ti
    capture = x11
    encoder = nvenc
    resolutions = [1920x1200, 1920x1080, 1440x900, 1280x720]
    audio_sink = sink-sunshine-stereo
    native_pen_touch = disabled
    key_repeat_delay = -1
    port = ${toString sunshinePort}
    global_prep_cmd = [{"do":"/home/zubin/.local/bin/sunshine-mice-disable","undo":"/home/zubin/.local/bin/sunshine-mice-enable"}]
  '';
in
{
  networking.firewall.allowedTCPPorts = [ 48984 48989 48990 49010 ];
  networking.firewall.allowedUDPPorts = [ 48998 48999 49000 49002 49010 ];

  # Ensure xf86-video-dummy is available for Xorg
  environment.systemPackages = with pkgs; [ xorg.xf86videodummy ];

  system.activationScripts.sunshineZubinConfig = ''
    mkdir -p /home/zubin/.config/sunshine
    cp ${sunshineConf} /home/zubin/.config/sunshine/sunshine.conf
    chown zubin:users /home/zubin/.config/sunshine/sunshine.conf
    chown zubin:users /home/zubin/.config/sunshine 2>/dev/null || true
    # Mouse toggle scripts for zubin's virtual display (:1)
    mkdir -p /home/zubin/.local/bin
    cat > /home/zubin/.local/bin/sunshine-mice-disable << 'EOF'
#!/run/current-system/sw/bin/sh
DISPLAY=:1 xinput list 2>/dev/null | grep 'VMware VMMouse' | grep -o 'id=[0-9]*' | cut -d= -f2 | while read id; do
  DISPLAY=:1 xinput enable "$id" 2>/dev/null || true
done
DISPLAY=:1 xinput list 2>/dev/null | grep 'VMware VMMouse' | grep -o 'id=[0-9]*' | cut -d= -f2 | while read id; do
  DISPLAY=:1 xinput disable "$id"
done
EOF
    cat > /home/zubin/.local/bin/sunshine-mice-enable << 'EOF'
#!/run/current-system/sw/bin/sh
DISPLAY=:1 xinput list 2>/dev/null | grep 'VMware VMMouse' | grep -o 'id=[0-9]*' | cut -d= -f2 | while read id; do
  DISPLAY=:1 xinput enable "$id"
done
EOF
    chmod +x /home/zubin/.local/bin/sunshine-mice-disable
    chmod +x /home/zubin/.local/bin/sunshine-mice-enable
    chown -R zubin:users /home/zubin/.local
  '';

  # Xvfb :1 — virtual framebuffer display for zubin's Sunshine session
  # Starts at boot, no physical display or login needed
  systemd.services.xvfb-zubin = {
    description = "Xvfb virtual display :1 for zubin Sunshine session";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    serviceConfig = {
      ExecStart = "${pkgs.xorg.xorgserver}/bin/Xvfb :1 -screen 0 1920x1080x24 -ac +extension GLX +render -noreset";
      Restart = "always";
      RestartSec = "3s";
      # Run as root (Xvfb needs to create /tmp/.X1-lock)
    };
  };

  # Sunshine for zubin — system service, runs as zubin user on DISPLAY=:1
  systemd.services.sunshine-zubin = {
    description = "Sunshine game stream host for zubin (DISPLAY :1)";
    wantedBy = [ "multi-user.target" ];
    after = [ "xvfb-zubin.service" "network-online.target" "sound.target" ];
    requires = [ "xvfb-zubin.service" ];
    serviceConfig = {
      User = "zubin";
      Group = "users";
      Environment = [
        "DISPLAY=:1"
        "HOME=/home/zubin"
        "XDG_RUNTIME_DIR=/run/user/1001"
      ];
      ExecStartPre = "${pkgs.coreutils}/bin/sleep 2"; # let Xvfb settle
      ExecStart = "${config.security.wrapperDir}/sunshine /home/zubin/.config/sunshine/sunshine.conf";
      Restart = "on-failure";
      RestartSec = "5s";
      StartLimitIntervalSec = 500;
      StartLimitBurst = 5;
    };
  };

  home-manager.users.zubin = {
    home.stateVersion = "26.05";
    # No user systemd service needed — sunshine-zubin is a system service now
  };
}
