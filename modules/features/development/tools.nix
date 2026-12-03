{
  flake.nixosModules.devTools = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      codex
      nodejs
      go-task
      nixfmt
      godot
    ];
  };
}
