{ lib, pkgs }:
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
in
pkgs.writeText "claude-managed-settings.json" (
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
)
