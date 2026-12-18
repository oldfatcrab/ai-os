# Starship prompt with p10k-style extras that starship can't do alone.
# 0. Exit status like p10k: "✔", "1 ✘", "INT ✘", or a pipeline "0|1|0 ✔" / "0|1 ✘".
#    Must run first in precmd, while $? and $pipestatus still hold the command's.
_star_status() {
  local -a ps=("${pipestatus[@]}") parts; local c
  for c in $ps; do (( c > 128 && c - 128 < $#signals )) && parts+=(${signals[c-127]}) || parts+=($c); done
  unset STAR_OK STAR_ERR
  if (( ${#ps} > 1 )) && [[ ${(j::)ps} == *[1-9]* ]]; then
    (( ps[-1] )) && export STAR_ERR="${(j:|:)parts} ✘" || export STAR_OK="${(j:|:)parts} ✔"
  elif (( ps[-1] )); then export STAR_ERR="$parts[-1] ✘"
  else export STAR_OK=✔; fi
}

# 0b. Command duration like p10k ("4s", "1m 5s", "2h 0m 3s"), shown from 3 seconds.
zmodload zsh/datetime
_star_start() { _star_t0=$EPOCHREALTIME }
_star_dur() {
  unset STAR_DUR
  (( $+_star_t0 )) || return
  local -F t=$((EPOCHREALTIME - _star_t0)); unset _star_t0
  (( t >= 3 )) || return
  local -i d=$((t + 0.5)); local text="$((d % 60))s"
  (( d >= 60 )) && text="$((d / 60 % 60))m $text"
  (( d >= 3600 )) && text="$((d / 3600 % 24))h $text"
  (( d >= 86400 )) && text="$((d / 86400))d $text"
  export STAR_DUR=$text
}
preexec_functions+=(_star_start)

# 1. Directory like p10k (truncate_to_unique). The first part, the last part and
#    project roots (a folder with .git, package.json, ...) are anchors: bold, in
#    another color. When the line would not fit, middle folders shrink left to
#    right to their shortest unique prefix (grey) until it does. Starship styles
#    only fixed pieces, so the path goes out as STAR_D<n><p|a|s>: plain, anchor,
#    shortened.
_star_dir() {
  emulate -L zsh -o extended_glob
  local marker='(.bzr|.citc|.git|.hg|.node-version|.python-version|.go-version|.ruby-version|.lua-version|.java-version|.perl-version|.php-version|.tool-versions|.mise.toml|.shorten_folder_marker|.svn|.terraform|CVS|Cargo.toml|composer.json|go.mod|package.json|stack.yaml)'
  local p=${(%):-%~} real= s
  local -a parts=("${(@s:/:)p}") reals anchor short hit
  local -i k n=$#parts first=1
  for (( k = 1; k <= n; k++ )); do
    s=$parts[k]
    if (( k == 1 )); then [[ $s == '~' ]] && real=$HOME; else real+=/$s; fi
    reals[k]=$real anchor[k]=0 short[k]=
    [[ -z $s ]] && continue
    hit=( $real/${~marker}(N) )
    (( first || k == n || $#hit )) && anchor[k]=1
    first=0
  done
  _star_dir_out
  # Shorten only when the path is long enough that it might not fit.
  if [[ $p != / ]] && (( ${#p} > 80 || ${#p} + 30 > COLUMNS )); then
    local line=${${(f)"$(starship prompt --terminal-width=$COLUMNS 2>/dev/null)"}[2]}
    line=${(S)line//\%\{*\%\}}
    local -i need=$(( ${#${line//─}} + 1 - COLUMNS )) j saved
    (( ${#p} - 80 > need )) && need=$(( ${#p} - 80 ))
    for (( k = 2; k < n && need > 0; k++ )); do
      s=$parts[k]
      [[ -z $s || $anchor[k] == 1 ]] && continue
      for (( j = $s[(i)[^.]]; j < $#s; j++ )); do
        hit=( ${reals[k-1]}/$s[1,j]*(N/) ); (( $#hit == 1 )) && break
      done
      saved=$(( $#s - j ))
      (( saved > 0 )) && short[k]=$s[1,j] && (( need -= saved ))
    done
    _star_dir_out
  fi
  if [[ ! -w $PWD ]]; then STAR_DIR_ICON=$'\uF023'
  elif [[ $PWD == $HOME ]]; then STAR_DIR_ICON=$'\uF015'
  elif [[ $PWD == $HOME/* ]]; then STAR_DIR_ICON=$'\uF07C'
  else STAR_DIR_ICON=$'\uF115'; fi
  export STAR_DIR_ICON
}
# Export parts/anchor/short as styled pieces, merging neighbours of one style.
_star_dir_out() {
  local -a st=() tx=(); local t y; local -i k
  for (( k = 1; k <= n; k++ )); do
    (( k > 1 )) && { [[ $st[-1] == p ]] && tx[-1]+=/ || { st+=(p); tx+=(/); } }
    [[ -z $parts[k] ]] && continue
    if [[ -n $short[k] ]]; then y=s t=$short[k]; elif (( anchor[k] )); then y=a t=$parts[k]; else y=p t=$parts[k]; fi
    if [[ $st[-1] == $y ]]; then tx[-1]+=$t; else st+=($y); tx+=($t); fi
  done
  unset -m 'STAR_D<->[aps]'
  # shortcut: 24 pieces at most; a longer path loses its tail pieces. Raise the count in starship.toml if it ever matters.
  for (( k = 1; k <= $#st && k <= 24; k++ )); do export STAR_D$k$st[k]=$tx[k]; done
}

# 1b. Git extras starship lacks: detached HEAD as "#tag" or "@hash", and "wip"
#     when the last commit message says wip. One git call per prompt.
_star_git() {
  unset STAR_GIT_AT STAR_GIT_REF STAR_GIT_WIP
  local out; out=$(git log -1 --format='%h%x1f%s%x1f%D' --abbrev=8 2>/dev/null) || return
  local -a f=("${(@ps:\x1f:)out}")
  [[ $f[2] == (|*[^[:alnum:]])(wip|WIP)(|[^[:alnum:]]*) ]] && export STAR_GIT_WIP=wip
  [[ $f[3] == 'HEAD -> '* ]] && return
  local tag=${${(M)${(s:, :)f[3]}:#tag: *}[1]#tag: }
  if [[ -n $tag ]]; then export STAR_GIT_AT='#' STAR_GIT_REF=$tag
  else export STAR_GIT_AT=@ STAR_GIT_REF=$f[1]; fi
}

precmd_functions=(_star_status _star_dur _star_dir _star_git $precmd_functions)
eval "$(starship init zsh)"

# 2. Transient prompt: once a command runs, its prompt shrinks to ❯.
_star_transient() {
  emulate -L zsh
  [[ $CONTEXT == start ]] || return 0
  local -i ret
  while true; do
    zle .recursive-edit; ret=$?
    [[ $ret == 0 && $KEYS == $'\4' ]] || break
    [[ -o ignore_eof ]] || exit 0
  done
  local p=$PROMPT r=$RPROMPT
  PROMPT='%(?.%F{#89c857}.%F{#e64f5c})❯%f ' RPROMPT=
  zle .reset-prompt
  PROMPT=$p RPROMPT=$r
  if (( ret )); then zle .send-break; else zle .accept-line; fi
  return ret
}
zle -N zle-line-init _star_transient
