{ config, ... }:
let
  m = config.flake.nixosModules;
in
{
  flake.nixosConfigurations.chell = config.aperture.mkHost {
    name = "chell";
    modules = [
      ./_hardware.nix
      m.base
      m.desktop
      m.chell
    ];
  };

  flake.nixosModules.chell =
    { config, pkgs, ... }:
    {
      boot.initrd.luks.devices."luks-03a95711-7069-4e50-8c7a-72773eb452f0".allowDiscards = true;

      boot.kernelPackages = pkgs.linuxPackages_latest;
      boot.extraModulePackages = [ config.boot.kernelPackages.framework-laptop-kmod ];
      boot.kernelModules = [
        "cros_ec"
        "cros_ec_lpcs"
        "framework_laptop"
      ];

      services.fwupd.enable = true;
      services.fprintd.enable = true;

      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="0bda", ATTR{idProduct}=="8156", ATTR{power/autosuspend}="20"
      '';

      system.stateVersion = "26.05";
    };

  flake.homeModules.chell =
    { lib, pkgs, ... }:
    {
      programs.plasma.startup.startupScript.monitor.text = ''
        ${lib.getExe' pkgs.kdePackages.libkscreen "kscreen-doctor"} \
          output.eDP-2.scale.1.5 \
          output.eDP-2.vrrpolicy.always
      '';

      plasma.panel = {
        location = "bottom";
        lengthMode = "fit";
      };

      theme.oled = false;
      theme.font = {
        family = "CommitMonoAperture";
        size = 14;
      };

      idle = {
        dimAfter = 60;
        screenOffAfter = 120;
        lockAfter = 180;
        suspendAfter = 300;
        suspendOnBatteryOnly = true;
      };

      home.stateVersion = "26.05";
    };
}
