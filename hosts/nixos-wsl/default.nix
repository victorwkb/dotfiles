{ pkgs, inputs, ... }:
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
    pkgs.azure-cli
    pkgs.poetry
    pkgs.python313
    pkgs.tree-sitter
  ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
    ];
  };

  environment.variables.VIMRUNTIME = "${pkgs.neovim}/share/nvim/runtime";
  environment.variables.LD_LIBRARY_PATH = "${pkgs.stdenv.cc.cc.lib}/lib:${pkgs.zlib}/lib";

  fonts.packages = [ pkgs.sf-mono-liga-bin ];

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
