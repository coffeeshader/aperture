{ config, ... }:
{
  flake.nixosModules.desktop = config.flake.nixosModules.mail;

  flake.homeModules.mail =
    { ... }:
    {
      programs.thunderbird = {
        enable = true;
        profiles.default = {
          isDefault = true;
          settings."mail.tabs.drawInTitlebar" = false;
        };
      };

      catppuccin.thunderbird.profile = "default";

      accounts.email.accounts.personal = {
        primary = true;
        address = "me@shader.coffee";
        userName = "me@shader.coffee";
        realName = "Hélder Rodrigues";

        imap = {
          host = "mail.kagimail.com";
          port = 993;
        };

        smtp = {
          host = "mail.kagimail.com";
          port = 465;
        };

        thunderbird.enable = true;
      };
    };
}
