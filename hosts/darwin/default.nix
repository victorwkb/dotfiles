{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  tapDir =
    tap:
    let
      parts = lib.splitString "/" tap;
      repo = lib.elemAt parts 1;
    in
    "${config.homebrew.prefix}/Library/Taps/${lib.head parts}/${
      if lib.hasPrefix "homebrew-" repo then repo else "homebrew-${repo}"
    }";
  unpinnedTaps = lib.subtractLists (builtins.attrNames config.nix-homebrew.taps) (
    map (tap: tap.name) config.homebrew.taps
  );
in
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

  system.activationScripts.homebrew.text = lib.mkOrder 750 (
    lib.concatMapStrings (tap: ''
      if [ -d ${lib.escapeShellArg "${tapDir tap}/.git"} ]; then
        echo >&2 ${lib.escapeShellArg "updating ${tap}..."}
        sudo --user=${lib.escapeShellArg config.homebrew.user} --set-home \
          ${lib.getExe pkgs.git} -C ${lib.escapeShellArg (tapDir tap)} pull --quiet --ff-only \
          || echo >&2 ${lib.escapeShellArg "warning: could not update ${tap}"}
      fi
    '') unpinnedTaps
  );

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
