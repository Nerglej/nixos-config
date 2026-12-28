{
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-KINGSTON_SNVS500G_50026B778464FEB4";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          uuid = "c4fb0fe5-a4f5-4a0d-9aff-ee7295757f94";
          type = "EF00";
          size = "512M";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
          };
        };

        root = {
          uuid = "728b5453-5031-48f8-959a-7188dfd21991";
          label = "root";
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };

  # Disko doesn't manage swap files. This one lives on `/`, so it has to move
  # to /persistent before little gets a tmpfs root.
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 14 * 1024; # 14 GiB
    }
  ];
}
