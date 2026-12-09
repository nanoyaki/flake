{
  withSystem,
  lib,
  config,
  ...
}:

let
  inherit (lib) mkEnableOption mkIf;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.awww ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.awww ];
  };

  modules.nixos.awww =
    { pkgs, config, ... }:

    {
      options.services.awww.enable = mkEnableOption "awww" // {
        default = true;
      };

      config = mkIf config.services.awww.enable {
        environment.systemPackages = [ pkgs.awww ];
        systemd.user.services.awww-daemon = {
          description = "An Answer to your Wayland Wallpaper Woes";
          documentation = [ "man:awww-daemon(1)" ];

          wantedBy = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          after = [ "graphical-session.target" ];
          requisite = [ "graphical-session.target" ];

          serviceConfig = {
            Type = "simple";
            ExecStart = lib.getExe' pkgs.awww "awww-daemon";
            Restart = "on-failure";
          };
        };

        systemd.user.services.awww-rotation = {
          description = "Rotate the wallpaper";

          wantedBy = [ "awww-daemon.service" ];
          after = [ "awww-daemon.service" ];
          requisite = [ "awww-daemon.service" ];

          environment.WALLPAPER_DIR = withSystem config.nixpkgs.hostPlatform.system (
            { config, ... }: config.packages.wallpaper-collection
          );

          serviceConfig = {
            ExecStart = lib.getExe (
              pkgs.writeShellApplication {
                name = "awww-rotation.sh";

                runtimeInputs = with pkgs; [
                  awww
                  coreutils
                  findutils
                ];

                text = ''
                  rand() {
                    start="$1"
                    step="$2"
                    end="$3"

                    LC_NUMERIC=en_US.UTF-8 seq "$start" "$step" "$end" | shuf | head -n1
                  }

                  if [ -z "$WALLPAPER_DIR" ]; then
                    echo "Missing WALLPAPER_DIR environment variable!" >&2
                    exit 1
                  fi

                  posX="$(rand 0 .01 1)"
                  posY="$(rand 0 .01 1)"

                  imageCount="$(find "$WALLPAPER_DIR" -mindepth 1 -maxdepth 1 | wc -l)"
                  imageIndex="$(printf "%02d" "$(rand 1 1 "$imageCount")")"

                  awww img --transition-type grow --transition-pos "$posX,$posY" "$WALLPAPER_DIR/$imageIndex.png"
                '';

                meta.mainProgram = "awww-rotation.sh";
              }
            );
            Type = "oneshot";
            Restart = "no";
          };
        };

        systemd.user.timers.awww-rotation = {
          description = "Rotate the awww wallpaper";
          wantedBy = [ "timers.target" ];
          timerConfig.OnCalendar = "*:0/5";
        };
      };
    };
}
