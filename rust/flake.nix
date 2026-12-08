{
  description = "PROJ_NAME";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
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

      pkgsFor = eachSystem (
        system:
        import nixpkgs {
          inherit system;
          overlays = [ rust-overlay.overlays.default ];
        }
      );

      formatter = eachSystem (system: pkgsFor.${system}.treefmt.withConfig ./nix/treefmt.nix);

      devShells = eachSystem (system: import ./nix/shell.nix { pkgs = pkgsFor.${system}; });
    in
    {
      inherit devShells formatter;

      checks = eachSystem (system: {
        devshell-default = devShells.${system}.default;
        formatting = formatter.${system}.check self;
      });
    };
}
