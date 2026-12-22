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
        ];
      };

      pythonDev = nixos-config.lib.mkPythonDevShell;
    in
    {
      apps.${system}.smoke-test = nixos-config.lib.mkSmokeTest {
        inherit pkgs;
        command = [ "bash" "-ec" ''
          bash tools/run_checks.sh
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

        pythonPackages = ps: [
          ps.pygame-ce
          ps.prompt-toolkit
        ];

        pythonTools = ps: [
          ps.pytest
          ps.mypy
          ps.build
          ps.setuptools
          ps.wheel
        ];

        extraPackages = with pkgs; [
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
