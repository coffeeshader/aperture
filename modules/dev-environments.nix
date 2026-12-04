{ config, lib, ... }:
let
  mkEnvironments = pkgs: {
    c = pkgs.buildEnv {
      name = "c-environment";
      paths = [
        pkgs.clang
        pkgs.clang-tools
        pkgs.lld
        pkgs.gnumake
      ];
    };

    rust = pkgs.buildEnv {
      name = "rust-environment";
      paths = [
        pkgs.rustc
        pkgs.cargo
        pkgs.rustfmt
        pkgs.clippy
        pkgs.rust-analyzer
      ];
    };

    zig = pkgs.buildEnv {
      name = "zig-environment";
      paths = [
        pkgs.zig
        pkgs.zls
      ];
    };

    odin = pkgs.buildEnv {
      name = "odin-environment";
      paths = [
        pkgs.odin
        pkgs.ols
      ];
    };

    java = pkgs.buildEnv {
      name = "java-environment";
      paths = [
        pkgs.jdk
        pkgs.maven
        pkgs.jdt-language-server
      ];
    };
  };
in
{
  flake.nixosModules.base = config.flake.nixosModules.dev-environments;

  perSystem =
    { pkgs, ... }:
    let
      environments = mkEnvironments pkgs;
    in
    {
      packages = environments;

      devShells = builtins.mapAttrs (
        _: environment:
        pkgs.mkShellNoCC {
          packages = [ environment ];
        }
      ) environments;
    };

  flake.homeModules.dev-environments =
    { pkgs, ... }:
    let
      devEnvironments =
        builtins.attrNames (mkEnvironments pkgs) |> map (name: ''"${name}"'') |> lib.concatStringsSep " ";
    in
    {
      programs.nushell.extraConfig = ''
        def --wrapped dev [environment: string, ...args: string] {
          let environments = [${devEnvironments}]
          if $environment not-in $environments {
            error make {
              msg: $"unknown environment '($environment)', expected one of: ($environments | str join ', ')"
            }
          }
          if ($args | is-empty) {
            nix shell $"aperture#($environment)" --command nu
          } else {
            nix shell $"aperture#($environment)" --command ...$args
          }
        }
      '';
    };
}
