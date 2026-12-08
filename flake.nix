{
  description = "Personal development templates";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      eachSystem = nixpkgs.lib.genAttrs systems;

      formatter = eachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        pkgs.treefmt.withConfig (
          { lib, ... }:
          {
            settings = {
              tree-root-file = "flake.nix";
              excludes = [
                "*.lock"
                ".gitattributes"
                ".gitignore"
              ];
              formatter = {
                deadnix = {
                  command = lib.getExe pkgs.deadnix;
                  options = [ "--edit" ];
                  includes = [ "*.nix" ];
                };
                nixfmt = {
                  command = lib.getExe pkgs.nixfmt;
                  includes = [ "*.nix" ];
                };
                shellcheck = {
                  command = lib.getExe pkgs.shellcheck;
                  includes = [
                    "*.sh"
                    "*.bash"
                    "*.envrc"
                    "*.envrc.*"
                  ];
                };
                statix = {
                  command = lib.getExe (
                    pkgs.writeShellApplication {
                      name = "statix-fix";
                      runtimeInputs = [ pkgs.statix ];
                      text = ''
                        for file in "$@"; do
                          statix fix "$file"
                        done
                      '';
                    }
                  );
                  includes = [ "*.nix" ];
                };
              };
            };
          }
        )
      );
    in
    {
      inherit formatter;

      checks = eachSystem (system: {
        formatting = formatter.${system}.check self;
      });

      templates = {
        default = {
          path = ./default;
          description = "Lightweight flake with treefmt";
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
