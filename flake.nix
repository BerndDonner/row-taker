{
  description = "Row-Taker development shell";

  inputs = {
    nixos-config.url = "github:BerndDonner/NixOS-Config";
    nixpkgs.follows = "nixos-config/nixpkgs";
  };

  outputs = { self, nixpkgs, nixos-config, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [
          nixos-config.overlays.unstable
          nixos-config.overlays.pygame-avx2
        ];
      };

      pythonDev = import (nixos-config + "/lib/python-develop.nix");
    in
    {
      apps.${system}.smoke-test = nixos-config.lib.mkSmokeTest {
        inherit pkgs;
        command = [ "bash" "-ec" ''
          python -m pytest -q
          python -c 'import pygame; from row_taker.gui.app import GuiApp; GuiApp(); print(pygame.version.ver)'
        '' ];
      };

      devShells.${system}.default = pythonDev {
        inherit pkgs;
        inputs = { inherit nixos-config nixpkgs; };
        checkInputs = [ "nixos-config" ];
        flakeLockPath = ./flake.lock;
        symbol = "🐍";
        pythonVersion = pkgs.python3;

        extraPackages = with pkgs; [
          python3Packages.pygame-avx2
          python3Packages.prompt-toolkit
          python3Packages.pytest
          unstable.python3Packages.ruff
          vscode-fhs
        ];

        extraShellHook = ''
          export PYTHONPATH="$PWD/src''${PYTHONPATH:+:$PYTHONPATH}"
          ln -sfn "$(command -v python)" .nix-python
        '';

        message = "🐍 Row-Taker development shell ready";
      };
    };
}
