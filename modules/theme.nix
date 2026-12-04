{ config, inputs, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.theme;

  flake.nixosModules.theme =
    { pkgs, ... }:
    {
      fonts.packages = [
        (pkgs.callPackage ../packages/commit-mono.nix { })
        pkgs.nerd-fonts.symbols-only
      ];
    };

  flake.homeModules.theme =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      oledOverrides = config.theme.oledColors |> lib.mapAttrs (_: c: c.to);
    in
    {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];

      options.theme = {
        oled = lib.mkEnableOption "OLED-optimized Catppuccin backgrounds";

        font = {
          family = lib.mkOption {
            type = lib.types.str;
            default = "CommitMonoAperture";
            description = "Monospace font used by the terminal, editor and other apps";
          };
          size = lib.mkOption {
            type = lib.types.ints.positive;
            default = 14;
            description = "Font size in points";
          };
        };

        oledColors = lib.mkOption {
          internal = true;
          readOnly = true;
          type = lib.types.attrsOf (lib.types.attrsOf lib.types.str);
          default = {
            base = {
              from = "1e1e2e";
              to = "000000";
            };
            mantle = {
              from = "181825";
              to = "010101";
            };
            crust = {
              from = "11111b";
              to = "020202";
            };
          };
        };

        palette = lib.mkOption {
          internal = true;
          readOnly = true;
          type = lib.types.attrsOf lib.types.str;
          default =
            (lib.importJSON "${config.catppuccin.sources.palette}/palette.json")
            .${config.catppuccin.flavor}.colors
            |> lib.mapAttrs (_: c: lib.removePrefix "#" c.hex);
        };

        paletteOled = lib.mkOption {
          internal = true;
          readOnly = true;
          type = lib.types.attrsOf lib.types.str;
          default = if config.theme.oled then config.theme.palette // oledOverrides else config.theme.palette;
        };
      };

      config.home.packages = [
        (pkgs.catppuccin-papirus-folders.override {
          inherit (config.catppuccin) flavor accent;
        })
      ];

      config.home.pointerCursor = {
        enable = true;
        size = 24;
      };

      config.catppuccin = {
        enable = true;
        autoEnable = true;
        flavor = "mocha";
        accent = "mauve";

        cursors.enable = true;

        sources = lib.mkIf config.theme.oled (
          inputs.catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.overrideScope (
            _final: prev: {
              whiskers = pkgs.symlinkJoin {
                name = "whiskers-wrapped";
                paths = [ prev.whiskers ];
                nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
                postBuild =
                  let
                    overrides = builtins.toJSON {
                      ${config.catppuccin.flavor} = oledOverrides;
                    };
                  in
                  ''
                    wrapProgram $out/bin/whiskers \
                      --add-flag ${lib.escapeShellArg "--color-overrides=${overrides}"}
                  '';
                meta.mainProgram = "whiskers";
              };
            }
          )
        );
      };
    };
}
