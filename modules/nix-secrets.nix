{
  self,
  inputs,
  config,
  ...
}:

{
  flake-file.inputs.nix-secrets.url = "https://codeberg.org/unnamed-systems/nix-secrets/archive/master.tar.gz";

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.nix-secrets ];

    security.nix-secrets.identityPaths = [ "/var/lib/sops/keys.txt" ];
  };

  configurations.nixos.kanokoyuri = {
    imports = [ config.modules.nixos.nix-secrets ];

    security.nix-secrets.identityPaths = [ "/home/hana/.config/sops/age/keys.txt" ];
  };

  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.nix-secrets ];

    security.nix-secrets.identityPaths = [
      "/home/hana/.config/sops/age/keys.txt"
      "/var/lib/secrets/keys.txt"
    ];
  };

  modules.nixos.nix-secrets = _: {
    imports = [ inputs.nix-secrets.nixosModules.default ];

    security.nix-secrets = {
      enable = true;
      storage = self + "/secrets";

      recipientAliases = {
        kanokoyuri = "age1r2p60zggsrxuvk6rehgchs5tr25vzlc534j0889wzp40u2wweylqy8zkh6";
        himawari = "age1evwgshqvfw7d383z9tudrchntttsg5gw6mg07hmtu5zuu8qhucvq6gfuty";
        shirayuri = "age1acvn4kmlm6h3a3cdvwzr3hf3wym7sg0y4t9snadwkeav4q6kdvnsz7d2l5";
      };
      defaultRecipients = [
        "shirayuri"
        "kanokoyuri"
        "himawari"
      ];
    };
  };
}
