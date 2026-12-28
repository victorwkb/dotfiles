{
  config,
  lib,
  pkgs,
  ...
}:
let
  rex = "/opt/homebrew/bin/rex";
  theme = "${pkgs.ghostty-bin}/Applications/Ghostty.app/Contents/Resources/ghostty/themes/Catppuccin Macchiato";
in
{
  imports = [ ./rex-plugins.nix ];

  home.sessionPath = lib.mkBefore [
    "${config.home.homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS"
  ];

  programs.rex = {
    enable = true;
    package = null;
    config = builtins.readFile ../../.config/rex/init.lua;
  };

  targets.darwin.defaults."com.superlogical.rex" = {
    "Workspace.terminalStartupCommand" = "zsh --login -c \"exec nu\"";
    "Workspace.appearance" = "dark";
    "Workspace.terminalFontName" = "SF Mono";
    "Workspace.terminalFontPointSize" = 16.0;
    "Workspace.terminalPaddingX" = 10.0;
    "Workspace.terminalPaddingY" = 10.0;
    "Workspace.experiments.isAdvancedAppearanceEnabled" = true;
    "Workspace.windowTransparencyPercent" = 15.0;
    "Workspace.windowBlurPercent" = 20.0;
    "rex.client.remoteControl" = true;
    "rex.developer-mode-enabled" = true;
    "rex.server.tailnet-outbound" = true;
  };

  home.activation.rexTerminfo = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ -x ${rex} ]; then
      run ${rex} terminfo setup > /dev/null || warnEcho "rex terminfo setup failed"
    fi
  '';

  home.activation.rexTheme = lib.hm.dag.entryAfter [ "setDarwinDefaults" ] ''
    if [ -x ${rex} ] && ! /usr/bin/defaults read com.superlogical.rex Workspace.darkThemeID 2>/dev/null | grep -q '^custom-'; then
      run ${rex} --autostart=false do client.theme.import "path=${theme}" > /dev/null || warnEcho "rex theme import skipped: open Rex, then run drs again"
    fi
  '';
}
