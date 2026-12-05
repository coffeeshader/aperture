{ config, ... }:
let
  inherit (config.aperture.vpn) interface port;
in
{
  flake.nixosModules.desktop = config.flake.nixosModules.vpn;

  flake.nixosModules.vpn =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        (pkgs.writers.writeNuBin "update-airvpn" (builtins.readFile ./update-airvpn.nu))
      ];

      networking.wg-quick.interfaces.${interface} = {
        configFile = "/etc/wireguard/${interface}.conf";
        autostart = false;
      };

      networking.firewall.interfaces.${interface} = {
        allowedTCPPorts = [ port ];
        allowedUDPPorts = [ port ];
      };
    };
}
