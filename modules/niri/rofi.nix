{
  withSystem,
  lib,
  config,
  ...
}@flake:

let
  inherit (lib) mkEnableOption mkIf;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.rofi ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.rofi ];
  };

  modules.nixos.rofi =
    { config, ... }:

    {
      imports = [ flake.config.modules.wrappers.launcher.install ];

      options.programs.rofi.enable = mkEnableOption "rofi" // {
        default = true;
      };

      config = mkIf config.programs.rofi.enable {
        environment.systemPackages = [ config.wrappers.launcher.wrapper ];
      };
    };

  modules.wrappers.launcher =
    { wlib, pkgs, ... }:

    let
      themes = withSystem pkgs.stdenv.hostPlatform.system ({ config, ... }: config.packages.rofi-themes);
    in

    {
      imports = [ wlib.wrapperModules.rofi ];

      "config.rasi".path = "${themes}/share/rofi/config.rasi";
      flags."-theme" = "${themes}/share/rofi/themes/launchers/type-7/style-4.rasi";
      flags."-show" = "drun";
      binName = "launcher";
    };

  perSystem =
    { pkgs, ... }:

    {
      packages.rofi-themes = pkgs.callPackage (
        {
          lib,
          stdenv,
          fetchFromGitHub,
          procps,
          gnused,
          hostname,
          util-linux,
          coreutils,
        }:

        stdenv.mkDerivation (finalAttrs: {
          pname = "rofi-themes";
          version = "1.7.4";

          src = fetchFromGitHub {
            owner = "adi1090x";
            repo = "rofi";
            rev = "512a585fff6da5b2a90e5948059b062516ddb2e7";
            hash = "sha256-iUX0Quae06tGd7gDgXZo1B3KYgPHU+ADPBrowHlv02A=";
          };

          postPatch = ''
            for file in $(grep -Rrl '.config/rofi' "$out"); do
              sed -i 's#~/.config/rofi#'"$out/share/rofi/themes"'#g' $file
            done

            for file in $(grep -Rrl '$HOME/.config/rofi' "$out"); do
              sed -i 's#$HOME/.config/rofi#'"$out/share/rofi/themes"'#g' $file
            done
          '';

          installPhase = ''
            runHook preInstall

            mkdir $out/share/rofi -p
            cp -a files $out/share/rofi/themes
            rm $out/share/rofi/themes/config.rasi

            cp files/config.rasi $out/share/rofi

            runHook postInstall
          '';

          preFixup = ''
            for file in $(grep -Rrl 'uptime -p | sed' "$out"); do
              sed -i 's#uptime -p | sed#${lib.getExe' procps "uptime"} -p | ${lib.getExe gnused}#g' $file
            done

            for file in $(grep -Rrl '`hostname`' "$out"); do
              sed -i 's#`hostname`#`${lib.getExe hostname}`#g' $file
            done

            for file in $(grep -Rrl 'last $USER' "$out"); do
              sed -i 's#last $USER#${lib.getExe' util-linux "last"} $USER#g' $file
              sed -i 's#head -n1#${lib.getExe' coreutils "head"} -n1#g' $file
              sed -i 's#tr -s#${lib.getExe' coreutils "tr"} -s#g' $file
              sed -i 's#cut -d#${lib.getExe' coreutils "cut"} -d#g' $file
            done
          '';

          meta = {
            description = "Huge collection of Rofi based custom Applets, Launchers & Powermenus";
            license = lib.licenses.gpl3;
            maintainers = with lib.maintainers; [ nanoyaki ];
          };
        })
      ) { };
    };
}
