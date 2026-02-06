{
  description = "Flake for building the aschhoff.de website";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs";
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";

    # TODO: Maybe switch this to main at some point
    # NOTE (Tim Aschhoff): While having the github url not end with .git is fine locally, it fails with weird network errors in github actions.
    # TODO: Make an issue about this, though I am unsure which project is responsible?
    # NOTE (Tim Aschhoff): For some reason the narHash mismatches in github actions, so I have been deleting it from the lockfile for now.
    factory-game.url = "git+https://github.com/BloodStainedCrow/FactoryGame.git?ref=dev";
  };

  inputs.self.submodules = true;

  outputs = {
    self, nixpkgs, ...
  }@inputs:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in
  {
    devShells.x86_64-linux.default = pkgs.mkShell {
      nativeBuildInputs = [
        pkgs.zola

        (pkgs.vscode-with-extensions.override {
          vscode = pkgs.vscodium;
          vscodeExtensions = with pkgs.vscode-extensions; [
            tamasfe.even-better-toml
          ];
        })

        pkgs.bashInteractive
      ];

      shellHook = ''
        export SHELL="${pkgs.bashInteractive}/bin/bash"
      '';
    };

    packages.x86_64-linux.default = pkgs.stdenv.mkDerivation {
      nativeBuildInputs = [
        pkgs.zola
      ];
      name = "aschhoff-de";
      
      src = ./.;

      buildPhase = ''
        zola build --base-url /
      '';

      installPhase = ''
        mkdir $out
        cp -r public/* $out/

        rm $out/factory-*

        # Add the wasm and js file
        cp ${inputs.factory-game.trunk}/factory* $out/
        # Put the index.js for factory game into the correct spot
        # TODO: maybe not hardcode this in here?
        cp ${inputs.factory-game.trunk}/index.html $out/projects/try/factory-game/index.html
      '';
    };
  };

}