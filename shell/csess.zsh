# csess key binding for zsh.
# Source this AFTER fzf's own shell integration (`source <(fzf --zsh)`).
#
# Ctrl-G: run csess, pick a Claude Code session, cd to its folder, resume it.

claude-session-widget() {
  BUFFER="csess"
  zle accept-line
}
zle -N claude-session-widget
bindkey '^G' claude-session-widget
