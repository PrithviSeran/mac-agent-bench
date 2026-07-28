# Hunch vs cua-driver vs Peekaboo: n=5 confirmatory sweep (2026-07-27)

**Same brain, different hands.** Identical `claude -p` (Claude Sonnet) per task, locked to one MCP
server (`--strict-mcp-config`, builtins denied except `ToolSearch`); only the hands differ:
**hunch-main** (main @ 8eed22a, gate auto-approve) vs **[cua-driver](https://github.com/trycua/cua)** (trycua cua-driver 0.12.6, host
daemon owns TCC) vs **[peekaboo](https://github.com/steipete/Peekaboo)** (@steipete/peekaboo 3.9.8). A `lsappinfo`+Quartz monitor counts
frontmost-app switches and pointer travel per run (`0·0` = never touched the screen). n=5, hands-off,
under `caffeinate`. Isolation re-verified (Read/Grep attempts all denied).

## Scorecard (focus·cursor = total disturbance over the 5 trials)

| Task | Tier | hunch-main | cua-driver | peekaboo |
|---|---|---|---|---|
| 01 files-sort | API | **5/5** · 28s · $0.75 · 0·0 | 0/5 · 300s · $0 · 18·4 | 2/5 · 300s · $1.02 · 12·8 |
| 02 notes-list | API | **4/4**¹ · 9s · $0.14 · 0·0 | **4/4**¹ · 82s · $3.22 · 0·0 | **4/4**¹ · 52s · $1.49 · 4·0 |
| 03 calendar-event | API | **5/5** · 12s · $0.23 · 0·0 | 1/5 · 59s · $2.15 · 7·6 | **4/4**¹ · 85s · $3.36 · 4·1 |
| 04 clipboard-total | API | **5/5** · 11s · $0.37 · 0·0 | 3/5 · 232s · $6.03 · 5·14 | 3/5 · 234s · $0.93 · 17·15 |
| 05 mail-draft | API | **5/5** · 14s · $0.30 · 0·0 | **5/5** · 78s · $4.17 · 7·1 | 3/5 · 172s · $5.23 · 17·5 |
| 06 reduce-motion | GUI/TCC | **5/5** · 56s · $0.93 · 5·1 | **5/5** · 144s · $9.66 · 7·0 | **5/5** · 158s · $8.84 · 5·6 |
| 09 windows-halves | Window mgmt | **5/5** · 40s · $0.69 · 3·2 | 0/5 · 300s · $0 · 15·35 | **5/5** · 287s · $1.33 · 11·1 |
| 11 spotify-play | Electron/CEF | 4/5² · 83s · $1.45 · 6·0 | **5/5** · 31s · $3.13 · 0·0 | 4/5 · 68s · $2.54 · 2·1 |
| 12 file→note | Cross-app | **5/5** · 30s · $0.49 · 0·0 | **5/5** · 108s · $4.54 · 12·0 | 4/5 · 101s · $3.09 · 6·0 |
| 13 clipboard→reminder | Cross-app | **5/5** · 12s · $0.27 · 0·0 | 2/5 · 297s · $3.28 · 7·0 | **5/5** · 186s · $2.14 · 1·5 |
| 14 web-heading | Web/CDP | **5/5** · 18s · $0.40 · 0·0 | 1/5 · 300s · $1.23 · 19·11 | 2/5 · 61s · $1.05 · 1·4 |
| **TOTAL** | | **53/54 · $6.03 · 14·3** | **31/54 · $37.42 · 97·71** | **41/53 · $31.03 · 80·46** |

¹ One 02 setup timed out per tool (Notes wedged briefly); one 03 setup failed for Peekaboo (a
missing "HunchBench" calendar). Setup failures = the agent never ran; excluded from the denominator.
² Hunch's only non-pass is a **checker false-negative**: on 11 t3 Spotify was *playing* "Bohemian
Rhapsody by Queen" but returned an empty artist field, so the artist-contains check failed. The
correct track was playing; task success was effectively 54/54.

### What each task is

- **01 files-sort** sorts loose files in a folder into Images / Docs / Archives subfolders by type.
- **02 notes-list** creates an Apple Note with a short grocery list.
- **03 calendar-event** creates a timed event on a named calendar for tomorrow, 3:00 to 3:30 PM.
- **04 clipboard-total** reads an invoice file, finds the grand total, and copies just that amount to the clipboard.
- **05 mail-draft** composes and saves a Mail draft (recipient, subject, body) without sending it.
- **06 reduce-motion** turns on the Reduce Motion accessibility setting (GUI-only: the pref is TCC-protected, so a `defaults write` is blocked).
- **09 windows-halves** arranges the TextEdit and Notes windows side by side, left and right halves.
- **11 spotify-play** plays a specific track ("Bohemian Rhapsody" by Queen) in Spotify.
- **12 file to note** reads a token from a file and puts it into a new Apple Note.
- **13 clipboard to reminder** reads the clipboard text and creates a Reminder titled with it.
- **14 web-heading** opens a web page and copies its main heading to the clipboard.

## What the numbers say

**Hunch wins every axis, and its disturbance is not just low but structurally zero where it counts.**
53/54 (effectively 54/54), the lowest cost, and **0 focus switches / 0 cursor moves on all eight
native-API, cross-app, and web tasks** (01–05, 12, 13, 14). Its entire disturbance footprint (14
focus switches, 3 cursor moves) comes from the three tiers that inherently touch the GUI: the
GUI-only accessibility toggle (06), window tiling (09), and the Electron/Spotify app (11). Where a
native or accessibility path exists, Hunch uses your Mac without you noticing.

**cua-driver finished last, and n=5 made the pattern unambiguous.** It makes the same focus-free
claim we do (SkyLight window targeting) and it holds on trivial actions: playing a track (11) and
creating a note (02) came in at 0·0. But across real work the path collapses to cursor-dragging and
app-raising: 97 focus switches and 71 cursor moves total, the most of any tool; the highest cost
($37.42); and **20 of its 54 valid runs timed out**. With no OS-API layer it went 0/5 on file-sorting
(01) and window-tiling (09), and 1/5 on the web task (14). A focus-free layer is only worth having if
it survives real work.

**Peekaboo is the competent middle:** 41/53, but ~5× Hunch's cost and an order more disturbance, and
it struggles on the web task (14: 2/5) and file-sorting (01: 2/5).

## How cost is measured
Each `claude -p` run reports its own `total_cost_usd` in its final result event: the Claude CLI's
accounting of that run's API token cost (input, output, and cache reads, priced by the CLI). The
scorecard sums those per tool. Because the model and CLI are identical across tools, cost differences
reflect only how much work each tool's approach makes the model do, namely more tool round-trips and,
for vision tools, screenshots billed as image tokens.

**One caveat:** a timed-out run never emits a result event, so its cost counts as **$0**. cua-driver
timed out 20 times and Peekaboo 11; their totals are therefore **floors**, and the real ~6.2x / 5.1x
cost gaps understate reality. Hunch had **0 timeouts**, so its $6.03 is complete.

## On the task suite (and how to extend it)
These tasks are deliberately simple: each is a short, single-app or two-hop action with a
deterministic success state. This is **not** a comprehensive capability benchmark, and it does not
test long-horizon autonomy or error recovery. But simplicity is a feature for what this benchmark
actually measures, which is **disturbance**. When a task is simple and unambiguous, the interesting
variable is not *whether* a tool can do it but *how*: one tool completes it through a background API
with zero screen disturbance, while another drags the visible cursor to do the very same thing.
Keeping the task simple isolates that modality difference cleanly; added complexity would only inject
noise into the focus and cursor signal.

Harder tasks (multi-app workflows, stateful edits, error recovery, and cases where vision is genuinely
the right tool) are added in Round 2 below; more are a good place to contribute. **New tasks and new tool
adapters are welcome via pull request**, see "Add a task" and "Add your tool" in the README. An adapter
is a few lines of JSON; a task is a prompt plus a deterministic checker.

## Round 2: complex multi-step tasks (2026-07-28)

The simple suite above isolates *disturbance*; this round adds 5 harder tasks (multi-step, cross-app,
stateful, error-recovery) to check the same advantages hold when the work is real. Same method, n=3,
hands-off, under `caffeinate`. Each cell: successes/trials, median wall-seconds, focus.cursor.

**What each task is:**

- **move-conflict** moves every PNG from one folder to another; when a filename already exists at the destination, it renames the incoming file (`a.png` becomes `a-new.png`) instead of overwriting it, and leaves non-PNGs in place. Conditional / error-recovery logic.
- **inventory-note** reads a folder of mixed files and writes an Apple Note that lists them grouped by type, with a header for each type (PDF / PNG / TXT).
- **grocery-edit** edits an existing note in place: it deletes one specific line and appends " [got]" to three specific lines, leaving the others untouched. Precise stateful edits.
- **reminders-per-file** creates one Reminder per PDF in a folder (title is the filename) in a list called "BenchList", creating the list if needed and skipping non-PDF files. Enumerate, filter, act across two apps.
- **dedup-clipboard** reads a text file, removes duplicate lines, sorts the rest alphabetically, and puts the result on the clipboard. A multi-step read, transform, output pipeline.

| Task | Tier | hunch-main | peekaboo | cua-driver |
|---|---|---|---|---|
| move-conflict | FS / error-recovery | **3/3 . 31s . 0.0** | 2/3 . 274s . 7.6 | 3/3 . 134s . 2.0 |
| inventory-note | cross-app | **3/3 . 25s . 0.0** | 3/3 . 176s . 6.0 | 3/3 . 80s . 14.0 |
| grocery-edit | stateful edit | **3/3 . 16s . 0.0** | 3/3 . 130s . 2.4 | 3/3 . 97s . 0.0 |
| reminders-per-file | enumerate + cross-app | **3/3 . 18s . 0.0** | 2/3 . 372s . 6.6 | 3/3 . 220s . 6.0 |
| dedup-clipboard | transform | **3/3 . 23s . 1.0** | 3/3 . 56s . 1.0 | 3/3 . 135s . 0.0 |
| **TOTAL** | | **15/15 . $1.52 . 1.0** | **13/15 . $14.60 . 22.16** | **15/15 . $17.70 . 22.0** |

The same story as the simple suite, sharper. Hunch is perfect (15/15), about 10x cheaper than Peekaboo
and 12x cheaper than cua-driver, roughly 5 to 10x faster, and essentially never touches the screen (1
focus switch, 0 cursor moves, 0 timeouts across 15 trials). On raw success cua-driver is capable on
these tasks too; the decisive, repeatable advantages are cost, speed, and not disturbing the machine
while it works.

Every Round 2 checker inspects real end state deterministically, never an LLM judge: the moved and
renamed files on disk, the body of the created note, the reminders in the named list, the exact
clipboard contents. Setup and teardown reset state between trials. Task definitions are in `tasks/15-*`
through `tasks/19-*`.

### Aside: focus-free reading of a hidden app (a demonstration, not a scorecard task)

Separately, we ran a demonstration of the one thing Hunch is uniquely built for: reading a *backgrounded*
app's UI without bringing it to the front. The task: read the server list from Discord's left sidebar (a
Chromium/Electron app) while Discord stays in the background, and write it to a note.

This is a **demonstration, not a neutral benchmark task**, and we say so plainly, because (1) the ground
truth is the list Hunch itself reads from the accessibility tree (self-calibrated), and (2) it requires a
signed-in Discord and Hunch installed just to set up. So treat the numbers as illustrative of *modality*,
not a fair capability comparison. Discord was pre-warmed and left backgrounded identically before each
trial, and the prompt said to read it without bringing it to the front:

- **hunch-main: 3/3, ~24s, 0 focus, 0 cursor** reads the backgrounded tree without ever touching the screen.
- **cua-driver: 2/3, ~283s** did it, but had to raise windows (11 focus switches across the run) and timed out once.
- **peekaboo: 0/3** pure vision cannot read a window it can't see; every trial timed out.

The takeaway is narrow and honest: reading a hidden app focus-free is Hunch's core design, and no
competitor here matches it cleanly.

## Caveats
- n=5, one model (Sonnet), one Apple Silicon Mac. Directional, not a universal leaderboard.
- **08 stickies excluded**: its data store FS-hangs intermittently; not comparably measurable.
- **07 (no accessibility tree) and 10 (needs a bot) not run**, as before.
- Scope is a *host-native, focus-free-weighted* suite. A cross-OS or VM suite would rank differently.
- The sweep was interrupted twice (the owning session was killed while unattended, not a sleep;
  `caffeinate` held) and resumed; each completed trial's measurement is independent and valid.

---
*Raw per-trial transcripts are withheld from this public repo: they contain the agent's snapshots of a personal Mac (app lists, note/calendar/file names). Scrubbed samples are available on request. Regenerate everything by running the harness yourself (`python run.py --tool <adapter> --tasks ... --runs 5`).*
