{ config, lib, ... }:
{
  imports = [ ./rex-plugins.nix ];

  programs.rex = {
    config = builtins.readFile ../../.config/rex/init.lua;
    sshGuard = false;
  };

  services.rex = {
    enable = true;
    tailscale = {
      enable = true;
      hostname = "wsl-rex";
    };
  };

  home.activation.rexTerminfo = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${lib.getExe config.programs.rex.package} terminfo setup > /dev/null || warnEcho "rex terminfo setup failed"
  '';
}
