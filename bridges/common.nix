# Builds a `<username>@<hostname>` NixOS module.
# Each bridge file calls this with the values that differ between combinations.
{ inputs }:
{
  username,
  hostname,
  uid,
  description,
  hashedPassword,
  profile, # hjem profile, usually from ../hjem
  persist, # directories (or groups from ./persist.nix) under /persistent, relative to home
  extraGroups ? [ ],
  authorizedKeys ? [ ],
  backup ? null, # borg backup; see below
  hjem ? { }, # extra hjem config for this user
  nixos ? { }, # extra NixOS module (which may be a function)
}:
# `backup`, when set, is an attrset:
#   paths    directories (or groups from ./persist.nix) to back up, relative to home
#   exclude  patterns to skip (default: .git and node_modules)
#   startAt  systemd calendar expression (default: "weekly")
# The repo is a local, unencrypted one at /var/lib/borgbackup/<username>.
let
  home = "/home/${username}";

  # Directories whose contents must stay unreadable to other users.
  privateDirs = [
    ".ssh"
    ".thunderbird"
  ];
in
{
  flake.nixosModules."${username}@${hostname}" =
    { lib, pkgs, ... }:
    {
      imports = [ nixos ];

      users.users.${username} = {
        inherit uid description extraGroups;
        isNormalUser = true;
        initialHashedPassword = hashedPassword;
        openssh.authorizedKeys.keys = authorizedKeys;
      };

      hjem.clobberByDefault = true;
      hjem.users.${username} = lib.mkMerge [
        {
          enable = true;
          directory = home;
          user = username;
        }

        (import profile { inherit inputs pkgs; })

        {
          wil.compositor.mango = {
            enable = true;
            monitors = import ../hosts/${hostname}/monitors.nix;
          };
        }

        hjem
      ];

      preservation.preserveAt."/persistent".users.${username} = {
        # Preservation applies a mode on the persistent side too (default 0755).
        directories = map (
          directory:
          if lib.elem directory privateDirs then
            {
              inherit directory;
              mode = "0700";
            }
          else
            directory
        ) (lib.flatten persist);
        files = [ ];
      };

      services.borgbackup.jobs = lib.mkIf (backup != null) {
        "${username}-${hostname}" = {
          user = username;
          paths = map (path: "${home}/${path}") (lib.flatten backup.paths);
          exclude =
            backup.exclude or [
              "*/.git"
              "*/node_modules"
              "*/target"
            ];

          repo = "/var/lib/borgbackup/${username}";
          encryption.mode = "none";

          startAt = backup.startAt or "weekly";
        };
      };
    };
}
