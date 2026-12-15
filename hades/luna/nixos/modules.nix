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
    ./modules/sunshine-guest.nix # Guest Sunshine on port 48989 — Steam Big Picture only
    ./modules/audio.nix        # PulseAudio (required for xrdp audio)
    
    # Networking
    ./modules/networking.nix   # Static IP configuration
    ./modules/tailscale.nix    # VPN access
    
    # User & Tools
    ./modules/user.nix         # moonblade user configuration
    ./modules/browsers.nix     # Firefox + Chrome
    ./modules/tools.nix        # Essential desktop tools

    # AI / LLM
    ./modules/ollama.nix       # Ollama + NVIDIA GPU + qwen3:14b (64k ctx)
    ./modules/hermes.nix       # Hermes Agent (NousResearch) using Ollama models
    ./modules/npm.nix          # Nginx Proxy Manager (Docker) — ollama.moonblade.work → :11434

    # Gaming
    ./modules/steam.nix        # Steam + Proton + NAS game library (/mnt/nas/storage/games)

    # Hardware
    ./modules/bluetooth.nix    # Bluetooth (Realtek 13d3:3571 USB passthrough from Hades host)

    # System stability
    ./modules/nix-build.nix    # zram swap + nix build RAM limits (prevent OOM during heavy builds)

    # Knowledge sync
    ./modules/basic-memory-sync.nix  # ~/basic-memory ↔ NAS rsync every 5min + qmd reindex
  ];
}
