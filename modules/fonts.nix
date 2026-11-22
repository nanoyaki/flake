{ config, ... }:

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.fonts ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.fonts ];
  };

  modules.nixos.fonts =
    { pkgs, ... }:

    {
      fonts = {
        enableDefaultPackages = false;
        packages = with pkgs; [
          dejavu_fonts
          noto-fonts-cjk-sans
          nerd-fonts.dejavu-sans-mono
          noto-fonts
          twitter-color-emoji
        ];

        fontconfig.enable = true;
        fontconfig.defaultFonts = {
          sansSerif = [
            "DejaVu Sans"
            "Noto Sans CJK JP"
          ];
          serif = [
            "DejaVu Sans"
            "Noto Sans CJK JP"
          ];
          monospace = [
            "DejaVuSansM Nerd Font"
            "Noto Sans Symbols 2"
          ];
          emoji = [ "Twitter Color Emoji" ];
        };
      };
    };
}
