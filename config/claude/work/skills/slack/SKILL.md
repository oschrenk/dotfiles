---
name: slack
description: Send Slack messages from the terminal via the `slack` fish function — post text now or scheduled for a specific time, ping a channel with an MR review request, list and cancel queued messages. Triggers on "post this to #channel", "ask for a review of my MR", "send that at 9am tomorrow", "what Slack messages are scheduled", "cancel that scheduled message".
user-invocable: true
---

# Slack Operations

Everything goes through the `slack` fish **function** at
`~/.config/fish/functions/slack.fish`. It is self-contained: it talks to the Slack web API
with `curl` and shells out to nothing. It replaced a `slack-cli` binary that used to own the
same name, so ignore any memory of a `slack send --kind` binary — this function *is* `slack`
now.

Because it's a fish function, it does not exist in `zsh`/`sh`. From any non-fish shell
(including the Bash tool) run it as `fish -c 'slack ...'`, or put a multi-command script in a
file and run `fish script.fish` to avoid nested-quoting pain.

## Command Mapping

| User Query | Command |
|------------|---------|
| "post this to #channel" | `slack send -c <channel> "..."` |
| "send it at 9am tomorrow" | `slack send -c <channel> -a "tomorrow 09:00" "..."` |
| "ask for review on my MR" | `slack review -c <channel>` |
| "ping them about it tomorrow morning" | `slack review -c <channel> -a "tomorrow 09:00"` |

`<channel>` is never chosen here. Take it from the user, or from `company.json` by `purpose` (see "Sending to a channel").
| "what's scheduled?" / "did that send?" | `slack list` |
| "cancel that scheduled message" | `slack cancel <ID>` |

## Writes need intent

- **Never post unless the user asked for that specific send.** A Slack message to a shared
  channel is public and cannot be unsent.
- **Dry-run first.** `--dry-run` / `-n` prints the exact JSON payload and calls nothing. Use
  it to confirm channel, time, and body, then run for real.
- **Confirm the resolved time.** `--at` accepts vague input like `"tomorrow 01:00"`, and a
  wrong day is easy. The function echoes the absolute time it resolved (`→ #channel at Fri 14
  Aug 01:00`) — repeat that back to the user before or right after sending.
- **There is no default channel.** `send` and `review` exit 1 with `slack: -c CHANNEL is
  required` before any HTTP call when `-c` is missing. Choosing a channel is a business
  decision, so neither the function nor this skill makes it.

## Subcommands

Bare `slack` and `slack help` print usage and post nothing — safe to run.

### `slack send -c CHANNEL [-k KIND] [-a WHEN] [-n] MESSAGE`

```fish
slack send -c '#channel' "deploy is done"
slack send -c '#channel' -a "tomorrow 08:00" "standup in 15"
slack send -c '#channel' -k block '[{"type":"section","text":{"type":"mrkdwn","text":"hi"}}]'
```

- `-k/--kind` is `text` (default), `block`, or `attachment`. For `block` and `attachment` the
  MESSAGE must be valid JSON; a bare object is wrapped into the array Slack requires.
- Invalid JSON, an unknown kind, and a missing message each fail with exit 1 before any HTTP
  call happens.

### `slack review [MR] -c CHANNEL [-a WHEN] [-n]`

Posts exactly this, built from a GitLab MR:

```
Please review

<MR title>
<MR web URL>
```

```fish
slack review -c '#channel'                       # current branch's MR, now
slack review -c '#channel' --at "tomorrow 09:00" # Slack holds it, posts at 09:00
slack review 2899 -c '#channel' -a 14:30         # explicit MR iid, today 14:30
```

The MR argument is optional and goes to `glab mr view`, so with no argument it resolves the
current branch's MR — which means it must run inside the repo. No MR found exits 1.

### `slack list` / `slack cancel ID`

```fish
slack list                # id, channel id, local time, first 56 chars of text
slack cancel Q0BQ07ECBN2  # looks up the id's channel, then deletes it
```

`cancel` takes only the id — it finds the channel from the queue itself.

## Sending to a person

Colleagues live in `~/Projects/timewax/orchestrator/company.json` (infuse manages it, not git) under
`.people`: an array with one object per person holding `real.name`, `email.work`, `jira.id`, `lific.handle`,
`gitlab.username`, `slack.{handle,url,id}` and, when known, `real.pronouns`.

- **DM:** pass the `D…` id at the end of `slack.url` to `-c`.
- **Mention in a channel:** put `<@U…>` with `slack.id` in the message text. A bare `@danny`
  does not ping anyone.

```fish
jq -r --arg q danny '.people[]
  | select([.real.name, .slack.handle, .gitlab.username, .lific.handle]
           | map(. // "" | ascii_downcase) | any(contains($q)))
  | [.real.name, .slack.id, (.slack.url // "" | split("/") | last)] | @tsv' \
  ~/Projects/timewax/orchestrator/company.json
```

- Use the match only when exactly one person matches; otherwise ask.
- An empty `slack.id` or `slack.url` means it was never filled in. Ask the user for it, and
  never guess an id. The token cannot look people up (`users:read` is missing).
- `slack.url` is the browser URL of the DM with that person.
- `slack.id` (the member id, `U…`) takes two profile views; the first menu has no copy item:
  1. In the DM window, click ⋮.
  2. Click **View full profile**.
  3. In that full profile view, click the second ⋮.
  4. Click **Copy member ID**.

## Sending to a channel

Channels live in `~/Projects/timewax/orchestrator/company.json` (infuse, not git) under
`.slack.channels`: an array with one object per channel holding `name` (`#production-deployments`), `slack.{id,url}` and `purpose`. Look a
channel up there before posting, and pass `slack.id` to `-c`; never guess a channel name, because
a wrong one fails with `channel_not_found`. An empty `slack.id` means it was never filled in: ask
the user, and add it once known.

When the user names no channel, pick it only by its `purpose` in `company.json`. If no purpose
fits, or more than one does, ask.

```fish
jq -r --arg q prod '.slack.channels[] | select(.name | contains($q)) | [.name, .slack.id, .purpose] | @tsv' \
  ~/Projects/timewax/orchestrator/company.json
```

## Scheduled messages are invisible in the Slack app

Messages created by `chat.scheduleMessage` do **not** appear in the Slack client's
**Scheduled** list, or in the "scheduled message" banner above a channel's composer. They are
genuinely queued — `slack list` reads Slack's own record of the queue — but the user has no
UI to view, edit, or cancel them. Consequences to honour:

- Always surface the `scheduled_message_id` after scheduling. It is the only cancel handle,
  and `slack send`/`slack review` print it with the ready-made `slack cancel <id>` command.
- If the user wants something they can see and edit inside Slack, say so plainly and suggest
  they schedule it in the app instead — then offer to cancel the API-scheduled one.
- Don't claim a scheduled message "isn't there" because the app doesn't show it. Check
  `slack list`.

## Timing rules

- `--at` is parsed by GNU `date -d` in the machine's local timezone (currently Guatemala,
  `CST -0600`). Accepts `"09:00"`, `"tomorrow 09:00"`, `"2026-08-20 14:30"`.
- A past time is refused rather than silently rolled forward to tomorrow.
- Slack itself refuses a `post_at` more than 120 days out.
- For another timezone, pass an explicit offset — `--at "2026-08-14 01:00 -0600"` — rather
  than doing mental arithmetic.

## Gotchas

- **`SLACK_TOKEN` must be exported.** A `xoxp-` user token, so messages post as the user and
  not as a bot. Every subcommand fails fast with a clear message if it's unset.
- **Channel names cannot be resolved to ids.** The token lacks the scope for
  `conversations.info`, so `slack list` shows raw channel ids like `C059T3QQR5W`. Passing a
  `#name` *to* a send works fine — Slack resolves names server-side.
- **`\n` is literal inside fish double quotes.** `slack send "a\nb"` posts a literal
  backslash-n. Fish only expands `$var`, `\"`, `\$`, `\\` in double quotes. Build multi-line
  bodies with `printf`.
- **Command substitution splits on newlines.** Fish turns each line into a separate argument,
  and `send` takes exactly one message argument. Pipe through `string collect`:

  ```fish
  slack send (printf 'line one\n\nline three' | string collect)
  ```

- **`\n` in a dry-run payload is correct.** JSON has no other way to encode a newline inside a
  string; Slack decodes it to a real line break. Don't "fix" it.
- **Verify writes.** After scheduling or cancelling, run `slack list` — don't trust the send
  response alone.
