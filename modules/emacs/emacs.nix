{ config, inputs, ... }:
let
  inherit (config.aperture) repoRoot;
in
{
  flake.nixosModules.desktop = config.flake.nixosModules.emacs;

  flake.nixosModules.emacs =
    { ... }:
    {
      nixpkgs.overlays = [
        inputs.emacs-overlay.overlays.package
        inputs.emacs-overlay.overlays.emacs
      ];
    };

  flake.homeModules.emacs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # The emacs-overlay's igc snapshot lags behind feature/igc3.
      emacsIgcPgtk =
        let
          version = "0-unstable-${lib.substring 0 8 inputs._meta.emacs-igc-src.rev}";
        in
        pkgs.emacs-igc-pgtk.overrideAttrs (old: {
          inherit version;
          name = "emacs-igc-pgtk-${version}";
          src = inputs.emacs-igc-src;

          configureFlags = old.configureFlags ++ [
            "--enable-link-time-optimization"
            "CFLAGS=-O2"
          ];

          env = (old.env or { }) // {
            NIX_CFLAGS_COMPILE = toString (old.env.NIX_CFLAGS_COMPILE or "") + " -march=native -pipe";
          };
          NIX_ENFORCE_NO_NATIVE = false;
          preferLocalBuild = true;
          allowSubstitutes = false;
        });

      emacsPgtk = (pkgs.emacsPackagesFor emacsIgcPgtk).emacsWithPackages config.programs.emacs.extraPackages;
      launcher =
        name: package:
        pkgs.writeShellScriptBin name ''
          exec ${package}/bin/emacs "$@"
        '';
      editor = pkgs.writeShellScript "emacs-editor" ''
        exec ${config.programs.emacs.finalPackage}/bin/emacsclient -c --alternate-editor= "$@"
      '';
    in
    {
      programs.emacs = {
        enable = true;
        package = pkgs.emacs-pwayl;
        extraPackages =
          epkgs: with epkgs; [
            dashboard
            catppuccin-theme
            ligature
            nerd-icons
            doom-modeline
            ultra-scroll
            vertico
            marginalia
            consult
            orderless
            corfu
            eldoc-box
            dape
            rust-mode
            zig-mode
            glsl-mode
            typst-ts-mode
            ws-butler
            vundo
            meow
            ace-window
            magit
            forge
            diff-hl
            markdown-mode
            nix-mode
            envrc
            org-roam
            org-modern
            org-appear
            org-fragtog

            (treesit-grammars.with-grammars (
              grammars: with grammars; [
                tree-sitter-rust
                tree-sitter-java
                tree-sitter-python
                tree-sitter-c
                tree-sitter-cpp
                tree-sitter-typst
              ]
            ))
          ];
      };

      services.emacs = {
        enable = true;
        startWithUserSession = "graphical";
      };

      home.packages = [
        (launcher "emacs-pwayl" config.programs.emacs.finalPackage)
        (launcher "emacs-pgtk" emacsPgtk)
      ];

      home.sessionVariables = {
        EDITOR = "${editor}";
        VISUAL = "${editor}";
      };

      xdg.configFile."emacs/early-init.el".source =
        config.lib.file.mkOutOfStoreSymlink "${repoRoot}/modules/emacs/early-init.el";
      xdg.configFile."emacs/init.el".source =
        config.lib.file.mkOutOfStoreSymlink "${repoRoot}/modules/emacs/init.el";
      xdg.configFile."emacs/lisp".source =
        config.lib.file.mkOutOfStoreSymlink "${repoRoot}/modules/emacs/lisp";
      xdg.configFile."emacs/aperture.svg".source =
        config.lib.file.mkOutOfStoreSymlink "${repoRoot}/modules/emacs/aperture.svg";

      xdg.configFile."emacs/font.el".text = ''
        ;;; -*- lexical-binding: t; -*-
        (set-face-attribute 'default nil :family "${config.theme.font.family}" :height ${
          toString (config.theme.font.size * 10)
        })
      '';

      xdg.configFile."emacs/theme.el".text = ''
        ;;; -*- lexical-binding: t; -*-
        (setq catppuccin-flavor '${config.catppuccin.flavor})
        (defvar aperture-accent '${config.catppuccin.accent})
        (defvar aperture-oled ${if config.theme.oled then "t" else "nil"})
      ''
      + lib.optionalString config.theme.oled (
        config.theme.oledColors
        |> lib.mapAttrsToList (name: c: "(catppuccin-set-color '${name} \"#${c.to}\")")
        |> lib.concatStringsSep "\n"
      );
    };
}
