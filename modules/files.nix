{ config, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.files;

  flake.homeModules.files =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.kdePackages.ark
      ];

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = "org.kde.dolphin.desktop";

          "application/zip" = "org.kde.ark.desktop";
          "application/gzip" = "org.kde.ark.desktop";
          "application/x-tar" = "org.kde.ark.desktop";
          "application/x-compressed-tar" = "org.kde.ark.desktop";
          "application/x-bzip2-compressed-tar" = "org.kde.ark.desktop";
          "application/x-xz-compressed-tar" = "org.kde.ark.desktop";
          "application/x-zstd-compressed-tar" = "org.kde.ark.desktop";
          "application/x-7z-compressed" = "org.kde.ark.desktop";
          "application/vnd.rar" = "org.kde.ark.desktop";
        };
      };

      xdg.configFile."mimeapps.list".force = true;
    };
}
