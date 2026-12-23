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
      passthru.shellEnv.JAVA_DEBUG_PLUGIN_DIR = javaDebugPluginDir pkgs;
    };

    python = pkgs.buildEnv {
      name = "python-environment";
      paths = [
        pkgs.python3
        pkgs.uv
        pkgs.ruff
        pkgs.ty
      ];
      passthru.shellEnv = {
        UV_PYTHON_SEARCH_PATH = "${pkgs.python3}/bin";
        UV_PYTHON_PREFERENCE = "only-system";
        UV_PYTHON_DOWNLOADS = "never";
      };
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
        _: environment:
        pkgs.mkShellNoCC {
          packages = map lib.getBin environment.paths;
          env = environment.shellEnv or { };
        }
      ) environments;
    };

  flake.homeModules.dev-shells =
    { pkgs, ... }:
    let
      devEnvironments = builtins.mapAttrs (_: env: env.shellEnv or { }) (mkEnvironments pkgs);
    in
    {
      programs.nushell.extraConfig = ''
        def --wrapped dev [environment: string, ...args: string] {
          let environments = ${builtins.toJSON devEnvironments}
          if $environment not-in $environments {
            error make {
              msg: $"unknown environment '($environment)', expected one of: ($environments | columns | str join ', ')"
            }
          }
          load-env ($environments | get $environment)
          if ($args | is-empty) {
            nix shell $"aperture#($environment)" --command nu
          } else {
            nix shell $"aperture#($environment)" --command ...$args
          }
        }
      '';
    };
}
