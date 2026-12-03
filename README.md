# buffy-sudo

Time-limited passwordless sudo for an AI assistant (or for you), so root tasks
like installing a package or running `vtx deploy` don't need you to type your
password for every single command.

(c) 2026 34 & Buffy. GPL-3.0-or-later.

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/femboyss/buffy-sudo/main/get.sh | sudo bash
```

That is the whole thing — one line, nothing to clone, it needs nothing else on
the machine but `curl` and `tar`.

Or from a clone:

```bash
git clone https://github.com/femboyss/buffy-sudo.git && cd buffy-sudo
sudo ./install.sh
```

Remove it again:

```bash
curl -fsSL https://raw.githubusercontent.com/femboyss/buffy-sudo/main/get.sh | sudo bash -s -- --remove
# or: sudo buffy-sudo --uninstall
```

## Use

```bash
sudo buffy-sudo 15      # open root access for 15 minutes
buffy-sudo status       # is it open, and how much is left?
sudo buffy-sudo off     # close it right now
```

`temp-sudo` is installed as a second name for the same command.

Once a ticket is open, a tool can run root commands like this:

```bash
sudo -n /usr/local/lib/buffy-sudo/run pacman -Sy some-package
```

## How it works

Two pieces:

1. `/etc/sudoers.d/buffy-sudo` — your user may run **exactly one** command
   without a password: `/usr/local/lib/buffy-sudo/run`.
2. `/usr/local/lib/buffy-sudo/run` — a root-owned runner that checks the ticket
   `/run/buffy-sudo/expiry` and only then executes the command as root.

The sudoers rule is useless on its own: with no ticket, or an expired one, the
runner refuses. Its check happens at execution time.

## Why not `NOPASSWD: ALL` plus a cleanup timer

Because a timer can fail to fire, and then the machine keeps passwordless root
forever with nothing to warn you. Here the expiry is enforced when a command is
actually run, so there is nothing to clean up for access to be gone — and the
ticket lives in `/run`, a tmpfs, so a reboot closes it no matter what.

The runner also ignores environment variables on purpose: an overridable ticket
path would be a way to point it at a ticket file the caller controls.

## Limits

- Maximum 120 minutes per ticket.
- While a ticket is open, anything running as your user can get root — that is
  what "sudo access" means. Open one only when it is actually needed.
- Every use is logged: `journalctl -t buffy-sudo`.

## Files

```
get.sh              the one-liner entry point (curl | sudo bash)
buffy-sudo          the command you run
lib/run             the root runner (the only passwordless command)
install.sh          installer / remover
VERSION
```
