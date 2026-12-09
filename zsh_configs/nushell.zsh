# ==============================================================================
# Nushell ls
# ==============================================================================
# `l`: nushell's table-style ls (name, type, size, relative date), with the
# catppuccin theme. Only the theme is loaded, not nushell's full config: ~20 ms.
# Flags are nushell's (-a, -l, -d…; -h is help). Paths are passed as nushell
# raw strings, so spaces and quotes in names survive.

# oh-my-zsh defines `alias l='ls -lah'`, which would shadow the function.
unalias l 2>/dev/null

function l() {
  local -a args
  local arg
  for arg in "$@"; do
    if [[ $arg == -* ]]; then
      args+=("$arg")
    else
      args+=("r#'$arg'#")
    fi
  done
  nu --config ~/.config/nushell/catppuccin_mocha.nu -c "ls ${args[*]}"
}
