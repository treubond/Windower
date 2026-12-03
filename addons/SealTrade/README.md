# SealTrade

A Windower 4 addon for Final Fantasy XI. It finds the seals and crests in your inventory and trades them to **Shemo** with one command, using the **TradeNPC** addon. It then presses Enter for you to get through Shemo's messages.

## Supported items

- Beastmen's Seal
- Kindred's Seal
- Kindred's Crest
- High Kindred's Crest
- Sacred Kindred's Crest

Trading these to Shemo adds them to your stored total. It does not convert them to another type. To get them back, talk to Shami, who stands next to him.

## Requirements

- Windower 4
- The TradeNPC addon

## Installation

1. Go to `C:\Program Files (x86)\Windower\addons\`.
2. Create a folder named `SealTrade`.
3. Put `SealTrade.lua` in that folder. If Windows asks for administrator permission, approve it.

The finished path is:

```
C:\Program Files (x86)\Windower\addons\SealTrade\SealTrade.lua
```

## Loading

Enter these commands in the game chat:

```
//lua load tradenpc
//lua load sealtrade
```

To load both automatically, add these lines to `Windower\scripts\init.txt`:

```
lua load tradenpc
lua load sealtrade
```

## How to use

1. Put the seals and crests you want to trade in your main inventory.
2. Go to Shemo in Port Jeuno (H-8) and stand within about 6 yalms. You do not need to target him.
3. Make sure you are idle: not engaged, resting, or in a menu or cutscene.
4. Enter `//st check` to see your counts and the command that will be sent. Nothing is traded.
5. Enter `//st` to trade.

## Automatic Enter

After the trade, the addon presses Enter once for each seal type in that trade, with a minimum of 2 presses. Several stacks of one type count as one type.

| Seal types traded | Enter presses |
|---|---|
| 1 | 2 |
| 2 | 2 |
| 3 | 3 |
| 4 | 4 |
| 5 | 5 |

- It starts only after Shemo's message begins or the seals leave your inventory. If neither happens within 10 seconds, it presses nothing.
- It waits 1.5 seconds before the first press and about 1 second between presses.
- Don't type or use menus until it finishes, because the key presses could affect what you're doing.

If a message is still open afterward, a press probably came too early. Close it by hand, then increase `FIRST_DELAY` or `ENTER_DELAY` near the top of `SealTrade.lua` and reload the addon.

## Commands

| Command | What it does |
|---|---|
| `//st` | Trades your seals and crests to Shemo, then presses Enter |
| `//st check` | Shows your counts and the trade command without trading |
| `//st help` | Lists the commands |

You can type `//sealtrade` in place of `//st`.

**`//st` trades immediately, with no confirmation.** It includes every supported seal and crest in your main inventory, up to the stack limit below. If you want to keep some on your character, move them out of your main inventory first.

## More than 8 stacks

One trade holds up to 8 item stacks. Each partial stack counts as one stack. If you have more than 8, the addon tells you how many are left over. After the first trade, wait for the Enter presses to finish and make sure Shemo's message has closed. Then enter `//st` again.

Repeat until all of them are traded. Sorting your inventory first may combine partial stacks.

## Troubleshooting

| Problem | What to do |
|---|---|
| `No seals or crests found in your inventory.` | Move them from your other bags to your main inventory. Items that are not free to trade are skipped. |
| `Shemo is not in range.` | Move closer to Shemo and try again. |
| `You must be idle` | Disengage, stand up, or close any open menu or message. |
| `No response to the trade, so Enter was not pressed.` | Make sure TradeNPC is loaded with `//lua load tradenpc`. Then check the Windower console for a TradeNPC message. |
| The addon says it is pressing Enter, but the message stays open | Try longer delays as described under Automatic Enter. If Enter still does nothing, check that `ENTER_KEY` in `SealTrade.lua` is set to `'enter'`. |
| `A trade is already in progress.` | Wait for it to finish. If the message keeps appearing, run `//lua reload sealtrade`. |
| `//st` does nothing at all | Load the addon with `//lua load sealtrade`. Check that the folder and file names match the installation path above. |
| Another addon also uses `//st` | Use `//sealtrade` instead. |

After editing the file, reload it with `//lua reload sealtrade`. To unload it, use `//lua unload sealtrade`.

## Testing status

The addon was tested in a simulated Windower environment, not in the game. Run `//st check` before your first trade, and watch the first `//st` to confirm the Enter presses close Shemo's messages.
