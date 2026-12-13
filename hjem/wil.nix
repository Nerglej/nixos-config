{ inputs, pkgs, ... }: {
  wil = {
    terminal.enable = true;

    shell = {
      zsh.enable = true;
      zsh.integrations.enable = true;

      starship.enable = true;
      direnv.enable = true;
      devenv.enable = true;
    };

    git = {
      enable = true;
      name = "William Jelgren";
      email = "william@jelgren.dk";
    };

    # Compositor and co
    noctalia.enable = true;
    bemenu.enable = true;
    screenshots.enable = true;
    wallpapers.enable = true;
    cursor.enable = true;
    fonts.enable = true;
    icons.enable = true;

    # Apps
    zellij.enable = true;
    rmpc.enable = true;
    gpg.enable = true;
    imv.enable = true;

    thunderbird.enable = true;
    claude-code.enable = true;
    vlc.enable = true;
    slack.msga.enable = true;

    librewolf = {
      enable = true;
      cookieAllow = [
        "https://jw.org"
        "https://numela.dk"
        "https://github.com"
        "https://web.whatsapp.com/"
        "https://whatsapp.com/"
      ];
      profiles = {
        wil = {
          id = 0;
          isDefault = true;
          extraExtensions = [ pkgs.nur.repos.rycee.firefox-addons.bitwarden ];
        };
        zealand.id = 1;
      };
    };

    xdg.enable = true;
    xdg.mimeApps.enable = true;
    xdg.mimeApps.defaultApplications = ''
      default-web-browser=librewolf.desktop
      text/html=librewolf.desktop

      x-scheme-handler/about=librewolf.desktop
      x-scheme-handler/http=librewolf.desktop
      x-scheme-handler/https=librewolf.desktop
      x-scheme-handler/unknown=librewolf.desktop
    '';
  };

  environment.sessionVariables = {
    EDITOR = "nvim";
    TERMINAL = "foot";
    BROWSER = "librewolf";
    MANPAGER = "nvim +Man!";
  };

  packages = with pkgs; [
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.neovim

    # Apps
    vesktop
    libreoffice
    prismlauncher # Minecraft

    firefox
    chromium

    inkscape
    gimp

    # CLI's'n'stuff
    jq
    nushell

    # Corner of kinda shame
    teams-for-linux

    # Corner of shame (unfree)
    spotify
    zoom-us
  ];
}
