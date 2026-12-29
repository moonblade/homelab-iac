# Affinity on Linux — Wine-based installation support
# Installs system-level dependencies required by the AffinityOnLinux installer:
#   https://github.com/ryzendew/Linux-Affinity-Installer
#
# HOW TO INSTALL AFFINITY (run once after nixos-rebuild):
#   curl -sSL https://raw.githubusercontent.com/ryzendew/AffinityOnLinux/refs/heads/main/AffinityScripts/AffinityLinuxInstaller.py | python3
#
# The GUI installer handles:
#   - Downloading patched Wine 11.21 (SHA-256 verified)
#   - Setting up ~/.AffinityLinux wine prefix
#   - Installing dotnet48, corefonts, vcrun2022, msxml via winetricks
#   - Installing Affinity Photo / Designer / Publisher / v3 (unified)
#   - Configuring vkd3d-proton (D3D12) + DXVK (D3D11) via Vulkan
#   - Desktop entries + file associations
#
# GPU: RTX 5060 Ti (GB206) — vkd3d-proton recommended (not OpenCL)
#
# UPDATES: Re-run the same installer URL and use "Update Affinity Applications".
# MANAGER: For multiple Wine prefixes side-by-side, run:
#   curl -sSL https://github.com/jfacemyer/Linux-Affinity-Manager/raw/main/AffinityManager/run.py | python3

{ config, lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Wine WoW64: 64-bit Wine with 32-bit support (required for Affinity Windows binaries)
    # Installer downloads its own patched Wine 11.21 build to ~/.AffinityLinux,
    # but wineWowPackages.stable provides system Wine for winetricks bootstrapping
    # and the initial prefix setup.
    wineWowPackages.stable

    # winetricks: required by the installer to set up dotnet48, vcrun2022, corefonts etc.
    # (already in steam.nix via protontricks, included here explicitly for clarity)
    winetricks

    # dotnet-sdk: installer uses it to build/run the AffinityPatcher (Mono.Cecil patcher)
    dotnet-sdk     # 8.0 (default)
    dotnet-sdk_10  # 10.0 (installer requests both 8.x and 10.x)

    # PyQt6: added to python3.withPackages in tools.nix (Python env isolation requires
    # it to be in the same withPackages call as other python packages like keyring).

    # Dependencies listed in the Arch guide (most already in tools.nix or steam.nix)
    wget
    curl
    p7zip
    jq
    zstd
  ];

  # Wine needs 32-bit OpenGL / Vulkan support from NVIDIA drivers.
  # hardware.graphics.enable32Bit is already set in ollama.nix — nothing extra needed.
  # Confirm with: glxinfo32 | grep "OpenGL renderer"
}
