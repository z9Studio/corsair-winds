<div align="center">

<img src="docs/images/hero_banner.jpg" alt="Corsair Winds: Golden Caribbean" width="100%">

# Corsair Winds: Golden Caribbean

**A macOS-native 17th-century Caribbean maritime trading, branching political intrigue, and real-time naval broadside game — crafted purely with Swift 6, SwiftUI, SpriteKit, and AVAudioEngine.**

[![CI](https://github.com/z9Studio/corsair-winds/actions/workflows/ci.yml/badge.svg)](https://github.com/z9Studio/corsair-winds/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/z9Studio/corsair-winds?include_prereleases&label=release&style=flat-square&color=d97706)](https://github.com/z9Studio/corsair-winds/releases)
[![Platform](https://img.shields.io/badge/platform-macOS%2014%2B%20Universal-1d1d1f?style=flat-square&logo=apple&logoColor=white)](#requirements--quick-start)
[![Swift](https://img.shields.io/badge/Swift-6.0%20Strict%20Concurrency-F05138?style=flat-square&logo=swift&logoColor=white)](#architecture)
[![Dependencies](https://img.shields.io/badge/dependencies-zero%20external-2ea44f?style=flat-square)](#architecture)
[![Tests](https://img.shields.io/badge/tests-41%2F41%20passing-0e8a16?style=flat-square)](#testing--engineering-discipline)
[![License](https://img.shields.io/badge/license-MIT-0969da?style=flat-square)](LICENSE)

[**Visual Showcase**](#visual-showcase) · [**The Shattered Compass Saga**](#the-shattered-compass-conspiracy) · [**Captains**](#playable-captains--arch-nemeses) · [**Fleet & Ordnance**](#flagship-classes--special-ordnance) · [**Economy**](#living-caribbean-economy) · [**Trade Empire**](#trade-empire--the-shattered-compass-loop) · [**Quick Start**](#requirements--quick-start) · [**Changelog**](CHANGELOG.md)

</div>

---

## Why Corsair Winds?

**Corsair Winds: Golden Caribbean** reimagines Golden Age of Sail merchant-privateer strategy as a zero-dependency native macOS experience. Every harbor painting, torn-parchment ledger, parabolic arched banner, procedural General MIDI orchestral score, bronze watch bell, and multi-stage ship-sinking sequence runs natively on Apple Silicon and Intel Macs at 60 FPS — with **zero third-party packages** and a deterministic simulation core.

- **20 Historical Caribbean Harbors & 7 Interactive Establishments:** Hover-illuminated *Marketplace*, *Shipyard & Ordnance Foundry*, *Colonial Bank*, *Moneylender*, *Stone Warehouse*, *Waterfront Tavern*, and *Governor's Residency*.
- **48-Chapter Branching Campaign (*The Shattered Compass Conspiracy*):** Six playable captains, each with an original 8-chapter, 3-act political & naval thriller, covert tavern contacts, **Crown / Merchant / Corsair** moral-strategic choices, and **18 literary epilogues**.
- **Curved Open-Water Sea Lanes & Mid-Voyage Intercepts:** Custom maritime waypoint routing across Caribbean passages (`Space` toggles `1x`/`2x` sailing speed) with pirate ambushes, fortress blockades, and speaking-trumpet hails from your personal **Arch-Nemesis**.
- **Tactical Real-Time Broadsides:** Explicit manual target lock, per-gun brass silhouette reload sweeps, 4-stage progressive tattered-sail hull wear, right-edge curled parchment hull gauge, and impact-synchronized **Fire Pots**, **Chain Shot**, and **Sun-Idol Bombs**.
- **Trade Empire Endgame:** Buy port charters, outbid three rival merchant houses, run hired convoys, and rule as **Lord of the Caribbean** — or relive a **96-week Shattered Compass time loop** where only your memories survive.
- **Procedural Multi-Voice Orchestra & Synthesized Maritime Foley:** Live `AVAudioUnitSampler` 6-voice Caribbean scores paired with real-time PCM synthesis for cannon thunder, ocean swells, mechanical typewriter ticks, and double-strike bronze harbor bells.

---

## Visual Showcase

<table>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screen_harbor.jpg" alt="Port Royale Harbor" width="100%"><br>
      <sub><b>Living Caribbean Harbors</b> — Hover-lit establishments, parabolic arched scroll typography, and live regional market events.</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screen_story.jpg" alt="Branching Story Theater" width="100%"><br>
      <sub><b>Two-Box Portrait Theater</b> — Typewriter character dialogue and 3-way Crown / Merchant / Corsair decisions with real gameplay perks.</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <img src="docs/images/screen_seachart.jpg" alt="Caribbean Sea Chart" width="100%"><br>
      <sub><b>20-Port Sea Chart</b> — Non-linear open-water sea lanes, pirate bastion badges, quest beacons, and helm speed toggle.</sub>
    </td>
    <td width="50%" align="center">
      <img src="docs/images/screen_combat.jpg" alt="Real-Time Naval Broadsides" width="100%"><br>
      <sub><b>Real-Time Naval Combat</b> — Per-cannon reload silhouettes, vertical parchment hull gauge, special ordnance, and capsizing sink FX.</sub>
    </td>
  </tr>
</table>

---

## The Shattered Compass Conspiracy

In **January 1665**, a shadowy cabal known as **The Obsidian Syndicate** — secretly bankrolled by corrupt Admiralty creditors and commanded at sea by **Grand Admiral Malakor Voss** — begins engineering artificial famines, forging colonial debt bonds, and arming island fortresses across the West Indies.

Every major milestone presents a **3-Way Alignment Choice** that permanently shifts how the Caribbean reacts to your flag once you commit 2 or more choices to a path:

| Alignment Path | Doctrine | Active Faction Perk (2+ Choices) | Campaign Finale |
| :--- | :--- | :--- | :--- |
| **Crown Envoy** | Royal charters, naval court-martials & harbor defense | **`-25%`** port docking dues & **`+10%`** charter gold rewards | Royal Viceroy, Chancellor, or Lord Hydrographer |
| **Merchant Sovereign** | Arbitrage, cooperative banks, boycotts & joint-stock syndicates | **`+15%`** annual bank deposit yield & **`+3%`** market sell prices | Supreme Banking Dynasty or Exchange Congress |
| **Corsair Lord** | Midnight raids, black-market powder, debt burning & plunder | **`+15%`** naval combat bounties & **`-20%`** customs seizure risk | Pirate Sovereign or Shadow Brotherhood |

Between main chapters, peaceful port arrivals dynamically trigger **Mid-Voyage Harbor Intrigues** — midnight magazine saboteurs, black-waxed bribe drafts from your Nemesis, wrecked reef surveyors, and mutinous Syndicate prize-crews.

---

## Playable Captains & Arch-Nemeses

| Portrait | Captain | Starting Ledger | Heirloom Relic & Perk | Personal Arch-Nemesis |
| :---: | :--- | :--- | :--- | :--- |
| <img src="Sources/CorsairWindsMedia/Resources/Art/captain_rowan.png" width="52"> | **Rowan Vance**<br><sub>*Waterfront Prodigy*</sub> | `1,000g` Cash<br>`0g` Debt · *HMS Resolve* | **Necklace of Swiftness**<br>`+10%` hull & `15%` cheaper repairs (*Reinforced Oak*) | **Garrick Thorne**<br><sub>*The Iron Vulture* (24 guns)</sub> |
| <img src="Sources/CorsairWindsMedia/Resources/Art/captain_clara.png" width="52"> | **Clara MacLeod**<br><sub>*Heir of the Trade Ledger*</sub> | `1,000g` Cash<br>`0g` Debt · *Highland Star* | **Ring of Good Fortune**<br>`+20%` bank interest & `+20%` faster reload (*Speed Cannon*) | **Director Sterling Kane**<br><sub>*Sovereign Debt* (25 guns)</sub> |
| <img src="Sources/CorsairWindsMedia/Resources/Art/captain_mateo.png" width="52"> | **Mateo Valdes**<br><sub>*Imperial Financier*</sub> | `1,000g` Cash<br>`0g` Debt · *El Dorado* | **Valdes Guild Seal**<br>Loan interest halved to `5%/mo` & `+30%` reload (*Heavy Cannon*) | **Don Rodrigo de Silva**<br><sub>*La Corona Negra* (26 guns)</sub> |
| <img src="Sources/CorsairWindsMedia/Resources/Art/captain_amara.png" width="52"> | **Amara Solis**<br><sub>*Queen of the Exchange*</sub> | `6,000g` Cash<br>`2,000g` Debt · *Azure Breeze* | **Solis Trade Compass**<br>`50%` off tavern rounds, `+5%` trade margin & `+20%` hold | **Commodore Vane Blackwood**<br><sub>*Crimson Shackles* (25 guns)</sub> |
| <img src="Sources/CorsairWindsMedia/Resources/Art/captain_bastian.png" width="52"> | **Bastian Moreau**<br><sub>*Scourge of the Main*</sub> | `20,000g` Cash<br>`60,000g` Debt · *Black Sovereign* | **Moreau's Obsidian Skull**<br>Enemies reload `10%` slower & `+25%` combat bounties | **Jean-Luc Duras**<br><sub>*Le Sang Royal* (26 guns)</sub> |
| <img src="Sources/CorsairWindsMedia/Resources/Art/captain_custom.png" width="52"> | **Custom Captain**<br><sub>*Master of Destiny*</sub> | `2,500g` Cash<br>`0g` Debt · *Golden Horizon* | **Mysterious Necklace**<br>`+10%` hull endurance & `+20%` cargo hold (*Storage Hull*) | **Grand Admiral Malakor Voss**<br><sub>*Leviathan's Wake* (26 guns)</sub> |

---

## Flagship Classes & Special Ordnance

Every mounted cannon occupies **5 cargo slots** (`1 Cannon = 5 Crates`) and incurs monthly gun-crew wages — forcing a constant strategic balance between merchant payload and broadside firepower.

| Hull | Class | Base Hull | Cargo Hold | Max Guns | Reload | Base Price |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_sloop.png" width="46"> | **Sloop** | `30` | `75` | `6` | `3.6s` | `30,000g` |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_schooner.png" width="46"> | **Schooner** | `60` | `125` | `10` | `3.1s` | `45,000g` |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_brigantine.png" width="46"> | **Brigantine** | `100` | `200` | `15` | `2.8s` | `100,000g` |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_barque.png" width="46"> | **Barque** | `200` | `250` | `20` | `2.5s` | `235,000g` |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_galleon.png" width="46"> | **Galleon** | `250` | `300` | `20` | `2.2s` | `1,000,000g` |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_frigate.png" width="46"> | **Frigate** | `300` | `400` | `25` | `1.95s` | `2,000,000g` |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ship_man_o_war.png" width="46"> | **Man-O-War** | `350` | `350` | `30` | `1.85s` | `2,500,000g` |

### Tactical Special Ordnance
| Icon | Ordnance | Price | Carry Cap | Cooldown | Battlefield Effect |
| :---: | :--- | :---: | :---: | :---: | :--- |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ammo_firePots.png" width="38"> | **Fire Pots** | `2,800g` | `12` | `3.0s` | Parabolic incendiary barrage igniting roaring deck fires across **all** enemy vessels (`22–36` AoE). |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ammo_chainShot.png" width="38"> | **Chain Shot** | `6,500g` | `10` | `4.0s` | Whirling twin-shot strike shredding masts (`75–110` damage) and delaying target reload by **`+2.2s`**. |
| <img src="Sources/CorsairWindsMedia/Resources/Art/ammo_idolBombs.png" width="38"> | **Sun-Idol Bombs** | `25,000g` | `5` | `8.0s` | Volcanic shockwave & water-geyser detonation dealing **`95–135`** AoE damage to every hostile ship and battery. |

---

## Living Caribbean Economy

- **10 Tiered Commodities:** *Fish*, *Cotton*, *Timber*, *Cocoa*, *Sugar* (early trade); *Arms*, *Textiles* (charter progression); *Tobacco*, *Wine* (high-margin contraband when banned); and *Gems* (unlocked by liberating pirate bastions).
- **Dynamic Supply, Demand & Regional Events:** Buying tightens local supply and lifts prices; dumping floods markets. Weekly mean reversion interacts with live harbor events (*Hurricane*, *Blockade*, *Festival*, *Naval War*, *Merchant Boom*, *Harvest Surplus*).
- **Banking, Moneylenders, Warehouses & Contraband:** Compound bank deposits (`4%+` APY, unplunderable at sea), `2x` net-worth credit lines, `250`-crate stone warehouses (`1.5%/mo` upkeep, direct market buy/sell from the vault, informant raid risk on hoarded contraband), and **Standard**, **Ironman**, and **Shattered Compass** rules.

---

## Trade Empire & the Shattered Compass Loop

- **Port Charters:** Each free harbor has `10` shares. Shares pay weekly dividends; `3+` waive docking fees and cheapen exports; `6+` is a buyout-proof majority. Open **Port Charter** from any Marketplace.
- **Rival Houses:** *House Van Doorn*, *Casa Medina*, and *Whitcombe & Sons* grow as you grow, buy out your minority stakes, and sponsor privateers around their ports.
- **Merchant Convoys:** Up to `5` hired ships run weekly routes on live prices — and get raided on rival lanes.
- **Lord of the Caribbean:** Hold majorities in `60%` of free harbors to win, then keep sailing. Track everything in the **EMPIRE** sidebar tab.
- **Shattered Compass (Free Trade rule):** Port Royale falls in `96` weeks. Market events and three Spanish silver fleets repeat every loop; death or doom rewinds to 1665, but **Compass Visions** you learn at docks and taverns persist. Break the loop with `6` majorities or `3,000,000g`.

---

## Requirements & Quick Start

- **macOS 14.0+** (Sonoma or newer — **Universal Binary** for Apple Silicon & Intel)
- **Prebuilt Installer:** Grab the latest **`CorsairWinds-v0.10.0-macOS-universal.dmg`** directly from [**GitHub Releases**](https://github.com/z9Studio/corsair-winds/releases), or build from source with **Swift 6.0+**:

```bash
# Clone the repository
git clone https://github.com/z9Studio/corsair-winds.git
cd corsair-winds

# Run the full 41-test simulation, narrative, route-planning & asset suite
swift test

# Launch directly from source
swift run CorsairWinds

# Package standalone .app + Universal .dmg/.zip release artifacts (dist/)
./scripts/bundle_app.sh --package
open dist/CorsairWinds.app
```

### Controls & Shortcuts
| Input | Action |
| :--- | :--- |
| **Mouse Hover / Click** | Inspect captain biographies, illuminate harbor establishments, lock enemy naval targets |
| **Click Quantity Box** | Instantly toggle **Max Affordable / Owned Crates** vs. `0` in Marketplace, Bank, Warehouse & Foundry |
| **`Space`** | Toggle Sea Chart sailing speed between **Classic (`1x`)** and **Brisk (`2x`)** |
| **`Return` / `Esc`** | Confirm dialogues & battle alerts (`Return`) · Close establishment ledgers & drawers (`Esc`) |

---

## Architecture

```mermaid
flowchart LR
    subgraph Core["CorsairWindsCore (Pure Swift 6)"]
        Models["Models & 48-Ch. Story Catalogs"]
        Engines["Economy • Voyage • Combat • Story Engines"]
        Models --> Engines
    end
    subgraph Media["CorsairWindsMedia (AVFoundation + AppKit)"]
        Art["ArtCatalog (62 Oil-Painted PNGs)"]
        Audio["6-Voice MIDI Orchestra & PCM Foley"]
    end
    subgraph App["CorsairWindsApp (SwiftUI + SpriteKit)"]
        UI["Wood & Parchment Two-Box Views"]
        Scenes["WorldMapScene & NavalCombatScene"]
        Ctrl["@MainActor GameController"]
        Ctrl --> UI
        Ctrl --> Scenes
    end
    Core --> Media
    Core --> App
    Media --> App
```

### Testing & Engineering Discipline
- **Strict Modularity:** Every `.swift` and `.sh` file in `Sources/`, `Tests/`, and `scripts/` is enforced at **`<= 250` lines** via `./scripts/verify_limits.sh`.
- **Deterministic Simulation:** `CorsairWindsCore` uses a zero-allocation `SeededRandom` splitmix64 PRNG so full 48-week economic loops and 8-chapter story campaigns run deterministically in `< 0.08s`.

---

## License

Released under the [MIT License](LICENSE) © 2026 **z9Studio**.
