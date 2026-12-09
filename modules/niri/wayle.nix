{ lib, config, ... }:

let
  inherit (lib) mkEnableOption mkIf;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.wayle ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.wayle ];
  };

  modules.nixos.wayle =
    { pkgs, config, ... }:

    {
      options.programs.wayle.enable = mkEnableOption "wayle" // {
        default = true;
      };

      config = mkIf config.programs.wayle.enable {
        environment.systemPackages = [ pkgs.wayle ];

        systemd.user.services.wayle = {
          description = "Wayle Desktop Shell";
          wantedBy = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          after = [ "graphical-session.target" ];

          unitConfig = {
            StartLimitIntervalSec = 30;
            StartLimitBurst = 5;
          };

          serviceConfig = {
            ExecStart = "${lib.getExe pkgs.wayle} shell";
            Restart = "on-failure";
            RestartSec = 3;
            Slice = "session.slice";
          };
        };
      };
    };
}
