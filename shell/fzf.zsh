# Optional fzf setup for zsh (fzf 0.48 or newer provides `fzf --zsh`).
#
#   Ctrl-T  paste selected file/directory paths onto the command line
#   Ctrl-R  fuzzy search shell history
#   Alt-C   cd into a selected directory

# Optional: syntax-highlighted file preview for Ctrl-T (needs `bat`).
export FZF_CTRL_T_OPTS="--preview \"bat --color=always {}\""

command -v fzf >/dev/null && source <(fzf --zsh)
