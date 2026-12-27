{ lib, pkgs, ... }:
{
  programs.atuin = {
    enable = true;
    flags = [ "--disable-up-arrow" ];
    settings = {
      auto_sync = false;
      update_check = false;
    };
  };

  home.activation.atuinMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if ! ${lib.getExe pkgs.jq} -e '.mcpServers.atuin' "$HOME/.claude.json" > /dev/null 2>&1; then
      run ${lib.getExe pkgs.claude-code} mcp add --scope user atuin -- atuin mcp > /dev/null || warnEcho "claude mcp add atuin failed"
    fi
  '';
}
