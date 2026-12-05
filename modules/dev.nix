{ config, ... }:
let
  inherit (config.aperture) devEnvDir;
in
{
  flake.nixosModules.desktop = config.flake.nixosModules.dev;

  flake.homeModules.dev =
    { config, pkgs, ... }:
    let
      freezeFont =
        pkgs.runCommand "CommitMonoAperture-400-Regular.woff2" { nativeBuildInputs = [ pkgs.woff2 ]; }
          ''
            cp ${../packages/commit-mono/CommitMonoAperture-400-Regular.otf} font.otf
            woff2_compress font.otf
            mv font.woff2 $out
          '';
    in
    {
      home.packages = [
        pkgs.nil
        pkgs.nixfmt
        pkgs.raddebugger

        (pkgs.symlinkJoin {
          name = "freeze-wrapped";
          paths = [ pkgs.charm-freeze ];
          nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
          postBuild = ''
            wrapProgram $out/bin/freeze --add-flags "--config full --theme catppuccin-${config.catppuccin.flavor} --border.color #${config.theme.palette.surface1} --output freeze.svg" \
              --add-flags "--font.family CommitMonoAperture --font.file ${freezeFont}"
          '';
          meta.mainProgram = "freeze";
        })
      ];

      home.sessionVariables = {
        CARGO_HOME = "${devEnvDir}/cargo";
        MAVEN_USER_HOME = "${devEnvDir}/maven";
        MAVEN_ARGS = "--settings ${devEnvDir}/maven/settings.xml";
        ZIG_GLOBAL_CACHE_DIR = "${devEnvDir}/zig/global-cache";
      };

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      home.file.".dev-env/maven/settings.xml".text = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <settings xmlns="http://maven.apache.org/SETTINGS/1.2.0"
                  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                  xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.2.0 https://maven.apache.org/xsd/settings-1.2.0.xsd">
          <localRepository>${devEnvDir}/maven/repository</localRepository>
        </settings>
      '';
    };
}
