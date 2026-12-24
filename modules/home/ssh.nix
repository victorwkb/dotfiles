{ config, ... }:
{
  enable = true;
  enableDefaultConfig = false;
  includes = [
    "${config.home.homeDirectory}/.config/rex/ssh_config"
    "~/.ssh/config.local"
  ];
  settings."github.com" = {
    AddKeysToAgent = "yes";
    UseKeychain = "yes";
    IdentityFile = "~/.ssh/id_ed25519";
  };
}
