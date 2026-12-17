{
  self,
  inputs,
  lib,
  config,
  ...
}@flake:

let
  inherit (lib) mkMerge mkIf;
in

{
  configurations.nixos.himawari = {
    imports = [ config.modules.nixos.git ];
  };

  configurations.nixos.shirayuri = {
    imports = [ config.modules.nixos.git ];
  };

  modules.nixos.git =
    { config, ... }:

    {
      imports = [ flake.config.modules.wrappers.git.install ];

      programs.git.enable = true;
      programs.git.lfs.enable = true;
      programs.git.package = config.wrappers.git.wrapper;
    };

  modules.wrappers.git = wrapper: {
    imports = [ inputs.wrappers.wrapperModules.git ];

    install.modules.nixos =
      { config, ... }:

      {
        config = wrapper.config.install.mkWrapperExtension "git-integrations" (_: {
          config = mkMerge [
            (mkIf (config.users.users.hana.enable or false) {
              settings = {
                user.email = "contact@nanoyaki.space";
                user.name = "nanoyaki";
              };
            })
            (mkIf (config.services.pcscd.enable) {
              settings = {
                # ignore the comment
                gpg.ssh.defaultKeyCommand = "sh -c 'echo \"key::$(ssh-add -L | tail | awk '\"'\"'{ print $1 \" \" $2; }'\"'\"')\"'";
                commit.gpgsign = true;
                tag.gpgsign = true;
              };
            })
          ];
        });
      };

    # https://gpg.fail/
    settings.gpg.format = "ssh";
  };
}
