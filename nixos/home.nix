{ pkgs, lib, ... }:
{
  imports = [ ./firefox.nix ];

  home.stateVersion = "25.05";

  # home.packages is for all NixOS packages without home manager support, or without special config
  home.packages = with pkgs; [
    wlr-randr kanshi wdisplays
    wl-clipboard grim slurp
    wmenu bluetui
    swaylock swayidle swaybg
    imagemagick satty
    brightnessctl
    ghostty neovim
    fastfetch oh-my-zsh
    htop pciutils
    zen-browser
    git-credential-manager
    signal-desktop proton-vpn
    vlc nextcloud-client
    docker-compose devcontainer coder
    (pkgs.dwl.override {
      configH = ../dwl/.dwl/config.h;
      withCustomConfigH = true;
    })
  ];
  # dotfiles for the raw packages
  xdg.configFile."ghostty/config".source = ../ghostty/.config/ghostty/config;
  xdg.configFile."neofetch.jsonc".source = ../fastfetch/.config/neofetch.jsonc;
  xdg.configFile."swaylock/config".source = ../swaylock/.swaylock/config;
  # Desktop and profile images
  xdg.configFile."tt_logo.png".source          = ../img/.config/tt_logo.png;
  xdg.configFile."desktopwallpaper.png".source = ../img/.config/desktopwallpaper.png;
  xdg.configFile."desktopwallpaper.jpg".source = ../img/.config/desktopwallpaper.jpg;

  # programs.app is for home-manager compatible applications where HM manages the configuration
  programs.zsh = {
    enable = true;
    initContent = builtins.readFile ../zsh/.zshrc;
    oh-my-zsh = {
      enable = true;
      theme = "norm";
      plugins = [ "git" ];
      extraConfig = ''
        ENABLE_CORRECTION="true"
        COMPLETION_WAITING_DOTS="true"
        HIST_STAMPS="mm/dd/yyyy"
      '';
    };
  };
  programs.zsh.shellAliases.agents = lib.concatStringsSep " " [
    "docker run --rm -it --init --pull always"
    "-v agents-home:/home/coder"
    "-v $HOME/dotfiles:/home/coder/dotfiles:ro"
    "-v $HOME/Development:/home/coder/Development"
    "-w /home/coder/Development"
    "-e AGENTS_CONTAINER=1"
    "git.turnerservices.cloud/thadigus/coder-base:latest"
    "bash -lc '~/dotfiles/script/bootstrap >/dev/null 2>&1; omp-models >/dev/null 2>&1; exec zsh -l'"
  ];
  programs.tmux = {
    enable = true;
    extraConfig = builtins.readFile ../tmux/.config/tmux/tmux.conf;
  };
  programs.git = {
    enable = true;
    settings = {
      user.name = "Thad Turner";
      user.email = "no-reply@turnerservices.cloud";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      credential = { 
        helper = "store";
      };
    };
  };

  systemd.user.targets.dwl-session = {
    Unit = {
      Description = "dwl Compositor Session";
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };
  };

  services.gnome-keyring.enable = true;
  services.nextcloud-client = {
    enable = true;
    startInBackground = true;
    package = pkgs.nextcloud-client;
  };
}
