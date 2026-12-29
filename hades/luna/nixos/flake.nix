{
  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # affinity-nix uses nixpkgs-unstable internally — don't override its nixpkgs
    # so its store hashes match the binary cache at cache.forall.systems
    affinity-nix.url = "github:mrshmllow/affinity-nix";
  };
  outputs = { nixpkgs, nixpkgs-unstable, hermes-agent, home-manager, affinity-nix, ... }@inputs:
    let
      system = "x86_64-linux";
      # Pull sunshine from unstable — it has autoAddDriverRunpath which bakes
      # /run/opengl-driver/lib into the binary RPATH at build time, enabling NVENC.
      # LD_LIBRARY_PATH is stripped for setcap binaries, so RPATH is required.
      pkgsUnstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
        config.cudaSupport = true;
      };
    in
    {
      nixosConfigurations.luna = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit pkgsUnstable; };
        modules = [
          hermes-agent.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            nixpkgs.config.allowUnfree = true;
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
          }
          # Inject affinity packages from affinity-nix's own package outputs
          # (built against its own nixpkgs-unstable, not our nixos-26.05)
          # This ensures store hashes match the binary cache at cache.forall.systems
          { environment.systemPackages =
              let
                affPkgs = import affinity-nix.inputs.nixpkgs {
                  system = "x86_64-linux";
                  config.allowUnfree = true;
                };
                affinity-v3 = affPkgs.callPackage (affinity-nix + "/packages/affinity-v3/package.nix") {
                  inputs = affinity-nix.inputs;
                };
              in [ affinity-v3 ];
          }
          ./configuration.nix
          ./modules.nix
        ];
      };
    };
}
