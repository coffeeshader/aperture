{ config, inputs, ... }:
let
  inherit (config.aperture) user repoRoot;
in
{
  flake.nixosModules.base = config.flake.nixosModules.core;

  flake.nixosModules.core =
    { pkgs, ... }:
    {
      nix = {
        registry.aperture.flake = inputs.self;

        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
            "pipe-operators"
          ];
          auto-optimise-store = true;
        };
      };

      programs.tack.enable = true;

      programs.nh = {
        enable = true;
        flake = repoRoot;

        clean = {
          enable = true;
          extraArgs = "--keep 5 --keep-since 14d";
        };
      };

      environment.sessionVariables.NH_ELEVATION_STRATEGY = "run0";

      nixpkgs.config.allowUnfree = true;

      boot.loader = {
        systemd-boot = {
          enable = true;
          editor = false;
          configurationLimit = 10;
        };
        efi.canTouchEfiVariables = true;
      };

      networking.networkmanager.enable = true;

      services.resolved = {
        enable = true;
        settings.Resolve.LLMNR = "false";
      };

      zramSwap.enable = true;

      services.fstrim.enable = true;

      time.timeZone = "Europe/Lisbon";

      i18n.defaultLocale = "en_US.UTF-8";

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "pt_PT.UTF-8";
        LC_IDENTIFICATION = "pt_PT.UTF-8";
        LC_MEASUREMENT = "pt_PT.UTF-8";
        LC_MONETARY = "pt_PT.UTF-8";
        LC_NAME = "pt_PT.UTF-8";
        LC_NUMERIC = "pt_PT.UTF-8";
        LC_PAPER = "pt_PT.UTF-8";
        LC_TELEPHONE = "pt_PT.UTF-8";
        LC_TIME = "en_GB.UTF-8";
      };

      users.users.${user} = {
        isNormalUser = true;
        description = "Hélder Rodrigues";
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };

      environment.systemPackages = [ pkgs.git ];

      # Use run0 instead of sudo
      security = {
        sudo.enable = false;

        run0 = {
          enable = true;
          persistentAuth.enable = true;
        };
      };

      system.tools.nixos-rebuild.enableRun0Elevation = true;
    };

  flake.homeModules.core =
    { pkgs, ... }:
    {
      xdg.enable = true;
      xdg.autostart.enable = true;

      home.packages = [
        pkgs.fastfetch
        pkgs.fd
        pkgs.ripgrep
      ];

      programs.btop.enable = true;

      programs.helix = {
        enable = true;
        settings.editor = {
          line-number = "relative";
          cursor-shape.insert = "bar";
        };
      };
    };
}
