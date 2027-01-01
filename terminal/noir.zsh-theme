# robbyrussell layout: purple arrow (crimson after an error), folder, git branch
PROMPT="%(?:%{%F{#b57bff}%}➜ :%{%F{#ff466a}%}➜ ) %{%B%F{#d9c2ff}%}%c%{%b%f%} "
PROMPT+='$(git_prompt_info)'
ZSH_THEME_GIT_PROMPT_PREFIX="%{%F{#8c80ff}%}git:(%{%F{#ff466a}%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{%f%} "
ZSH_THEME_GIT_PROMPT_DIRTY="%{%F{#8c80ff}%}) %{%F{#f5c478}%}✗"
ZSH_THEME_GIT_PROMPT_CLEAN="%{%F{#8c80ff}%})"
