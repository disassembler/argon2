{
  description = "A Haskell project with serial communication and QR code generation.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    flake-parts.url = "github:hercules-ci/flake-parts";
    haskell-nix = {
      url = "github:input-output-hk/haskell.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, flake-parts, haskell-nix, ... }:
  flake-parts.lib.mkFlake { inherit inputs; } {
    systems = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    perSystem = { config, pkgs, ... }:
    let
      pkgsWithHaskell = import nixpkgs {
        inherit (pkgs) system;
        overlays = [
          haskell-nix.overlay
        ];
      };

          haskellPkgs = pkgsWithHaskell.haskell-nix.cabalProject' ({config, ...}: {
            src = self;
            compiler-nix-name = "ghc967";
            #modules = [{ packages.argon2.components.exes.argon2.libs = [ pkgsWithHaskell.qrencode ]; }];
          });
    in {
      legacyPackages.project = haskellPkgs;
      packages.argon2 = builtins.trace (builtins.attrNames haskellPkgs) haskellPkgs.hsPkgs.argon2.components.exes.argon2;

      devShells.default = haskellPkgs.shellFor {
        packages = hsPkgs: [ hsPkgs.argon2 ];
        tools = {
          cabal = "latest";
          hlint = "latest";
          haskell-language-server = "latest";
        };
        buildInputs = [
        ];
        withHoogle = true;
      };
    };
  };
}
