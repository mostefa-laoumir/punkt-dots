# Punkt prompt: a red dot, the folder, the git branch.
# The dot is hollow when the last command failed.
PROMPT='%(?.%F{red}●.%F{red}○)%f %B%~%b$(git_prompt_info) '
ZSH_THEME_GIT_PROMPT_PREFIX=" %F{8}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY="*"
ZSH_THEME_GIT_PROMPT_CLEAN=""
