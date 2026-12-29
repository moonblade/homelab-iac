# Zubin user module: second user on luna with Cinnamon desktop
# Password: set manually with `sudo passwd zubin`
# Session: Cinnamon (declared in desktop.nix via services.xserver.desktopManager.cinnamon)
# Apps: shared globally (browsers, tools, steam, etc. are system-level packages)
{ config, lib, pkgs, ... }:

{
  users.users.zubin = {
    isNormalUser = true;
    home = "/home/zubin";
    description = "Zubin";
    initialPassword = "changeme"; # change after first login: sudo passwd zubin

    # Same groups as moonblade except wheel (no sudo)
    extraGroups = [
      "audio"
      "video"
      "networkmanager"
      "input"
      "uinput"
    ];

    shell = pkgs.bash;
  };

  # Deploy alacritty config for zubin (inlined — same theme as moonblade)
  system.activationScripts.alacrittyConfigZubin = ''
    mkdir -p /home/zubin/.config/alacritty
    if [ ! -f /home/zubin/.config/alacritty/alacritty.toml ]; then
      cat > /home/zubin/.config/alacritty/alacritty.toml << 'EOFALACRITTY'
[window]
opacity = 0.95
padding = { x = 5, y = 5 }

[font]
size = 12.0

[font.normal]
family = "Ubuntu Mono"
style = "Regular"

[font.bold]
family = "Ubuntu Mono"
style = "Bold"


[colors.primary]
background = "#1e1e2e"
foreground = "#cdd6f4"

[colors.normal]
black   = "#45475a"
red     = "#f38ba8"
green   = "#a6e3a1"
yellow  = "#f9e2af"
blue    = "#89b4fa"
magenta = "#f5c2e7"
cyan    = "#94e2d5"
white   = "#bac2de"

[colors.bright]
black   = "#585b70"
red     = "#f38ba8"
green   = "#a6e3a1"
yellow  = "#f9e2af"
blue    = "#89b4fa"
magenta = "#f5c2e7"
cyan    = "#94e2d5"
white   = "#a6adc8"
EOFALACRITTY
      chown -R zubin:users /home/zubin/.config/alacritty
    fi
    # Ensure entire .config is zubin-owned so home-manager can write subdirs
    chown zubin:users /home/zubin/.config
    # Mount point for NFS storage (192.168.1.10:/mnt/primary/root/storage/zubin)
    mkdir -p /home/zubin/storage
    mountpoint -q /home/zubin/storage || chown zubin:users /home/zubin/storage
  '';
}
