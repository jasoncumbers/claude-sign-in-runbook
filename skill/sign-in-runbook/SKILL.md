---
name: sign-in-runbook
description: Walk the user through any sign-in, login, API key, token or two-factor step with Claude doing the legwork and the user doing only what is theirs (typing a password or 2FA code, clicking a consent button, approving a cost). Opens one page at a time and names the one click or field that is theirs, takes any secret at a hidden prompt or into a private file (never in chat), proves it works with one minimal call, and logs where it lives (path only) and when it expires. Includes Claude Code's own sign-in expiry and long-lived tokens. Use when the user says "sign in", "log in", "set up the API key", "connect my account", "token expired", "2FA", "my login expired", or when a tool reports an expired or missing credential. NOT for changing permissions or settings, or anything that spends money without the user's OK.
---

# sign-in-runbook: Claude drives, the user types only what's theirs

**Who does what.** The user types a password or a two-factor code, clicks a consent button, and approves money.
Everything else is Claude's job: finding the right page, writing the steps, storing the secret safely, testing it, and
writing down what was done. If a helper agent drafts the steps (step 2), it never sees a secret and never runs the
sign-in itself.

## Hard rules

1. **A secret never appears in chat, in a command's output, in a note, a commit or a prompt.** Check one only by its
   length, its prefix and its file mode. `cat`, `grep`, `head` and a loose `jq .` over a file that may hold a key all
   print it. Read a credential through a parser that prints one named field, or use `secret-tool.sh check`.
2. **Money is the user's call.** A plan, a credit purchase, a spend limit, a review fee or a "start free trial" means
   stop and ask, with the number. Say what a click costs before they reach the button, not after.
3. **Their screen beats the docs.** Platforms change faster than their help pages. Ask for a screenshot before naming
   a button you haven't confirmed this session, and read every line of text on a screenshot before writing a step
   from it.
4. **One account per job, named out loud.** Many people have several logins (work, personal, a client's). Say which
   account this is for before anything else, and never sign one project's tool in with another's account.
5. **Never sign in for them** and never type their password. If a page opens to a login screen, say so and wait.
6. **Two or more secrets: one private note**, not the clipboard one value at a time. One secret: the hidden prompt.
7. **Never change a live permission, scope or setting** during a sign-in without asking; that's a separate job.
   Never overwrite an existing key file; move it aside under a dated name first.

## The five steps

### 1. Brief first, before asking them anything

Fill in this card, then say it to the user in four lines at most. If a line is unknown, find it out first.

| Line | Fill in |
|---|---|
| **Needed** | which sign-in or key, in plain words |
| **Why** | what stops working without it, and when |
| **Account** | exactly which login |
| **Money?** | yes/no. Yes: stop, tell them the number, wait for their yes |
| **Steps' source** | the platform's own help page and the date you read it, or "UNCONFIRMED" |
| **Expiry** | when the result ends, or "no expiry stated" |

Check what already exists first (a key file's existence, mode and size only), so they're never asked to redo a step
that's already done.

### 2. Steps from the platform's own help, each click marked

Every click line is tagged:
- **CONFIRMED:** the help page says it (with its URL and the date read), or their screenshot this session shows it.
- **UNCONFIRMED:** say so ("the help page shows 'Generate token' but I haven't seen your screen") and ask for a
  screenshot before they click. Where a click path can't be confirmed, the answer is "stop and send me a screenshot",
  never a guess.

Paid steps are marked **MONEY** and stop the run.

### 3. One page at a time, and name the one thing that's theirs

Open the page for them if you can (on macOS, `open "<url>"`), and always paste the plain URL too. Then one line:

> "The developer dashboard is open: https://example.com/apps . Yours: type your password and the 2FA code. Tell me
> when you're in."

One page, one ask, then wait. If it opens to something you didn't expect, ask for a screenshot rather than guessing.
If a step needs a hidden prompt, give them **one command to paste** into their own terminal window. A prompt run
through Claude's command tool has no keyboard to hide the typing.

### 4. Secrets: a hidden prompt or a private file, then one proof call

Where it goes: `~/.config/<tool>/<name>`, file mode **600**, folder **700**. Never inside a project folder, and never
in `.env` unless the tool already reads that variable from there.

- **One value:** they run the bundled helper in their own terminal. It asks at a hidden prompt, checks the start and
  the length, and saves it with the right modes:
  `<skill>/secret-tool.sh take ~/.config/<tool>/<name> <prefix> <min-length>`
  (`<skill>` is this skill's folder, normally `~/.claude/skills/sign-in-runbook`; `<prefix>` is the platform's
  documented key start, such as `sk-`; use `none` only when there truly is none). It refuses a wrong start, a value
  that's too short, and an existing file. It prints only the saved length.
- **Two or more values:** they write one private note (a file with mode 600, one labeled line per value, labels copied
  from their screen) and say "saved". Read it with a parser that prints only which labels were found and each value's
  length, split the values into their own files, then delete the note and confirm it's gone.
- **Validate without printing:** `secret-tool.sh check <file> <prefix> <min-length>` prints mode, size, prefix yes/no
  and length ok/not. Fix anything other than `-rw-------` in a `drwx------` folder first.
- **Prove it with one minimal call:** the cheapest read the platform offers (a "who am I" or profile read; for a paid
  API, a free account endpoint, never a paid generation). The answer must name the account from step 1. Pass the
  secret from the file inside the command or a header file, never echoed and never as a visible command-line argument.
- **Check the scopes it really has** after issuing; a permission added later often doesn't reach an already-issued key.
- **Never commit it:** make sure the file is outside every repo, or covered by `.gitignore`. A secret that was ever
  committed or printed is compromised: rotate it, don't just delete it. If one did get printed, say so at once and
  rotate it.

### 5. Log: what, where, until when

Before saying "done":
1. **A note** in the project's notes or journal: what was set up, for which account, the secret's **path only**, the
   proof's result, and the expiry.
2. **An expiry reminder** two to four weeks before it ends, wherever the user keeps reminders or to-dos. If no expiry
   is stated, write "no expiry stated" rather than "never expires".
3. **A lesson** if anything dragged (a wrong label, a stale help page), so the next sign-in is faster.

Then say what changed in two or three lines, name anything not verified, and stop.

## Claude Code's own sign-in

From Anthropic's authentication docs (https://code.claude.com/docs/en/authentication). Check them for changes.

- **See when your sign-in ends:** `claude auth status --text`. A headless `claude -p` run also warns when a claude.ai
  sign-in is near its end. Using Claude Code doesn't extend the sign-in.
- **Two different fixes:**

| | `claude auth login` | `claude setup-token` |
|---|---|---|
| What it does | renews the sign-in your own sessions use | makes a separate long-lived token for unattended jobs (scripts, schedulers, CI) |
| Lasts | a new sign-in window | about a year |
| Limits | none | per the docs it can't start Remote Control sessions or fetch claude.ai connectors |

- **Store a token** with the helper above (`secret-tool.sh take ~/.config/claude-token/token none 40`). `setup-token`
  shows the token in the terminal once, so after pasting it, have them `clear` and close that window.
- **Use it** in an unattended job by reading the file into `CLAUDE_CODE_OAUTH_TOKEN` for that one command only. Never
  log it and never put it in a prompt.
- **Test it on its own**, in an empty config folder so it can't borrow your normal sign-in:
  ```bash
  t=$(mktemp -d); (cd "$t" && env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN CLAUDE_CONFIG_DIR="$t" \
    CLAUDE_CODE_OAUTH_TOKEN="$(<"$HOME/.config/claude-token/token")" claude -p 'Reply with exactly: OK'); rm -rf "$t"
  ```
  You want `OK`. A sign-in warning instead means the token didn't take. Run it once; don't loop it. The `env -u` part
  matters: an API key or auth token in the environment outranks the token and would make a bad token look fine
  (an `apiKeyHelper` in a settings file would too; the empty config folder leaves those out).
- **Which account?** The browser decides which account a token belongs to, and no file check can tell afterward. Say
  which account out loud before they sign in.

## When something goes wrong

- **A 401 or 403 after the proof:** wrong account or wrong scope first, a stale help page second. Don't regenerate in
  a loop: read what the platform says once, then change one thing.
- **Their screen doesn't match your steps:** stop, ask for the screenshot, rewrite the step.
- **They say it's faster by hand:** let them, and still do step 5.
