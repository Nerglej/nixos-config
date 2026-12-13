{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption;
  inherit (lib) mkOption;

  cfg = config.wil.git;
in
{
  options.wil.git = {
    enable = mkEnableOption "git";

    name = mkOption {
      type = lib.types.nullOr lib.types.str;
      example = "John Doe";
    };

    email = mkOption {
      type = lib.types.nullOr lib.types.str;
      example = "john@example.com";
    };

    defaultBranch = mkOption {
      type = lib.types.str;
      default = "main";
      example = "master";
    };
  };

  config = mkIf cfg.enable {
    packages = [ pkgs.git ];

    xdg.config.files = {
      "git/config".source = (pkgs.formats.gitIni { listsAsDuplicateKeys = true; }).generate "config" {
        user =
          lib.optionalAttrs (cfg.name != null) { inherit (cfg) name; }
          // lib.optionalAttrs (cfg.email != null) { inherit (cfg) email; };

        init.defaultBranch = cfg.defaultBranch;
      };

      "git/ignore".text = ''
        .direnv
      '';
    };
  };
}
