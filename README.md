# Bash Wrapped

A seven-screen recap of your saved Bash history. Flip through your most-used commands, longest repeat, busiest hour and shell persona. No timestamps? You get a one-hit wonders screen instead.

![Demo: the title screen and command count](preview.png)

## Play it

Use Bash 4.4 or newer and a UTF-8 terminal with at least 40 columns and 20 rows. Keep the executable and both `.bash` modules together. No package installation, external commands or network access required at runtime.

```bash
./bash-wrapped --demo          # synthetic data, no history access
./bash-wrapped                 # all saved entries
./bash-wrapped --year 2026     # timestamped entries only
./bash-wrapped --file "$HISTFILE"
./bash-wrapped --plain > recap.txt
```

**Space**, **Enter** or **→** advances; **←** goes back. You can also use **h/l**, jump with **1–7**, or quit with **q**. The last screen loops back to the cover.

Set `NO_COLOR=1` for monochrome or `NO_MOTION=1` to freeze the cover waveform. Redirecting output or using a dumb terminal automatically selects the plain recap.

## What counts?

- The default input is the exported `HISTFILE`, falling back to `~/.bash_history`. If you use a custom path that isn't exported, pass `--file`. Commands in open sessions may not have been saved yet. Run `history -a` in your interactive Bash first if you want to append them.
- Each recognized physical line counts once. `git status | less` counts as `git`, `/usr/bin/git` also counts as `git`, and `sudo apt update` counts as `sudo`. Simple leading variable assignments are skipped. Tied commands rank in order of first appearance.
- Bash `#epoch` markers date the next line in local time. Only dated entries contribute to the hourly graph. The earliest hour wins ties. A year filter excludes undated lines; the app never guesses a year.
- The persona is a playful label based on the top command, its share of plays and the proportion of one-offs.

History is read locally as text, never executed or modified. The parser recognizes simple ASCII command names, not the full shell grammar. It skips some syntax and can mistake pasted text, here-documents or multiline continuations for commands. Arguments aren't included in rankings, but **review names before sharing** a screenshot or recap.

## Tests

```bash
bash tests.bash
```

Tests use synthetic fixtures only.
