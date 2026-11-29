# Copy F1 session leaderboard for Discord

## Intent

During a Formula One session (when the current order has been entered as a
provisional "result"), and afterwards, we want to post the current session
leaderboard into a Discord channel as text rather than a screenshot. A single
button copies a ready-to-paste, monospace-aligned table to the clipboard.
It will be re-copied and re-pasted several times as the order changes, so the
paste should be short.

## Goals

- A "Copy for Discord" button on the F1 session leaderboard section.
- Copied text is a ranked list of player names and totals, wrapped in a
  ```` ``` ```` code fence so Discord renders it in a fixed-width font.
- The button gives in-place feedback ("Copied!") without any popup.

## Non-goals

- Season leaderboards, Formula E, over/under leaderboards (too wide / later).
- Per-driver prediction breakdowns in the copied text.
- Discord integration beyond the clipboard (no bots or webhooks).

## Anti-goals

- A paste so long or wide that it wraps or scrolls on a phone.
- A modal/alert on every copy.

## Approaches considered

1. **New Elm port** (`copy_to_clipboard`) via `Msg` -> `Effect` -> port -> JS
   in `app.py`. Matches existing port pattern, but "Copied!" feedback needs
   model state plus a timer (or an annoying `native_alert`), and the clipboard
   write happens outside the click handler, which Safari can reject.
2. **`<copy-button>` custom element** (chosen). Elm renders
   `<copy-button data-text="...">`; the element copies its `data-text` on
   click and briefly shows "Copied!". No new Msg/Effect/model state, the copy
   happens inside the user gesture, and it is reusable for other tables later.

## Design

**Text format** (built by a pure Elm function):

```
Bahrain GP – Race
 1. allan     34
 2. sam       29
 2. jo        29
 4. pat       12
```

wrapped in ```` ``` ```` fences, each on its own line.

- Header line: event name (`Types.FormulaOne.eventName`) and session name.
- Rows in the order the leaderboard already displays them.
- Rank uses standard competition ranking: equal totals share a rank, the next
  rank skips (1, 2, 2, 4).
- Rank right-aligned to the widest rank; names left-aligned and padded to the
  longest name; totals right-aligned to the widest total.

**Custom element** in `static/custom-elements.js`, next to `SortableList`:

- `copy-button`; on click, `navigator.clipboard.writeText(this.dataset.text)`.
- On success, set its label to "Copied!" for ~2 seconds, then restore the
  original label. On failure, show "Copy failed" the same way.
- Reads `data-text` at click time, so Elm re-renders with new data are picked
  up automatically.

**Elm side:**

- A small helper (e.g. `Components.CopyButton.view : { label, text } -> Html msg`)
  rendering `Html.node "copy-button"` with `data-text` and the label.
- The formatting function lives with the F1 session code (or
  `Types.FormulaOne`), taking the event/session names and the
  `SessionLeaderboard`.
- Button placed in the "Leaderboard" section in
  `src/Pages/FormulaOneSession.elm` (`leaderboardSection`), only shown when
  the leaderboard has loaded.
- Minimal CSS in `static/styles.css` so it looks like the other buttons.

## Left to the builder

- Exact button placement within the section and styling details.
- Where the formatting function lives.
- How the header is built if the event isn't available in the view
  (fall back to session name alone).
