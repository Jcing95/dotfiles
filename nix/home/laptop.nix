# Home Manager configuration for laptop
{ config, pkgs, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./linux.nix
  ];

  home.file.".config/hypr/host.lua".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/hypr/laptop.lua";

  home.packages = with pkgs; [
    bolt-launcher
    runelite
  ];

  home.pointerCursor.size = 24;

  services.hypridle = {
    enable = true;
    settings = {
      general = {
        # Clear the ssh-agent on every lock (idle, sleep, manual all route here via
        # loginctl lock-session) so the key passphrase must be re-entered after unlock.
        lock_cmd = "SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/gcr/ssh ssh-add -D 2>/dev/null; pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        # A plain "on" can leave the output without frames after suspend; a full cycle recovers it.
        after_sleep_cmd = "sleep 1; hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'; sleep 1; hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };

      listener = [
        # 2.5min: dim display backlight (avoid 0 on OLED)
        {
          timeout = 150;
          "on-timeout" = "brightnessctl -s set 10";
          "on-resume" = "brightnessctl -r";
        }
        # 2.5min: turn off keyboard backlight
        {
          timeout = 150;
          "on-timeout" = "brightnessctl -sd rgb:kbd_backlight set 0";
          "on-resume" = "brightnessctl -rd rgb:kbd_backlight";
        }
        # Lock before DPMS off: hyprlock started on a powered-off output never draws.
        # 5min: lock screen
        {
          timeout = 300;
          "on-timeout" = "loginctl lock-session";
        }
        # 5.5min: DPMS off
        {
          timeout = 330;
          "on-timeout" = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          "on-resume" = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })' && brightnessctl -r";
        }
        # 15min: suspend
        {
          timeout = 900;
          "on-timeout" = "systemctl suspend";
        }
      ];
    };
  };

  systemd.user.services.wlsunset = {
    Unit = {
      Description = "wlsunset day/night gamma adjustment";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.wlsunset}/bin/wlsunset -l 49.0 -L 8.4 -t 4500";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
