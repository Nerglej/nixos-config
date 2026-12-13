{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib.modules) mkIf;
  inherit (lib.options) mkEnableOption;

  cfg = config.wil.shell.direnv;
in
{
  options.wil.shell.direnv = {
    enable = mkEnableOption "direnv";
    zshIntegration.enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && config.wil.shell.zsh.integrations.enable;
      description = "Enable direnv zsh integration";
    };
  };

  config = mkIf cfg.enable {
    packages = [ pkgs.direnv ];

    xdg.config.files = {
      "direnv/direnv.toml".source = (pkgs.formats.toml { }).generate "direnv.toml" {
        global.log_format = "%s";
      };
      "direnv/lib/nix-direnv.sh".source = "${pkgs.nix-direnv}/share/nix-direnv/direnvrc";
    };
  };
}
