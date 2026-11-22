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
}
