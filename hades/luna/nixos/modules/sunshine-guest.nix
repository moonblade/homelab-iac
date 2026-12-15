# sunshine-guest.nix: Second Sunshine instance for guest access
# Runs as moonblade user (same X display) but on separate ports with only Steam Big Picture.
# Ports: port=48989 → offsets to 48984 (control), 48989 (https), 48990 (http), 49010 (rtsp)
# Web UI: https://192.168.1.199:48990
# Credentials: separate from main sunshine instance (set via --creds on first run)
#
# This instance has only the "Steam Big Picture" app — no Desktop app.
# Guests connect via Moonlight pointing to port 48989 and can only launch Steam.
{ config, lib, pkgs, pkgsUnstable, ... }:

let
  sunshineGuestConf = ''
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
    # Advertise as a different host so Moonlight shows it separately from the main instance
    sunshine_name = Luna Guest
    # Use different ports from main sunshine instance (default is 47989)
    port = 48989
    # Separate state file so credentials don't conflict with main instance
    credentials_file = /home/moonblade/.config/sunshine-guest/credentials/sunshine_state.json
    # Separate key/cert pair
    pkey = /home/moonblade/.config/sunshine-guest/credentials/cakey.pem
    cert = /home/moonblade/.config/sunshine-guest/credentials/cacert.pem
    # Only capture moonblade's X display
    global_prep_cmd = [{"do":"/home/moonblade/.local/bin/sunshine-mice-disable","undo":"/home/moonblade/.local/bin/sunshine-mice-enable"}]
  '';

  sunshineGuestApps = ''
    {
      "env": {
        "PATH": "$(PATH):$(HOME)/.local/bin"
      },
      "apps": [
        {
          "name": "Steam Big Picture",
          "detached": [
            "setsid steam steam://open/bigpicture"
          ],
          "prep-cmd": [
            {
              "do": "",
              "undo": "setsid steam steam://close/bigpicture"
            }
          ],
          "image-path": "steam.png"
        }
      ]
    }
  '';
in
{
  # Place guest sunshine config + apps in /etc so activationScript can copy them
  environment.etc."sunshine-guest/sunshine.conf".text = sunshineGuestConf;
  environment.etc."sunshine-guest/apps.json".text = sunshineGuestApps;

  # Create the guest config dir and seed config files on activation
  system.activationScripts.sunshineGuestConfig = ''
    mkdir -p /home/moonblade/.config/sunshine-guest/credentials
    chown -R moonblade:users /home/moonblade/.config/sunshine-guest

    # Seed conf if not already present (preserves manual web-UI tweaks)
    if [ ! -f /home/moonblade/.config/sunshine-guest/sunshine.conf ]; then
      cp /etc/sunshine-guest/sunshine.conf /home/moonblade/.config/sunshine-guest/sunshine.conf
      chown moonblade:users /home/moonblade/.config/sunshine-guest/sunshine.conf
    fi

    # Always keep apps.json up to date (only Steam — no desktop)
    cp /etc/sunshine-guest/apps.json /home/moonblade/.config/sunshine-guest/apps.json
    chown moonblade:users /home/moonblade/.config/sunshine-guest/apps.json
    chmod 644 /home/moonblade/.config/sunshine-guest/apps.json
  '';

  # Note: firewall is disabled on Luna (networking.nix), so no port rules needed.
  # Guest ports: 48984 (control), 48989 (https), 48990 (http), 49010 (rtsp)

  # Systemd user service for guest sunshine instance
  # Runs as moonblade (same user, same DISPLAY=:0) but separate config dir + ports
  systemd.user.services.sunshine-guest = {
    description = "Sunshine guest instance (Steam Big Picture only)";
    after = [ "graphical-session.target" "sunshine.service" ];
    wants = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    startLimitBurst = 5;
    startLimitIntervalSec = 500;

    serviceConfig = {
      # Use the setcap wrapper (cap_sys_admin + cap_setpcap) — same as main sunshine.
      # The wrapper is created by services.sunshine.capSysAdmin = true in sunshine.nix.
      ExecStart = "/run/wrappers/bin/sunshine /home/moonblade/.config/sunshine-guest/sunshine.conf";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
}
