# Trade Empire: money becomes power over the map

## Why

The play-test showed the problem: by late 1666 (about 23 months in) a Free Trade captain had 10.3M cash, 4.5M banked and a Man-O-War, and nothing left to do. The causes:

- Nothing costs more than 2.5M.
- The bank pays a risk-free 10% a year.
- There is no goal after the best ship.
- Nothing threatens a rich player.

Patrician and Port Royale fix this by turning the rich trader into the owner of the sea. This feature adds that stage in three systems, plus a balance change.

## Scope

- **Free Trade only.** This includes the Shattered Compass rule, which is a Free Trade variant. Story mode is unchanged: no empire state, UI or weekly ticks.
- All state lives in one new top-level `GameState.empire: EmpireState`. It is decoded with `decodeIfPresent ?? EmpireState()`, so old saves load. Do not add fields to `PortState`: nested decoding is strict.
- New logic goes in a new `EmpireEngine`, split into files as needed. Pure functions use `(inout GameState, inout SeededRandom)`.
- Each week, the engine runs once, called right after `EconomyEngine.tickWeeklyMarkets` inside the voyage week loop.

## 1. Port charters (shares)

Each active, non-pirate port has **10 shares**. Owners are the player or a rival house.

| What | Rule |
|---|---|
| Share price | `basePrice(port) × (1 + 0.12 × sharesAlreadySold)`. `basePrice` is 150k for small ports, 300k for medium and 500k for large; use the port's existing size or tier data, and the builder picks the mapping. |
| Where to buy | A **Port Charter** panel for the current port, opened from the Marketplace screen. |
| Buyout | Buying a share from another owner when none are free costs 2× the current price. Rivals get paid. |
| Majority | 6 or more shares. A majority holder's shares can no longer be bought out. |
| Dividend | Every week, each player share pays `price × 0.4%`, about 20% a year. A port under a raid or plague-style market event pays nothing that week. |
| 3+ shares | Docking fee is waived in that port. |
| 3+ shares | That port's export goods get more stock, which makes them cheaper. This is `+5%` equilibrium stock per player share. |
| Selling | Shares sell back at 70% of the current price. |

Shares count toward `netWorth` at 70% of their current price.

## 2. Rival merchant houses

There are three AI houses:

- House Van Doorn (Dutch)
- Casa Medina (Spanish)
- Whitcombe & Sons (English)

Each house has a treasury.

**Weekly treasury income.** Each week a house earns `20k + 0.3% × max(0, player netWorth)` plus its own dividends. This is a rubber band: the richer the player, the faster the houses grow.

**Weekly share purchase.** When a house's treasury covers a share price, it buys one share.

- It prefers ports where the player holds shares but no majority. Its next choice is the port with the highest dividend.
- If no share is free in the port it chose, it buys out a non-majority player share at 2× the price.
- The player is paid for the buyout and gets a log entry and a toast: "Casa Medina bought out your share in Havana".

**Privateers.** When the player sails to a port where a rival holds 3 or more shares, there is an extra `12%` chance of meeting a privateer of that house. It is a normal combat, labelled with the house's name, with strength scaled to the player's ship tier. Winning takes `min(treasury, 50k + 10% of treasury)` from that house as bounty.

**Fleet raids.** Rivals also raise the raid chance on fleet routes that touch their ports (see section 3).

Rival choices use the game `rng`. In Compass mode this means rivals can act differently in each loop. That is fine: the chronicle stays fixed, and the rivals are the thing the player has to outplay.

## 3. Hired fleet (merchant convoys)

From the Empire tab, the player can buy a ship for a route.

- The ship's class price is `ShipClass.basePrice`. The player also pays a one-time 5k captain fee.
- The player picks a route: a buy port, a sell port and a commodity. Both ports must be active and not held by pirates.
- The fleet holds at most 5 ships.

**Each week, for every convoy:**

- Profit is `min(capacity, sell-port stock room) × (sell price − buy price)`, using current prices. If that is negative, the week earns nothing.
- Weekly upkeep is the ship's `monthlyBaseUpkeep / 4`.
- Markets react to the trade. The buy port's stock goes down and the sell port's stock goes up by the quantity traded.

**Raids.** The weekly raid chance is `8%`, plus `6%` for each rival with 3 or more shares in either route port, minus `1%` per ship tier. The minimum is 2%.

- A raid wipes out that week's profit.
- With `15%` chance, a raid also sinks the ship.
- A raid writes a log entry. Raid alerts are the hook that sends the player out to hunt privateers.

The player can reassign a route, or sell a ship back at 50% of its price.

Convoy ships count toward `netWorth` at 50% of their price.

## 4. Goal

**Free Trade.** The player becomes **Lord of the Caribbean** by holding a majority in `max(4, 60% of active non-pirate ports)` ports.

- This reuses the existing victory path (`isVictory` and the victory overlay) and records the victory meta.
- After winning, the player may keep sailing.

**Shattered Compass.** The loop breaks when the player holds a majority in 6 ports before week 96, **or** reaches the 750k net worth goal. Whichever comes first counts.

- Keep 750k as an alternative so the earlier design still works.
- Raise `victoryNetWorth` to 3,000,000, because 750k is too easy.

## 5. Balance

- Cut the base bank rate from 10% to **4%** a year, in `FinanceEngine.annualBankRate`.
- Item and alignment multipliers stay as they are.
- Update any test that pins the old rate.

## UI

- **Port Charter panel** (current port), opened from a button in the Marketplace header. It shows the 10 share pips coloured by owner, the price, the player's dividend and buttons for Buy share, Buy out and Sell share. Use the existing `WoodParchmentBox` and `ScrollButtonStyle` look.
- **Empire tab** in the Captain drawer, added as a new `CaptainDrawerTab` case and shown in Free Trade only. It has three sections:
  - Holdings: each port's shares, majority flag and weekly income.
  - Rival houses: treasury, shares and majorities.
  - Fleet: each convoy's route, last week's result and status, plus a "Commission convoy" form with a ship class, two ports and a commodity.
- **Weekly summary.** At arrival, one toast or log line sums up the voyage's weeks: dividends +X, convoys +Y, plus rival moves.
- **Map.** If it fits within the file limits, show a small flag marker on ports where the player has a majority. Otherwise skip it.

## Constraints

- Every file in Sources, Tests and scripts must stay at most 250 lines. Split files with extensions; never compress code to fit.
- English only in source files.
- `scripts/verify_limits.sh`, `swift build` and `swift test` must all pass.
- Engines stay deterministic.
- No new dependencies.

## Tests (Swift Testing, new file)

- Share price escalates; 11th share refused; buyout blocked against a majority.
- Dividends credited per week, skipped during a raid event.
- Rivals buy shares over N weeks with a fixed seed and buy out a non-majority player share.
- Convoy weekly profit matches the formula; a forced raid wipes profit; markets move.
- Lord of the Caribbean victory triggers at the majority count; Compass breaks on 6 majorities.
- A save without an `empire` key still decodes.
- Story mode never touches empire state.
- Bank rate is 4% base.

## Left to the builder

- The port-size mapping for `basePrice`.
- Exact panel layouts.
- Rival names and flavor text.
- How to fit the code into the existing files: keep their structure and conventions.
