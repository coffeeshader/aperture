{ config, ... }:
let
  inherit (config.aperture) user;
in
{
  flake.nixosModules.base = config.flake.nixosModules.tailscale;

  flake.nixosModules.tailscale =
    { ... }:
    {
      services.tailscale = {
        enable = true;
        openFirewall = true;
        useRoutingFeatures = "none";
        disableUpstreamLogging = true;
        extraSetFlags = [ "--operator=${user}" ];
      };
    };
}
