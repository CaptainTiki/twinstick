# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Signal Zero** — twin-stick shooter + incremental base-defense hybrid in Godot 4.6. The player (The Guardian) defends an AGI tower against waves of viral enemies while managing two currencies: **Bits** (dropped by kills, collected near bodies) and **Cycles** (passively accumulated while the tower is alive).

Full design spec: `docs/GDD_SIGNAL_ZERO.md`

## Godot CLI

```bash
godot --headless --path . --check-only   # check scripts for errors
godot --headless --path . --quit         # run headlessly
```

## Architecture

### Scene Root & Menu System
```
main.tscn  ← root, never swapped out
└── MenuRoot (Control)  ← menus instantiated here by MenuManager
```
`MenuManager` (`system/menu_manager.gd`, `class_name MenuManager`) is the primary API for all transitions:
- `change_to_menu(scene: PackedScene)` — swap current menu
- `show_modal(scene)` / `close_modal()` — overlay (end screen, quit confirm)
- `show_menus()` / `hide_menus()` — toggle visibility during gameplay

The game world (level) is loaded/unloaded via `Main.load_level(scene)` / `Main.unload_level()` as a sibling of MenuRoot.

### Static "Singleton" Pattern
Several classes use `class_name` + `static var` instead of autoloads:
- `PlayerWallet` — bits, cycles, purchased upgrades; persists across runs
- `RunStats` — enemies killed, damage dealt/taken, waves reached, etc.; reset each run
- `CareerStats` — lifetime totals; accumulated from RunStats at run end
- `SaveManager` — JSON save to `user://save.json`; call `save()` after purchases and at run end
- `Prefabs` — all `PackedScene` refs via `load("uid://...")`; add new scenes here
- `UpgradeRegistry` — builds and holds all UpgradeItem instances; `find(key)` / `all_keys()`

**Only `CameraShake` is a true autoload** (registered in project.godot). All others are accessed by class name.

### Enemy Architecture
`BaseEnemy` extends `CharacterBody3D`. Subclasses override `_tick(delta)` for AI.

Key BaseEnemy features:
- `_dying: bool` — set during ragdoll; skips AI tick, decelerates to stop
- `_stun_timer: float` — skips AI tick while > 0, quick deceleration
- `apply_knockback(dir, force)` — adds to XZ velocity; ignored while dying
- `stun(duration)` — sets stun timer
- `_should_ragdoll() -> bool` — virtual; override to return false (VolatileDrone does this)
- `_spawn_death_vfx()` — virtual; override for custom burst color/size
- Death path: `health.died` → `_on_died()` → VFX + bits + ragdoll or queue_free

### VFX Pattern
All VFX classes (`EnemyDeathBurst`, `ShockwaveRing`, `BulletImpact`, `MuzzleFlash`, `HitDebris`) use a `play()` pattern:
```gdscript
var vfx := SomeVFX.new()
parent_node.add_child(vfx)
vfx.global_position = pos
vfx.play(...)   # starts animation, self-destructs when done
```
**Known issue**: Using `get_parent()` from inside the spawning entity can parent VFX to a node that is about to be freed. **Planned fix**: A `VFXRoot` node in the level scene (found by group) so all VFX have a stable parent.

### Wave Spawner
- `EnemyEntry` — Resource: `scene`, `cost: float`, `weight: float`
- Budget is **exponential**: `budget = budget_start * budget_scale_per_wave ^ wave_number`
- Signals: `wave_started(wave_number)`, `wave_cleared(wave_number)`, `enemy_count_changed(count)`
- Tuning in the level scene (override exports): `budget_start`, `budget_scale_per_wave`, `between_wave_wait`

### Research / Upgrade System
- `UpgradeItem` — Resource: `display_name`, `description`, `cost_bits`, `cost_cycles`, `effect: Effect`, `effect_value`, `max_purchases`
- `UpgradeRegistry.build()` — call before using registry; safe to call multiple times
- `PlayerWallet.purchase(item)` — allows duplicates for multi-buy; count via `purchase_count(item)`
- `PlayerWallet.get_total_effect(effect)` — sums all matching purchased items

### Player Alt-Fire (Grenade)
- Right mouse button (`fire_alt` action); 5s cooldown
- `Grenade` (`gameplay/projectiles/grenade.gd`) — Node3D, 1.8s fuse, manual gravity arc
- On explode: 6m radius, damage/knockback/stun falloff by distance; double ShockwaveRing VFX

### Magnetic Pickup
- `PickupDetector` (Area3D on player) radius = 5m — the magnet range
- Pickups in range get `linear_velocity` set toward player each physics frame
- Pull speed scales quadratically (5–22 m/s); instant collect within 1.5m
- `body_exited` removes from tracking array to stop pulling

### HUD Wiring
`Main._setup_hud()` finds nodes by group (`"player"`, `"tower"`, `"wave_spawner"`), then calls `HUD.instance.setup(player_health, tower_health, spawner)`.

### Directory Layout
- `system/` — static singletons and managers
- `menus/` — all menu scenes and scripts
- `gameplay/player/` — player, follow camera
- `gameplay/enemies/` — base_enemy + 3 enemy subdirectories
- `gameplay/projectiles/` — pulse_bullet, grenade
- `gameplay/vfx/` — all VFX classes
- `gameplay/components/shared/` — HealthComponent, DamageableComponent
- `gameplay/spawner/` — WaveSpawner, EnemyEntry
- `gameplay/pickups/bits/` — BitPickup
- `gameplay/levels/` — debug_level.tscn (only level so far)

## Coding Standards

- **Static class pattern** over autoloads for most singletons (see above)
- `class_name` on every script that is referenced by name elsewhere
- Enum values must be fully qualified: `UpgradeItem.Effect.FIRE_RATE` (not `Effect.FIRE_RATE`)
- `JSON.parse_string()` returns `Variant` — always type explicitly: `var parsed: Variant = JSON.parse_string(text)`
- VFX nodes self-destruct; never call `queue_free()` on them from outside

## Cross-Device Memory

This section is the shared memory between Claude Code instances across multiple machines. The user works on multiple computers — this file is the only persistent context that travels with the git repo. Update this section at the end of every session so the next instance (on any machine) can pick up immediately.

### Last Session: 2026-03-15

**Stopped here:** End of a big juice/feel pass. Everything below is done and committed.

**First task next session — VFX Root fix:**
Grenade explosion VFX (burst + shockwave rings) and VolatileDrone shockwave ring are not appearing in-game. Suspected cause: `get_parent()` called from inside a node that is mid-free, or returns the wrong level node.

Planned fix:
1. Add a `VFXRoot` Node3D to `debug_level.tscn`, add it to group `"vfx_root"`
2. Add a helper (probably a static func or autoload) that does:
   ```gdscript
   get_tree().get_first_node_in_group("vfx_root") ?? get_parent()
   ```
3. Replace all `get_parent().add_child(vfx)` in: `base_enemy.gd`, `volatile_drone.gd`, `grenade.gd`, `tower.gd`, `player.gd`, `pulse_bullet.gd`

**What was completed this session:**
- Serialization: `SaveManager`, `RunStats`, `CareerStats`, `PlayerWallet.reset()`, `UpgradeRegistry.all_keys()`
- Main menu Continue / New Game flow with confirmation dialog
- Career stats screen (`menus/stats_menu.gd/.tscn`) accessible from research menu footer
- Save on purchase (research menu) and on run end (end screen)
- Enemy rebalance: all speeds halved, all HP doubled
- Hit debris (`HitDebris` VFX): 2–14 chunks per hit, 3–6s lifetime, settles on floor
- Death ragdoll: enemies tip over and slide to stop (~1.3s); volatile skips it
- Bullet knockback: `apply_knockback()` on BaseEnemy, called from pulse_bullet on hit
- Stun system: `stun(duration)` on BaseEnemy; AI tick skipped while stunned
- Grenade alt-fire (RMB, `fire_alt` action): `grenade.gd/.tscn`, 5s cooldown, 1.8s fuse, 6m AoE with damage/knockback/stun falloff, double ShockwaveRing on explode
- Magnetic pickup: PickupDetector radius 5m, quadratic pull speed (5–22 m/s), collect at 1.5m
- Wave spawner changed to exponential budget: `budget_start * scale^wave`; debug level uses `budget_start=5`, `budget_scale_per_wave=1.45` (wave 0=5, wave 5≈32, wave 10≈123 budget)

**Pending / not started:**
- Sound effects and music
- Art/materials pass (all placeholder meshes currently)
- Flow field enemy movement (currently beelines directly to tower)
- Object pooling
- Game phase system (Desperate Defense → Tower Finds Its Feet → Take the Fight)
- More enemy types, more upgrade branches

## Rendering & Physics

- Renderer: GL Compatibility (Direct3D 12 on Windows) — flat-shaded low-poly, no textures
- Physics: Jolt Physics 3D
- Visual style: 3/4 isometric, neon geometry (cyan/magenta/electric blue/hot orange), dark grid terrain
