{ config, lib, pkgs, ctx, ... }:
let 
  inputs = ctx.inputs;
in
  {
  config = lib.mkIf (config.modules.desktop.niri.enable && config.modules.desktop.enable) {
    environment.systemPackages = with pkgs; [
      wlsunset
      grim
      ghostty
      libinput
      wayland-utils
      wl-clipboard
      cliphist
      wl-clip-persist
      dmenu
      xwayland-satellite
      libnotify
      ddcutil
      brightnessctl
      pulseaudio
      libqalculate
      wl-mirror
      glib
      adw-gtk3
      cava
      sqlite
    ];
    programs.dconf.enable = true;
    programs.kdeconnect.enable = true;
    programs.niri.enable = true;
    hardware.i2c.enable = true;                    
    services.udev.packages = [ pkgs.brightnessctl ];
    users.users.Stelare.extraGroups = [ "i2c" "video" ];
    services.logind.settings.Login.HandlePowerKey = "ignore";
    systemd.user.services.color-scheme = {
      description = "Set light or dark mode by time of day";
      path = [ 
        pkgs.dconf 
        inputs.quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
      script = ''
    hour=$(date +%-H)
    if [ "$hour" -ge 18 ] || [ "$hour" -lt 7 ]; then
      mode=dark
    else
      mode=light
    fi

    if ! qs ipc call theme set "$mode" 2>/dev/null; then
      # Shell not running yet: write dconf directly; the shell reads it on startup
      if [ "$mode" = dark ]; then
        dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
        dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3-dark'"
      else
        dconf write /org/gnome/desktop/interface/color-scheme "'prefer-light'"
        dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3'"
      fi
    fi
    '';
      serviceConfig.Type = "oneshot";
      wantedBy = [ "graphical-session.target" ];
    };
    systemd.user.timers.color-scheme = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = [ "*-*-* 07:00" "*-*-* 18:00" ];
        Persistent = true;
      };
    };
  };
}
