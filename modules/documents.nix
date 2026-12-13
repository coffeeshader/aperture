{ config, ... }:
let
  m = config.flake.nixosModules;
in
{
  flake.nixosModules.desktop = m.documents;

  flake.nixosModules.documents.imports = [
    m.latex
    m.libreoffice
    m.typst
    m.sioyek
  ];

  flake.homeModules.latex =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.texliveBasic.withPackages (
          ps: with ps; [
            wrapfig
            capt-of
            ulem
            ec
            cm-super
            dvisvgm
            amsmath
            amsfonts
            xcolor
            newtx
            fontaxes
            xkeyval
            etoolbox
            xstring
            kastrup
          ]
        ))
      ];
    };

  flake.homeModules.libreoffice =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.libreoffice-qt ];
    };

  flake.homeModules.typst =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.typst
        pkgs.tinymist
      ];
    };

  flake.homeModules.sioyek =
    { config, ... }:
    {
      programs.sioyek = {
        enable = true;

        config = {
          should_load_tutorial_when_no_other_file = "0";
          collapsed_toc = "1";
          ui_font = config.theme.font.family;
          should_launch_new_window = "1";
          startup_commands = [ "toggle_custom_color" ];
        };

        bindings = {
          move_up = "k";
          move_down = "j";
          move_left = "h";
          move_right = "l";
        };
      };

      xdg.mimeApps.defaultApplications."application/pdf" = "sioyek.desktop";
    };
}
