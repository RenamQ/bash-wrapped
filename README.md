# Bash Wrapped

What do you usually run right after `cd`? How many times did you check `git status`? Bash Wrapped turns your saved Bash history into a Spotify Wrapped–style recap in your terminal.

<p align="center">
  <img src="docs/cover.png" width="720" alt="Bash Wrapped demo cover in green and pink block lettering">
</p>

## Try it

You only need [one script](bash-wrapped.sh) and **Bash 4.4 or newer**. For the interactive view, use a UTF-8 terminal at least 40 columns wide and 20 rows tall.

```bash
git clone https://github.com/UnusualNick/bash-wrapped.git
cd bash-wrapped
./bash-wrapped.sh --demo   # sample data, no access to your history
./bash-wrapped.sh          # your saved history
```

Press **Space** or **Enter** to advance, **← / →** or **h / l** to browse, and **q** to quit. **1–9** jump to a card and **0** skips to your shell persona.

### Run without cloning

```bash
curl -fsSL https://raw.githubusercontent.com/UnusualNick/bash-wrapped/main/bash-wrapped.sh | bash
```

For the sample recap, replace `| bash` with `| bash -s -- --demo`. The interactive view reads keys from your terminal. Redirect the output for a plain text report.

This runs the current version on `main` with your user permissions. To review it first, download [the script](bash-wrapped.sh), read it, then run that same copy with `bash bash-wrapped.sh`.

## Inside the recap

| Your top five | Your busiest hour |
| :---: | :---: |
| ![Command chart led by git, followed by cd, nvim, npm and ls](docs/top-five.png) | ![Hourly activity graph with a peak at 19:00 local time](docs/activity.png) |

All screenshots use `--demo`. In that history, `git` followed `cd` **79 times**, and just five commands accounted for **72%** of all entries.

Your recap adapts to your history. You might see a command you ran 13 times in a row, a breakdown of Git calls, or the share of your commands that fell on weekends. Without timestamps, Bash Wrapped skips the clock and calendar cards.

If your saved history includes direct `curl` or `wget` pipes into `bash` or `sh`, the recap counts them and gives you a little grief. Yes, the one-liner above counts too, once Bash saves it. The check looks for simple patterns, not aliases or complex shell expressions.

## Choose your history

```bash
./bash-wrapped.sh --file "$HISTFILE"   # use your current shell's history path
./bash-wrapped.sh --year 2026          # timestamped entries in that local year
./bash-wrapped.sh --plain > recap.txt  # save a text report
```

By default, Bash Wrapped reads the exported `HISTFILE` or falls back to `~/.bash_history`. If recent commands are missing, run `history -a` in your interactive Bash session to append them before starting the recap. The year filter uses Bash's `#epoch` timestamp lines and excludes undated entries.

Set `NO_MOTION=1` to freeze the cover waveform or `NO_COLOR=1` for monochrome. Piping or redirecting output automatically selects the plain report. Run `./bash-wrapped.sh --self-test` to check the analyzer with synthetic data.

## What gets counted?

Bash Wrapped reads history locally. It never executes, modifies or uploads your entries. It counts the first recognizable command on each physical line: `git status | less` counts as `git`, while `sudo apt update` counts as `sudo`. A transition compares neighboring counted entries in file order, even across sessions.

The report shows command names rather than full command lines. **Review it before sharing:** private script names can appear, and the parser can mistake lines from pasted or multiline input for commands.

## License

[WTFPL, version 2](LICENSE).
