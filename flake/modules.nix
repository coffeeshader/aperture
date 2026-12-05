{
  config,
  inputs,
  lib,
  moduleLocation,
  ...
}:
let
  inherit (config.aperture) user;

  wrap =
    kind: name: value:
    lib.fix (module: {
      _file = "${toString moduleLocation}#${kind}.${name}";
      key = module._file;
      imports = [ value ];
    });
in
{
  disabledModules = [ "${inputs.flake-parts}/modules/nixosModules.nix" ];

  options.flake.nixosModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
    apply = lib.mapAttrs (wrap "nixosModules");
  };

  options.flake.homeModules = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.deferredModule;
    default = { };
    apply = lib.mapAttrs (wrap "homeModules");
  };

  config.flake.nixosModules = lib.mapAttrs (_: module: {
    home-manager.users.${user}.imports = [ module ];
  }) config.flake.homeModules;
}
