#!/usr/bin/env bash
# Run with bash tests.bash. All fixtures are synthetic.
set -euo pipefail
case ${BASH_SOURCE[0]} in
    */*) source "${BASH_SOURCE[0]%/*}/stats.bash" ;;
    *) source ./stats.bash ;;
esac
export TZ=UTC0
unset year
checks=0
equal() {
    if [[ $1 != "$2" ]]; then
        printf 'FAIL line %d: expected %q, got %q\n' "${BASH_LINENO[0]}" "$2" "$1" >&2
        exit 1
    fi
    ((++checks))
}

analyze <<'INPUT'
  # ignored

  A=one B="two words" /usr/bin/foo private
X='more words' EMPTY= ./foo | ignored
bar; ignored
# ordinary comment
bar && ignored
./bin/z++
cc
zee
later
later
later
foo
INPUT
equal "$total $unique $singles" '11 6 3'
equal "$streak $streak_cmd" '3 later'
equal "${top[*]}" 'foo later bar z++ cc'
equal "${hits[*]}" '3 3 2 1 1'
equal "$dated $days $peak" '0 0 '

analyze <<'INPUT'
$(printf secret)
`printf secret`
"quoted command" private
VAR=$(printf private) bad
NAME=only
/invalid/path/
>private
cmd[x] private
./safe --token=secret $(exit 1)
a-b --private
INPUT
equal "$total $unique $singles" '2 2 2'
equal "${top[*]}" 'safe a-b   '
equal "$streak_cmd" safe
equal "${#BASH_REMATCH[@]}" 0

fixture='#0
alpha
#000032400
beta
#28800
alpha
#115200
alpha
#1704067200
beta
undated
#32400
# comment
plain'
analyze <<< "$fixture"
equal "$total $dated $days $peak" '7 5 3 00'
equal "${hours[0]} ${hours[8]} ${hours[9]}" '2 2 1'
year=1970
analyze <<< "$fixture"
equal "$total $dated $days $peak" '4 4 2 08'
equal "$streak $streak_cmd" '2 alpha'
equal "${hours[0]} ${hours[8]} ${hours[9]}" '1 2 1'
export TZ=EST5
year=2023
analyze <<< "$fixture"
equal "$total $dated $days $peak ${top[0]}" '1 1 1 19 beta'
year=2024
analyze <<< "$fixture"
equal "$total $dated $unique $singles $days $streak" '0 0 0 0 0 0'
equal "$peak$streak_cmd${top[0]}" ''
equal "${hits[*]}" '0 0 0 0 0'
equal "${#hours[@]}" 24
for value in "${hours[@]}"; do equal "$value" 0; done

year=''
printf 'foo\r\nfoo' | (analyze; equal "$total $streak ${top[0]}" '2 2 foo')
year='20xx'
if analyze <<< 'foo'; then exit 1; else equal "$?" 2; fi
printf 'PASS: %d checks plus unterminated-line test\n' "$checks"
