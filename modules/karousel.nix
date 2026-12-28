{ config, ... }:
{
  flake.homeModules.plasma = config.flake.homeModules.karousel;

  flake.homeModules.karousel =
    { lib, pkgs, ... }:
    let
      karousel = pkgs.kdePackages.karousel.overrideAttrs (old: {
        postPatch = old.postPatch + ''
          substituteInPlace src/lib/layout/Window.ts \
            --replace-fail 'if (this.skipArrange) {' \
              'if (this.skipArrange || (!this.client.kwinClient.fullScreen && Clients.isFullScreenGeometry(this.client.kwinClient))) {'
          substituteInPlace src/lib/world/Clients.ts \
            --replace-fail '>= fullScreenArea.width &&' '>= fullScreenArea.width.round() &&' \
            --replace-fail '>= fullScreenArea.height;' '>= fullScreenArea.height.round();'
        '';
      });

      outerGap = 12;
      innerGap = 8;
      tiled = map toString (lib.range 1 8);
      desktops = tiled ++ [ "9" ];
      tiledDesktops = "(${lib.concatStringsSep "|" tiled})";
    in
    {
      home.packages = [
        karousel
        pkgs.kwin-script-geometry-change
      ];

      xdg.dataFile = {
        "kwin/scripts/focus-or-desktop/metadata.json".source = ./karousel/metadata.json;
        "kwin/scripts/focus-or-desktop/contents/code/main.js".source = ./karousel/focus-or-desktop.js;
      };

      programs.plasma = {
        kwin = {
          virtualDesktops = {
            names = desktops;
            rows = builtins.length desktops;
          };
          effects.desktopSwitching = {
            animation = "slide";
            navigationWrapping = false;
          };
        };

        window-rules = [
          {
            description = "Force window decorations for Steam";
            match = {
              window-class = {
                value = "steam";
                type = "exact";
                match-whole = false;
              };
              window-types = [ "normal" ];
            };
            apply.noborder = {
              value = false;
              apply = "force";
            };
          }
        ];

        shortcuts = {
          ksmserver."Lock Session" = [
            "Meta+Esc"
            "Screensaver"
          ];
          plasmashell = {
            "show-on-mouse-pos" = [ ];
            "manage activities" = [ ];
          };

          kwin = {
            karousel-focus-left = "Meta+H";
            karousel-focus-right = "Meta+L";
            karousel-focus-down = [ ];
            karousel-focus-up = [ ];
            focus-down-or-desktop = "Meta+J";
            focus-up-or-desktop = "Meta+K";
            karousel-focus-start = "Meta+Home";
            karousel-focus-end = "Meta+End";

            karousel-column-move-left = "Meta+Shift+H";
            karousel-column-move-right = "Meta+Shift+L";
            karousel-window-move-down = "Meta+Shift+J";
            karousel-window-move-up = "Meta+Shift+K";
            karousel-column-move-start = "Meta+Shift+Home";
            karousel-column-move-end = "Meta+Shift+End";
            karousel-window-move-start = [ ];
            karousel-window-move-end = [ ];
            karousel-window-move-left = "Meta+[";
            karousel-window-move-right = "Meta+]";

            karousel-cycle-preset-widths = "Meta+F";
            karousel-column-width-decrease = "Meta+-";
            karousel-column-width-increase = "Meta+=";
            karousel-grid-scroll-focused = "Meta+Ctrl+C";
            karousel-window-toggle-floating = "Meta+V";
            view_zoom_in = [ ];
            view_zoom_out = [ ];

            "Switch to Next Desktop" = [
              "Meta+U"
              "Meta+PgDown"
            ];
            "Switch to Previous Desktop" = [
              "Meta+I"
              "Meta+PgUp"
            ];
            karousel-column-move-to-next-desktop = "Meta+Ctrl+U";
            karousel-column-move-to-previous-desktop = "Meta+Ctrl+I";
            "Window Close" = [
              "Meta+Q"
              "Alt+F4"
            ];
            "Window Fullscreen" = "Meta+Shift+F";
            "Grid View" = "Meta+Shift+O";
          }
          // lib.genAttrs (map (n: "karousel-focus-${n}") desktops) (_: [ ])
          // lib.mergeAttrsList (
            map (n: {
              "Window to Desktop ${n}" = [ ];
              "karousel-column-move-to-desktop-${n}" = "Meta+Ctrl+${n}";
            }) tiled
          );
        };

        configFile = {
          kwinrc = {
            Plugins = {
              karouselEnabled = true;
              focus-or-desktopEnabled = true;
              kwin4_effect_geometry_changeEnabled = true;
            };
            "Effect-kwin4_effect_geometry_change".Duration = 300;
            "Script-focus-or-desktop" = {
              inherit outerGap innerGap tiledDesktops;
            };
            "Script-karousel" = {
              inherit tiledDesktops;
              tiledKeepBelow = true;
              gapsOuterTop = outerGap;
              gapsOuterBottom = outerGap;
              gapsOuterLeft = outerGap;
              gapsOuterRight = outerGap;
              gapsInnerHorizontal = innerGap;
              gapsInnerVertical = innerGap;
              presetWidths = "33%, 50%, 67%, 100%";
              windowRules = builtins.toJSON [
                {
                  class = "(org[.]kde[.])?(plasmashell|polkit-kde-authentication-agent-1|kded6|kcalc|kruler|krunner|yakuake)|ksshaskpass|wl-copy|wl-paste";
                  tile = false;
                }
                {
                  class = "(org[.]keepassxc[.])?[Kk]ee[Pp]ass[Xx][Cc]";
                  tile = false;
                }
                {
                  class = "steam_app_.*|gamescope|gamescope-wl|.*[.]exe";
                  tile = false;
                }
                {
                  class = "steam";
                  caption = "Steam Big Picture Mode";
                  tile = false;
                }
                {
                  class = "(org[.]mozilla[.])?firefox|[Ll]ibre[Ww]olf|[Hh]elium|chromium|google-chrome";
                  caption = "Picture-in-Picture|Picture in picture";
                  tile = false;
                }
              ];
            };
            "Effect-overview" = {
              FilterWindows = true;
              IgnoreMinimized = true;
            };
            "org.kde.kdecoration2" = {
              BorderSize = "None";
              BorderSizeAuto = false;
            };
          };
          "klassy/klassyrc" = {
            Windeco = {
              WindowCornerRadius = 8;
              RoundAllCornersWhenNoBorders = true;
              AnimationsEnabled = false;
            };
            "Windeco Exception 0" = {
              Enabled = true;
              ExceptionWindowPropertyPattern = ".*";
              HideTitleBarChecked = true;
              HideTitleBar = "Always";
            };
            ShadowStyle = {
              ShadowSizeActive = "None";
              ShadowSizeInactive = "None";
            };
            WindowOutlineStyle = {
              WindowOutlineThickness = 2;
              WindowOutlineStyleActive = "AccentColor";
              WindowOutlineAccentColorOpacityActive = 100;
              WindowOutlineStyleInactive = "None";
              ColorizeWindowOutlineWithButton = false;
            };
          };
        };
      };
    };
}
