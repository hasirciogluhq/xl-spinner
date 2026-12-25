# xl-spinner

Spinners and progress bars for the terminal, for [xlang](https://github.com/hasirciogluhq/xlang).

[![ci](https://github.com/hasirciogluhq/xl-spinner/actions/workflows/ci.yml/badge.svg)](https://github.com/hasirciogluhq/xl-spinner/actions/workflows/ci.yml)

```text
⠹ Fetching packages
Copying ███████████████▌░░░░░░░░░░░░░░  51% 51/100 0:03
✓ Fetched 3 packages
```

## Install

```bash
xl pkg add github.com/hasirciogluhq/xl-spinner
xl pkg install
```

## Usage

```xlang
from "github.com/hasirciogluhq/xl-spinner" import Spinner, ProgressBar

@entry fn main() -> i32 {
    local spinner = Spinner("Fetching packages")
    // ... the work; the spinner turns on a thread of its own
    spinner.succeed("Fetched 3 packages")

    local progress = ProgressBar("Copying", 100)
    for i in 0..100 { progress.add(1) }
    progress.finish()
    return 0
}
```

Both write to standard error, so the output of a program stays clean. When that is a file or a pipe, or `TERM` is `dumb`, nothing
moves and only the lines that stay are written. Colors follow [xl-color](https://github.com/hasirciogluhq/xl-color), `NO_COLOR`
included.

### Spinner

| Call | What it does |
|---|---|
| `Spinner(text)`, `Spinner(text, options)` | starts turning |
| `s.setText(text)` | changes the text |
| `s.log(line)` | writes a line above the spinner |
| `s.succeed(text)`, `s.fail(text)`, `s.warn(text)`, `s.info(text)` | stops and leaves `✓`, `✗`, `!` or `i` and the text |
| `s.finish(sign, color, text)` | the same with a sign and an `Attribute` of your own |
| `s.stop()` | stops and leaves nothing; so does the end of its block |

`SpinnerOptions`, from `defaultOptions()`: `frames` (`DOTS`, `LINE`, `ARC`, `BLOCKS`, `BOUNCE`, `MOON`, or
`Frames { signs: "- \\ | /", ms: 130 }`), `color`, `fd` and `animated`.

While a spinner or a bar is shown, print other lines with its `log`, or they land in the same line.

### Progress bar

| Call | What it does |
|---|---|
| `ProgressBar(text, total)`, `ProgressBar(text, total, options)` | shows an empty bar |
| `p.add(n)`, `p.set(done)` | `n` more are done, or `done` in all |
| `p.setText(text)`, `p.log(line)` | as for a spinner |
| `p.finish()` | leaves the bar as it is and goes to the next line |
| `p.stop()` | leaves nothing; so does the end of its block |
| `bar(done, total, width)` | only the bar, as a `String` |

The line shows the percent, the count and the time that is left at the speed so far. It is redrawn at most every 50 ms, so `add` is
cheap to call often. `BarOptions`, from `defaultBarOptions()`: `width`, `color`, `fd`, `animated` and `ascii` (`###---`).

A bar belongs to one thread; a spinner may be used from several.

## Development

```bash
xl pkg install                   # fetches xl-color
xl test                          # unit tests
xl run examples/demo.xl          # a spinner and a bar
test/run.sh <xlc> <stdlib dir>   # what CI runs
```

CI runs the tests on Linux (x86-64, arm64) and Windows x86-64 with the newest `xlc` and stdlib releases.

Releases are made by [release-please](https://github.com/googleapis/release-please) from
[Conventional Commits](https://www.conventionalcommits.org/) on `main`. Merging its release pull request writes `CHANGELOG.md`, tags
the commit and creates the GitHub release.

## License

Apache 2.0
