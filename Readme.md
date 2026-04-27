# 🏹 Kingshot Prototype - Base Architecture Documentation

Welcome to the Kingshot prototype project! This document outlines the core gameplay mechanics, node structures, and interaction rules. 

**⚠️ ALL TEAM MEMBERS: Please read this before modifying the base scenes.** The architecture relies on specific Godot node setups, Group names, and signal connections. Modifying these without updating the corresponding systems will break the game loop.

---

## 🏗️ 1. Core Architecture Rules (DO NOT BREAK)

To ensure decoupled and scalable code, we adhere to the following rules:
1. **Node Groups are Mandatory:** We use Godot's built-in "Groups" to identify objects. Do not check for specific node names or script types. 
   * **`player`**: Must be applied to the Player root node.
   * **`enemy`**: Must be applied to the Enemy root node.
2. **Projectiles belong to the World, not the Tower:** When an arrow is spawned, it is added to `get_tree().current_scene`. Never make projectiles children of the shooter, or they will rotate when the shooter rotates.
3. **CSG Collision:** Prototype floor/wall meshes use Godot's CSG nodes. If you add a new floor, you **must** check `Use Collision` in the inspector, otherwise physics objects (Player/Enemy) will fall through the map.

---

## 📂 2. Scene Breakdowns & Implementation

### 👤 Player (`Player.tscn`)
* **Type:** `CharacterBody3D`
* **Group:** `player`
* **Workings:** 
  * Movement direction is supplied by the child `InputManager` node — keyboard/gamepad on PC, virtual joystick on mobile. No input code lives in `player.gd`.
  * Auto-fires arrows via the child `WeaponSystem` node only while standing still (Archero-style).
  * Uses `move_and_slide()` with a built-in velocity.
  * The physical collision body is what triggers world events (like stepping on Build Spots).

#### Required child nodes in `Player.tscn`

| Node name | Type | Script | Purpose |
|---|---|---|---|
| `InputManager` | Node | `input_manager.gd` | Reads joystick / keyboard; exposes `movement_direction: Vector2` |
| `WeaponSystem` | Node | `weapon_system.gd` | Auto-aims at closest enemy; fires when player is idle |

#### Inspector wiring for `WeaponSystem`

After adding the node, assign these two properties in the Inspector:
* **`detection_zone`** → drag the existing `Area3D` child of Player
* **`spawn_point`** → drag the existing `Marker3D` child of Player

The old `FireTimer` node on the Player is no longer used and can be removed.

#### Adding a Virtual Joystick (mobile builds)

1. Open the **AssetLib** tab in Godot and search for **"Virtual Joystick"**.
2. Install a highly-rated result (e.g. *Virtual Joystick* by MarcoFalke).
3. Add the joystick `Control` node to a `CanvasLayer` in your main scene.
4. Select the Player's `InputManager` node → in the Inspector, drag the joystick node into the **Joystick** slot.
5. The keyboard fallback still works automatically for PC testing — no code changes needed.

### 👹 Enemy (`Enemy.tscn`)
* **Type:** `CharacterBody3D`
* **Group:** `enemy`
* **Workings:**
  * **Movement:** It expects to be a child of a `PathFollow3D` node in the main level. The script moves the enemy by updating the parent's `progress` property.
  * **Health System:** Exposes a `take_damage(amount)` function. Arrows look for this exact function name when they hit the enemy. 
  * **Physics:** Must remain a physics body so Area3D nodes (like Arrows and Towers) can detect it.

### 🎯 Tower (`Tower.tscn`)
* **Type:** `Node3D`
* **Dependencies:** Requires `Arrow.tscn` to be assigned in the Inspector under "Arrow Scene".
* **Workings:**
  * **Detection:** Uses a child `Area3D` (CylinderShape3D) as a radar. It appends any body in the `enemy` group to an array when they enter, and removes them when they exit or die.
  * **Targeting:** Locks onto the first enemy in the array. Uses `interpolate_with` to smoothly rotate the tower toward the enemy's X/Z coordinates (keeping the Y axis flat).
  * **Firing:** Driven by an auto-starting `Timer` node. On timeout, it instances an Arrow, moves it to the `Marker3D` spawn point, and points it directly at the target.

### 🏹 Projectile / Arrow (`Arrow.tscn`)
* **Type:** `Area3D`
* **Workings:**
  * **Movement:** Moves continuously forward along its local `-Z` axis (`global_transform.basis.z * -speed`).
  * **Hit Detection:** Uses the `body_entered` signal. If the overlapping body is in the `enemy` group, it calls `body.take_damage(damage)` and deletes itself via `queue_free()`.
  * **Memory Management:** Contains a `Timer` set to ~3 seconds. If the arrow misses and flies off the map, the timer kills the arrow to prevent memory leaks.

### 🛠️ Build Spot (`BuildSpot.tscn`)
* **Type:** `Area3D`
* **Dependencies:** Requires `Tower.tscn` to be assigned in the Inspector under "Tower Scene".
* **Workings:**
  * Placed statically in the main level where towers are allowed.
  * Listens for the `body_entered` signal. If the body is in the `player` group, it instantiates a Tower at its exact `global_position`.
  * Instantly deletes itself (`queue_free()`) after spawning the tower so multiple towers cannot be built on the same tile.

---

## 🗺️ 3. Main Level Setup (`GameMechanics.tscn`)

If you are building a new level or modifying the current one, adhere to this hierarchy:

* **Environment/Ground:** Built using `CSGMesh3D` or `CSGBox3D`. **Must have `Use Collision` enabled** in the inspector.
* **Enemy Paths:** 
  * Use a `Path3D` to draw the route.
  * Add a `PathFollow3D` as a child of the `Path3D`.
  * Add the `Enemy.tscn` as a child of the `PathFollow3D`. (Duplicate the PathFollow3D node to add more enemies to the same line).
* **Tower Spawns:** Drag and drop `BuildSpot.tscn` into the level. Ensure they are slightly raised above the floor so the player can physically touch their collision shapes.

## 🐛 4. Common Troubleshooting

* **Player falls through the floor:** You forgot to check `Use Collision` on the CSG floor mesh.
* **Tower isn't shooting/Game crashes when Tower shoots:** The `Arrow Scene` export variable is empty. Click the Tower/BuildSpot node and assign the PackedScene in the right-hand Inspector.
* **Arrows pass right through enemies:** 
  1. The enemy is missing the `enemy` tag in the Groups tab.
  2. The enemy root node was accidentally changed back to a `Node3D` instead of a `CharacterBody3D`.
* **Tower isn't spawning when player walks on Build Spot:** The player is missing the `player` tag in the Groups tab.