{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption;
  inherit (lib) mkOption types;

  cfg = config.wil.icons;

  gtk2Location = ".config/gtk-2.0/gtkrc";

  gtkSettings = lib.generators.toINI { } {
    Settings = {
      gtk-application-prefer-dark-theme = cfg.prefer-dark-theme;
      gtk-icon-theme-name = cfg.icon-theme-name;
    };
  };
in
{
  options.wil.icons = {
    enable = mkEnableOption "icons";

    packages = mkOption {
      type = types.listOf types.package;
      default = [ ];
    };

    icon-theme-package = mkOption {
      type = types.package;
      default = pkgs.dracula-icon-theme;
    };
    icon-theme-name = mkOption {
      type = types.str;
      default = "Dracula";
    };

    prefer-dark-theme = mkOption {
      type = types.bool;
      default = true;
    };
  };

  config = mkIf cfg.enable {
    xdg.data.files."icons/${cfg.icon-theme-name}".source =
      "${cfg.icon-theme-package}/share/icons/${cfg.icon-theme-name}";

    packages = cfg.packages ++ [ cfg.icon-theme-package ];

    xdg.config.files = {
      "gtk-3.0/settings.ini".text = gtkSettings;
      "gtk-4.0/settings.ini".text = gtkSettings;
    };

    files.${gtk2Location}.text = ''
      gtk-application-prefer-dark-theme=${lib.boolToString cfg.prefer-dark-theme}
      gtk-icon-theme-name="${cfg.icon-theme-name}"'';

    environment.sessionVariables.GTK2_RC_FILES = "${config.directory}/${gtk2Location}";
  };
}
