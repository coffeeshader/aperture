{ pkgs, ... }:

{
  imports = [
    ./repo.nix
    ./idle.nix
    ./theme.nix
    ./git.nix
    ./ssh.nix
    ./shell.nix
    ./terminal.nix
    ./emacs.nix
    ./discord.nix
    ./browser.nix
    ./mail.nix
    ./passwords.nix
    ./documents.nix
    ./files.nix
    ./media.nix
    ./music.nix
    ./development.nix
    ./graphics.nix
  ];

  xdg.enable = true;
  xdg.autostart.enable = true;

  home.packages = [
    pkgs.fastfetch
    pkgs.fd
    pkgs.ripgrep
  ];

  programs.btop.enable = true;
}
