{
  flake.nixosModules.media = { config, pkgs, ... }: {
    home-manager.users.${config.hon.user.username}.programs.mpv = {
      enable = true;
      config = {
        vo = "gpu-next";
        gpu-api = "vulkan";
        gpu-context = "waylandvk";
        # Signal the video's color space even while the desktop is in SDR.
        # Hyprland's cm_auto_hdr switches the display for fullscreen HDR video.
        target-colorspace-hint = "yes";
        target-colorspace-hint-mode = "source";
      };
    };
    environment.systemPackages = with pkgs; [
      kdePackages.ffmpegthumbs
      kdePackages.audiocd-kio
      kdePackages.kimageformats
      kdePackages.kdenlive
      kdePackages.kamoso
      yt-dlp
      (pkgs.callPackage ../../../pkgs/capture-view.nix { })
      freetube
    ];
  };
}
