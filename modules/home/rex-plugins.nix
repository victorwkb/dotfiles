{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  rexdiff = pkgs.buildGoModule {
    pname = "rexdiff";
    version = "0.8.0";
    src = inputs.rexdiff;
    subPackages = [ "cmd/rexdiff" ];
    vendorHash = "sha256-cuONUZGA6fuR+JRMeOgj280Zamg08JQP8yB2mEIoYgs=";
  };
in
{
  programs.rex.config = lib.mkAfter ''
    require("plugins.rex-fzf-url").setup({ key = "ctrl+a>u" })
    require("plugins.rexessions").setup({ key = "ctrl+a>o" })
    require("rexdiff_toggle")({})
  '';

  home.packages = [
    rexdiff
    pkgs.jq
  ];

  xdg.configFile = {
    "rex/plugins/rex-fzf-url".source = inputs.rex-fzf-url;
    "rex/plugins/rexessions".source = inputs.rexessions;
    "rex/rexdiff_toggle.lua".text =
      "local BIN = \"${rexdiff}/bin/rexdiff\"\n"
      + builtins.readFile "${inputs.rexdiff}/cmd/rexdiff/rexdiff_toggle.lua";
  };
}
