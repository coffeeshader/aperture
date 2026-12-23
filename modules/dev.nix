{ config, ... }:
let
  inherit (config.aperture) devEnvDir;
  mavenHome = "${devEnvDir}/maven";
  mavenSettings = "${mavenHome}/settings.xml";
in
{
  flake.nixosModules.desktop = config.flake.nixosModules.dev;

  flake.homeModules.dev =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.nil
        pkgs.nixfmt
      ];

      home.sessionVariables = {
        CARGO_HOME = "${devEnvDir}/cargo";
        MAVEN_USER_HOME = mavenHome;
        MAVEN_ARGS = "--settings ${mavenSettings}";
        ZIG_GLOBAL_CACHE_DIR = "${devEnvDir}/zig/global-cache";
      };

      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
      };

      home.file.${mavenSettings}.text = ''
        <?xml version="1.0" encoding="UTF-8"?>
        <settings xmlns="http://maven.apache.org/SETTINGS/1.2.0"
                  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
                  xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.2.0 https://maven.apache.org/xsd/settings-1.2.0.xsd">
          <localRepository>${mavenHome}/repository</localRepository>
        </settings>
      '';
    };
}
