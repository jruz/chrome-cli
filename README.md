# chrome-cli

Control Chrome from the command line using the Chrome DevTools Protocol (CDP). Each browser has its own session, so agents and scripts can work in parallel.

- Launch a browser or connect to an existing debugging port.
- Inspect accessibility trees, screenshots, console messages, and network failures.
- Act on elements by role and name or snapshot uid.
- Run commands directly without an MCP server.

## Install

### Nix (flake)

```
nix run github:jruz/chrome-cli -- launch
```

Or add to your flake inputs:

```nix
chrome-cli.url = "github:jruz/chrome-cli";
```

### Pre-built binaries

Download a static binary from [GitHub releases](https://github.com/jruz/chrome-cli/releases).

Install Chrome or Chromium separately. Set `CHROME_PATH` if the browser is not on your `PATH`.

## Usage

For a single capture, launch and close the browser automatically:

```bash
chrome-cli oneshot snapshot http://localhost:3000
chrome-cli oneshot screenshot http://localhost:3000
```

For multiple commands, keep the session ID:

```bash
# launch a headless Chrome and load a page
s=$(chrome-cli launch --url http://localhost:3000)

# read the accessibility tree with element uids
chrome-cli snapshot -s "$s"

# act by role and name, waiting for the result
chrome-cli click -s "$s" 'button "Save"' --wait-for Saved
chrome-cli fill-form -s "$s" 'Email=a@b.com' 'Password=secret' --submit 'button "Sign in"'

# capture screenshots across viewports and color schemes
chrome-cli screenshot -s "$s" --viewport mobile,desktop --color-scheme light,dark

# inspect problems since launch
chrome-cli console -s "$s"
chrome-cli network -s "$s"

# evaluate JavaScript
chrome-cli eval -s "$s" "document.title"

# close the browser
chrome-cli kill -s "$s"
```

Use `chrome-cli --help` to list commands and `chrome-cli <command> --help` for arguments and flags.

Add `--json` before any command for machine-readable output.

To control a Chrome you started with a local remote-debugging port, use `--port <port>` instead of `-s`.

### Stop Chrome sessions

- `chrome-cli kill-all` closes sessions tracked by the current daemon.
- `chrome-cli daemon-stop` also stops the current daemon.

On Linux, pause agents before running `chrome-cli kill-all --include-orphans`.
The flag stops your chrome-cli daemons and their browsers even if the socket is dead.

## How it works

```
CLI → Unix socket → Daemon → CDP pipe → Chrome
```

A long-lived daemon runs on a Unix socket (`/tmp/chrome-cli-<uid>/daemon.sock`) and starts automatically on first use.
It holds an exclusive lock on `daemon.lock` in the same private directory, so concurrent cold starts share one daemon.
Logs go to `daemon.log` in that directory.

The daemon owns each browser it launches through a private CDP pipe, so these browsers expose no debugging port.
It owns at most 8 browsers, counting launches in progress.

Browsers idle for 30 minutes are closed unless a command is still running.
`SIGTERM` and `SIGINT` close tracked browsers before the daemon exits.
After a `SIGKILL`, Chrome exits when the pipe closes, and its temporary profile can remain on disk.

## Agent skill

The bundled [Chrome skill](skills/chrome/SKILL.md) describes the workflow and non-obvious behavior. Install `skills/chrome/` in your agent's skills directory.

## AI disclaimer

This project was built with AI assistance. Code quality is enforced by gofmt, go vet, staticcheck, and [slop-detector](https://github.com/jruz/slop-detector).

## License

[EUPL-1.2](LICENSE)
