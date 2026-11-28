{ withSystem, config, ... }:

{
  configurations.nixos.kanokoyuri = {
    imports = [ config.modules.nixos.acme ];

    security.acme.defaults.email = "contact@nanoyaki.space";
  };

  modules.nixos.acme = {
    security.acme.acceptTerms = true;
  };

  modules.nixos.nix-secrets =
    { lib, config, ... }:

    let
      inherit (lib) mkIf;

      writeEnv =
        name: attrs:
        withSystem config.nixpkgs.hostPlatform.system (
          { config, ... }: config.legacyPackages.writeEnv name attrs
        );
    in

    {
      config = mkIf config.security.acme.acceptTerms {
        security.nix-secrets.secrets."porkbun/secret-api-key".recipients = [ config.networking.hostName ];
        security.nix-secrets.secrets."porkbun/api-key".recipients = [ config.networking.hostName ];

        security.nix-secrets.templates."acme.env".content = writeEnv "acme.env.tpl" {
          PORKBUN_API_KEY = toString config.security.nix-secrets.secrets."porkbun/api-key";
          PORKBUN_SECRET_API_KEY = toString config.security.nix-secrets.secrets."porkbun/secret-api-key";
        };

        security.acme.defaults.environmentFile = config.security.nix-secrets.templates."acme.env".path;
      };
    };
}
