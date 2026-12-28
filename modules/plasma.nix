{ config, inputs, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.plasma;

  flake.nixosModules.plasma =
    { lib, pkgs, ... }:
    {
      services = {
        displayManager.plasma-login-manager.enable = true;
        desktopManager.plasma6.enable = true;
      };

      environment.plasma6.excludePackages = [
        pkgs.kdePackages.elisa
        pkgs.kdePackages.okular
        pkgs.kdePackages.khelpcenter
        pkgs.kdePackages.plasma-browser-integration
        pkgs.kdePackages.krdp
        pkgs.kdePackages.kate
        pkgs.kdePackages.ktexteditor
        pkgs.kdePackages.spectacle
        pkgs.kdePackages.gwenview
        pkgs.kdePackages.konsole
        pkgs.kdePackages.plasma-keyboard
        pkgs.kdePackages.qtvirtualkeyboard
        pkgs.kdePackages.union
        pkgs.kdePackages.aurorae
        pkgs.kdePackages.qrca
        pkgs.kdePackages.baloo-widgets
      ];

      environment.systemPackages = [
        (pkgs.symlinkJoin {
          inherit (pkgs.klassy) pname version;
          paths = [ pkgs.klassy ];
          # Use the current KDE colour scheme for panels and widgets.
          postBuild = ''
            rm "$out"/share/plasma/desktoptheme/klassy-{dark,light}/colors
          '';
        })
      ];

      programs.kde-pim.enable = false;

      programs.kdeconnect.enable = true;

      security.pam.services = {
        login.kwallet.enable = lib.mkForce false;
        kde.kwallet.enable = lib.mkForce false;
      };

      qt = {
        enable = true;
        platformTheme = "kde";
      };
    };

  flake.homeModules.plasma =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config) idle;
      inherit (config.catppuccin) flavor accent;
      cursor = config.home.pointerCursor;
      inherit (config.plasma) panel;

      idleProfile = suspend: {
        dimDisplay =
          if idle.dimAfter == null then
            { enable = false; }
          else
            {
              enable = true;
              idleTimeout = idle.dimAfter;
            };
        turnOffDisplay.idleTimeout = if idle.screenOffAfter == null then "never" else idle.screenOffAfter;
        autoSuspend =
          if suspend && idle.suspendAfter != null then
            {
              action = "sleep";
              idleTimeout = idle.suspendAfter;
            }
          else
            { action = "nothing"; };
      };
    in
    {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

      options.plasma.panel = {
        location = lib.mkOption {
          type = lib.types.enum [
            "top"
            "bottom"
            "left"
            "right"
          ];
          default = "top";
          description = "Screen edge where the Plasma panel is placed";
        };
        lengthMode = lib.mkOption {
          type = lib.types.enum [
            "fill"
            "fit"
            "custom"
          ];
          default = "fit";
          description = "Panel length mode";
        };
        minLength = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "Minimum panel length when lengthMode is custom";
        };
        maxLength = lib.mkOption {
          type = lib.types.nullOr lib.types.ints.positive;
          default = null;
          description = "Maximum panel length when lengthMode is custom";
        };
      };

      config = {
        home.packages = [
          (pkgs.catppuccin-kde.override {
            flavour = [ flavor ];
            accents = [ accent ];
          })
          pkgs.flameshot
        ];

        xdg.configFile."plasma-workspace/env/hm-session-vars.sh".text = ''
          . ${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh
        '';

        programs.plasma = {
          enable = true;

          workspace = {
            theme = "klassy-dark";
            widgetStyle = "Klassy";
            windowDecorations = {
              library = "org.kde.klassy";
              theme = "Klassy";
            };
            colorScheme = "Catppuccin${lib.toSentenceCase flavor}${lib.toSentenceCase accent}";
            iconTheme = "Papirus-Dark";
            wallpaperPlainColor = "0,0,0";
            clickItemTo = "open";
            cursor = {
              theme = cursor.name;
              inherit (cursor) size;
            };
          };

          input.keyboard.numlockOnStartup = "on";

          kwin = {
            virtualDesktops = {
              number = 9;
              rows = lib.mkDefault 1;
            };
            effects.desktopSwitching.animation = lib.mkDefault "fade";
          };

          powerdevil = {
            AC = idleProfile (!idle.suspendOnBatteryOnly) // {
              powerProfile = "performance";
            };
            battery = idleProfile true // {
              powerProfile = "balanced";
            };
            lowBattery = idleProfile true // {
              powerProfile = "powerSaving";
            };
          };

          kscreenlocker = {
            autoLock = idle.lockAfter != null;
            timeout = lib.mkIf (idle.lockAfter != null) ((idle.lockAfter + 59) / 60);
          };

          panels = [
            (
              {
                inherit (panel) location lengthMode;
                height = 46;
                floating = true;
                hiding = "autohide";
                alignment = "center";
                widgets = [
                  "org.kde.plasma.kickoff"
                  {
                    iconTasks.launchers = [
                      "applications:systemsettings.desktop"
                      "preferred://filemanager"
                      "applications:com.mitchellh.ghostty.desktop"
                      "applications:librewolf.desktop"
                      "applications:helium.desktop"
                      "applications:emacsclient.desktop"
                      "applications:vesktop.desktop"
                      "applications:steam.desktop"
                    ];
                  }
                  "org.kde.plasma.marginsseparator"
                  "org.kde.plasma.colorpicker"
                  "org.kde.plasma.systemtray"
                  "org.kde.plasma.digitalclock"
                  "org.kde.plasma.showdesktop"
                ];
              }
              // lib.optionalAttrs (panel.minLength != null) { inherit (panel) minLength; }
              // lib.optionalAttrs (panel.maxLength != null) { inherit (panel) maxLength; }
            )
          ];

          shortcuts = {
            "services/com.mitchellh.ghostty.desktop"._launch = "Meta+Return";
            "services/emacsclient.desktop"._launch = "Meta+E";
            "services/helium.desktop"._launch = "Meta+B";
            "services/rmpc.desktop"._launch = "Meta+M";
            "services/org.kde.krunner.desktop"._launch = "Meta+Space";

            "services/org.kde.dolphin.desktop"._launch = [ ];

            org_kde_powerdevil.powerProfile = "Battery";

            plasmashell = lib.mergeAttrsList (
              map (i: { "activate task manager entry ${toString i}" = [ ]; }) (lib.range 1 9)
            );

            kwin = {
              Overview = "Meta+O";
            }
            // lib.mergeAttrsList (
              map (
                i:
                let
                  n = toString i;
                in
                {
                  "Switch to Desktop ${n}" = "Meta+${n}";
                  "Window to Desktop ${n}" = lib.mkDefault "Meta+Ctrl+${n}";
                }
              ) (lib.range 1 9)
            );
          };

          hotkeys.commands =
            let
              rmpc = lib.getExe config.programs.rmpc.package;
              flameshot = lib.getExe pkgs.flameshot;
            in
            {
              screenshot-area = {
                name = "Screenshot an area";
                keys = [
                  "Meta+S"
                  "Print"
                ];
                command = "${flameshot} gui";
              };
              screenshot-screen = {
                name = "Screenshot the screen";
                key = "Meta+Shift+S";
                command = "${flameshot} screen --clipboard";
              };
              rmpc-volume-down = {
                name = "Decrease rmpc volume";
                key = "Meta+;";
                command = "${rmpc} volume -5";
              };
              rmpc-volume-up = {
                name = "Increase rmpc volume";
                key = "Meta+'";
                command = "${rmpc} volume +5";
              };
              rmpc-toggle-pause = {
                name = "Toggle rmpc playback";
                key = "Meta+Shift+M";
                command = "${rmpc} togglepause";
              };
            };

          configFile = {
            kdeglobals.General = {
              TerminalApplication = "ghostty";
              TerminalService = "com.mitchellh.ghostty.desktop";
            };
            kdeglobals.KDE.AnimationDurationFactor = 0.5;
            krunnerrc.Plugins = {
              baloosearchEnabled = false;
              krunner_appstreamEnabled = false;
              krunner_recentdocumentsEnabled = false;
              krunner_webshortcutsEnabled = false;
              krunner_bookmarksrunnerEnabled = false;
              krunner_sessionsEnabled = false;
              helprunnerEnabled = false;
            };
            ksmserverrc.General.loginMode = "emptySession";
            kwalletrc.KSecretD.Enabled = false;
            kwalletrc."org.freedesktop.secrets".apiEnabled = false;
            kwinrc."Effect-overview".BorderActivate = 9;
            kwinrc.Plugins.hidecursorEnabled = true;
            kwinrc."Effect-hidecursor" = {
              InactivityDuration = 3;
              HideOnTyping = true;
            };
          };
        };
      };
    };
}
