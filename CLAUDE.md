# CLAUDE.md

Guidance for AI assistants working in this repository.

## What this is

A tiny personal info site for Kieran, served by **GitHub Pages** from the
`main` branch. There is no framework, no build step, no package manager, and no
dependencies to install — everything is plain HTML/CSS/JS in a handful of
hand-written files. The only external resource is the JetBrains Mono webfont
pulled from Google Fonts via `<link>`.

The centerpiece (`index.html`) is a single self-contained page: twelve cards of
"things about me." Reading all twelve triggers a completion sequence. The site
once hid a **secret-word challenge** — read every card, get a word, trade it for
a small reward in person — which is now **closed** (the word has been retired
from the live page; see "The two states" below).

## Files

| File              | Purpose                                                                                              |
| ----------------- | ---------------------------------------------------------------------------------------------------- |
| `index.html`      | The whole site. CSS in one `<style>`, JS in one `<script>`, content in the `items` array. ~1500 lines. |
| `no_peeking.html` | Standalone teaser page — a single animated "no peeking..." typed message. Self-contained.            |
| `switch.sh`       | Flips the live site between the challenge's `open` and `closed` states (see below).                  |
| `README.md`       | Human-facing summary of the states and the switch workflow.                                          |

There is no `index.html` content split across partials or external `.css`/`.js`
files — **keep it inline**. That single-file design is intentional (easy to host,
easy to copy a state between branches).

## The two states (branch model) — read this before editing content

The challenge has two states, each preserved in full on its own branch:

| State    | Branch             | What visitors see                                                   |
| -------- | ------------------ | ------------------------------------------------------------------- |
| `open`   | `challenge-open`   | Challenge running — secret word revealed, reward available.         |
| `closed` | `challenge-closed` | Challenge ended — word removed, "already claimed" message.          |

- **`main` is whatever is currently live.** Today it holds the **closed** state.
- The secret word only ever exists on the `challenge-open` branch. It must
  **never** land on `main` (the live site) while the challenge is closed.
- `switch.sh open|closed` copies the chosen branch's `index.html` onto `main`,
  commits, and pushes. No force-push, no history rewriting.

```bash
./switch.sh open      # put the challenge back on (word live again)
./switch.sh closed    # end the challenge (word removed, "already claimed")
```

### Editing content

Edit the relevant **state branch** (`challenge-open` or `challenge-closed`),
commit, push, then run `./switch.sh <state>` to roll the change onto `main`.
Do **not** hand-edit `index.html` directly on `main` for content changes — your
edit would be overwritten by the next `switch.sh`, and you risk leaking the
secret word onto the live site.

> Note: this current working branch is a feature branch for docs. The
> state-branch workflow above is the rule for **content** changes to the site
> itself.

## How `index.html` works

It's one file with clearly commented sections. Key pieces:

- **Content** — the `items` array (one object per card: `num`, `cat`, `tag`,
  `icon`, `title`, `body`, `extra`). Twelve items, grouped into four categories:
  - `visible` ("what I do"), `howwork` ("how I work"), `obsess` ("obsessions"),
    `rabbit` ("rabbit holes") — three cards each.
  - Each category has an accent color set via CSS custom properties
    (`--c-visible`, `--c-howwork`, `--c-obsess`, `--c-rabbit`), defined for both
    dark and light themes.
- **Rendering** — `renderCards()` builds the grid from `items`. Cards toggle
  open/closed; `opened` (a `Set`) tracks progress; `readCount` shows `N / 12`.
- **Filtering** — the legend swatches filter cards by category (`applyFilter()`).
- **Theme** — light/dark via the `html.light` class toggling CSS variables.
  Default is dark.
- **Sound** — generated live with the Web Audio API (`sfx()` builds tones from
  oscillator "blips"); no audio files. Audio context is unlocked on first user
  interaction (browsers block autoplay). Mute toggle in the topbar.
- **Drift** — when the mouse is idle (`IDLE_DRIFT_MS`, 12s), cards float around
  via `requestAnimationFrame` (`driftFrame`); they smoothly return on activity.
  Disabled on touch devices.
- **Completion sequence** — `checkCompletion()` → `runCompletionSequence()`:
  cards collapse, a reveal overlay types out, the logo animates to center, then
  a bonus 13th card appears. In the closed state the secret-word reveal and
  unlock form are deliberately retired — the code paths (`handleUnlockSubmit`,
  `REVEAL_TEXT`) are left in place but inert.
- **Keyboard shortcuts** — `1`–`9` toggle cards, `A` toggles all, `Esc` closes
  all and clears filters.
- **Logo** — an inline `<svg>` whose fills are driven by CSS (`.logo-head` uses
  `var(--fg)`) so it inverts with the theme. To swap logos, replace the whole
  `<svg>`.

### Conventions to follow inside `index.html`

- All `let`/`const` state declarations live at the top of the `<script>` to
  avoid temporal-dead-zone errors, because functions can run during initial
  render. Preserve that ordering.
- Card content is injected via template strings in `renderCards()` — when adding
  a card, add an object to `items` (and add a matching `.card:nth-child(n)`
  animation-delay rule and `.grid.collapsing` delay if you change the count from
  twelve).
- Keep CSS as custom-property-driven as possible so the light/dark themes stay
  in sync. Both themes must define any new accent variable.
- Match the existing terse, lowercase, monospace voice in UI copy.

## Running / previewing

No build. Open the file directly or serve the folder:

```bash
python3 -m http.server 8000   # then visit http://localhost:8000/index.html
```

GitHub Pages serves `main` automatically; a push to `main` redeploys in ~1 min.

## Git / deployment notes

- Do **not** create a pull request unless explicitly asked.
- Content changes flow: state branch → commit/push → `./switch.sh <state>`.
- `switch.sh` is the only thing that should write site content to `main`.
- Never commit the secret word to `main` or to `challenge-closed`.
