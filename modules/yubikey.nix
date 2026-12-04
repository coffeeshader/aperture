{ config, ... }:
{
  flake.nixosModules.base = config.flake.nixosModules.yubikey;

  flake.nixosModules.yubikey =
    { pkgs, ... }:
    {
      services.udev.packages = [ pkgs.yubikey-personalization ];
    };
}
