{ config, lib, ... }:
let
  inherit (config.aperture) user;
in
{
  options.aperture = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "coffeeshader";
      description = "Primary user account name";
    };

    repoRoot = lib.mkOption {
      type = lib.types.str;
      default = "/home/${user}/aperture";
      description = "Absolute path to the checked-out aperture repository";
    };

    devEnvDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/${user}/.dev-env";
      description = "Directory holding language caches and toolchains";
    };

    vpn = {
      interface = lib.mkOption {
        type = lib.types.str;
        default = "airvpn";
        description = "WireGuard interface name for AirVPN";
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 11867;
        description = "Forwarded AirVPN port";
      };
    };
  };
}
