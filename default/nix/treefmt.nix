{
  projectRootFile = "flake.nix";
  programs = {
    # Nix
    deadnix.enable = true;
    nixfmt.enable = true;

    # shell
    shellcheck.enable = true;
    statix.enable = true;
  };
}
