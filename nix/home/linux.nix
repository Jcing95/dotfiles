# Shared Home Manager configuration for Linux desktops
{ config, pkgs, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./common.nix
    ./fonts.nix
  ];
 
  home.packages = with pkgs; [
    mgba
    # The lab runs the herdr server (modules/herdr.nix); laptop and workstation only
    # need the client for `herdr --remote lab`.
    herdr
    signal-desktop
  ];
  home.stateVersion = "26.11";

  # Use the persistent gnome-keyring ssh-agent rather than wezterm's per-mux one,
  # so a key added in one terminal is reachable everywhere (incl. the lock script).
  home.sessionVariables.SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/gcr/ssh";

  programs.zsh.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --flake $DOTFILES/nix#$(hostname)";
    os-gc = "nix-collect-garbage -d && sudo nix-collect-garbage -d && sudo /run/current-system/bin/switch-to-configuration boot";
    secrets = "sudo -E sops";
    k = "kubectl";
  };

  home.file.".config/waybar".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/waybar";
  home.file.".config/hypr/hyprland.lua".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/hypr/hyprland.lua";
  home.file.".config/hypr/config".source       = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/hypr/config";
  home.file.".config/hypr/hyprlock.conf".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/hypr/config/hyprlock.conf";
  home.file.".config/dunst".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/dunst";

  home.pointerCursor = {
    enable = true;
    name = "Nordzy-cursors-white";
    package = pkgs.nordzy-cursor-theme;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;

    theme = {
      name = "catppuccin-mocha-blue-standard";
      package = pkgs.catppuccin-gtk.override {
        variant = "mocha";
        accents = [ "blue" ];
        size = "standard";
      };
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = true;
    };

    gtk4 = {
      extraConfig.gtk-application-prefer-dark-theme = true;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "adwaita-dark";
  };

  services.hyprpolkitagent.enable = true;

  systemd.user.services.dunst = {
    Unit = {
      Description = "Dunst notification daemon";
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.Notifications";
      ExecStart = "${pkgs.dunst}/bin/dunst";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
