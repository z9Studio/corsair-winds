# Changelog

All notable changes to **Corsair Winds: Golden Caribbean** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Planned
- Expanded custom ship figureheads, localized sea-weather shaders, and additional late-game legendary bounty contracts.
- Optional Apple Developer ID notarization & Stapler pipeline when signing certificates are configured.

---

## [1.0.1] - 2026-12-12 — *Safer Saves*

### Fixed
- Starting a new Ironman or Shattered Compass voyage now asks before replacing the shared autosave instead of silently erasing it.
- Sailing on after breaking the Compass loop brings back hurricanes, festivals, blockades and other regional events past the doom week.
- Ironman market trades autosave at once, so quitting can no longer undo a sale.
- Combat loot and warehouse contraband inspections are seed-stable across app launches.
- Contraband stored right before a monthly settlement is no longer inspected on that first settlement.

### Changed
- Internal cleanup: one combat-outcome builder in the voyage engine and one session reset in the game controller.

---

## [1.0.0] - 2026-12-12 — *Trade Empire & Shattered Compass*

### Added
- **Trade Empire Endgame (Free Trade):**
  - **Port Charters:** Every free harbor issues `10` shares with escalating prices, weekly dividends (~`20%` a year), a docking-fee waiver and cheaper exports at `3+` shares, and a buyout-proof **majority** at `6+` shares. Open the new **Port Charter** panel from any Marketplace.
  - **Rival Merchant Houses:** *House Van Doorn*, *Casa Medina*, and *Whitcombe & Sons* grow with your fortune, buy up charters, buy out non-majority stakes, and send privateers to harass captains sailing into their ports. Sinking a privateer plunders the sponsoring house's treasury.
  - **Merchant Convoys:** Commission up to `5` hired ships on weekly trade routes priced against live markets, with raid and sinking risk that rises on rival-held routes.
  - **Lord of the Caribbean Victory:** Hold a majority in `60%` of free harbors to claim the title, then keep sailing.
  - **EMPIRE** sidebar tab with holdings, rival houses, and fleet management, plus a **Voyage Ledger** toast summarizing dividends, convoy results, and rival moves on arrival.
- **Shattered Compass Rule (Free Trade):** A 96-week time loop toward the fall of Port Royale. A fixed chronicle of market events and three Spanish silver fleets repeats every loop; death or doom rewinds to 1665 while your memories (**Compass Visions** in the Captain's Log) persist. Break the loop with `6` port majorities or `3,000,000g` net worth.
- **Warehouse ⇄ Market Trading:** Buy from the market straight into your vault and sell straight from it, without using ship cargo space.

### Changed
- **Bank interest** base rate lowered from `10%` to `4%` a year so idle deposits no longer outpace active play.
- **Net worth** now counts warehouse goods, charter shares, and convoy ships.
- **UI polish:** Compact top-right toasts, centered building panels, per-row Buy/Sell scroll controls, compact Captain's Drawer panels, and balanced market dialogue text sizes.

### Fixed
- **Buy/sell gold loop:** Removed the instant buy-price lift; dealers now pay `85%` of the posted price, so same-port round trips always lose.
- **Save resilience:** Top-level `GameState` fields decode with defaults so older saves keep loading; Ironman now saves at combat start and surfaces save errors.
- **Victory records:** Victories reached on arrival are now recorded to the captain meta profile.
- Warehouse informant raids check every owned port; the Alehouse only charges when a rumor is delivered.

---

## [0.9.1] - 2026-12-09 — *Sea Chart Readability & Polish Patch*

### Changed
- **Color-Coded Sea Chart Port Markers:** Safe trading ports now render with **Sea Emerald** pins, active docked / quest-target ports with **Bright Gold** pins, and hostile pirate fortresses exclusively with **Crimson Red** pins and red **`☠`** (or gold-rimmed **`!`**) fortress badges.
- **Dynamic Flagship Sidebar Icon:** The `SHIP` button in the Captain's Sidebar now automatically reflects your current upgraded hull class instead of always showing a Sloop.
- **Custom Captain Unlock Tooltip:** Added clear hover guidance explaining how to unlock the Custom Captain in Story Mode.

### Fixed
- **Shipyard Trade-In & Error Feedback:** Included excess cannon refund credit in the Shipyard's displayed net ship price to match `ShipyardEngine.buyOfferedShip`, and prevented success coin SFX / dialogue from playing when Shipyard, Bank, Moneylender, Warehouse, or Ordnance transactions fail validation.
- **Captain's Log Punctuation:** Removed duplicate `!:` punctuation on log titles already ending in `!` or `?`.
- **Save-File Forward Compatibility:** Added resilient `decodeIfPresent` decoding to `StoryProgressState` so saved campaigns load cleanly across future updates.
- **Combat Escape Cleanup:** Removed unreachable victory-fanfare check in the `FLEE` resolution reveal path.

---

## [0.9.0] - 2026-12-09 — *Golden Caribbean Public Beta*

### Added
- **48-Chapter Branching Campaign (*The Shattered Compass Conspiracy*):**
  - Six playable captains (**Rowan Vance**, **Clara MacLeod**, **Mateo Valdes**, **Amara Solis**, **Bastian Moreau**, and unlockable **Custom Captain**), each featuring an original 8-chapter, 3-act narrative against **The Obsidian Syndicate**.
  - Six named **Arch-Nemesis Flagships** (*The Iron Vulture*, *Sovereign Debt*, *La Corona Negra*, *Crimson Shackles*, *Le Sang Royal*, and *Leviathan's Wake*) with mid-voyage speaking-trumpet hails and multi-ship boss battles.
  - **Two-Box Wood & Parchment Portrait Theater:** Character-by-character typewriter dialogue (`TypewriterDialogueView`) with zero word-wrap reflow, covert Waterfront Tavern informant contacts, and 4 dynamic **Mid-Voyage Harbor Intrigues**.
  - **3-Way Alignment System & 18 Literary Epilogues:** **Crown Envoy** (`-25%` harbor dues, `+10%` charter gold), **Merchant Sovereign** (`+15%` bank APY, `+3%` market sell margin), and **Corsair Lord** (`+15%` combat bounties, `-20%` customs risk), culminating in 18 distinct campaign endings and full 20-port Free Trade continuation.
- **20 Historical Caribbean Ports & Dynamic Maritime Economy:**
  - Seven interactive establishments per major harbor (*Marketplace*, *Shipyard & Ordnance Foundry*, *Colonial Bank*, *Moneylender*, *Warehouse*, *Waterfront Tavern*, and *Governor's Residency*) with hover-illuminated plaques and parabolic curved scroll banners.
  - Ten tiered commodities (*Fish*, *Cotton*, *Timber*, *Cocoa*, *Sugar*, *Arms*, *Textiles*, *Tobacco*, *Wine*, and *Gems*) with live supply-and-demand shifts, regional harbor events, contraband inspections, and `250`-crate stone warehouses.
- **Curved Open-Water Sea Lanes & Real-Time Naval Broadsides:**
  - Non-linear Caribbean passage routing (`SeaRoutePlanner`) with `Space` (`1x`/`2x`) compass speed control, quest target beacons, and pirate fortress markers.
  - Seven flagship classes (*Sloop*, *Schooner*, *Brigantine*, *Barque*, *Galleon*, *Frigate*, *Man-O-War*) enforcing the `1 Cannon = 5 Cargo Slots` strategic tradeoff and 4-stage progressive battle wear.
  - Explicit target lock, individual brass cannon reload silhouettes, right-edge vertical curled parchment hull gauge, `FLEE` maneuver under fire, parabolic **Fire Pots**, **Chain Shot** rigging slow, **Sun-Idol Bombs**, and 2-stage capsizing ship-sinking animations.
- **Bespoke Art & Procedural Audio Engine:**
  - 62 custom Golden Age oil-painted harbor scenes, ship cutouts, captain/NPC portraits, and parchment chrome textures (`CorsairWindsMedia`).
  - Live 6-voice General MIDI Caribbean orchestral scores (`MusicEngine`) plus real-time PCM foley synthesis (`SoundEngine`) including double-strike bronze harbor watch bells.
- **Automated CI/CD & Universal macOS Packaging:**
  - GitHub Actions `CI` workflow (`macos-15`, Swift 6 build, `verify_limits.sh`, and 22-test suite) and tag-driven `Release` workflow publishing Universal (`arm64` + `x86_64`) `.dmg`, `.zip`, and `SHA256SUMS.txt` artifacts.

[Unreleased]: https://github.com/z9Studio/corsair-winds/compare/v1.0.1...HEAD
[1.0.1]: https://github.com/z9Studio/corsair-winds/compare/v1.0.0...v1.0.1
[1.0.0]: https://github.com/z9Studio/corsair-winds/compare/v0.9.1...v1.0.0
[0.9.1]: https://github.com/z9Studio/corsair-winds/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/z9Studio/corsair-winds/releases/tag/v0.9.0
