# Preservation specific to emperor; shared entries are in ../common/preservation.nix.
{
  preservation.preserveAt."/persistent".directories = [
    "/var/lib/flatpak" # system-wide flatpak installs
  ];
}
