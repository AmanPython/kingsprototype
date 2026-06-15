extends Node
class_name WeaponSystem

## Emitted when an arrow is fired. fire_dir is the flat (XZ) world-space direction
## toward the target, normalized.
signal arrow_fired(fire_dir: Vector3)

## Preloaded automatically — no Inspector assignment needed.
var arrow_scene: PackedScene = preload("res://Arrow.tscn")

## Seconds between each auto-fired arrow.
@export var fire_rate: float = 1.0

## The Area3D used for enemy detection.
## In the Inspector, drag the Player's existing Area3D node here.
@export var detection_zone: Area3D

## The Marker3D spawn point for arrows.
## In the Inspector, drag the Player's existing Marker3D node here.
@export var spawn_point: Node3D

# ── Private state ─────────────────────────────────────────────────────────────
var _enemies_in_range: Array[Node3D] = []
var _fire_timer: float = 0.0
var _firing_enabled: bool = false

# ── Lifecycle ─────────────────────────────────────────────────────────────────
func _ready() -> void:
	if detection_zone == null:
		push_warning("WeaponSystem: detection_zone not assigned — no enemy detection.")
		return
	if spawn_point == null:
		push_warning("WeaponSystem: spawn_point not assigned — cannot fire arrows.")
		return
	detection_zone.body_entered.connect(_on_body_entered)
	detection_zone.body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	# Remove stale enemy references (e.g. enemies that died mid-range)
	_enemies_in_range = _enemies_in_range.filter(func(e): return is_instance_valid(e))

	if not _firing_enabled:
		return

	var target := _get_closest_enemy()
	if target == null:
		return

	_fire_timer += delta
	if _fire_timer >= fire_rate:
		_fire_timer = 0.0
		_fire_at(target)

# ── Public API ────────────────────────────────────────────────────────────────

## Called by player.gd to toggle auto-fire.
## Firing is only active while the player is standing still (Archero-style).
func set_firing_enabled(enabled: bool) -> void:
	_firing_enabled = enabled
	# When the player stops moving, set timer to fire_rate so the next
	# _process tick immediately fires (Archero-style: shoot the moment you stop).
	if enabled:
		_fire_timer = fire_rate

# ── Internal helpers ──────────────────────────────────────────────────────────
func _get_closest_enemy() -> Node3D:
	if _enemies_in_range.is_empty():
		return null

	var player := get_parent() as Node3D
	if player == null:
		return null

	var closest: Node3D = null
	var closest_dist: float = INF
	for enemy in _enemies_in_range:
		var d := player.global_position.distance_to(enemy.global_position)
		if d < closest_dist:
			closest_dist = d
			closest = enemy
	return closest

func _fire_at(target: Node3D) -> void:
	if spawn_point == null or not is_instance_valid(target):
		return
	ArrowShooter.shoot(get_tree(), spawn_point, target, arrow_scene, "enemy")
	print("[WeaponSystem] Fired at: ", target.name)
	var player := get_parent() as Node3D
	var fire_dir := Vector3.ZERO
	if player != null:
		fire_dir = target.global_position - player.global_position
		fire_dir.y = 0.0
		if fire_dir.length_squared() > 0.0:
			fire_dir = fire_dir.normalized()
	arrow_fired.emit(fire_dir)

# ── Detection zone signals ────────────────────────────────────────────────────
func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy") and body not in _enemies_in_range:
		_enemies_in_range.append(body)

func _on_body_exited(body: Node3D) -> void:
	_enemies_in_range.erase(body)
