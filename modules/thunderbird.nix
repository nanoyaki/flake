{ config, ... }:

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.thunderbird ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.thunderbird ];
  };

  modules.nixos.thunderbird = _: {
    programs.thunderbird.enable = true;
  };

  modules.nixos.xdg =
    { lib, config, ... }:

    let
      inherit (lib) mkIf;
    in

    {
      config = mkIf config.programs.thunderbird.enable {
        xdg.mime.defaultApplications = {
          "message/rfc822" = "thunderbird.desktop";
          "x-scheme-handler/mailto" = "thunderbird.desktop";
          "x-scheme-handler/mid" = "thunderbird.desktop";
          "application/x-extension-eml" = "thunderbird.desktop";
          "text/calendar" = "thunderbird.desktop";
          "application/ics" = "thunderbird.desktop";
          "x-scheme-handler/webcal" = "thunderbird.desktop";
        };
      };
    };
}
