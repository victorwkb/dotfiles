{ config, pkgs, ... }:
{
  imports = [
    ../../modules/home/common.nix
    ../../modules/home/ghostty.nix
    ../../modules/home/rex-server.nix
  ];

  home.username = "vicwkb";
  home.homeDirectory = "/home/vicwkb";
  home.stateVersion = "25.05";

  home.sessionPath = [ "/run/wrappers/bin" ];

  programs.nushell.loadSessionVariables = false;
  programs.nushell.extraEnv = ''
    $env.PATH = ($env.PATH | prepend "/run/wrappers/bin")
    $env.VIMRUNTIME = "${pkgs.neovim}/share/nvim/runtime"
  '';

  programs.zsh.dotDir = "${config.xdg.configHome}/zsh";
  programs.zsh.shellAliases.wsl = "wsl.exe";
  programs.zsh.initContent = ''
    export PATH="/run/wrappers/bin:$PATH"
    _sys_code="/mnt/c/Program Files/Microsoft VS Code/bin/code"
    if [[ -f "$_sys_code" ]]; then
      code() { "$_sys_code" "$@"; }
    else
      _wcode="$(wslpath "$(powershell.exe -c '$env:USERPROFILE' | tr -d '\r\n')")/AppData/Local/Programs/Microsoft VS Code/bin/code"
      [[ -f "$_wcode" ]] && code() { "$_wcode" "$@"; }
    fi
  '';

  programs.nushell.extraConfig = ''
    def --wrapped code [...args] {
      let system_path = "/mnt/c/Program Files/Microsoft VS Code/bin/code"
      let p = if ($system_path | path exists) {
        $system_path
      } else {
        $"(wslpath (powershell.exe -c '$env:USERPROFILE' | str trim))/AppData/Local/Programs/Microsoft VS Code/bin/code"
      }
      ^$p ...$args
    }
  '';

  programs.tmux.extraConfig = ''
    bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "clip.exe"
    bind -T copy-mode-vi Enter send-keys -X copy-pipe-and-cancel "clip.exe"
  '';

  programs.git.settings.user = {
    name = "victorignite";
    email = "victor.goh@ignitedata.com.au";
  };
}
