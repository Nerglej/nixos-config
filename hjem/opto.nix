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
      email = "wij@optoceutics.com";
    };

    # Compositor and co
    noctalia.enable = true;
    bemenu.enable = true;
    screenshots.enable = true;

    wallpapers.enable = true;
    cursor.enable = true;
    icons.enable = true;
    fonts.enable = true;

    # Apps
    zellij.enable = true;
    rmpc.enable = true;
    imv.enable = true;
    vlc.enable = true;
    gpg.enable = true;
    slack.msga.enable = true;

    thunderbird.enable = true;
    claude-code.enable = true;

    librewolf = {
      enable = true;
      cookieAllow = [
        "https://numela.dk"
        "https://optogit.optoceutics.com"

        "https://github.com"
        "https://google.com"
        "https://claude.ai"
      ];
      profiles.optoceutics = {
        id = 0;
        isDefault = true;
        extraExtensions = [ pkgs.nur.repos.rycee.firefox-addons.dashlane ];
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
    libreoffice

    firefox
    chromium

    inkscape
    gimp

    # CLI's'n'stuff
    jq
    nushell

    # Corner of shame (unfree)
    spotify
    zoom-us
  ];
}
