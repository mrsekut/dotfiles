{ ... }:

{
  programs.home-manager.enable = true;

  home = {
    username = "mrsekut";
    homeDirectory = "/Users/mrsekut";
    stateVersion = "24.11";
  };

  imports = [
    ./options.nix
    ./nix
    ./editors
    ./languages
    ./terminals
    ./ai
    ./1password
    ./orbstack
    ./terraform

    # commands
    ./bat
    ./eza
    ./ripgrep
    ./ast-grep
    ./fzf

    # others
    ./git
    ./ssh
    ./book
    ./cosense-cli
    ./crit
    ./utils
    ./keyboard/karabiner
    ./gomi
    ./kubernetes
    ./yazi
    ./tmux
    ./launchd
    ./herdr
    ./orca
  ];
}
