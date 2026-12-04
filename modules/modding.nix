{ config, inputs, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.modding;

  flake.homeModules.modding =
    { pkgs, ... }:
    {
      home.packages = [ inputs.grimoire.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    };
}
