{
  projectRootFile = "flake.nix";
  programs = {
    # nix
    deadnix.enable = true;
    nixfmt.enable = true;
    statix.enable = true;

    # shell
    shellcheck.enable = true;
    shfmt.enable = true;
  };
}
