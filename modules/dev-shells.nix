{ config, lib, ... }:
let
  mkEnvironments = pkgs: {
    c = pkgs.buildEnv {
      name = "c-environment";
      paths = [
        pkgs.clang
        pkgs.clang-tools
        pkgs.lld
        pkgs.lldb
        pkgs.gnumake
        pkgs.cmake
        pkgs.ninja
        pkgs.pkg-config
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
        pkgs.stdenv.cc
        pkgs.lldb
        pkgs.pkg-config
      ];
    };

    zig = pkgs.buildEnv {
      name = "zig-environment";
      paths = [
        pkgs.zig
        pkgs.zls
        pkgs.lldb
      ];
    };

    odin = pkgs.buildEnv {
      name = "odin-environment";
      paths = [
        pkgs.odin
        pkgs.ols
        pkgs.lldb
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

  javaDebugPluginDir =
    pkgs:
    let
      extension = pkgs.vscode-extensions.vscjava.vscode-java-debug;
    in
    "${extension}/share/vscode/extensions/${extension.vscodeExtUniqueId}/server";
in
{
  flake.nixosModules.base = config.flake.nixosModules.dev-shells;

  perSystem =
    { pkgs, ... }:
    let
      environments = mkEnvironments pkgs;
    in
    {
      packages = environments;

      devShells = builtins.mapAttrs (
        name: environment:
        pkgs.mkShellNoCC {
          packages = map lib.getBin environment.paths;
          env = lib.optionalAttrs (name == "java") {
            JAVA_DEBUG_PLUGIN_DIR = javaDebugPluginDir pkgs;
          };
        }
      ) environments;
    };

  flake.homeModules.dev-shells =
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
          if $environment == "java" {
            $env.JAVA_DEBUG_PLUGIN_DIR = "${javaDebugPluginDir pkgs}"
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
