# Groups of home directories to preserve.
# `common.nix` flattens the result.
{
  xdgDirs = [
    "Desktop"
    "Documents"
    "Downloads"
    "Music"
    "Pictures"
    "Projects"
    "Videos"
  ];

  appState = [
    ".cache"
    ".config"
  ];
}
