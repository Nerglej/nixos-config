{
  inputs,
  ...
}:
let
  systemSettings = {
    hostname = "little";
    timezone = "Europe/Copenhagen";
    locale = "en_DK.UTF-8";
  };
in
{
  flake.nixosConfigurations."little" = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };

    modules = [
      inputs.self.nixosModules.commonModule
      inputs.self.nixosModules.littleModule

      inputs.self.nixosModules.noctalia-greeter

      inputs.self.nixosModules.printing
      inputs.self.nixosModules.power

      inputs.self.nixosModules.mangowc

      inputs.self.nixosModules.tailscale

      inputs.self.nixosModules."williamj@little"
      inputs.self.nixosModules."optowij@little"
      inputs.self.nixosModules."BEC@little"

      ./disko.nix
    ];
  };

  flake.nixosModules.littleModule =
    { pkgs, ... }:
    {
      # Locale
      time.timeZone = systemSettings.timezone;
      i18n.defaultLocale = systemSettings.locale;
      console.keyMap = "dk-latin1";

      # Bootloader
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      networking = {
        # Networking
        hostName = systemSettings.hostname;
        networkmanager.enable = true;

        # Firewall
        firewall = {
          enable = true;
          allowedTCPPorts = [
            57621 # Spotify
          ];
          allowedUDPPorts = [
            5353 # Spotify
          ];
        };
      };

      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
      };

      programs.wayvnc.enable = true;

      # Enable pipewire for sound
      services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };

      services.upower.enable = true;

      hardware = {
        facter.reportPath = ./facter.json;
        # Using Network Manager instead
        facter.detected.dhcp.enable = false;
        # The ELAN fingerprint sensor (04f3:0903) is too unreliable to enroll
        # I'm disabling it just for the cleanliness of it.
        hardware.facter.detected.fingerprint.enable = false;

        # Steam
        graphics.enable32Bit = true;

        # Bluetooth
        bluetooth.enable = true;
        bluetooth.powerOnBoot = true;
      };

      environment.systemPackages = with pkgs; [ amdgpu_top ];

      # Pipewire realtime security
      security.rtkit.enable = true;

      system.stateVersion = "24.11";
    };
}
