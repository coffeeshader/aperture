{ config, inputs, ... }:
let
  m = config.flake.nixosModules;
in
{
  flake.nixosModules.desktop = m.ai;

  flake.nixosModules.ai.imports = [
    m.autolith
    m.antigravity
  ];

  flake.homeModules.autolith =
    { pkgs, ... }:
    let
      autolith = pkgs.symlinkJoin {
        name = "autolith-wrapped";
        paths = [ inputs.autolith.packages.${pkgs.stdenv.hostPlatform.system}.default ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          for program in autolith aui; do
            wrapProgram "$out/bin/$program" \
              --run 'export AUTOLITH_EMACS_SERVER="''${AUTOLITH_EMACS_SERVER:-$XDG_RUNTIME_DIR/emacs/server}"' \
              --set DO_NOT_TRACK 1 \
              --set AUTOLITH_TELEMETRY off \
              --set AUTOLITH_NO_UPDATE_CHECK 1 \
              --set AUTOLITH_SUPPRESS_UPDATE_OFFER 1
          done
        '';
        meta.mainProgram = "autolith";
      };
    in
    {
      home.packages = [ autolith ];

      xdg.desktopEntries.aui = {
        name = "AUI";
        genericName = "Autolith GUI";
        exec = "${autolith}/bin/aui";
        icon = "${autolith}/share/aui/assets/icon.png";
        terminal = false;
        categories = [ "Development" ];
      };
    };

  flake.homeModules.antigravity =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.antigravity-cli ];
    };
}
