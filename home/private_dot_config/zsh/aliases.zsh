# Colorful replacements for everyday commands, for a person at a terminal.
# Rule: the colorful tool runs only when it shows the same result. In a pipe, with
# an option it might read differently, or if it fails, the real command runs with
# the arguments unchanged. So a pasted command behaves as written.
# They are aliases, so scripts and functions never see them; `\grep` or
# `command grep` skips them. Tests: tests/aliases.zsh

alias vi=nvim vim=nvim
alias grep='_pretty_grep grep' egrep='_pretty_grep egrep' fgrep='_pretty_grep fgrep' rg='_pretty_grep rg'
alias cat=_pretty_cat less=_pretty_less man=_pretty_man diff=_pretty_diff
alias df=_pretty_df ps=_pretty_ps  # ls is below
alias watch='batwatch --color=auto'

# Is this search one that batgrep answers the same way? If so, put its arguments
# in $reply. batgrep is ripgrep inside, so grep patterns must mean the same there.
_batgrep_args() {
  emulate -L zsh -o extended_glob
  local tool=$1 a f val pat; shift
  local -i recurse=0 follow=0 fixed=0 ere=0
  local -a opts=() words=()
  [[ $tool == egrep ]] && ere=1
  [[ $tool == fgrep ]] && fixed=1 && opts+=(-F)
  while (( $# )); do
    a=$1; shift
    case $a in
      --hidden) [[ $tool == rg ]] || return 1; opts+=($a) ;;
      --glob=*) [[ $tool == rg ]] || return 1; opts+=(-g ${a#*=}) ;;
      -g|--glob) [[ $tool == rg && $# -gt 0 ]] || return 1; opts+=(-g $1); shift ;;
      --*) return 1 ;;
      -[ABC]<->) opts+=(${a[1,2]} ${a[3,-1]}) ;;
      -[ABC]) [[ ${1-} == <-> ]] || return 1; opts+=($a $1); shift ;;
      -?*)
        for f in ${(s::)a[2,-1]}; do
          case $tool:$f in
            *:[iw]) opts+=(-$f) ;;
            *:F) fixed=1; opts+=(-F) ;;
            *:n) ;;  # batgrep always shows line numbers
            rg:*) return 1 ;;
            *:r) recurse=1 ;;
            *:R) recurse=1 follow=1 ;;
            *:E) ere=1 ;;
            *) return 1 ;;
          esac
        done ;;
      *) words+=("$a") ;;
    esac
  done
  pat=${words[1]-}
  [[ -n $pat && $pat != *$'\n'* ]] || return 1
  if [[ $tool != rg ]]; then
    (( fixed && ere )) && return 1
    if (( ! fixed )); then
      # Plain text, `.`, `*`, and ^ or $ at the ends; -E also allows ( ) | + ?
      val=${${pat#^}%\$}
      [[ $val == [*+?]* || $val == *[\\\[\]{}^\$]* ]] && return 1
      (( ere )) || [[ $val != *[\(\)\|+?]* ]] || return 1
    fi
    if (( recurse )); then opts+=(--hidden --no-ignore)  # grep -r skips nothing
    else
      (( $#words > 1 )) || return 1
      for f in "${(@)words[2,-1]}"; do [[ -f $f ]] || return 1; done
    fi
  fi
  for f in "${(@)words[2,-1]}"; do [[ -e $f ]] || return 1; done
  (( follow )) || opts+=(--no-follow)
  reply=("${opts[@]}" "${words[@]}")
}

_pretty_grep() {
  local tool=$1; shift
  local -a reply color
  if [[ -t 0 && -t 1 ]] && _batgrep_args $tool "$@"; then
    batgrep --color --paging=never "${reply[@]}" 2>/dev/null && return 0
  fi
  # Nothing found also lands here, for the real exit status and messages.
  if [[ $tool == rg && -t 1 ]]; then
    # Set for this one call, not exported: an agent started from here would inherit it.
    RIPGREP_CONFIG_PATH=${XDG_CONFIG_HOME:-~/.config}/ripgrep/config command rg "$@"
    return
  fi
  [[ $tool == rg ]] || color=(--color=auto)
  command $tool $color "$@"
}

# True when stdout is a terminal and no argument is an option.
_pretty_ok() { [[ -t 1 && -z ${(M)@:#-*} ]] }

_pretty_cat() {
  if (( $# )) && _pretty_ok "$@"; then bat --paging=never --style=plain "$@"; else command cat "$@"; fi
}
_pretty_less() { if _pretty_ok "$@"; then bat "$@"; else command less "$@"; fi }
_pretty_man() { if (( $# )) && _pretty_ok "$@"; then batman "$@"; else command man "$@"; fi }
_pretty_df() { if _pretty_ok "$@"; then duf "$@"; else command df "$@"; fi }
# `ps aux` has no dash but is still an option, so only a bare `ps` is procs.
_pretty_ps() { if (( ! $# )) && [[ -t 1 ]]; then procs; else command ps "$@"; fi }

# With no arguments, batdiff shows uncommitted git changes.
_pretty_diff() {
  if (( ! $# )) && [[ -t 1 ]]; then batdiff --color --paging=never
  elif (( $# == 2 )) && _pretty_ok "$@" && [[ -f $1 && -f $2 ]]; then
    batdiff --color --paging=never "$@"
    command cmp -s "$@"  # diff's exit status: 1 when the files differ
  else command diff "$@"; fi
}

# Keep the zsh-eza plugin's own `ls` alias, with its icons and git columns, as a function.
# eza reads other option letters (-t, -S, ...) differently from ls.
functions[_eza_ls]="${aliases[ls]:-eza} \"\$@\""
_pretty_ls() {
  emulate -L zsh -o extended_glob
  if [[ -t 1 && -z ${(M)@:#-*~-[1aAldhrRF]##} ]]; then _eza_ls "$@"; else command ls "$@"; fi
}
alias ls=_pretty_ls

batfind() { command find "$@" -exec bat {} + }
batlog() { command tail -f "$@" | command bat --paging=never --language=log }
export BATDIFF_USE_DELTA=true

# Color any command's help text. A global alias replaces the word anywhere in a line, so
# `-h` is one only while the whole line is `<command> -h`; `psql -h localhost` never sees it.
alias -g -- --help='--help 2>&1 | bat --language=help --style=plain'

# Commands where -h alone is not help: host, human-readable sizes, headers, halt.
_h_is_not_help=(
  psql pg_dump pg_dumpall pg_restore pg_isready createdb dropdb pgcli
  mysql mysqldump mysqladmin mariadb mycli mongo mongosh redis-cli valkey-cli clickhouse-client
  ssh scp sftp nc ncat telnet hostname
  ls l la ll llm lt lx tree eza df duf du dua sort free ps procs top btop head tail cat less diff
  chown chgrp chmod touch shutdown halt reboot poweroff
  echo print printf cd test export history
)
_is_help_line() {
  local -a w=(${(z)1})
  [[ $1 != *$'\n'* && $#w -eq 2 && $w[1] == [[:alnum:]_.+-]## && $w[2] == -h ]] &&
    (( ! ${_h_is_not_help[(Ie)$w[1]]} ))
}
_help_alias() {  # runs when Enter is pressed, before zsh reads the line
  emulate -L zsh -o extended_glob
  if [[ $CONTEXT == start ]] && _is_help_line "$BUFFER"; then
    alias -g -- -h='-h 2>&1 | bat --language=help --style=plain'
  else
    unalias -- -h 2>/dev/null
  fi
  return 0
}
if [[ -o zle ]]; then
  autoload -Uz add-zle-hook-widget && add-zle-hook-widget line-finish _help_alias
fi

# Tab-complete them as the commands they stand for.
_pretty_complete() {
  if [[ $words[1] == _pretty_grep ]]; then shift words; (( CURRENT-- ))
  else words[1]=${words[1]#_pretty_}; fi
  local service=$words[1]
  ${_comps[$service]:-_files}
}
(( $+functions[compdef] )) && compdef _pretty_complete _pretty_{grep,cat,less,man,diff,ls,df,ps}
return 0
