{ pkgs, ... }:

{
  imports = [
    ../../modules/home/emacs.nix
    ../../modules/home/fonts.nix
    ../../modules/home/git.nix
    ../../modules/home/languages/data-formats.nix
    ../../modules/home/languages/dockerfile.nix
    ../../modules/home/languages/go.nix
    ../../modules/home/languages/protobuf.nix
    ../../modules/home/languages/python.nix
    ../../modules/home/languages/web.nix
    ../../modules/home/niri.nix
    ../../modules/home/noctalia.nix
  ];

  home.username = "arman";
  home.homeDirectory = "/home/arman";

  home.sessionVariables = {
    EDITOR = "emacs";
  };

  home.packages = with pkgs; [
    ripgrep
    fd
    curl
    aria2
    python314Packages.oathtool
    throne
    vlc
    telegram-desktop
  ];

  programs.firefox.enable = true;

  programs.home-manager.enable = true;

  home.stateVersion = "26.05";
}
