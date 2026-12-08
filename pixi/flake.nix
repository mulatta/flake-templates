{
  description = "PROJ_NAME";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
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

      formatter = eachSystem (system: pkgsFor.${system}.treefmt.withConfig ./nix/treefmt.nix);

      devShells = eachSystem (system: import ./nix/shell.nix { pkgs = pkgsFor.${system}; });
    in
    {
      inherit devShells formatter;

      checks = eachSystem (
        system:
        {
          formatting = formatter.${system}.check self;
        }
        // lib.optionalAttrs pkgsFor.${system}.stdenv.hostPlatform.isLinux {
          devshell-default = devShells.${system}.default;
        }
      );
    };
}
