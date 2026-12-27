{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [ ../../modules/system/common.nix ];

  environment.systemPackages = [
    pkgs.awscli2
    pkgs.google-cloud-sdk
    pkgs.ghostty-bin
  ];

  users.users.victorwkb = {
    name = "victorwkb";
    home = "/Users/victorwkb";
  };

  system.primaryUser = "victorwkb";

  homebrew = {
    enable = true;
    brews = [ "mas" ];
    casks = [
      "aerospace"
      "jordanbaird-ice"
      "font-sf-mono"
      "rex-app"
    ];
    masApps = { };
    taps = builtins.attrNames config.nix-homebrew.taps ++ [ "nikitabobko/tap" ];
    onActivation.cleanup = "uninstall";
    onActivation.upgrade = true;
  };

  system.activationScripts.homebrew.text = lib.mkOrder 750 ''
    sudo --user=victorwkb --set-home ${lib.getExe pkgs.git} \
      -C /opt/homebrew/Library/Taps/nikitabobko/homebrew-tap pull --quiet --ff-only \
      || echo >&2 "warning: could not update nikitabobko/tap"
  '';

  system.activationScripts.postActivation.text = ''
    mkdir -p "/Library/Application Support/ClaudeCode"
    ln -sfn ${
      import ../../modules/system/claude-code.nix { inherit lib pkgs; }
    } "/Library/Application Support/ClaudeCode/managed-settings.json"
  '';

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 5;

  system.defaults = {
    dock.autohide = true;
    dock.autohide-delay = 0.0;
    dock.mru-spaces = false;
    finder.AppleShowAllExtensions = true;
    finder.FXPreferredViewStyle = "clmv";
    screencapture.location = "~/Pictures/screenshots";
    screensaver.askForPasswordDelay = 10;
    NSGlobalDomain.InitialKeyRepeat = 10;
    NSGlobalDomain.KeyRepeat = 3;
  };

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.overlays = import ../../overlays/default.nix { inherit inputs; };
}
