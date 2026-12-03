{
  flake.nixosModules.inputMethod = { config, pkgs, ... }: {
    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      enableGtk2 = false;
      fcitx5 = {
        waylandFrontend = true;
        addons = [ pkgs.fcitx5-mozc ];
      };
    };

    # Native Wayland clients use text-input; these settings cover XWayland
    # and older Qt clients without overriding GTK's native Wayland frontend.
    environment.sessionVariables = {
      QT_IM_MODULE = "fcitx";
      QT_IM_MODULES = "wayland;fcitx;ibus";
      SDL_IM_MODULE = "fcitx";
    };

    # The packaged XDG autostart entry starts Fcitx under UWSM and Plasma.
    home-manager.users.${config.hon.user.username} = {
      gtk.gtk3.extraConfig.gtk-im-module = "fcitx";
      gtk.gtk4.extraConfig.gtk-im-module = "fcitx";
      xdg.configFile = {
        "fcitx5/profile".text = ''
          [Groups/0]
          Name=Default
          Default Layout=${config.hon.locale.keyboard}
          DefaultIM=mozc

          [Groups/0/Items/0]
          Name=keyboard-${config.hon.locale.keyboard}
          Layout=

          [Groups/0/Items/1]
          Name=mozc
          Layout=${config.hon.locale.keyboard}

          [GroupOrder]
          0=Default
        '';
        "fcitx5/config".text = ''
          [Hotkey]
          EnumerateWithTriggerKeys=False

          [Hotkey/TriggerKeys]
          0=Control+space

          [Hotkey/AltTriggerKeys]

          [Hotkey/EnumerateGroupForwardKeys]

          [Hotkey/EnumerateGroupBackwardKeys]

          [Behavior]
          ActiveByDefault=False
          ShareInputState=All
          PreeditEnabledByDefault=True
        '';
      };
    };
  };
}
