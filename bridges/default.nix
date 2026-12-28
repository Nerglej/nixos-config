{ lib, ... }:
{
  # Imports every bridge in this directory.
  imports = map (file: ./. + "/${file}") (
    lib.filter (file: lib.hasInfix "@" file && lib.hasSuffix ".nix" file) (
      lib.attrNames (builtins.readDir ./.)
    )
  );
}
