# Bloodcore terminal look. Loads Oh My Zsh (if it isn't loaded already) and the purple prompt.
if (( ! $+functions[omz] )); then
  for d in ${ZSH:-/usr/share/oh-my-zsh} ~/.oh-my-zsh; do
    [[ -r $d/oh-my-zsh.sh ]] || continue
    export ZSH=$d ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh"; mkdir -p "$ZSH_CACHE_DIR/completions"
    zstyle ':omz:update' mode disabled
    ZSH_THEME= plugins=(git extract); (( $+commands[fzf] )) && plugins+=(fzf)
    source $ZSH/oh-my-zsh.sh; break
  done
fi
setopt PROMPT_SUBST
(( $+functions[git_prompt_info] )) || git_prompt_info() { }
source ~/.config/bloodcore/noir.zsh-theme
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6f5a96'
for f in autosuggestions syntax-highlighting; do
  (( $+functions[_zsh_${${f/autosuggestions/autosuggest_start}/syntax-highlighting/highlight}] )) && continue
  [[ -r /usr/share/zsh/plugins/zsh-$f/zsh-$f.zsh ]] && source /usr/share/zsh/plugins/zsh-$f/zsh-$f.zsh
done
typeset -gA ZSH_HIGHLIGHT_STYLES
for k in command builtin alias function; do ZSH_HIGHLIGHT_STYLES[$k]='fg=#c46eff'; done
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff466a' ZSH_HIGHLIGHT_STYLES[path]='fg=#e2d6f6,underline'
# The owl and system info, once per new Konsole window or tab (not in shells started inside it, or in small splits)
if [[ -o interactive && "$(</proc/$PPID/comm)" == konsole && $COLUMNS -ge 76 && $LINES -ge 20 ]] && (( $+commands[fastfetch] )); then
  fastfetch -c ~/.config/fastfetch/noir.jsonc
fi
unset d f k
