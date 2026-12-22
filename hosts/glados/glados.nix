{ config, inputs, ... }:
let
  inherit (config.aperture) user;
  m = config.flake.nixosModules;
in
{
  flake.nixosConfigurations.glados = config.aperture.mkHost {
    name = "glados";
    modules = [
      ./_hardware.nix
      m.base
      m.desktop
      m.university
      m.blender
      m.hdr
      m.obs
      m.vr
      m.modding
      m.music-library
      m.torrent
      m.glados
    ];
  };

  flake.nixosModules.glados =
    { lib, pkgs, ... }:
    {
      boot.kernelPackages =
        inputs.nix-cachyos-kernel.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages-cachyos-latest;

      specialisation.linux-latest.configuration = {
        boot.kernelPackages = lib.mkForce pkgs.linuxPackages_latest;
      };

      fileSystems."/".options = [
        "noatime"
        "compress=zstd"
      ];
      fileSystems."/home".options = [
        "noatime"
        "compress=zstd"
      ];
      fileSystems."/nix".options = [
        "noatime"
        "compress=zstd"
      ];

      services.btrfs.autoScrub.enable = true;

      hardware.openrazer = {
        enable = true;
        users = [ user ];
      };

      services.syncthing.settings.folders = {
        Music.type = "sendonly";
        Vault.type = "sendonly";
      };

      system.stateVersion = "26.05";
    };

  flake.homeModules.glados =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      apply-display-settings = pkgs.writers.writeNuBin "apply-display-settings" {
        makeWrapperArgs = [
          "--prefix"
          "PATH"
          ":"
          (lib.makeBinPath [ pkgs.kdePackages.libkscreen ])
          "--add-flag"
          (toString config.hdr.sdrWhiteLevel)
          "--add-flag"
          (toString config.hdr.peakLuminance)
        ];
      } (builtins.readFile ./apply-display-settings.nu);
    in
    {
      home.packages = [
        pkgs.razergenie
        apply-display-settings
      ];

      programs.plasma.input.mice = [
        {
          name = "Razer Razer Viper V3 Pro";
          vendorId = "1532";
          productId = "00c1";
          acceleration = -0.6;
          accelerationProfile = "none";
        }
      ];

      hdr = {
        sdrWhiteLevel = 250;
        peakLuminance = 560;
      };

      programs.plasma.startup.startupScript.monitor.text = lib.getExe apply-display-settings;

      plasma.panel = {
        location = "top";
        lengthMode = "custom";
        minLength = 1355;
        maxLength = 3879;
      };

      theme.oled = true;

      idle = {
        dimAfter = 90;
        screenOffAfter = 150;
        lockAfter = 600;
      };

      home.stateVersion = "26.05";
    };
}
