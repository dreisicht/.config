### Main ###

zsh_path="$HOME/.config/zsh/"

source "${zsh_path}tool_setup.zsh"
source "${zsh_path}variables.zsh"
source "${zsh_path}history.zsh"
source "${zsh_path}zinit.zsh"
source "${zsh_path}aliases.zsh"
source "${zsh_path}keybinds.zsh"
source "${zsh_path}widgets_fzf.zsh"
source "${zsh_path}widgets_eh.zsh"
source "${zsh_path}fzf.zsh"
source "${zsh_path}icloud.zsh"
[[ -f "${zsh_path}passwords.zsh" ]] && source "${zsh_path}passwords.zsh"
source "${zsh_path}tandem.zsh"
