# sign-in-runbook: logins and API keys without pasting secrets into chat

Connecting a new tool usually means a login, an API key, maybe a two-factor code. Done casually with an AI assistant,
that's how keys end up pasted into a chat, printed in a terminal, or committed to a repo.

This skill turns Claude into a careful guide for every sign-in:

- **You only do what's yours.** Type a password, enter a 2FA code, click "Allow", approve a cost. Claude finds the
  page, writes the steps from the platform's own help, and names the one thing you need to do on each page.
- **Secrets never touch the chat.** Keys go in at a hidden prompt (a small bundled helper) straight into a private
  file (mode 600) outside your projects. Claude checks them by length and prefix only, never by printing them.
- **Proven, not assumed.** Each key gets one cheap test call that confirms it works and is for the right account.
- **Written down.** What was set up, where the key lives (the path only), and when it expires, with a reminder before
  it does.
- **Money stops the run.** Anything with a cost is flagged before you reach the button.

It also covers Claude Code's own sign-in: how to see when it expires, and how to set up a long-lived token for
unattended jobs.

Built by Jason Cumbers.

## Install

Requires [Claude Code](https://claude.com/claude-code). macOS or Linux.

```bash
git clone https://github.com/jasoncumbers/claude-sign-in-runbook.git
cd claude-sign-in-runbook
./install.sh
```

This copies one folder: `~/.claude/skills/sign-in-runbook/` (or into `$CLAUDE_CONFIG_DIR` if you set it).

## Use

In a new Claude Code session, just say what you need: "set up my OpenAI API key", "connect my Google account", "my
token expired". The helper is yours to run in a normal terminal window when asked:

```bash
~/.claude/skills/sign-in-runbook/secret-tool.sh take  ~/.config/<tool>/<name> <key-prefix> <min-length>
~/.claude/skills/sign-in-runbook/secret-tool.sh check ~/.config/<tool>/<name> <key-prefix> <min-length>
```

## Uninstall

```bash
./uninstall.sh
```

Keys it helped you save stay where they are, in `~/.config/`.

## License

MIT. See [LICENSE](LICENSE).
