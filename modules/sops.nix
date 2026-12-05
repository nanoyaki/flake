{ inputs, config, ... }:

{
  flake-file.inputs.sops-nix.url = "github:Mic92/sops-nix";

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.sops ];

    sops.age.keyFile = "/home/hana/.config/sops/age/keys.txt";
  };

  configurations.nixos.kanokoyuri = {
    imports = [ config.modules.nixos.sops ];

    sops.age.keyFile = "/home/hana/.config/sops/age/keys.txt";
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.sops ];

    sops.age.keyFile = "/var/lib/sops/keys.txt";
    sops.age.sshKeyPaths = [ ];
    sops.gnupg.sshKeyPaths = [ ];
  };

  modules.nixos.sops =
    { pkgs, ... }:

    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      environment.systemPackages = [ pkgs.sops ];
      sops.defaultSopsFormat = "yaml";
    };

  perSystem =
    { pkgs, ... }:

    {
      packages.age-plugin-yubikey = pkgs.age-plugin-yubikey.overrideAttrs (
        finalAttrs: _prevAttrs: {
          version = "0.6.0";
          src = pkgs.fetchFromGitHub {
            owner = "str4d";
            repo = "age-plugin-yubikey";
            tag = "v${finalAttrs.version}";
            hash = "sha256-BLiwOLXYR8cXV0RwB/mgGeYubAi3vwvvkHpnZz2FayY=";
          };

          cargoHash = "sha256-vtamtRysiB22GA40gaeScQiElH9+VZcSa97CjTodhHA=";
        }
      );

      packages.age = pkgs.age.overrideAttrs (
        finalAttrs: _prevAttrs: {
          version = "1.4.0";
          src = pkgs.fetchFromGitHub {
            owner = "FiloSottile";
            repo = "age";
            tag = "v${finalAttrs.version}";
            hash = "sha256-nigbTdhVWlG9Hc6zuMg2Fdxub3AxMul9YIlV1yGhKtA=";
          };

          vendorHash = "sha256-cNh9U7OjoxewskX/+Ezln+U7p44g2h+Zx1dVKAaK6Ww=";
        }
      );
    };
}
