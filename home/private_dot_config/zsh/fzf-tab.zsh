# Tab completion in an fzf menu with previews.
zinit light Aloxaf/fzf-tab

zstyle ':completion:*:git-checkout:*' sort false
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no
zstyle ':fzf-tab:*' use-fzf-default-opts yes  # Bicerin colors
zstyle ':fzf-tab:*' show-group no
zstyle ':fzf-tab:*' single-group ''
zstyle ':fzf-tab:*' fzf-flags '--preview-window=right:60%:border-left'
zstyle ':fzf-tab:*' continuous-trigger tab
zstyle ':fzf-tab:*' fzf-bindings 'space:accept' 'btab:ignore'

# Files: a tree for folders, highlighted text, otherwise the file type.
zstyle ':fzf-tab:complete:*:*' fzf-preview '
  if [[ -d $realpath ]]; then eza -T -L 2 --color=always --icons=always $realpath
  elif [[ -f $realpath && $(file -bL --mime-encoding $realpath) != binary ]]; then
    bat --color=always --paging=never --style=numbers,changes,header --line-range :100 $realpath
  elif [[ -e $realpath ]]; then file -b $realpath
  else echo $word; fi'
zstyle ':fzf-tab:complete:(-command-|-parameter-|-brace-parameter-|export|unset|expand):*' fzf-preview 'echo ${(P)word}'
zstyle ':fzf-tab:complete:alias:*' fzf-preview 'alias $word 2>/dev/null'
zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview '[[ $group == "[process ID]" ]] && ps -p $word -o command -w | tail -n +2'
zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:3:wrap
