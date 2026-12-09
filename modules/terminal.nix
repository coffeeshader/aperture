{ config, ... }:
let
  m = config.flake.nixosModules;
in
{
  flake.nixosModules.desktop = m.terminal;

  flake.nixosModules.terminal.imports = [
    m.ghostty
    m.zellij
  ];

  flake.homeModules.ghostty =
    { config, ... }:
    {
      programs.ghostty = {
        enable = true;

        settings = {
          window-decoration = "server";
          window-theme = "ghostty";
          window-padding-color = "extend";
          window-padding-balance = true;
          quit-after-last-window-closed = false;
          shell-integration-features = "ssh-env,ssh-terminfo";
          gtk-wide-tabs = false;
          font-family = config.theme.font.family;
          font-size = config.theme.font.size;
          background-opacity = if config.theme.oled then 1.0 else 0.85;

          keybind = [
            "performable:ctrl+c=copy_to_clipboard"
            "ctrl+v=paste_from_clipboard"
          ];
        };
      };

      xdg.dataFile."nushell/vendor/autoload/ghostty.nu".source =
        "${config.programs.ghostty.package}/share/ghostty/shell-integration/nushell/vendor/autoload/ghostty.nu";

      xdg.configFile."nushell/autoload/ghostty.nu".text = ''
        $env.GHOSTTY_SHELL_FEATURES = ($env.GHOSTTY_SHELL_FEATURES? | default "")
        use ghostty *
      '';
    };

  flake.homeModules.zellij =
    { config, lib, ... }:
    let
      p = config.theme.paletteOled |> lib.mapAttrs (_: hex: "#${hex}");
      accent = p.${config.catppuccin.accent};
    in
    {
      catppuccin.zellij.enable = false;

      programs.zellij = {
        enable = true;

        settings = {
          default_shell = lib.getExe config.programs.nushell.package;
          show_startup_tips = false;
          session_serialization = false;
          scroll_buffer_size = 50000;
          pane_frames = true;
          mouse_mode = true;
          theme = "aperture";
        };

        extraConfig = ''
          terminal {
            font "${config.theme.font.family}"
            font_size ${toString config.theme.font.size}
            padding_balance true
            padding_color "extend"
            opacity ${if config.theme.oled then "1.0" else "0.85"}
            opacity_mode "background"

            theme {
              foreground "${p.text}"
              background "${p.base}"
              cursor "${p.rosewater}"
              black "${p.surface1}"
              red "${p.red}"
              green "${p.green}"
              yellow "${p.yellow}"
              blue "${p.blue}"
              magenta "${p.pink}"
              cyan "${p.teal}"
              white "${p.subtext0}"
              bright_black "${p.surface2}"
              bright_red "${p.red}"
              bright_green "${p.green}"
              bright_yellow "${p.yellow}"
              bright_blue "${p.blue}"
              bright_magenta "${p.pink}"
              bright_cyan "${p.teal}"
              bright_white "${p.subtext1}"
            }
          }

          themes {
            aperture {
              text_unselected {
                base "${p.text}"
                background "${p.base}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              text_selected {
                base "${p.text}"
                background "${p.surface0}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              ribbon_unselected {
                base "${p.base}"
                background "${p.subtext1}"
                emphasis_0 "${p.red}"
                emphasis_1 "${p.text}"
                emphasis_2 "${p.blue}"
                emphasis_3 "${p.pink}"
              }
              ribbon_selected {
                base "${p.base}"
                background "${p.green}"
                emphasis_0 "${p.red}"
                emphasis_1 "${p.peach}"
                emphasis_2 "${p.pink}"
                emphasis_3 "${p.blue}"
              }
              table_title {
                base "${p.green}"
                background "${p.base}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              table_cell_selected {
                base "${p.text}"
                background "${p.surface0}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              table_cell_unselected {
                base "${p.text}"
                background "${p.base}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              list_selected {
                base "${p.text}"
                background "${p.surface0}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              list_unselected {
                base "${p.text}"
                background "${p.base}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.green}"
                emphasis_3 "${p.pink}"
              }
              frame_selected {
                base "${accent}"
                background "${p.base}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.pink}"
                emphasis_3 "${p.base}"
              }
              frame_highlight {
                base "${p.peach}"
                background "${p.base}"
                emphasis_0 "${p.pink}"
                emphasis_1 "${p.peach}"
                emphasis_2 "${p.peach}"
                emphasis_3 "${p.peach}"
              }
              frame_unselected {
                base "${p.surface1}"
                background "${p.base}"
                emphasis_0 "${p.peach}"
                emphasis_1 "${p.teal}"
                emphasis_2 "${p.pink}"
                emphasis_3 "${p.base}"
              }
              exit_code_success {
                base "${p.green}"
                background "${p.base}"
                emphasis_0 "${p.teal}"
                emphasis_1 "${p.base}"
                emphasis_2 "${p.pink}"
                emphasis_3 "${p.blue}"
              }
              exit_code_error {
                base "${p.red}"
                background "${p.base}"
                emphasis_0 "${p.yellow}"
                emphasis_1 "${p.base}"
                emphasis_2 "${p.base}"
                emphasis_3 "${p.base}"
              }
              multiplayer_user_colors {
                player_1 "${p.pink}"
                player_2 "${p.blue}"
                player_3 "${p.green}"
                player_4 "${p.yellow}"
                player_5 "${p.teal}"
                player_6 "${p.mauve}"
                player_7 "${p.red}"
                player_8 "${p.peach}"
                player_9 "${p.lavender}"
                player_10 "${p.sky}"
              }
            }
          }
        '';
      };

      programs.nushell.extraConfig = ''
        def zj [name?: string] {
          if "ZELLIJ" in $env {
            print "already inside a Zellij session"
            return
          }
          let dir = ($env.PWD | path basename)
          let default_name = if ($dir | is-empty) { "root" } else { $dir }
          zellij attach --create ($name | default $default_name)
        }
      '';

      xdg.desktopEntries.zellij-inbox = {
        name = "Zellij Inbox";
        exec = "zellij terminal --inbox";
        terminal = false;
      };
    };
}
