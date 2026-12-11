# LayerSwap Ungated

Version 0.1.0, for LayerSwap 1.14.67 to 1.14.80.

A small patch for the LayerSwap addon on WoW Forever. It takes out the limits LayerSwap itself puts on asking
for a layer, so you decide when to ask, and it leaves Blizzard's own limits alone.

## What it changes

| Setting    | LayerSwap's rule | With the patch |
|------------|------------------|----------------|
| `combat`   | No ask in a fight or for 6 s after; a running search is dropped and an invite declined when a fight starts. | Asks, keeps searching, keeps the invite. |
| `dead`     | The same while dead or a ghost. | The same as `combat`. |
| `flight`   | No ask on a flight path. | Asks. |
| `retry`    | After the game refuses the player search once, it is off for the session. | Each click tries again. |
| `nohost`   | A swap that worked turns Host on for 4 min, and every login turns it on. | Host stays as you set it: off stays off, on stays on. Asking works either way. |
| `cooldown` | 10 s between two asks. | None. |
| `general`  | 60 s before the same request goes to General again. | 20 s. |
| `reask`    | 15 min before a player who did not answer is whispered again. | 2 min. |
| `cap`      | Counts the zone's swaps and stops asking at 10 an hour. | **Off** - left as it is, because that count is Blizzard's own limit. |

`general` and `reask` are shortened, not removed: Blizzard's answer to spam is a silence, and LayerSwap's
author added those waits after players reported one.

The settings are the lines at the top of `LayerSwapUngated.lua`. Change one, then run the install script again.

## Install

1. Put this folder in the game's `Interface/AddOns` folder, next to `LayerSwap`.
2. **Windows:** double-click `install.cmd`. **macOS:** in Terminal, `sh install.sh` in this folder.
3. Type `/reload` in the game, or restart it.

Both scripts are short and plain, about 30 lines each; read them before you run them. Neither downloads anything,
and each does two things:

1. If `LayerSwap.lua` has no patch in it yet, it keeps a copy as `LayerSwap-unpatched.lua`, in the LayerSwap folder.
2. It makes `LayerSwap.lua` that copy with `LayerSwapUngated.lua` added to the end.

So running it again after a change, or after a new version of this patch, replaces the patch instead of adding a
second one. You can do the same by hand: open both files in a text editor and paste `LayerSwapUngated.lua` on a new
line at the very end of `LayerSwap.lua`.

A LayerSwap update replaces `LayerSwap.lua`, so install again after one.

## Remove

In the LayerSwap folder, delete `LayerSwap.lua` and rename `LayerSwap-unpatched.lua` to `LayerSwap.lua`.

Or open `LayerSwap.lua`, find `-- ==== LayerSwapUngated`, and delete from there to the end of the file. Or
reinstall LayerSwap.

## Other LayerSwap versions

Nothing of LayerSwap's own code is edited; the patch only adds to the end of the file. If a later version no
longer has something a setting changes, that setting keeps LayerSwap's own rule, the rest still apply, and chat
names the ones skipped. If the patch hits an error, it says so in chat and LayerSwap still loads.

What it cannot do is notice a new rule a later LayerSwap adds - that needs a new line here.

## LayerSwap's check for other addons

LayerSwap 1.14.80 added a check that stops other addons from changing its rules. Each time you ask, and each time
an invite arrives, it looks at whether another addon has:

- replaced a game function it uses to tell combat, death or a flight path (`UnitIsDeadOrGhost`, `InCombatLockdown`,
  `UnitOnTaxi` and others),
- turned off the combat events it listens to, or
- written to its saved settings: Host, and its count of the swaps made in each zone.

If one has, LayerSwap does not ask, or declines the invite, and writes that addon's name, spelt backwards, to its
log. Nothing is shown in chat; the Swap button seems to do nothing.

The patch is not caught by the check, because it does none of those things. It runs inside `LayerSwap.lua`, so
what it changes are LayerSwap's own functions and settings, and the check does not look at those. It does not
touch the check itself either.

A later LayerSwap could check its own functions too. Swap would then seem to do nothing again, and the log in
`WTF/Account/<account>/SavedVariables/LayerSwap.lua` would show `not asked` with a reason that starts `w `. If
you see that, this patch needs an update.

## Licence

LayerSwap Ungated is under the MIT licence: see `LICENSE`.

LayerSwap is "all rights reserved" and its licence does not allow modified copies to be shared. This folder
holds none of LayerSwap's code. Share this folder, not a patched `LayerSwap.lua`.
