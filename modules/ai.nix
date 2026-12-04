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

  sandboxRootsModule = {
    key = "aperture#ai-sandbox-writable-roots";
    imports = [
      (
        { lib, ... }:
        {
          home.activation.createSandboxWritableRoots = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            run mkdir -p ${lib.escapeShellArgs sandboxWritableRoots}
          '';
        }
      )
    ];
  };
in
{
  flake.nixosModules.desktop = m.ai;

  flake.nixosModules.ai.imports = [
    m.claude-code
    m.codex
    m.autolith
    m.antigravity
  ];

  flake.nixosModules.claude-code =
    { lib, pkgs, ... }:
    let
      privatePaths = [
        "~/Vault"
        "~/Notes"
        "~/.config/syncthing"
        "~/.local/share/syncthing"
        "~/.config/net.imput.helium"
        "~/.cache/net.imput.helium"
        "~/.librewolf"
        "~/.config/librewolf"
        "~/.cache/librewolf"
      ];

      denyAccess = path: [
        "Read(${path}/**)"
        "Edit(${path}/**)"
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

              ask = [
                "Bash(dangerouslyDisableSandbox:true)"
              ];

              allow = [
                "Bash(git status)"
                "Bash(git diff *)"
                "Bash(git log *)"
              ];

              deny = [
                "Read(./.env)"
                "Read(./.env.*)"
                "Read(~/.ssh/**)"
                "Read(~/.cargo/credentials)"
                "Read(~/.cargo/credentials.toml)"
                "Read(~/.dev-env/cargo/credentials)"
                "Read(~/.dev-env/cargo/credentials.toml)"
              ]
              ++ lib.concatMap denyAccess privatePaths;
            };

            sandbox = {
              enabled = true;
              failIfUnavailable = true;
              allowUnsandboxedCommands = true;

              filesystem.allowWrite = sandboxWritableRoots;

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
    { config, ... }:
    {
      imports = [ sandboxRootsModule ];

      programs.claude-code = {
        enable = true;
        configDir = "${config.xdg.dataHome}/claude";
      };
    };

  flake.nixosModules.codex =
    { pkgs, ... }:
    {
      environment.etc."codex/requirements.toml".source =
        (pkgs.formats.toml { }).generate "codex-requirements.toml"
          {
            allowed_approval_policies = [ "on-request" ];

            allowed_sandbox_modes = [
              "workspace-write"
              "read-only"
            ];

            feedback.enabled = false;
          };

      environment.etc."codex/managed_config.toml".source =
        (pkgs.formats.toml { }).generate "codex-managed-config.toml"
          {
            analytics.enabled = false;

            sandbox_workspace_write.writable_roots = sandboxWritableRoots;

            otel = {
              exporter = "none";
              metrics_exporter = "none";
              trace_exporter = "none";
              log_user_prompt = false;
            };
          };
    };

  flake.homeModules.codex =
    { config, lib, ... }:
    {
      imports = [ sandboxRootsModule ];

      home.sessionVariables.CODEX_HOME = "${config.xdg.dataHome}/codex";

      home.activation.createCodexHome = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run mkdir -p -m 700 ${lib.escapeShellArg "${config.xdg.dataHome}/codex"}
      '';

      programs.codex.enable = true;
    };

  flake.homeModules.autolith =
    { pkgs, ... }:
    let
      autolith = pkgs.symlinkJoin {
        name = "autolith-wrapped";
        paths = [ inputs.autolith.packages.${pkgs.stdenv.hostPlatform.system}.default ];
        nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
        postBuild = ''
          wrapProgram $out/bin/autolith \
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
