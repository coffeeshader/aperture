{
  pkgs,
  inputs,
  user,
  ...
}:

{
  nixpkgs.overlays = [ inputs.millennium.overlays.default ];

  users.users.${user}.extraGroups = [ "gamemode" ];

  boot.kernelModules = [ "ntsync" ];

  programs.steam = {
    enable = true;
    package = pkgs.millennium-steam;
    extraCompatPackages = [ pkgs.proton-ge-bin ];

    gamescopeSession.enable = false;
    extest.enable = true;

    remotePlay.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  programs.gamescope = {
    enable = true;
    capSysNice = false;
  };

  programs.gamemode = {
    enable = true;
    enableRenice = true;

    settings = {
      general = {
        renice = 11;
      };
    };
  };

  environment.sessionVariables.ENABLE_LAYER_MESA_ANTI_LAG = "1";
}
