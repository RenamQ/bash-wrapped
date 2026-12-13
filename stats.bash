# Bash 4.4+. Source this file, then call analyze < input.
# Only validated basenames and aggregate statistics leave the function.
analyze() {
    local LC_ALL=C line stamp='' date hour previous='' run=0 cmd i j best=0
    local -A counts=() active=()
    local -a order=()
    local marker='^#([0-9]{1,12})$'
    # Accept a literal or a single quoted value, but never expand shell syntax.
    local assignment="^[a-zA-Z_][a-zA-Z0-9_]*=('[^']*'|\"[^\"\\\`$]*\"|[a-zA-Z0-9_./:+,@%=-]*)[[:space:]]+"
    local command='^([a-zA-Z0-9_./+@-]+)($|[[:space:];|&<>])'

    total=0 unique=0 singles=0 streak=0 streak_cmd='' dated=0 peak='' days=0
    hours=() top=() hits=()
    for ((i=0; i<24; i++)); do hours[i]=0; done
    for ((i=0; i<5; i++)); do top[i]=''; hits[i]=0; done
    [[ -z ${year:-} || $year =~ ^[0-9]{4}$ ]] || return 2

    while IFS= read -r line || [[ -n $line ]]; do
        line=${line%$'\r'}
        if [[ $line =~ $marker ]]; then
            stamp=${BASH_REMATCH[1]}
            continue
        fi
        # A marker applies only to the immediately following physical line.
        date=''
        if [[ -n $stamp ]]; then
            printf -v date '%(%Y-%m-%d %H)T' "$((10#$stamp))" || date=''
            stamp=''
        fi
        [[ -z ${year:-} || ${date%%-*} == "$year" ]] || continue
        line=${line#"${line%%[![:space:]]*}"}
        [[ -n $line && $line != '#'* ]] || continue
        while [[ $line =~ $assignment ]]; do
            line=${line#"${BASH_REMATCH[0]}"}
        done
        [[ $line =~ $command ]] || continue
        cmd=${BASH_REMATCH[1]##*/}
        [[ $cmd =~ ^[a-zA-Z0-9_.+][a-zA-Z0-9_.+-]*$ && $cmd != .. ]] || continue

        ((++total))
        if [[ ! ${counts[$cmd]+seen} ]]; then
            order[unique]=$cmd
            ((++unique))
            counts[$cmd]=0
        fi
        counts[$cmd]=$((counts[$cmd] + 1))
        if [[ $cmd == "$previous" ]]; then
            ((++run))
        else
            previous=$cmd run=1
        fi
        if ((run > streak)); then streak=$run streak_cmd=$cmd; fi

        if [[ -n $date ]]; then
            ((++dated))
            hour=${date##* }
            ((++hours[10#$hour]))
            active[${date% *}]=1
        fi
    done
    # Clear captures without assigning BASH_REMATCH (readonly in older Bash).
    [[ '' =~ x ]] || :
    days=${#active[@]}
    for ((i=0; i<24; i++)); do
        if ((hours[i] > best)); then
            best=${hours[i]}
            printf -v peak '%02d' "$i"
        fi
    done
    # Stable insertion into five slots, not a sort of the entire command set.
    for cmd in "${order[@]}"; do
        if ((counts[$cmd] == 1)); then ((++singles)); fi
        for ((i=0; i<5; i++)); do
            if ((counts[$cmd] > hits[i])); then
                for ((j=4; j>i; j--)); do
                    hits[j]=${hits[j-1]} top[j]=${top[j-1]}
                done
                hits[i]=${counts[$cmd]} top[i]=$cmd
                break
            fi
        done
    done
    return 0
}
