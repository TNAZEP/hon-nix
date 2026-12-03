{
  flake.nixosModules.entertainment = { pkgs, ... }: {
    # DebridDownloader stores provider tokens through org.freedesktop.secrets.
    services.gnome.gnome-keyring.enable = true;
    environment.systemPackages = with pkgs; [
      stremio-linux-shell
      (pkgs.callPackage ../../../pkgs/debriddownloader.nix { })
      kdePackages.elisa
      kdePackages.dragon
    ];
  };
}
