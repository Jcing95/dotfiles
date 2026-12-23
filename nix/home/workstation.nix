# Home Manager configuration for workstation
{ config, pkgs, lib, ... }:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
in
{
  imports = [
    ./linux.nix
    ./affinity.nix
  ];

  home.file.".config/hypr/host.lua".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/hypr/workstation.lua";

  # Nextcloud must own its own config file: it persists account/sync state and
  # saves via an atomic rename, so the target has to be a real, writable file —
  # not a (read-only) nix-store symlink or an out-of-store symlink (the rename
  # would clobber the link). We only seed the experimental-options flag once,
  # then leave the file for Nextcloud to manage.
  home.activation.nextcloudCfg = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="$HOME/.config/Nextcloud/nextcloud.cfg"
    $DRY_RUN_CMD mkdir -p "$(dirname "$cfg")"

    # Drop a read-only store symlink left by a previous generation.
    if [ -L "$cfg" ]; then
      $DRY_RUN_CMD rm -f "$cfg"
    fi

    if [ ! -e "$cfg" ]; then
      $DRY_RUN_CMD tee "$cfg" >/dev/null <<'EOF'
[General]
showExperimentalOptions=true
EOF
      $DRY_RUN_CMD chmod 600 "$cfg"
    elif ! ${pkgs.gnugrep}/bin/grep -q '^showExperimentalOptions' "$cfg"; then
      # Enable the experiment without disturbing Nextcloud's own settings.
      $DRY_RUN_CMD ${pkgs.gnused}/bin/sed -i '0,/^\[General\]/s//[General]\nshowExperimentalOptions=true/' "$cfg"
    fi
  '';

  home.packages = with pkgs; [
    telegram-desktop
    discord

    # Games
    prismlauncher
    bolt-launcher
    runelite
    heroic
    lutris
    umu-launcher
    osu-lazer-bin

    # misc
    cameractrls-gtk4
    pkgsRocm.blender
  ];

  programs.btop.package = pkgs.btop-rocm;

  home.pointerCursor.size = 36;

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
        # 30min: lock screen
        {
          timeout = 1800;
          "on-timeout" = "loginctl lock-session";
        }
        # 30.5min: DPMS off
        {
          timeout = 1830;
          "on-timeout" = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          "on-resume" = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })' && brightnessctl -r";
        }
        # 60min: suspend
        {
          timeout = 3600;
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
