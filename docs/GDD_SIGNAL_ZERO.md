# SIGNAL ZERO — Game Design Document
### Version 0.1 | Game Jam Draft

---

## Table of Contents

1. [Overview](#overview)
2. [Core Fantasy](#core-fantasy)
3. [Theme & Setting](#theme--setting)
4. [The Game Loop](#the-game-loop)
5. [Progression Arc](#progression-arc)
6. [Currency System](#currency-system)
7. [Player — The Guardian](#player--the-guardian)
8. [The AGI Tower](#the-agi-tower)
9. [Enemy Design](#enemy-design)
10. [Map Design](#map-design)
11. [Artifacts](#artifacts)
12. [Phase Structure](#phase-structure)
13. [Architecture & Engineering](#architecture--engineering)
14. [Coding Standards](#coding-standards)
15. [Scope & Jam Strategy](#scope--jam-strategy)

---

## Overview

**Title:** Signal Zero *(working title)*
**Engine:** Godot 4
**View:** 3/4 perspective, 3D low poly, flat shading per triangle, no textures
**Genre:** Twin-stick shooter / Incremental base defense
**Core Loop:** Deploy → Defend → Collect → Upgrade → Deploy stronger

**Elevator pitch:**
You are a guardian program deployed inside a computer to protect a nascent AGI as it runs its training cycles. Waves of viruses, corrupted processes, and hostile intrusion agents attack the AGI tower. You fight them off, collect what they leave behind, and use that to grow — both yourself and the AGI — across repeated deployments until you have the strength to take the fight to the source.

---

## Core Fantasy

The player should feel three distinct things across a full playthrough:

1. **Desperate and outnumbered** — early runs where every enemy feels threatening and the tower feels fragile
2. **A capable defender** — mid-game where the tower starts holding its own and the player can breathe and explore
3. **An apex predator** — late game where the player is hunting enemies, the tower is a fortress, and the power fantasy is fully realized

The incremental structure earns that third feeling. The player *built* that power. That's what makes it land.

---

## Theme & Setting

### The World
Everything takes place inside a computer system. The visual language is:
- Dark grid-based terrain
- Neon geometry with bloom — cyan, magenta, electric blue, hot orange
- Flat color per triangle — no textures, just clean low-poly forms
- Enemy designs read as corrupted data — glitchy geometry, red/black color palettes
- The AGI tower physically evolves as it upgrades — starts as a small pulsing node, grows into an impressive structure

### The AGI
The AGI is not a story character but it has a personality — curious, clinical, occasionally wry. It communicates through brief UI text popups, not cutscenes. Its "voice" grows slightly warmer as it accumulates more training cycles. It never explains the lore — it just *comments* on what's happening.

Example flavor lines:
- *(First deployment)* `INITIALIZING. THREAT ASSESSMENT: POOR. PROCEEDING ANYWAY.`
- *(After a good run)* `CYCLE COUNT NOMINAL. THAT WAS EFFICIENT.`
- *(After being destroyed)* `RETRACTING. DATA PRESERVED. REDEPLOYING WHEN READY.`
- *(Unlocking autocannon)* `EXTERNAL DEFENSE SUBROUTINE ACTIVE. YOU MAY EXPLORE NOW.`

### The Loss Framing
When the tower is destroyed mid-run, it does not feel like failure — it feels like an interrupted deployment. The AGI retracts to safety. Whatever cycles completed during the run are banked. The guardian (player) retreats with collected bits. Next deployment the AGI re-initializes with its accumulated learning intact.

**Death is not failure. It is an interrupted training cycle.**

---

## The Game Loop

### Single Run Loop
```
[ Deploy AGI Tower ]
        ↓
[ Waves of enemies spawn and path toward tower ]
        ↓
[ Player fights, collects Bits from enemy deaths ]
        ↓
[ Cycles accumulate passively while tower is alive ]
        ↓
[ Tower destroyed OR wave clear threshold reached ]
        ↓
[ AGI retracts — all collected Bits and Cycles banked ]
        ↓
[ Upgrade Screen — spend Bits and Cycles ]
        ↓
[ Deploy again — stronger ]
```

### Between-Run Loop
The upgrade screen is the only place currency is spent. Players choose tower upgrades, player upgrades, and unlock artifacts using their banked Bits and Cycles. Then they redeploy.

There is no randomness in the upgrade tree. Every upgrade is visible and predictable. Players plan their path.

---

## Progression Arc

The game has three distinct phases that emerge from the upgrade tree — not gated by story, but by what the player chooses to unlock.

### Phase 1 — Desperate Defense
**Feel:** Tense. The tower is fragile. The player is the primary line of defense.

- Tower has no auto-defenses
- Player is glued to the tower perimeter
- Enemies feel threatening in small numbers
- Resource income is modest
- Goal: survive long enough to bank enough Bits and Cycles to start building

**Ends when:** Player unlocks the first tower auto-defense (Autocannon Mk1)

---

### Phase 2 — The Tower Finds Its Feet
**Feel:** Breathing room. Exploration opens up. The map becomes interesting.

- Tower can handle small groups independently
- Player can venture out to collect Bits from distant enemies
- Map artifacts become reachable — these unlock new weapons and abilities
- Doors and walls become available as tactical tools
- The player-tower relationship shifts from "I am the only defense" to "we are working together"

**Ends when:** Player has strong tower defenses AND has explored most artifacts on the map

---

### Phase 3 — Take the Fight to Them
**Feel:** Power fantasy. The player goes on offense. Boss encounters. An ending.

- Enemy spawn points become objectives the player can attack and destroy
- Boss encounters — named threat entities with distinct attack patterns
- Clearing boss encounters permanently reduces enemy pressure
- Final boss ends the game

**Boss examples:**
- `OVERCLOCK.EXE` — a corrupted process that speeds all nearby enemies
- `BREACH_AGENT_7` — a hacker intrusion with a shield that must be flanked
- `NULL_KERNEL` — the source of the infection, the final encounter

---

## Currency System

Two currencies. Both persist across all runs — nothing is lost on death.

### Bits
- **Source:** Dropped by enemies on death. Player must be near the body to collect, or within a vacuum radius if upgraded.
- **Feel:** Active. You earn Bits by fighting. Aggressive players earn more.
- **Spends on:** Player weapons, player abilities, player movement upgrades, wall/door construction
- **Risk:** Farming Bits means being away from the tower

### Cycles
- **Source:** Passively accumulated every second the AGI tower is alive and running
- **Feel:** Passive. You earn Cycles by keeping the tower safe. Defensive players earn more.
- **Spends on:** Tower upgrades, tower auto-defenses, tower HP, AGI abilities
- **Risk:** If the tower is destroyed early, cycle income for that run stops

### The Tension
To maximize Bits you push out and fight aggressively.
To maximize Cycles you stay close and protect.
Neither strategy dominates. The upgrade costs ensure both currencies remain relevant throughout every phase.

### Currency Balance Rule
Neither currency should ever feel like the "real" one. If playtesting shows players always prioritize one track, rebalance upgrade costs — not the mechanics.

---

## Player — The Guardian

### Controls
- **Left stick / WASD:** Move
- **Right stick / Mouse:** Aim (rotates character independently of movement direction)
- **Right trigger / Left click:** Fire primary weapon
- **Left trigger / Right click:** Fire secondary weapon or activate ability
- **Face button / Space:** Dodge (unlocked via artifact)

### Base Stats
All values are working estimates — tune in prototype.

| Stat | Base Value |
|------|------------|
| Movement speed | 6.0 units/sec |
| Max health | 100 |
| Dodge cooldown | — (locked until artifact) |
| Bit vacuum radius | 1.5 units |

### Weapons
Players start with one weapon and unlock more via artifacts. Weapons are not random — they are permanent unlocks.

**Starter:**
- `PULSE_RIFLE` — medium fire rate, medium damage, reliable

**Artifact unlocks (examples):**
- `SCATTER_BURST` — wide spread shotgun, devastating at close range
- `BEAM_LANCE` — continuous laser, penetrates multiple enemies
- `SEEKER_SWARM` — fires homing micro-projectiles, weak individually
- `VOID_CANNON` — slow, massive AOE, knocks enemies back

### Abilities
Unlocked via artifacts. Slot into the secondary fire input.

**Examples:**
- `DODGE_ROLL` — short invincibility dash, directional
- `BLINK_TELEPORT` — instant short-range teleport to cursor position
- `PULSE_NOVA` — AOE burst that pushes enemies away from player
- `DECOY_NODE` — drops a dummy target that draws enemy aggro temporarily

---

## The AGI Tower

### Base Behavior
- Stationary. Placed at the center of each map at deployment.
- Accumulates Cycles every second while alive
- Has HP — reduced by enemy melee attacks
- When HP reaches zero: tower retracts, run ends, all banked resources kept

### Visual Evolution
The tower's mesh physically changes as upgrades are purchased. Each major upgrade tier adds geometry — new structures, new emitters, new visual complexity. Players should be able to *see* their investment.

| Upgrade Tier | Visual State |
|---|---|
| Base | Small pulsing node, single light |
| Tier 1 | Low platform added, secondary pulse ring |
| Tier 2 | Central spire begins forming |
| Autocannon unlocked | Visible rotating cannon arm |
| Tier 3 | Full fortress structure, multiple emitters |

### Tower Upgrades (Cycle-purchased)
- `TOWER_MAX_HEALTH_UPGRADE` — increases HP pool
- `TOWER_REGEN_RATE_UPGRADE` — slow passive HP regeneration between waves
- `CYCLE_ACCUMULATION_RATE_UPGRADE` — earn Cycles faster per second
- `AUTOCANNON_MK1` — first auto-defense, targets nearest enemy, limited range *(Phase 2 gate)*
- `AUTOCANNON_MK2` — improved fire rate and range
- `SHIELD_EMITTER` — periodic damage absorption bubble
- `AREA_DENIAL_MINES` — spawns proximity mines around tower perimeter

---

## Enemy Design

### Core Philosophy
Enemies are horde entities. They are not individually clever. Their threat comes from volume, composition, and pressure. Keep per-enemy logic minimal — let numbers do the work.

### Base Enemy — `VIRAL_DRONE`
- Paths directly toward AGI tower using flow field
- Switches to direct player chase if player enters aggro radius
- Melee attacks only — deals damage on contact with tower or player
- Low HP, low damage, high volume
- Drops Bits on death

### Enemy State Machine
Every enemy runs the same three-state brain:

```
FLOW_TO_TOWER
    Player enters aggro radius → AGGRO_PLAYER
    No valid path to tower → ATTACK_OBSTACLE

AGGRO_PLAYER
    Player exits aggro radius → FLOW_TO_TOWER
    Player dies → FLOW_TO_TOWER

ATTACK_OBSTACLE
    Obstacle destroyed → recalculate flow field → FLOW_TO_TOWER
    Valid path found → FLOW_TO_TOWER
```

### Enemy Variants (unlock progressively with wave count)

| Enemy | Behavior | Threat |
|---|---|---|
| `VIRAL_DRONE` | Basic horde unit | Volume |
| `ARMORED_PROCESS` | High HP, slow | Absorbs fire, reaches tower |
| `BURST_PACKET` | Explodes on death or contact | AOE damage, affects player positioning |
| `AERIAL_THREAD` | Ignores ground obstacles, flies over walls | Bypasses door/wall defenses |
| `CORRUPTED_SHARD` | Splits into smaller units on death | Punishes AOE-heavy strategies |
| `STEALTH_ROUTINE` | Briefly cloaks during approach | Requires awareness to track |

### Aggro Radius
The radius at which enemies switch from tower-pathing to player-chasing. This is a tunable value and a potential upgrade vector — the player may be able to reduce it (enemies ignore you more) or exploit it (pull aggro to protect tower).

---

## Map Design

### View & Camera
- 3/4 perspective, fixed camera per map zone
- Camera does not rotate — world is static, player rotates freely
- Map may have multiple camera zones if the space is large enough to explore

### Map Structure
Each map is a handcrafted arena with:
- A designated tower deployment zone (center or advantageous position)
- Multiple enemy spawn points at map edges
- Interactable obstacles — doors and destructible walls
- Artifact nodes placed in risky or distant locations
- Bit-rich areas that require player to leave the tower perimeter to access

### Dynamic Obstacles

**Doors**
- Player-controlled. Can be opened and closed.
- When closed, blocks enemy flow field path
- Enemies in `ATTACK_OBSTACLE` state will melee the door until it breaks
- Doors have HP. Destroyed doors must be rebuilt with Bits.
- Closing a door buys time — it does not permanently block

**Walls**
- Placeable by player (if wall-building is unlocked)
- Permanent until destroyed by enemies
- Can create choke points — funnel the horde through a killzone
- Flow field recalculates on wall placement and destruction

**Path Validity Rule:**
If a wall or door configuration leaves no valid path to the tower, enemies enter `ATTACK_OBSTACLE` mode and attack the nearest obstacle until a path opens. This is intentional and creates the "zombie horde battering the door" moment.

### Map Progression
Maps are unlocked as the player advances through phases. Early maps are compact arenas. Later maps are larger with more zones to explore and more artifact nodes.

---

## Artifacts

Artifacts are permanent discoveries found on the map. They are not purchased from the upgrade screen — they must be physically reached in the world.

### What Artifacts Do
- Unlock new player weapons
- Unlock new player abilities (dodge, teleport, etc.)
- Unlock new upgrade categories in the between-run screen
- Grant passive multipliers (Bit gain +25%, Cycle rate +15%, etc.)

### Finding Artifacts
- Artifact nodes glow visibly on the map
- Most are placed in locations that require the player to leave the tower perimeter
- Some are guarded by enemy clusters or placed near spawn points
- Finding an artifact is a meaningful moment — it changes what's possible

### Artifact Interaction Design
Artifacts should feel like *discoveries*, not *purchases*. The difference matters:
- A damage upgrade from the upgrade screen is a number going up
- Finding the `BLINK_TELEPORT` artifact is a moment that changes how the player moves forever

Lean into that distinction. Artifacts should visually stand out and have a small pickup fanfare.

---

## Phase Structure

### How Phases Work
There are no hard gates or story triggers. The three phases emerge from the upgrade tree naturally. The player is always in the phase their upgrades support.

Phase 2 begins when the first tower auto-defense is purchased — the player *feels* it because they suddenly have breathing room.

Phase 3 begins when the player chooses to attack enemy spawn points — the map objectives become available once the tower is sufficiently defended.

### Wave Structure
Enemies spawn in waves managed by the `WaveManager`. Wave data is defined per map as a data resource — not hardcoded logic. This allows tuning without touching code.

Wave parameters:
- `enemy_types_in_wave` — array of enemy type identifiers
- `spawn_count_per_wave` — how many enemies this wave contains
- `spawn_interval_seconds` — time between individual spawns within a wave
- `wave_rest_duration_seconds` — pause between waves
- `wave_number_when_new_type_unlocks` — when new variants start appearing

---

## Architecture & Engineering

### Guiding Principles
- **Composition over inheritance** — behaviors are components, not base classes
- **Small scripts** — every script does one thing, target 30–80 lines max
- **No spaghetti** — components never reach up the tree to find siblings; they communicate via signals or the EventBus
- **Event-driven** — meaningful state changes fire signals, nothing polls

---

### Autoload Singletons

**`GameState.gd`**
Owns all persistent data. Data only — no logic.
```
current_bits_balance
current_cycles_balance
all_tower_upgrade_levels        (Dictionary)
all_player_upgrade_levels       (Dictionary)
unlocked_artifacts              (Array)
current_phase                   (enum: DEFEND / EXPLORE / ATTACK)
highest_map_reached
```

**`EventBus.gd`**
Signals only. No logic. Everything talks through here.
```
signal enemy_died(enemy_position, bits_dropped_amount)
signal tower_took_damage(damage_amount, remaining_health)
signal tower_destroyed
signal cycle_tick(cycles_earned_this_tick)
signal bit_collected(bit_amount)
signal artifact_discovered(artifact_id)
signal obstacle_destroyed(obstacle_node)
signal flow_field_recalculate_requested
signal player_entered_aggro_range(enemy_node)
```

**`FlowFieldManager.gd`**
Owns the flow field grid. Exposes a single read method to enemies.
```
recalculate_flow_field()               — triggered by EventBus signal
get_flow_direction_at_position(world_position) → Vector2
mark_cell_blocked(grid_position)
mark_cell_open(grid_position)
```

**`ObjectPool.gd`**
Pre-instantiates enemy nodes at scene load. Zero runtime instantiation.
```
request_enemy(enemy_type) → Node3D
return_enemy_to_pool(enemy_node)
```

---

### Scene Structure

```
Main
├── Autoloads (GameState, EventBus, FlowFieldManager, ObjectPool)
└── Scenes
    ├── GameScene
    │   ├── World
    │   │   ├── TerrainMesh
    │   │   ├── AGITower
    │   │   ├── EnemyPool
    │   │   ├── ObstacleLayer (doors, walls)
    │   │   └── ArtifactNodes
    │   ├── Player
    │   ├── WaveManager
    │   └── UILayer
    └── UpgradeScreen
```

---

### Component Architecture

Entities are composed from small single-purpose child nodes. Reuse components across entity types.

**Example: Enemy composition**
```
Enemy (Area3D)
├── MeshInstance3D
├── FlowFieldMovementComponent.gd
├── AggroDetectorComponent.gd      ← Area3D sphere, watches for player
├── ObstacleAttackerComponent.gd
├── SeparationForceComponent.gd
├── HealthComponent.gd
└── BitDropComponent.gd
```

**Example: AGI Tower composition**
```
AGITower (Node3D)
├── MeshInstance3D
├── HealthComponent.gd             ← reused from enemy
├── CycleAccumulatorComponent.gd
├── TowerUpgradeStateComponent.gd
└── Weapons/
    ├── AutoCannonComponent.gd
    └── ShieldEmitterComponent.gd
```

**Example: Door composition**
```
Door (Node3D)
├── MeshInstance3D
├── HealthComponent.gd             ← reused again
├── DoorStateComponent.gd          ← open/closed toggle
└── ObstacleBlockerComponent.gd    ← notifies FlowFieldManager
```

**`HealthComponent.gd`** is the clearest example of composition payoff — written once, used everywhere. It exposes:
```
signal health_damage_received(damage_amount)
signal entity_died
func apply_damage(damage_amount)
func get_current_health() → float
func get_health_percentage() → float
```

---

### Enemy Movement Architecture

Enemies never use Godot's physics bodies. They are `Area3D` nodes with mesh children.

Each frame, an enemy's position is updated via:

1. **Flow field direction** — sample `FlowFieldManager.get_flow_direction_at_position()`
2. **Separation force** — cheap radius overlap check against nearby enemy nodes, push away from each
3. **Aggro override** — if in `AGGRO_PLAYER` state, ignore flow field, steer directly toward player position
4. **Combined vector** — normalize and apply to `global_position`

```gdscript
# Rough per-frame movement in FlowFieldMovementComponent.gd
var flow_direction: Vector3 = flow_field_manager.get_flow_direction_at_position(global_position)
var separation_direction: Vector3 = calculate_separation_from_neighbors()
var final_movement_direction: Vector3 = (flow_direction + separation_direction).normalized()
global_position += final_movement_direction * movement_speed * delta
```

### Flow Field Architecture

The flow field is a 2D grid projected onto the XZ plane of the world. Y position follows terrain, but navigation is computed in 2D.

Each cell stores a normalized XZ direction vector pointing toward the AGI tower.

**Recalculation triggers:**
- Tower position changes
- Obstacle placed or destroyed
- Door opened or closed

**Recalculation cost:** O(grid_width × grid_height) BFS — runs once per trigger event, not per frame. At 100×100 this is negligible.

---

## Coding Standards

### The Mantra
> **Human readable. Verbose variables. Better to spend extra keystrokes than to read `er.flg = pls.no.mr` at 2am.**

### GDScript Conventions
- Always use static typing: `var movement_speed: float = 6.0` not `var movement_speed = 6.0`
- All signals use past tense: `entity_died`, `damage_received`, not `die`, `take_damage`

### Autoload Exceptions
- Few autoloads are permitted in this project. try to load at run time when possible, so that we have control over when things load into the game.
- EventBus.gd — signals only, no logic
- FlowFieldManager.gd — owns the flow field grid, read by enemies every frame
- GameState.gd — persistent data only, no logic

### Variable Names
```gdscript
# Never
var hp = 100
var spd = 3.5
var atk_cd = 0.5

# Always
var current_health: float = 100.0
var movement_speed: float = 3.5
var attack_cooldown_seconds: float = 0.5
```

### Function Names
```gdscript
# Never
func upd_ff():
func chk_aggro():
func dmg(x):

# Always
func recalculate_flow_field():
func check_player_aggro_radius():
func apply_damage(damage_amount: float):
```

### Signal Names
```gdscript
# Never
signal dmg(amt)
signal died

# Always
signal health_damage_received(damage_amount: float)
signal entity_died
```

### Component Communication Rule
Components never reach up the tree to find siblings. If a component needs to communicate something to the rest of the game, it fires a signal — either its own, or through the `EventBus`. Parent nodes are responsible for wiring their children together.

### Script Length Guideline
If a script exceeds ~100 lines, ask whether it is doing two things. If it is, split it.

---

## Scope & Jam Strategy

### Minimum Shippable (Phase 1 complete)
- Player movement and twin-stick aiming
- One weapon (PULSE_RIFLE)
- AGI tower with HP and cycle accumulation
- Flow field enemy pathing
- Basic enemy (VIRAL_DRONE) with three-state brain
- Bits dropped on enemy death
- Between-run upgrade screen (even with limited options)
- A single playable map
- Win condition: survive X waves
- Loss + retry loop with currency persistence

This is a complete experience. Tight Phase 1 is a shippable jam entry.

### Good Outcome (Phase 1 + partial Phase 2)
- Everything above
- 2–3 tower upgrades including AUTOCANNON_MK1
- 2–3 player upgrades
- One or two map artifacts
- Enemy variety: BURST_PACKET added
- Doors with enemy door-bashing behavior
- Visual tower evolution (at least 2 upgrade states visible)

### Stretch Goal (Phase 3 glimpse)
- One boss encounter
- A second map
- Teleport or dodge ability
- 2–3 more enemy variants

### Cut Without Regret If Time Runs Out
- Multiple boss encounters
- Wall-building system
- Stealth or aerial enemy variants
- Full AGI dialog system
- More than 2 maps

### Tuning Priority Order
1. Enemy count and wave pacing — find the number that feels overwhelming but fair
2. Bit drop rates — the player should always feel like they're getting somewhere
3. Cycle accumulation rate — should feel meaningful but not trivial
4. First tower autocannon timing — this is the pivotal feel-good moment, get it right

---

*Document version 0.2 — living document, update as design evolves*
*Last updated: Game Jam Day 2*
