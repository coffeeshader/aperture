{ inputs, lib, ... }:
{
  options.aperture.mkHost = lib.mkOption {
    type = lib.types.functionTo lib.types.raw;
    readOnly = true;
    description = "Build a NixOS configuration with shared Home Manager wiring";
  };

  config = {
    perSystem =
      { pkgs, system, ... }:
      {
        _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system};
        formatter = pkgs.nixfmt-tree;
      };

    aperture.mkHost =
      {
        name,
        system ? "x86_64-linux",
        modules,
      }:
      inputs.nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          inputs.home-manager.nixosModules.home-manager
          {
            networking.hostName = name;
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
            };
          }
        ]
        ++ modules;
      };
  };
}
