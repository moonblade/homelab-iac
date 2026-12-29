# VNC server for zubin — full Cinnamon desktop via TigerVNC
#
# Architecture:
#   - Xvnc (TigerVNC's built-in X server) on display :2, port 5902
#   - Full cinnamon-session-cinnamon starts with correct XDG_DATA_DIRS
#   - Starts at boot — no user login needed
#
# Connect: any VNC client → 192.168.1.199:5902
#
# NFS storage note: TrueNAS export must use mapall User=zubin (uid=1001)
# for /home/zubin/storage to be writable.

{ config, lib, pkgs, ... }:

let
  # All the packages whose share/ dirs cinnamon-session needs to find components
  cinnamonDataDirs = lib.concatStringsSep ":" [
    "${pkgs.cinnamon}/share"
    "${pkgs.cinnamon-session}/share"
    "${pkgs.cinnamon-screensaver}/share"
    "${pkgs.nemo-with-extensions}/share"
    "${pkgs.cinnamon-settings-daemon}/share"
    "${pkgs.cinnamon-control-center}/share"
    "${pkgs.muffin}/share"
    "/run/current-system/sw/share"
  ];

  startScript = pkgs.writeScript "zubin-vnc-start.sh" ''
    #!/run/current-system/sw/bin/sh
    export DISPLAY=:2
    export HOME=/home/zubin
    export USER=zubin
    export LOGNAME=zubin
    export XDG_RUNTIME_DIR=/run/user/1001
    export XDG_SESSION_TYPE=x11
    export XDG_SESSION_DESKTOP=cinnamon
    export DESKTOP_SESSION=cinnamon
    export CLUTTER_BACKEND=x11
    export CLUTTER_VBLANK=none
    export XDG_DATA_DIRS="${cinnamonDataDirs}"
    export XDG_CONFIG_DIRS="/run/current-system/sw/etc/xdg:/etc/xdg"
    export PATH="/run/current-system/sw/bin:/run/current-system/sw/sbin:/usr/bin:/bin"

    # Start dbus session
    eval $(${pkgs.dbus}/bin/dbus-launch --sh-syntax)
    export DBUS_SESSION_BUS_ADDRESS

    # Full cinnamon session
    exec /run/current-system/sw/bin/cinnamon-session-cinnamon
  '';
in
{
  environment.systemPackages = with pkgs; [
    tigervnc
    # Mint-like app suite for Windows users
    nemo-with-extensions                 # file manager
    vlc                                  # video player
    eog                                  # image viewer
    gedit                                # text editor
    gnome-screenshot                     # screenshot tool
    libreoffice                          # office suite
    cinnamon-control-center              # system settings
    cinnamon-screensaver                 # screensaver/lock
    xdg-utils                            # xdg-open etc
    shared-mime-info                     # file type associations
    desktop-file-utils                   # desktop file DB
  ];

  networking.firewall.allowedTCPPorts = [ 5902 ];

  system.activationScripts.zubinVncSetup = lib.mkAfter ''
    # VNC password — set manually once: sudo -u zubin vncpasswd /home/zubin/.vnc/passwd
    mkdir -p /home/zubin/.vnc
    if [ ! -f /home/zubin/.vnc/passwd ]; then
      # No default password seeded — run: sudo -u zubin vncpasswd /home/zubin/.vnc/passwd
      chmod 700 /home/zubin/.vnc
    fi
    chown -R zubin:users /home/zubin/.vnc
  '';

  systemd.services.vnc-zubin = {
    description = "TigerVNC + Cinnamon desktop for zubin (port 5902)";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" "sound.target" "run-user-1001.mount" ];
    serviceConfig = {
      Type = "simple";
      User = "zubin";
      Group = "users";
      Environment = [
        "HOME=/home/zubin"
        "XDG_RUNTIME_DIR=/run/user/1001"
      ];
      ExecStart = "${pkgs.tigervnc}/bin/Xvnc :2 " +
        "-rfbport 5902 " +
        "-rfbauth /home/zubin/.vnc/passwd " +
        "-desktop zubin@luna " +
        "-geometry 1920x1080 " +
        "-depth 24 " +
        "-dpi 96 " +
        "-SecurityTypes VncAuth " +
        "-localhost no";
      ExecStartPost = "${pkgs.bash}/bin/bash -c 'sleep 2 && ${startScript} &'";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };
}
