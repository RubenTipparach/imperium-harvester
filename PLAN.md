# Dune: Spice Imperium - Implementation Plan

## Overview
A Dune-inspired incremental/idle game for Picotron (480x270 resolution). Mine spice on planet Arrakis, build harvesters, defend against rebels, and expand your empire through a vast tech tree.

---

## Visual Design

### Screen Layout
```
+--------------------------------------------------+
|  SPICE: 1,234    CREDITS: $567   [MENU] [TECH]  |  <- Top bar (20px)
+--------------------------------------------------+
|     *  *      [Ship]    *                       |
|            *        *      [Satellite]   *      |  <- Space (stars, ships)
|   *    [Ship]     *    *       *                |
+--------------------------------------------------+
|              [BASE with flag]                    |  <- Planet horizon
|         /                       \                |
|       /    [H]    [E]    [H]     \              |  <- Planet surface
|      /                            \              |     with harvesters,
|     /  [Rock]  [Spice]  [Rock]    \             |     enemies, rocks
+--------------------------------------------------+
| [Hire Merc: $50]  [Buy Harvester: $200]         |  <- Bottom bar
| Harvesters: 2/3   Enemies: 3   Threat: 15%      |
+--------------------------------------------------+
```

### Planet Rendering
- Large circle centered at (240, 350) with radius 200
- Only top portion visible (hemisphere effect)
- Orange/tan gradient (lighter at horizon, darker below)
- Rocks and spice deposits scattered on surface
- Base structure at top center (angle 0.5)

---

## File Structure

```
dune.p64/
  main.lua           -- Game loop, global state
  config.lua         -- Constants, balance values
  planet.lua         -- Planet rendering, click detection
  resources.lua      -- Spice, credits, production rates
  base.lua           -- Base structure, upgrades
  harvesters.lua     -- Harvester units, AI movement
  enemies.lua        -- Rebels, spawning, threat scaling
  military.lua       -- Mercenaries, soldiers, satellites
  combat.lua         -- Damage, health bars, death
  techtree.lua       -- Research tree, unlocks
  ships.lua          -- Orbital ships, carryalls
  ui.lua             -- HUD, buttons, panels
  notifications.lua  -- Floating text, alerts
  particles.lua      -- Visual effects
  gfx/0.gfx          -- Sprites
```

---

## Core Systems

### 1. Click-to-Mine
- Click anywhere on planet surface to extract spice
- Visual feedback: floating "+X" text, particle burst
- Spice per click upgradeable through tech tree

### 2. Harvesters
- Auto-mine units that travel on planet surface
- States: idle -> moving -> harvesting -> returning -> unloading
- Position tracked as angle (0-1) on hemisphere arc
- Health bars when damaged, can be destroyed by enemies

### 3. Resources
- **Spice** (raw) - Mined by clicking/harvesters
- **Refined Spice** - Processed at refineries
- **Credits** - Currency from selling refined spice

### 4. Combat (Wave-Based)
- **Enemies**: Spawn in distinct waves with breaks between them
- **Wave escalation**: Each wave brings more/stronger enemies
- **Mercenaries**: Cheap, temporary defenders (duration-based)
- **Soldiers**: Expensive, permanent, require upkeep
- **Space Laser**: Auto-targets strongest enemy cluster when fired
- **Fighters/Bombers**: Air support units

### 5. Corruption System
- Wealth accumulation increases corruption (0-100%)
- Higher corruption = more frequent/stronger enemy spawns
- Creates escalating challenge as player progresses

### 6. Tech Tree Categories
- **Harvesting**: Speed, capacity, extra slots, mobile refineries
- **Refining**: Unlock refineries, efficiency upgrades
- **Military**: Mercenaries, barracks, unit upgrades
- **Defense**: Shields, turrets, base protection
- **Orbital**: Carryalls, satellites, orbital collection
- **Economy**: Click power, auto-clickers, multipliers

---

## Implementation Phases

### Phase 1: Core Foundation
- [ ] Basic game loop (_init, _update, _draw)
- [ ] Planet hemisphere rendering (orange gradient circle)
- [ ] Procedurally generated rocks (random positions/sizes each game)
- [ ] Click detection on curved surface
- [ ] Spice resource counter
- [ ] Floating text notifications
- [ ] Basic particle effects
- [ ] Top bar UI with spice display

**Deliverable**: Click planet, gain spice, see visual feedback
**Start Mode**: Click-only (no free harvester - player earns first purchase)

### Phase 2: Harvesters
- [ ] Harvester entity with angle-based movement
- [ ] Spice deposits on planet surface
- [ ] Base structure at top of hemisphere
- [ ] Harvester state machine (move/harvest/return)
- [ ] "Buy Harvester" button
- [ ] Cargo indicators on harvesters

**Deliverable**: Purchase harvesters that auto-collect spice

### Phase 3: Economy & Tech Tree
- [ ] Credits currency
- [ ] Refined spice conversion
- [ ] Tech tree data structure
- [ ] Research UI panel
- [ ] First upgrades (click power, harvester speed)
- [ ] Base upgrade levels

**Deliverable**: Research upgrades, progress through tech tree

### Phase 4: Combat (Wave System)
- [ ] Wave manager (wave number, spawn timing, breaks between waves)
- [ ] Enemy spawning per wave (escalating difficulty)
- [ ] Rebel AI (roam, attack harvesters)
- [ ] Health bars on units
- [ ] Damage/death handling
- [ ] Mercenary hiring
- [ ] Corruption scaling (affects wave difficulty)
- [ ] Wave countdown/warning UI

**Deliverable**: Enemies attack in waves, hire mercenaries to defend

### Phase 5: Advanced Military
- [ ] Permanent soldiers with upkeep
- [ ] Space laser satellite (auto-targets enemy clusters)
- [ ] Fire button triggers auto-targeting
- [ ] Fighters and bombers
- [ ] Carryalls (rescue harvesters)
- [ ] Full military tech branch

**Deliverable**: Complete combat progression

### Phase 6: Polish
- [ ] Detailed sprites for all entities
- [ ] Animated harvesters/units
- [ ] Explosion effects
- [ ] Star field background
- [ ] Orbiting ships
- [ ] Sound effects

### Phase 7: Balance & Save
- [ ] Balance pass on all costs/rates
- [ ] Save/load game state
- [ ] Menu screens
- [ ] Win/progression conditions

---

## Key Technical Details

### Coordinate System
Objects on planet use angle (0-1) where:
- 0.0 = left edge of visible hemisphere
- 0.5 = top center (where base is)
- 1.0 = right edge of visible hemisphere

```lua
function angle_to_screen(angle, height_offset)
    local rad = (angle - 0.5) * math.pi
    local r = PLANET_RADIUS - (height_offset or 0)
    local x = PLANET_CENTER_X + cos(rad) * r
    local y = PLANET_CENTER_Y - sin(rad) * r
    return x, y
end
```

### Planet Click Detection
```lua
function is_on_planet(screen_x, screen_y)
    if screen_y < HORIZON_Y then return false end
    local dx = screen_x - PLANET_CENTER_X
    local dy = screen_y - PLANET_CENTER_Y
    return sqrt(dx*dx + dy*dy) <= PLANET_RADIUS
end
```

### Constants
```lua
SW, SH = 480, 270
PLANET_CENTER_X = 240
PLANET_CENTER_Y = 350
PLANET_RADIUS = 200
HORIZON_Y = 150  -- Where planet meets space
```

---

## Sprite Sheet Layout (gfx/0.gfx)

```
Row 0 (0-15):   UI icons
Row 1 (16-31):  Harvesters (variants + animation)
Row 2 (32-47):  Base building (upgrade levels)
Row 3 (48-63):  Enemies (types + animation)
Row 4 (64-79):  Military ground units
Row 5 (80-95):  Aircraft
Row 6 (96-111): Satellites, orbital
Row 7 (112-127): Rocks, terrain, deposits
```

---

## Multi-Planet Campaign System

### Overview
- 10 unique planets to conquer in a graph-based progression
- Each planet has unique hazards (sandstorms, wildlife, earthquakes, asteroids, radiation)
- Prestige points earned from conquering planets
- Persistent upgrades that carry between planets

### Campaign Files
```
campaign.lua        -- Campaign state, prestige system, planet transitions
campaign_ui.lua     -- Planet map, prestige upgrades, tab system
planet_types.lua    -- 10 planet definitions with unique challenges
```

### Prestige System
- **Prestige Points**: Earned by conquering planets (1-10 per planet)
- **Research Retention**: Keep harvesting/military/economy/orbital techs between planets
- **Unit Cap Bonuses**: +harvesters, +soldiers, +fighters, +bombers, +satellites
- **Starting Bonuses**: +credits, +spice, +click power
- **Special Unlocks**: Carryall start, shield start, radar start

### Planet Hazards
- **Sandstorms**: Reduce visibility and harvest rate
- **Wildlife**: Attack harvesters, require perimeter fences
- **Earthquakes**: Damage base and stun harvesters, need seismic stabilizers
- **Asteroids**: Random impacts, need point defense
- **Radiation**: Damage unshielded units, need radiation shielding

---

## Expansion Systems

### New Files
```
planet_render.lua   -- Procedural planet texture generation
colonization.lua    -- Settlement building, territory expansion
terraforming.lua    -- Planet modification system
politics.lua        -- Policies, stability, factions
market.lua          -- Stock market, commodities trading
```

### Procedural Planet Visuals (planet_render.lua)
- Offscreen userdata buffers for texture generation
- Noise-based terrain patterns (noise2d, fbm functions)
- Each planet has unique seed, palette, and visual parameters
- Scrolling cloud layers using blit()
- Hemisphere clipping for proper planet shape

### Colonization System (colonization.lua)
- Build settlements on conquered planets
- Settlement types: Mining Outpost, Full Colony, Trade Hub
- Generate passive income and production bonuses
- Requires colonization_tech

### Terraforming System (terraforming.lua)
- Modify planet conditions to reduce hazards
- Projects: Atmosphere Processor, Moisture Traps, Seismic Dampener, Climate Control
- Permanent improvements that survive planet completion
- Requires terraforming_tech

### Politics System (politics.lua)
- Stability meter (0-100) affecting production and events
- Policies: High Taxes, Martial Law, Open Borders, Conscription, Spice Subsidy
- Tradeoffs between income, stability, and wave timing
- Faction standings with major houses
- Requires politics_tech

### Market System (market.lua)
- Stock trading with 5 commodities
- Commodities unlocked by conquering planets
- Price simulation with volatility and mean reversion
- Portfolio management and sparkline graphs
- Requires market_access tech

### Campaign UI Tabs
1. **Map** - Planet graph with connections and progress
2. **Upgrades** - Prestige upgrades purchase
3. **Info** - Selected planet details
4. **Colony** - Settlement management (requires colonization_tech)
5. **Terraform** - Planet modification (requires terraforming_tech)
6. **Politics** - Policies and stability (requires politics_tech)
7. **Market** - Stock trading (requires market_access)

---

## New Technologies (Expansion Branch)

| Tech ID | Name | Cost | Requires | Effect |
|---------|------|------|----------|--------|
| colonization_tech | Colonization | 8000 | space_station | Build settlements |
| terraforming_tech | Terraforming | 12000 | colonization_tech | Modify planets |
| politics_tech | Imperial Politics | 6000 | housing_complex | Enact policies |
| market_access | Market Access | 2500 | banking_system | Stock trading |

---

## Commodities (Market System)

| Commodity | Planet | Base Price | Volatility |
|-----------|--------|------------|------------|
| Spice Futures | 1 | 100 | 15% |
| Water Rights | 3 | 250 | 10% |
| Weapons Tech | 5 | 500 | 25% |
| Guild Tokens | 7 | 1000 | 5% |
| Imperial Bonds | 10 | 2500 | 2% |
