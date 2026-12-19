# tandem: yazi on top, zsh below. Defines `tx` (cds to where you left off on exit)
# and starts tandem automatically in new interactive terminals.
eval "$(tandem init zsh)"

# Auto-start, unless:
#   - we're already the shell inside tandem (TANDEM_RUN is set there),
#   - stdin/stdout aren't a terminal, or the terminal is dumb,
#   - this is an editor-embedded terminal (VS Code & co.),
#   - this is an SSH session,
#   - it's been disabled with NO_TANDEM=1.
if [[ -o interactive && -t 0 && -t 1 && $TERM != dumb \
      && -z ${TANDEM_RUN-} && -z ${NO_TANDEM-} \
      && ${TERM_PROGRAM-} != vscode \
      && -z ${SSH_CONNECTION-}${SSH_CLIENT-}${SSH_TTY-} ]] && (( $+commands[tandem] )); then
  tx
fi
