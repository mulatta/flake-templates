{
  mkShellNoCC,
  formatter,
}:
mkShellNoCC {
  packages = [ formatter ];
}
