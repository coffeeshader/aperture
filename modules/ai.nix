{ config, inputs, ... }:
let
  inherit (config.aperture) devEnvDir;
  m = config.flake.nixosModules;

  sandboxWritableRoots = [
    "${devEnvDir}/cargo"
    "${devEnvDir}/maven/repository"
    "${devEnvDir}/maven/wrapper"
    "${devEnvDir}/zig/global-cache"
  ];
in
{
  flake.nixosModules.desktop = m.ai;

  flake.nixosModules.ai.imports = [
    m.claude-code
    m.autolith
    m.antigravity
  ];

  flake.nixosModules.claude-code =
    { lib, pkgs, ... }:
    let
      permPath = path: if lib.hasPrefix "/" path then "/${path}" else path;

      privatePaths = [
        "~/Vault"
        "~/Notes"
        "~/.thunderbird"
        "~/.config/syncthing"
        "~/.local/share/syncthing"
        "~/.config/streamrip"
        "~/.config/vesktop"
        "~/.config/net.imput.helium"
        "~/.cache/net.imput.helium"
        "~/.librewolf"
        "~/.config/librewolf"
        "~/.cache/librewolf"
      ];

      cargoCredentials = [
        "~/.cargo/credentials"
        "~/.cargo/credentials.toml"
        "${devEnvDir}/cargo/credentials"
        "${devEnvDir}/cargo/credentials.toml"
      ];

      denyDir = path: [
        "Read(${permPath path}/**)"
        "Edit(${permPath path}/**)"
      ];

      denyFile = path: [
        "Read(${permPath path})"
        "Edit(${permPath path})"
      ];
    in
    {
      environment.etc."claude-code/managed-settings.json".source =
        (pkgs.formats.json { }).generate "claude-code-managed-settings.json"
          {
            env = {
              DISABLE_TELEMETRY = "1";
              DISABLE_ERROR_REPORTING = "1";
              CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
            };

            cleanupPeriodDays = 14;

            attribution = {
              commit = "";
              pr = "";
            };

            permissions = {
              defaultMode = "default";
              disableBypassPermissionsMode = "disable";

              allow = [
                "Bash(git status)"
                "Bash(git diff *)"
                "Bash(git log *)"
              ];

              deny = [
                "Read(**/.env)"
                "Read(**/.env.*)"
                "Edit(**/.env)"
                "Edit(**/.env.*)"
                "Read(~/.ssh/**)"
                "Edit(~/.ssh/**)"
              ]
              ++ lib.concatMap denyFile cargoCredentials
              ++ lib.concatMap denyDir privatePaths;
            };

            sandbox = {
              enabled = true;
              failIfUnavailable = true;
              allowUnsandboxedCommands = true;

              filesystem = {
                allowWrite = sandboxWritableRoots;
                denyRead = [ "~/.ssh" ] ++ cargoCredentials ++ privatePaths;
                denyWrite = cargoCredentials;
              };

              network.allowedDomains = [
                "github.com"
                "api.github.com"
                "raw.githubusercontent.com"
                "codeload.github.com"
                "objects.githubusercontent.com"
                "release-assets.githubusercontent.com"

                "codeberg.org"
                "git.sr.ht"

                "cache.nixos.org"
                "channels.nixos.org"
                "releases.nixos.org"
                "search.nixos.org"

                "crates.io"
                "static.crates.io"
                "index.crates.io"
                "docs.rs"

                "ziglang.org"

                "repo.maven.apache.org"
                "repo1.maven.org"

                "developer.mozilla.org"
              ];
            };
          };
    };

  flake.homeModules.claude-code =
    { config, lib, ... }:
    {
      home.activation.createSandboxWritableRoots = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run mkdir -p ${lib.escapeShellArgs sandboxWritableRoots}
      '';

      programs.claude-code = {
        enable = true;
        configDir = "${config.xdg.dataHome}/claude";
      };
    };

  flake.homeModules.autolith =
    { pkgs, ... }:
    let
      autolith = pkgs.symlinkJoin {
        name = "autolith-wrapped";
        paths = [ inputs.autolith.packages.${pkgs.stdenv.hostPlatform.system}.default ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/autolith \
            --run 'export AUTOLITH_EMACS_SERVER="''${AUTOLITH_EMACS_SERVER:-$XDG_RUNTIME_DIR/emacs/server}"' \
            --set DO_NOT_TRACK 1 \
            --set AUTOLITH_TELEMETRY off \
            --set AUTOLITH_NO_UPDATE_CHECK 1 \
            --set AUTOLITH_SUPPRESS_UPDATE_OFFER 1
        '';
        meta.mainProgram = "autolith";
      };
    in
    {
      home.packages = [ autolith ];
    };

  flake.homeModules.antigravity =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.antigravity-cli ];
    };
}
