{
  flake.nixosModules.onepassword = { config, ... }: {
    programs._1password.enable = true;
    environment.etc."1password/custom_allowed_browsers" = {
      text = ''
        .zen-wrapped
      '';
      mode = "0755";
    };
    home-manager.users.${config.hon.user.username}.xdg.configFile."autostart/1password.desktop".text =
      ''
        [Desktop Entry]
        Type=Application
        Name=1Password
        Exec=${config.programs._1password-gui.package}/bin/1password --silent
        Terminal=false
      '';
    programs._1password-gui = {
      enable = true;
      polkitPolicyOwners = [ config.hon.user.username ];
    };
  };
}
