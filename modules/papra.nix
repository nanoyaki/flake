{ config, ... }:

{
  configurations.nixos.kanokoyuri = {
    imports = [ config.modules.nixos.papra ];
  };

  modules.nixos.papra =
    { lib, config, ... }:

    let
      inherit (lib) concatStringsSep mkIf;
      sep = concatStringsSep ",";
    in

    {
      services.papra.enable = true;
      services.papra.environment = {
        SERVER_HOSTNAME = "::1";

        APP_BASE_URL = "https://papra.hanakretzer.de";
        DOCUMENT_SHARE_LINKS_BASE_URL = "https://doc.hanakretzer.de";
        TRUSTED_ORIGINS = sep [
          "https://papra.hanakretzer.de"
          "https://doc.hanakretzer.de"
        ];

        DOCUMENTS_OCR_LANGUAGES = sep [
          "eng"
          "deu"
        ];
      };

      services.caddy.virtualHosts = mkIf config.services.caddy.enable {
        "papra.hanakretzer.de".tailnetOnly = true;
        "papra.hanakretzer.de".extraConfig = ''
          reverse_proxy [::1]:${toString config.services.papra.environment.PORT}
        '';

        "doc.hanakretzer.de".extraConfig = ''
          @allowed path /share/* /api/share-links/* /api/auth/get-session /api/config /assets/* /favicon* /icons/*

          handle @allowed {
            reverse_proxy [::1]:${toString config.services.papra.environment.PORT}
          }

          handle {
            respond 404
          }
        '';
      };
    };
}
