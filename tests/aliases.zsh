#!/bin/zsh -f
# Checks which searches go to batgrep, and that everything else is byte-identical
# to the real command. Run: zsh -f tests/aliases.zsh
source ${0:A:h}/../home/private_dot_config/zsh/aliases.zsh
d=$(mktemp -d); trap 'rm -rf $d' EXIT; cd $d
print -l 'foo bar' 'Foo' 'a|b' 'x+y' > a; print 'foo' > b; mkdir sub; print 'foo' > sub/c
integer fails=0
bad() { print -u2 "FAIL: $1"; (( ++fails )) }

# Each line is a command. bat = batgrep, real = the real command.
while read -r want cmd; do
  local -a argv_=("${(@Q)${(z)cmd}}") reply=()
  _batgrep_args "${argv_[@]}" && got=bat || got=real
  [[ $got == $want ]] || bad "$cmd: expected $want, got $got"
done <<'CASES'
bat rg foo
bat rg -i foo .
bat rg 'fo+\b' a
bat rg -n --hidden -g '*.md' -C 3 foo
bat rg --glob='*.md' foo
bat grep foo a b
bat grep -rn foo .
bat grep -R foo
bat grep -inw foo a
bat grep -A3 foo a
bat grep -F 'a|b' a
bat grep '^foo.*bar$' a
bat grep -E '(foo|bar)+' a
bat egrep 'foo|bar' a
bat fgrep 'x+y' a
real rg --files
real rg -l foo
real rg -c foo
real rg --json foo
real rg -r new foo
real rg -v foo
real rg -- -foo
real rg foo a missing
real grep -r foo . missing
real rg
real grep foo
real grep foo sub
real grep foo missing
real grep -c foo a
real grep -q foo a
real grep -o foo a
real grep -v foo a
real grep -l foo a b
real grep -L foo a b
real grep -e foo a
real grep -P 'fo\d' a
real grep -C foo a
real grep --include='*.md' -r foo .
real grep 'foo\|bar' a
real grep 'a|b' a
real grep '\(f\)\1' a
real grep 'x+y' a
real grep -E 'a{2}' a
real grep '[[:alpha:]]' a
real egrep '^*' a
CASES

# Output goes to a file here, so the wrappers must match the real command exactly.
for cmd in 'grep foo a b' 'grep -rn foo .' 'grep nomatch a' 'grep foo missing' 'grep -c foo a' \
  "egrep 'foo|bar' a" "fgrep 'x+y' a" 'rg --sort path foo' 'rg -n foo a' 'rg --files --sort path' 'rg nomatch' \
  'cat a b' 'cat -n a' 'diff a b' 'diff -u a a' 'ls -la' 'ls -lt' 'df -k' 'ps -p 1'; do
  words=("${(@Q)${(z)cmd}}")
  case $words[1] in *grep|rg) fn=(_pretty_grep $words) ;; *) fn=(_pretty_$words[1] "${(@)words[2,-1]}") ;; esac
  "${fn[@]}" > $d/../got.$$ 2>&1 </dev/null; g=$?
  command "${words[@]}" > $d/../real.$$ 2>&1 </dev/null; r=$?
  cmp -s $d/../got.$$ $d/../real.$$ || bad "$cmd: output differs"
  (( g == r )) || bad "$cmd: exit $g, real $r"
done
rm -f $d/../{got,real}.$$
got=$(print 'foo' | _pretty_grep grep foo); [[ $got == foo ]] || bad "piped input: $got"
(( fails )) && exit 1
print "all alias checks passed"
