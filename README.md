# Chronometer (food-mod)

An Ace2 timer-bar addon for tracking spell/event durations, curses, DoTs, HoTs, cooldowns, and racial/proc buffs — with live, server-accurate per-target tracking powered by [Nampower](https://github.com/brues-code/nampower).

This is a fork/continuation of the original Ace2 **Chronometer** addon, extended with a Nampower-driven multi-dot tracking system and a large set of display, targeting, and reliability improvements.

## Requirements

- **Nampower** — required for the per-target boxed tracking system (`C_UnitAuras` ClassicAPI compatibility layer). Without it, Chronometer falls back to its original client-side cast-hook tracking.
- **pfUI** *(optional)* — if installed, Chronometer can match pfUI's flat visual style on its own frames.

## Core Features

- Timer bars for class spells, class events, racial abilities, and common items (trinkets, potions, etc.), fully configurable per-spell.
- **Per-target tracking boxes**: when multi-dotting several targets, each target gets its own labeled, movable box of bars — driven by a live poll of Nampower's server-accurate aura data rather than guessing from cast events.
- A separate, independently movable box for self-buffs and procs (Shadow Trance, racials like Blood Fury, etc.), kept apart from per-target combat bars.
- Deep visual customization: bar texture, color, size, spacing, growth direction, icon position, border, background, and text formatting — all via LibSharedMedia.
- FuBar plugin support.
- `/chron` or `/chronometer` to open the options panel.

## What's Changed From the Original Chronometer

The following is everything added, fixed, or changed on top of the original addon:

### New: Nampower-driven per-target tracking
- Replaced guesswork-based DoT/HoT tracking (reacting to cast events, which can miss overwrites, multi-effect spells, and coexisting curses) with a live poll of Nampower's `C_UnitAuras` API — the same data source nameplate addons use.
- Each distinct target you're dotting gets its own boxed group of bars with a numbered header, instead of everything mixing into one flat list.
- A `/npdebug` and `/npdebugdump` diagnostic mode was added for tracing exactly what the poll sees, useful for reporting bugs against this system.

### New: "foodmod options" tab
A dedicated settings tab for everything added on top of the original addon:

- **Target Box Spacing** — horizontal/vertical distance between per-target boxes.
- **Stack Vertically** — switch box layout from side-by-side to stacked.
- **Show Target In Box Header** — toggle between showing the target's name in the box header (bars show spell name) or the classic pre-Nampower style (bars show the target's name, no header name).
- **Clickable Target Header** — click a box's header to target that exact unit via Nampower's GUID-aware targeting, immune to same-name mob confusion.
- **Shorten Target Names** — abbreviate long mob names in headers (e.g. "Reanimated Corpse" → "Reanimated C.").
- **DoT Clear Grace (Polls)** — tunable debounce for how many consecutive missed polls a dot can tolerate before its bar is cleared, protecting against Nampower's aura data occasionally dropping a still-active dot for a few polls.
- **Box Background** — optional background behind each box's header.
- **Match pfUI Style** — when pfUI is loaded, skins the draggable anchors, the debug log window, and box backgrounds to match pfUI's flat look.
- **Separate Event Bars** + **Event Anchor** — moves self-buff/proc bars (Shadow Trance, Blood Fury, etc.) into their own independently positioned box instead of the main bar group.

### New: expiring-soon warning
- Bars turn red once their remaining time drops below a configurable threshold (**Bar** tab: "Expiring Soon Warning" / "Warning Threshold"), so an expiring dot is visible at a glance across multiple boxes.

### Bug fixes
- **Bars vanishing while the target was still alive and dotted.** Root-caused to two separate issues and fixed:
  - A single missed/glitched poll of Nampower's aura data was enough to instantly clear a bar. Now requires several consecutive misses (tunable) before treating a dot as actually gone, and a poll is skipped entirely if the unit isn't currently visible.
  - Two different mobs sharing the same name (e.g. two "Shardtooth Mauler"s in a pack) computed identical bar IDs, so dotting the second one would tear down and release the first one's still-active bar and box. Bar IDs for Nampower-tracked bars are now qualified by the target's actual GUID instead of its name, and the legacy chat-log death detector now skips GUID-tracked bars entirely (they have their own precise death handling) to avoid the same collision on kill.
- **Spurious bar rebuilds/flicker.** Nampower's aura snapshot can occasionally report a jittery or momentarily-reset duration for a dot with no real recast behind it. This is now cross-checked against the addon's own cast-interception hooks — a duration jump is only trusted immediately if there's actual evidence the player cast that spell recently; otherwise it requires corroboration across polls before being treated as a real refresh.
- **Target boxes getting orphaned** (stuck on screen with an unusable slot number) when a bar was cleared through a path other than the Nampower poll cleanup (legacy chat-log death detection, `PLAYER_DEAD`, the ghost-fade timeout). Box-slot release now happens from the single function all of those paths funnel through, instead of only from the Nampower-specific call sites.
- **Timers tab checkboxes becoming unresponsive** (visible, but clicks did nothing). The dynamically-built spell/event checkboxes were constructed from fresh anonymous closures per entry with no `passValue`; rebuilt using the same shared-function-plus-`passValue` pattern already used everywhere else in the options tree. Waterfall's options registration was also moved to occur after these checkboxes are actually built, rather than before.

## Installation

1. Download or clone this repository.
2. Place the folder in `Interface/AddOns/Chronometer`.
3. Ensure [Nampower](https://github.com/brues-code/nampower/releases) is installed for full per-target tracking; the addon degrades gracefully without it.
4. `/reload` or restart the client.

## Usage

- `/chron` or `/chronometer` — open the options panel.
- `/npdebug` — toggle Nampower tracking debug logging.
- `/npdebugdump` — show a copyable window of the recent debug log.

## Known Limitations

- The main options menu is rendered by the Waterfall-1.0 Ace2 GUI library, so pfUI styling can only be applied to Chronometer's own hand-built frames (anchors, the debug window, target box backgrounds) — not the options menu's own widgets.
- Target-by-click uses Nampower's GUID-aware unit-token extension; it has no effect if Nampower isn't loaded.

## Credits

Original Chronometer addon authors and contributors.
Nampower integration, per-target tracking, and the fixes/features above developed collaboratively on top of that base by foOd.
