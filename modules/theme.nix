{
  withSystem,
  lib,
  config,
  ...
}:

let
  inherit (lib) removePrefix attrsToList;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.theme ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.theme ];
  };

  modules.nixos.theme =
    {
      lib,
      pkgs,
      config,
      ...
    }:

    let
      inherit (lib) mkOption types;
    in

    {
      options.environment.theme.wallpaper = mkOption {
        type = types.nullOr types.storePath;
        default = withSystem config.nixpkgs.hostPlatform (
          { config, ... }: config.legacyPackages.wallpapers.wallpaper01
        );
        defaultText = "withSystem config.nixpkgs.hostPlatform ({ config, ... }: config.packages.wallpaper.outPath)";
      };

      config = {
        programs.dconf.enable = true;
        programs.dconf.profiles.user.databases = [
          {
            settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
            settings."org/gnome/desktop/interface".gtk-theme = "Adwaita-dark";
          }
        ];

        environment.systemPackages = [
          (withSystem config.nixpkgs.hostPlatform.system ({ config, ... }: config.packages.cursor))
          pkgs.gnome-themes-extra
        ];

        xdg.icons.fallbackCursorThemes = [ "Wii-Pointer-P1" ];
        environment.variables.XCURSOR_SIZE = "36";
      };
    };

  perSystem =
    { pkgs, config, ... }:

    {
      packages.wallpaper-collection = pkgs.linkFarm "wallpapers" (
        map ({ name, value }: {
          # silly to assume it's png lol
          name = "${removePrefix "wallpaper" name}.png";
          path = value;
        }) (attrsToList config.legacyPackages.wallpapers)
      );

      legacyPackages.wallpapers = {
        wallpaper01 = pkgs.fetchPixivIllust {
          id = 140824539;
          hash = "sha256-MjEEnE6t4B2zhGE1oDCpMGGQO9rI97eFnhH4Nz4P9X0=";
        };

        wallpaper02 = pkgs.fetchPixivIllust {
          id = 121867383;
          hash = "sha256-6wTjF9j5X/gm9Nhacd/uZrr5DNUOIiJAzy4KRBc9A7I=";
        };

        wallpaper03 = pkgs.fetchPixivIllust {
          id = 151727981;
          hash = "sha256-5+coNaXxnr9lMWieKzuqOeraoe7o3mivajbq9jngVMI=";
        };
      };

      packages.cursor = pkgs.fetchzip {
        url = "https://web.archive.org/web/20261023191544/https://files.primm.gay/extras/cursors/Wii/Linux%20Cursors%20Scalabler.7z";
        hash = "sha256-+pwfJFCojJwvR44dShK2yz2NUPYEdhDzZtGGBDSdJAQ=";
        stripRoot = false;
        nativeBuildInputs = [ pkgs.p7zip ];

        postFetch = ''
          mkdir $out/share/icons -p
          rm -f $out/README.txt
          mv $out/Wii* $out/share/icons
        '';
      };
    };
}
