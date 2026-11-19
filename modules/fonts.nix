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
          twitter-color-emoji
          nerd-fonts.caskaydia-cove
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
          monospace = [ "CaskaydiaCove Nerd Font" ];
          emoji = [ "Twitter Color Emoji" ];
        };
      };
    };
}
