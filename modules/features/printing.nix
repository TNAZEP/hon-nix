{
  flake.nixosModules.printing = {
    services.printing = {
      enable = true;
      # The host provisions a named queue; avoid duplicate auto-created queues.
      browsed.enable = false;
    };
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
  };
}
