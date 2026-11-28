{ config, ... }:

{
  configurations.nixos.himawari = {
    # Use interactive auth you silly
    imports = [ config.modules.nixos.tailscale ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.tailscale ];
  };

  configurations.nixos.kanokoyuri = {
    imports = [ config.modules.nixos.tailscale ];

    services.tailscale.thelessone.enable = true;
  };

  modules.nixos.tailscale =
    { lib, config, ... }:

    let
      inherit (lib)
        mkEnableOption
        mkOption
        types
        mkMerge
        mkIf
        ;

      cfg = config.services.tailscale;
    in

    {
      options.services.tailscale.thelessone = {
        enable = mkEnableOption "the thelessone non-interactive authenticated network connection";

        keyFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = ''
            The path to the *permanent* headscale preauth-key required to authenticate.
          '';
        };
      };

      config = mkMerge [
        {
          services.tailscale = {
            enable = true;
            useRoutingFeatures = "server";
            extraUpFlags = [ "--advertise-exit-node" ];
          };
        }
        (mkIf cfg.thelessone.enable {
          services.tailscale.authKeyFile = cfg.thelessone.keyFile;
          services.tailscale.extraUpFlags = [
            "--login-server=https://headscale.nanoyaki.space"
            "--force-reauth"
            "--accept-dns=true"
          ];
        })
      ];
    };

  modules.nixos.nix-secrets =
    { lib, config, ... }:

    let
      inherit (lib) mkIf;
    in

    {
      config = mkIf config.services.tailscale.thelessone.enable {
        security.nix-secrets.secrets."tailscale/${config.networking.hostName}".recipients = [
          config.networking.hostName
        ];
        services.tailscale.thelessone.keyFile =
          config.security.nix-secrets.secrets."tailscale/${config.networking.hostName}".path;
      };
    };
}
