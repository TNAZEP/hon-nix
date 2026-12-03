{ pkgs, ... }:
{
  # Provision separately from CUPS startup: the Wi-Fi printer may be powered off
  # during a rebuild or boot. Retry until its driverless capabilities are available.
  systemd.services.brother-printer = {
    description = "Configure the Brother DCP-J4250N printer";
    requires = [ "cups.service" ];
    wants = [ "network-online.target" ];
    after = [
      "cups.service"
      "network-online.target"
    ];
    path = [
      pkgs.cups
      pkgs.coreutils
      pkgs.gnugrep
    ];
    environment = {
      PRINTER_QUEUE = "Brother_DCP_J4250N";
      PRINTER_URI = "ipp://192.168.10.175/ipp/print";
      PRINTER_IPP_TEST = "${pkgs.cups}/share/cups/ipptool/get-printer-attributes.test";
    };
    script = builtins.readFile ./configure-printer.sh;
    serviceConfig = {
      Type = "oneshot";
      TimeoutStartSec = "45s";
    };
  };
  systemd.timers.brother-printer = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "30s";
      OnUnitInactiveSec = "2min";
    };
  };
}
