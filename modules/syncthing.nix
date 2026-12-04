{ config, ... }:
let
  inherit (config.aperture) user;
in
{
  flake.nixosModules.base = config.flake.nixosModules.syncthing;

  flake.nixosModules.syncthing =
    { config, ... }:
    let
      homeDirectory = config.users.users.${user}.home;

      tailnetAddresses = host: [
        "tcp://${host}:22000"
        "dynamic"
      ];

      allDevices = {
        glados = {
          id = "MSMOCWY-FKLTHHO-ERQPZ42-HJVER5Z-KPW2Q2C-56RVHK5-2A4PION-3APWFAG";
          addresses = tailnetAddresses "glados";
        };
        chell = {
          id = "UB3ES7F-42DEIDB-STBTBQT-T47F5UU-IWGOD3S-QOOTLDG-ASBEAVN-QNKTYQE";
          addresses = tailnetAddresses "chell";
        };
        phone.id = "F6HJUKI-XSLZYZ3-COPRDER-LN7ZXWU-3CTNHEX-AKEIF4O-E6JUVOE-DV7NXAC";
        work-phone.id = "OJ2LI3Y-2MQYY3T-D4QZPQ3-UZDCKHR-LGZTLMA-L4GMPZF-Z5J3AUU-E7WC6QM";
      };

      devices = builtins.removeAttrs allDevices [
        config.networking.hostName
      ];
    in
    {
      services.syncthing = {
        enable = true;
        inherit user;
        group = "users";
        dataDir = homeDirectory;
        openDefaultPorts = true;

        overrideDevices = true;
        overrideFolders = true;

        settings = {
          inherit devices;

          folders.Music = {
            path = "${homeDirectory}/Music";
            type = if config.networking.hostName == "glados" then "sendonly" else "receiveonly";
            devices = builtins.attrNames devices;
          };

          folders.Notes = {
            path = "${homeDirectory}/Notes";
            type = "sendreceive";
            devices = builtins.attrNames devices;

            versioning = {
              type = "simple";
              fsPath = "${homeDirectory}/.local/share/syncthing/versions/Notes";
              params.keep = "10";
            };
          };

          folders.Vault = {
            path = "${homeDirectory}/Vault";
            type = if config.networking.hostName == "glados" then "sendonly" else "receiveonly";
            devices = builtins.attrNames devices;
          };

          options = {
            urAccepted = -1;
            globalAnnounceEnabled = false;
            relaysEnabled = false;
            natEnabled = false;
            crashReportingEnabled = false;
          };
        };
      };
    };
}
