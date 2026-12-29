# Sunshine instance for zubin user
# Runs as a systemd --user service under the zubin account via home-manager.
#
# Ports are offset from base 48989 (moonblade uses default base 47989):
#   moonblade: TCP 47984 47989 47990 48010 | UDP 47998 47999 48000 48002 48010
#   zubin:     TCP 48984 48989 48990 49010 | UDP 48998 48999 49000 49002 49010
#
# Web UI: https://192.168.1.199:48990
# Moonlight: add 192.168.1.199 as a second host (Moonlight supports multiple hosts)
#
# Reuses /run/wrappers/bin/sunshine (cap_sys_admin+p, root-owned) — the capability
# is a permitted cap that any user process can inherit, so no second wrapper needed.
{ config, lib, pkgs, pkgsUnstable, ... }:

let
  sunshinePort = 48989;  # base port; offsets: -5=48984, +1=48990, +21=49010

  # Generate the config file as a nix store path so it's immutable and clean
  sunshineConf = pkgs.writeText "sunshine-zubin.conf" ''
    min_bitrate = 20000
    fps = 60
    qp = 20
    adapter_name = NVIDIA GeForce RTX 5060 Ti
    capture = x11
    encoder = nvenc
    resolutions = [1920x1200, 1920x1080, 1440x900, 1280x720]
    # PipeWire: explicitly name the virtual sink for audio capture
    audio_sink = sink-sunshine-stereo
    native_pen_touch = disabled
    key_repeat_delay = -1
    # Zubin port base (+1000 from moonblade's 47989)
    port = ${toString sunshinePort}
    global_prep_cmd = [{"do":"/home/zubin/.local/bin/sunshine-mice-disable","undo":"/home/zubin/.local/bin/sunshine-mice-enable"}]
  '';
in
{
  # Open firewall for zubin sunshine ports (base 48989, offsets -5/0/+1/+21 TCP; +9/10/11/13/21 UDP)
  networking.firewall.allowedTCPPorts = [ 48984 48989 48990 49010 ];
  networking.firewall.allowedUDPPorts = [ 48998 48999 49000 49002 49010 ];

  # Seed config dir on first activation
  system.activationScripts.sunshineZubinConfig = ''
    mkdir -p /home/zubin/.config/sunshine
    # Only copy if no conf exists yet (preserve any user edits)
    if [ ! -f /home/zubin/.config/sunshine/sunshine.conf ]; then
      cp ${sunshineConf} /home/zubin/.config/sunshine/sunshine.conf
      chown zubin:users /home/zubin/.config/sunshine/sunshine.conf
    fi
    chown zubin:users /home/zubin/.config/sunshine 2>/dev/null || true
  '';

  home-manager.users.zubin = {
    home.stateVersion = "26.05";

    # VMware VMMouse toggle scripts (same as moonblade but for zubin's display)
    home.file = {
      ".local/bin/sunshine-mice-disable" = {
        executable = true;
        force = true;
        text = ''
          #!/run/current-system/sw/bin/sh
          # Reset first (cleans up any stale state from unclean shutdown)
          DISPLAY=:1 xinput list 2>/dev/null | grep 'VMware VMMouse' | grep -o 'id=[0-9]*' | cut -d= -f2 | while read id; do
            DISPLAY=:1 xinput enable "$id" 2>/dev/null || true
          done
          DISPLAY=:1 xinput list 2>/dev/null | grep 'VMware VMMouse' | grep -o 'id=[0-9]*' | cut -d= -f2 | while read id; do
            DISPLAY=:1 xinput disable "$id"
          done
        '';
      };
      ".local/bin/sunshine-mice-enable" = {
        executable = true;
        force = true;
        text = ''
          #!/run/current-system/sw/bin/sh
          DISPLAY=:1 xinput list 2>/dev/null | grep 'VMware VMMouse' | grep -o 'id=[0-9]*' | cut -d= -f2 | while read id; do
            DISPLAY=:1 xinput enable "$id"
          done
        '';
      };
    };

    # Sunshine systemd user service for zubin
    # Uses the same /run/wrappers/bin/sunshine binary (cap_sys_admin+p is inherited)
    # Config is read from ~/.config/sunshine/sunshine.conf (seeded above)
    systemd.user.services.sunshine = {
      Unit = {
        Description = "Self-hosted game stream host for Moonlight (zubin)";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
        Wants = [ "graphical-session.target" ];
        StartLimitIntervalSec = 500;
        StartLimitBurst = 5;
      };
      Service = {
        ExecStart = "${config.security.wrapperDir}/sunshine %h/.config/sunshine/sunshine.conf";
        Restart = "on-failure";
        RestartSec = "5s";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };
}
