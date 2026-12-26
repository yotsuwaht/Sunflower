{ ... }:

let
  vars = import ../lib/variables.nix;
in

{
  imports = [
    ./git
    ./zsh
    ./kitty
    ./tmux
    ./fastfetch
    ./ssh
    ./xdg
    ./neovim
    ./hyprland
    ./quickshell
    ./obsidian
    ./theme
    ./mpv
    ./thunar
    ./apps
    ./rustudio
  ];

  xdg.systemDirs.data = [
     "/var/lib/flatpak/exports/share"
     "/home/yobber/.local/share/flatpak/exports/share"
  ];

  home.username = vars.user.username;
  home.homeDirectory = "/home/${vars.user.username}";
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
}
