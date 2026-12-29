# Affinity Photo / Designer / Publisher v3 — native Nix package
# Source: https://github.com/mrshmllow/affinity-nix
#
# Packages Affinity v3 (unified) via Wine in a Nix-managed prefix.
# The overlay (affinity-nix.overlays.default) is applied in flake.nix.
# User preferences: ~/.local/share/affinity-v3/
#
# Binary cache available — add to avoid compiling Wine from source:
#   https://cache.forall.systems/
#
# HOW TO ADD THE BINARY CACHE (run once):
#   sudo nix run nixpkgs#cachix -- use forall
# Or manually in /etc/nix/nix.conf:
#   substituters = ... https://cache.forall.systems
#   trusted-public-keys = ... cache.forall.systems:...
#
# To run without installing:
#   nix run github:mrshmllow/affinity-nix#affinity-v3

{ config, lib, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    affinity-v3        # Affinity Photo + Designer + Publisher (unified v3)
    # affinity-photo   # v2 standalone alternatives if needed
    # affinity-designer
    # affinity-publisher
  ];
}
