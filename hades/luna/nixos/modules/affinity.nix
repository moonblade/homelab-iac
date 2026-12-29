# Affinity Photo / Designer / Publisher v3 — native Nix package
# Source: https://github.com/mrshmllow/affinity-nix
#
# affinity-v3 is injected directly from affinity-nix.packages.x86_64-linux
# in flake.nix (not via overlay) so its store hashes match the binary cache
# at cache.forall.systems (which builds against nixpkgs-unstable).
#
# User preferences: ~/.local/share/affinity-v3/
# Run: affinity-v3
# Troubleshoot: affinity-v3 --help  (wine/winetricks/wineboot subcommands available)
{ config, lib, pkgs, ... }:

{
  # affinity-v3 package added directly in flake.nix via:
  #   environment.systemPackages = [ affinity-nix.packages.x86_64-linux.affinity-v3 ]
  # Nothing extra needed here.
}
