{
  description = "PROJ_NAME";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
      ...
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      inherit (nixpkgs) lib;

      eachSystem = lib.genAttrs systems;

      pkgsFor = eachSystem (system: import nixpkgs { inherit system; });

      treefmtEval = eachSystem (system: treefmt-nix.lib.evalModule pkgsFor.${system} ./nix/treefmt.nix);
      formatter = eachSystem (system: treefmtEval.${system}.config.build.wrapper);

      devShells = eachSystem (system: import ./nix/shell.nix { pkgs = pkgsFor.${system}; });
    in
    {
      inherit devShells formatter;

      checks = eachSystem (
        system:
        {
          formatting = treefmtEval.${system}.config.build.check self;
        }
        // lib.optionalAttrs pkgsFor.${system}.stdenv.hostPlatform.isLinux {
          devshell-default = devShells.${system}.default;
        }
      );
    };
}
