# Syncthing module: continuous file sync
# Runs syncthing as moonblade user, auto-starts at login
{ config, pkgs, ... }:

{
  environment.systemPackages = [ pkgs.syncthing ];

  services.syncthing = {
    enable = true;
    user = "moonblade";
    group = "users";
    dataDir = "/home/moonblade";
    configDir = "/home/moonblade/.config/syncthing";
    openDefaultPorts = true;
    # GUI accessible only locally
    guiAddress = "127.0.0.1:8384";
    overrideFolders = false;
    overrideDevices = false;
  };
}
