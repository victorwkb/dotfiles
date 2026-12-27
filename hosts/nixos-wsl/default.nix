{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  imports = [ ../../modules/system/common.nix ];

  environment.systemPackages = [
    pkgs.tmux
    pkgs.direnv
    pkgs.gcc
    pkgs.gnumake
    pkgs.cmake
    pkgs.clang
    pkgs.uv
  ];

  programs.nix-ld.enable = true;

  environment.etc."claude-code/managed-settings.json".source =
    import ../../modules/system/claude-code.nix
      { inherit lib pkgs; };

  security.sudo.wheelNeedsPassword = false;
  users.mutableUsers = true;

  users.users.vicwkb = {
    isNormalUser = true;
    group = "vicwkb";
    extraGroups = [ "wheel" ];
    initialPassword = "nixos";
    linger = true;
    shell = pkgs.zsh;
  };
  users.groups.vicwkb = { };

  nixpkgs.overlays = import ../../overlays/default.nix { inherit inputs; };
}
