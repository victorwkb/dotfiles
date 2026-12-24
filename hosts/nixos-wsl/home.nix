{
  config,
  pkgs,
  lib,
  ...
}:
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

  home.activation.installWindowsFonts = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    _install_win_fonts() {
      local localappdata winfonts fname winpath fontname
      local PATH="$PATH:/bin:/usr/bin:/mnt/c/Windows/System32:/mnt/c/Windows/System32/WindowsPowerShell/v1.0"
      localappdata="$(powershell.exe -NoProfile -NonInteractive -c \
        '[Environment]::GetFolderPath("LocalApplicationData")' 2>/dev/null | tr -d '\r\n')"
      [ -z "$localappdata" ] && return 0
      winfonts="$(wslpath "$localappdata")/Microsoft/Windows/Fonts"
      mkdir -p "$winfonts"
      local regkey="HKCU\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Fonts"
      for f in ${pkgs.sf-mono-liga-bin}/share/fonts/opentype/*.otf; do
        fname="$(basename "$f")"
        if [ ! -f "$winfonts/$fname" ]; then
          cp "$f" "$winfonts/$fname"
          winpath="$(wslpath -w "$winfonts/$fname")"
          fontname="''${fname%.otf} (TrueType)"
          reg.exe add "$regkey" /v "$fontname" /t REG_SZ /d "$winpath" /f > /dev/null 2>&1 || true
        fi
      done
    }
    _install_win_fonts || true
  '';

  programs.git.settings.user = {
    name = "victorignite";
    email = "victor.goh@ignitedata.com.au";
  };
}
