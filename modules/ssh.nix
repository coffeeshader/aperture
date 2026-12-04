{ config, ... }:
{
  flake.nixosModules.base = config.flake.nixosModules.ssh;

  flake.nixosModules.ssh =
    { ... }:
    {
      programs.ssh = {
        startAgent = true;
        enableAskPassword = true;
      };

      environment.sessionVariables.SSH_ASKPASS_REQUIRE = "prefer";
    };

  flake.homeModules.ssh =
    { ... }:
    {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = {
          "*" = {
            AddKeysToAgent = "yes";
          };
          "github.com git.sr.ht codeberg.org" = {
            User = "git";
            IdentityFile = "~/.ssh/id_ed25519_sk_ciri";
            IdentitiesOnly = "yes";
          };
        };
      };
    };
}
