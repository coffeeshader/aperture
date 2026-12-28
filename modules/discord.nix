{ config, inputs, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.discord;

  flake.homeModules.discord =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      tomlFormat = pkgs.formats.toml { };

      inherit (config.catppuccin) flavor accent;

      rgb =
        hex:
        [
          0
          2
          4
        ]
        |> map (i: builtins.substring i 2 hex |> lib.fromHexString |> toString)
        |> lib.concatStringsSep ", ";

      subs =
        config.theme.oledColors
        |> lib.mapAttrsToList (
          _: c: [
            {
              from = "#${c.from}";
              to = "#${c.to}";
            }
            {
              from = "rgba(${rgb c.from}";
              to = "rgba(${rgb c.to}";
            }
          ]
        )
        |> lib.concatLists;

      sedArgs = subs |> map (s: "-e 's/${s.from}/${s.to}/gI'") |> lib.concatStringsSep " ";

      guardEre =
        subs
        |> map (s: s.from)
        |> lib.concatStringsSep "|"
        |> lib.replaceStrings [ "(" ] [ "\\(" ];

      themeName = "catppuccin-${flavor}-${accent}-oled.theme";

      oledTheme =
        pkgs.runCommand "${themeName}.css"
          {
            src = "${inputs.catppuccin-discord}/dist/catppuccin-${flavor}-${accent}.theme.css";
          }
          ''
            sed ${sedArgs} "$src" > "$out"

            if grep -qiE '${guardEre}' "$out"; then
              echo "oled substitution missed occurrences of the ${flavor} palette" >&2
              grep -oiE '${guardEre}' "$out" | sort | uniq -c >&2
              exit 1
            fi
          '';
    in
    {
      catppuccin.vesktop.enable = !config.theme.oled;

      programs.vesktop = {
        enable = true;
        settings = {
          discordBranch = "stable";
          arRPC = true;
          nativeTitleBar = true;
          tray = true;
          minimizeToTray = true;
          hardwareAcceleration = true;
        };
        vencord = {
          themes = lib.mkIf config.theme.oled {
            ${themeName} = oledTheme;
          };
          settings = {
            autoUpdate = true;
            autoUpdateNotification = false;
            enabledThemes = lib.mkIf config.theme.oled [ "${themeName}.css" ];
            plugins = {
              FakeNitro.enabled = true;
              AnonymiseFileNames.enabled = true;
              BetterGifPicker.enabled = true;
              BiggerStreamPreview.enabled = true;
              CallTimer.enabled = true;
              ClearURLs.enabled = true;
              FixYoutubeEmbeds.enabled = true;
              ForceOwnerCrown.enabled = true;
              oneko.enabled = true;
            };
          };
        };
      };

      home.file."${config.xdg.configHome}/vesktop/settings.json".force = true;

      xdg.configFile."mprisence/config.toml".source = tomlFormat.generate "mprisence-config" {
        cover.provider.provider = [ "musicbrainz" ];
      };

      systemd.user.services.mprisence = {
        Unit = {
          Description = "Discord Rich Presence for MPRIS media players";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };

        Service = {
          ExecStart = lib.getExe pkgs.mprisence;
          Restart = "on-failure";
          RestartSec = 10;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };

      xdg.mimeApps.defaultApplications."x-scheme-handler/discord" = "vesktop.desktop";
    };
}
