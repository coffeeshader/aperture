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
