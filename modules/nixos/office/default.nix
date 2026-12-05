{ config, lib, pkgs, ... }:
let 
  cfg = config.modules.office;
in
  {
  options.modules.office.enable = lib.mkEnableOption "office and productivity packages";
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      libreoffice-qt
      (pkgs.obsidian.override { electron = pkgs.electron_43-bin; })
      zathura
      presenterm
      pandoc
      texliveFull
      zip
      unzip
      rar
      imagemagick
      typst
      mermaid-filter
    ];
  };
}
