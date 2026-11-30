{ config, nixcfg, lib, ctx, ...}:
let
  cfg = config.home.ghostty;
  root = ctx.root; 
in
  {
  options.home.ghostty.enable = lib.mkOption {
    type = lib.types.bool;
    default = nixcfg.modules.desktop.enable;
    description = "Enables the home-manager side of ghostty";
  };
  config = lib.mkIf cfg.enable {
    xdg.configFile."ghostty".source = config.util.link "/dotfiles/ghostty";
  };
}
