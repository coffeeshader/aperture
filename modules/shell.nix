{ config, ... }:
let
  inherit (config.aperture) user repoRoot;
in
{
  flake.nixosModules.base = config.flake.nixosModules.shell;

  flake.nixosModules.shell =
    { pkgs, ... }:
    {
      users.users.${user}.shell = pkgs.yash;
      environment.shells = [ pkgs.yash ];
    };

  flake.homeModules.shell =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      hmSessionVars = ''
        if [ -f "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh" ]; then
          . "${config.home.profileDirectory}/etc/profile.d/hm-session-vars.sh"
        fi
      '';
    in
    {
      programs.bat.enable = true;
      programs.zoxide.enable = true;

      programs.nushell = {
        enable = true;
        loadSessionVariables = false;

        settings = {
          edit_mode = "vi";
          show_banner = false;
          history = {
            max_size = 5000;
            file_format = "sqlite";
          };
        };

        shellAliases = {
          cat = "bat";
          nrs = "nh os switch";
          ff = "fastfetch";
        };

        extraConfig = ''
          def nru [] {
            let flake = ($env.NH_FLAKE? | default "${repoRoot}")
            let lock = ".tack/pins.lock.json"
            do { cd $flake; tack update }
            nh os switch $flake
            let changed = (git -C $flake diff --quiet -- $lock | complete | get exit_code) != 0
            if $changed {
              git -C $flake commit -m "tack: update pins" -- $lock
            }
          }
        '';

        plugins = [
          pkgs.nushellPlugins.formats
          pkgs.nushellPlugins.query
          pkgs.nushellPlugins.gstat
        ];

        environmentVariables = {
          PROMPT_COMMAND = lib.hm.nushell.mkNushellInline ''
            {||
              let pwd = ($env.PWD | str replace $env.HOME "~")
              let host = (sys host | get hostname | split row "." | first)
              let colors = $env.config.color_config

              $"(ansi { fg: $colors.shape_operator attr: b })($env.USER)(ansi { fg: $colors.shape_filepath attr: b })@(ansi { fg: $colors.shape_keyword attr: b })($host)(ansi reset) (ansi { fg: $colors.shape_garbage })($pwd)(ansi reset) "
            }
          '';
          PROMPT_INDICATOR = "";
          PROMPT_INDICATOR_VI_INSERT = "";
          PROMPT_INDICATOR_VI_NORMAL = ": ";
        };
      };

      xdg.configFile."yash/profile".text = hmSessionVars;

      xdg.configFile."yash/rc".text = hmSessionVars + ''

        if [ "''${TERM:-}" != "dumb" ] && command -v nu >/dev/null 2>&1 && [ "$(ps -o comm= -p $PPID)" != "nu" ]; then
          exec nu
        fi
      '';
    };
}
