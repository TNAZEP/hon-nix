{ pkgs }:
pkgs.runCommand "hon-printing-checks"
  {
    nativeBuildInputs = [
      pkgs.python3
      pkgs.bash
      pkgs.coreutils
      pkgs.gnugrep
    ];
  }
  ''
    python ${./printer.py} ${../hosts/midgar/configure-printer.sh}
    touch "$out"
  ''
