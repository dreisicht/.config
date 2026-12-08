
if [[ -f "/opt/homebrew/bin/brew" ]] then
  # If you're using macOS, you'll want this enabled
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi


# direnv: hook only if installed (keep last so it wraps other prompt hooks)
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi
