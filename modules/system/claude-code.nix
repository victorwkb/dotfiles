{ lib, pkgs, ... }:
let
  atuinHook = [
    {
      matcher = "^(Bash|PowerShell)$";
      hooks = [
        {
          type = "command";
          command = "/bin/sh -c '${lib.getExe pkgs.atuin} hook claude-code; exit 0'";
          timeout = 5;
        }
      ];
    }
  ];
  settings = pkgs.writeText "claude-managed-settings.json" (
    builtins.toJSON {
      attribution = {
        commit = "";
        pr = "";
        sessionUrl = false;
      };
      claudeMd = "Commits and pull requests carry only the git identity configured on this machine. Never add a Co-Authored-By trailer for Claude, a \"Generated with Claude Code\" line, or any other Claude attribution to commit messages or PR descriptions.";
      hooks = {
        PreToolUse = atuinHook;
        PostToolUse = atuinHook;
        PostToolUseFailure = atuinHook;
      };
    }
  );
in
{
  environment.etc."claude-code/managed-settings.json" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    source = settings;
  };

  system.activationScripts.postActivation = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = ''
      mkdir -p "/Library/Application Support/ClaudeCode"
      ln -sfn ${settings} "/Library/Application Support/ClaudeCode/managed-settings.json"
    '';
  };
}
