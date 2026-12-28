# Host-level preservation shared by every host. Per-user entries live in
# ../../bridges.
{ config, lib, ... }:
let
  private = directory: {
    inherit directory;
    mode = "0700";
  };

  # Host keys are symlinked so sshd can create them on first boot.
  sshHostKeys = lib.concatMap (key: [
    {
      file = key.path;
      how = "symlink";
      configureParent = true;
    }
    {
      file = "${key.path}.pub";
      how = "symlink";
      configureParent = true;
    }
  ]) config.services.openssh.hostKeys;
in
{
  preservation = {
    enable = lib.mkDefault false; # set to true per host once / is ephemeral

    preserveAt."/persistent" = {
      files = [
        {
          file = "/etc/machine-id";
          how = "symlink";
          inInitrd = true;
        }
        {
          # Expected not to exist before first boot. You can read the
          # preservation docs to see more.
          file = "/var/lib/systemd/random-seed";
          how = "symlink";
          inInitrd = true;
          configureParent = true;
        }
      ]
      ++ sshHostKeys;

      # Preservation sets owner and mode on the persistent side,
      # so anything that differs must be stated here.
      directories = [
        {
          directory = "/var/lib/nixos"; # uid/gid allocations
          inInitrd = true;
        }
        (private "/etc/NetworkManager/system-connections") # Wi-Fi, VPNs
        (private "/var/lib/bluetooth") # paired devices
        (private "/var/lib/private") # state of DynamicUser services
        (private "/var/lib/tailscale") # node identity and login
        {
          directory = "/var/lib/AccountsService"; # user icons and settings
          mode = "0775";
        }
        {
          directory = "/var/lib/noctalia-greeter"; # last selected user
          user = "greeter";
          group = "greeter";
          mode = "0750";
        }
        {
          directory = "/var/lib/systemd/timesync"; # last known clock
          user = "systemd-timesync";
          group = "systemd-timesync";
        }
        "/var/lib/NetworkManager" # secret_key (stable addresses), leases
        "/var/lib/borgbackup" # backup repos from ../../bridges
        "/var/lib/containers" # root podman images and containers
        "/var/lib/cups" # printers
        "/var/lib/libvirt" # VM definitions and disk images
        "/var/lib/systemd/backlight"
        "/var/lib/systemd/coredump"
        "/var/lib/systemd/linger"
        "/var/lib/systemd/rfkill"
        "/var/lib/systemd/timers" # so `Persistent=` timers survive reboots
        "/var/log"
      ];
    };
  };

  # Commit the machine-id to persistent storage instead of the volatile root.
  # Recipe from preservation's TODO.md (nixpkgs#351151).
  systemd.services.systemd-machine-id-commit = lib.mkIf config.preservation.enable {
    unitConfig.ConditionPathIsMountPoint = [
      ""
      "/persistent/etc/machine-id"
    ];
    serviceConfig.ExecStart = [
      ""
      "systemd-machine-id-setup --commit --root /persistent"
    ];
  };
}
