# Module configuration for luna desktop
# Enable/disable features by commenting out imports
# This file is the central place to toggle modules

{ config, lib, pkgs, ... }:

{
  imports = [
    # Desktop Environment
    ./modules/desktop.nix      # X11 + i3 window manager
    ./modules/i3config.nix     # i3 config with vim-style keybindings
    ./modules/i3status-rust.nix # Status bar (native i3bar integration)
    ./modules/xrdp.nix         # Remote desktop access
    ./modules/sunshine.nix     # Game streaming (Moonlight) — moonblade, all apps
    # ./modules/sunshine-zubin.nix # Game streaming (Moonlight) — zubin user, ports +1000 (replaced by VNC)
    ./modules/vnc-zubin.nix      # VNC remote desktop for zubin (TigerVNC, port 5902)
    ./modules/audio.nix        # PulseAudio (required for xrdp audio)
    
    # Networking
    ./modules/networking.nix   # Static IP configuration
    ./modules/tailscale.nix    # VPN access
    
    # User & Tools
    ./modules/user.nix         # moonblade user configuration
    ./modules/zubin.nix        # zubin user + Cinnamon desktop session
    ./modules/browsers.nix     # Firefox + Chrome
    ./modules/tools.nix        # Essential desktop tools

    # AI / LLM
    ./modules/ollama.nix       # Ollama + NVIDIA GPU + qwen3:14b (64k ctx)
    ./modules/hermes.nix       # Hermes Agent (NousResearch) using Ollama models
    ./modules/npm.nix          # Nginx Proxy Manager (Docker) — ollama.moonblade.work → :11434

    # Video editing
    ./modules/concat.nix           # Concat — free open-source video editor (AppImage, v0.2.15)
    # DaVinci Resolve — installed via Flatpak (not Nix — avoids ~2GB Blackmagic installer build)
    # Install once: flatpak install flathub com.blackmagicdesign.resolve

    # Creative tools
    ./modules/affinity.nix     # Affinity Photo/Designer/Publisher — Wine deps + installer support

    # Gaming
    ./modules/steam.nix        # Steam + Proton + NAS game library (/mnt/nas/storage/games)

    # Hardware
    ./modules/bluetooth.nix    # Bluetooth (Realtek 13d3:3571 USB passthrough from Hades host)

    # System stability
    ./modules/nix-build.nix    # zram swap + nix build RAM limits (prevent OOM during heavy builds)

    # Sync
    ./modules/syncthing.nix          # Syncthing continuous file sync

    # Knowledge sync
    ./modules/basic-memory-sync.nix  # ~/basic-memory ↔ NAS rsync every 5min + qmd reindex
  ];
}
