{
  description = "Personal development templates";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix.inputs.nixpkgs.follows = "nixpkgs";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      treefmt-nix,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      eachSystem = nixpkgs.lib.genAttrs systems;

      treefmtEval = eachSystem (
        system:
        treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} {
          projectRootFile = "flake.nix";
          programs = {
            deadnix.enable = true;
            nixfmt.enable = true;
            shellcheck.enable = true;
            statix.enable = true;
          };
        }
      );
    in
    {
      formatter = eachSystem (system: treefmtEval.${system}.config.build.wrapper);

      checks = eachSystem (system: {
        formatting = treefmtEval.${system}.config.build.check self;
      });

      templates = {
        default = {
          path = ./default;
          description = "Lightweight flake with treefmt-nix";
        };
        python = {
          path = ./python;
          description = "Python project with venv and ruff";
        };
        rust = {
          path = ./rust;
          description = "Rust project with rust-overlay";
        };
        uv = {
          path = ./uv;
          description = "Python project with uv package manager";
        };
        uv2nix = {
          path = ./uv2nix;
          description = "Reproducible Python project with uv2nix";
        };
        cuda = {
          path = ./cuda;
          description = "Python ML project with uv2nix and CUDA wheel support";
        };
        nix-shell = {
          path = ./nix-shell;
          description = "Non-flake nix-shell with direnv";
        };
        pixi = {
          path = ./pixi;
          description = "Scientific projet with pixi for complex dependnecies";
        };
      };
    };
}
