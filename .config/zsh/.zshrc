#!/bin/zsh

#                       __
#                      /  |
#     ________  _______$$ |____   ______   _______
#    /        |/       $$      \ /      \ /       |
#    $$$$$$$$//$$$$$$$/$$$$$$$  /$$$$$$  /$$$$$$$/
#      /  $$/ $$      \$$ |  $$ $$ |  $$/$$ |
#  __ /$$$$/__ $$$$$$  $$ |  $$ $$ |     $$ \_____
# /  /$$      /     $$/$$ |  $$ $$ |     $$       |
# $$/$$$$$$$$/$$$$$$$/ $$/   $$/$$/       $$$$$$$/

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.config/zsh/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Pull-in custom config
for conf_file in "${ZDOTDIR}"/conf.d/*.zsh; do
  source "${conf_file}";
done
unset conf_file;

# Init `zinit`
source "${XDG_CONFIG_HOME}/zinit/init.zsh"

# Load all plugins
source "${XDG_CONFIG_HOME}/zinit/plugins.zsh";

# Load completions
[[ -d "${XDG_CACHE_HOME}/zsh" ]] || mkdir -p "${XDG_CACHE_HOME}/zsh";
[[ -d "${XDG_DATA_HOME}/zsh/completions" ]] || mkdir -p "${XDG_DATA_HOME}/zsh/completions";
fpath=("${XDG_DATA_HOME}/zsh/completions" $fpath);

# `rex` ships its own completion; regenerate it when the CLI is newer
if (( $+commands[rex] )); then
  _rex_completion="${XDG_DATA_HOME}/zsh/completions/_rex";
  if [[ ! -s "$_rex_completion" || "$_rex_completion" -ot "${commands[rex]}" ]]; then
    # A unique name keeps concurrent shells from clobbering each other's output
    _rex_completion_tmp="${_rex_completion:h}/rex.$$.tmp";
    if rex completion zsh > "$_rex_completion_tmp"; then
      mv -f "$_rex_completion_tmp" "$_rex_completion";
    else
      rm -f "$_rex_completion_tmp";
    fi
    unset _rex_completion_tmp;
  fi
  unset _rex_completion;
fi

autoload -Uz compinit && compinit -d "${XDG_CACHE_HOME}/zsh/.zcompdump";

# Enable replaying of cached completions
zinit cdreplay -q;

# Activate `mise`
eval "$("$HOME/.local/bin/mise" activate zsh)";

# Set up `fzf` key bindings and fuzzy completion
source <(fzf --zsh);

# Init `zoxide`
_zsh_eval_cache zoxide init zsh;

# To customize prompt, run `p10k configure` or edit ~/.config/zsh/.p10k.zsh
[[ ! -f "${XDG_CONFIG_HOME}/zsh/.p10k.zsh" ]] || source "${XDG_CONFIG_HOME}/zsh/.p10k.zsh";
