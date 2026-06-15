extends CharacterBody3D

# ── Movement ──────────────────────────────────────────────────────────────────
@export var speed: float = 0.5               # ← TWEAK: king movement speed

# ── Modular sub-systems ───────────────────────────────────────────────────────
@onready var _input_manager: InputManager = $InputManager
@onready var _weapon_system: WeaponSystem = $WeaponSystem
@onready var _anim_sprite: AnimatedSprite3D = $AnimatedSprite3D

# ── Camera-space basis on the XZ plane (derived from Camera3D transform) ──────
# Screen-right in world XZ: normalized(+X, -Z)
# Screen-up    in world XZ: normalized(-X, -Z)
const CAM_RIGHT_XZ := Vector2(0.707107, -0.707107)
const CAM_UP_XZ    := Vector2(-0.707107, -0.707107)

# How long the arrow animation persists after a shot (matches fire_rate so it
# transitions cleanly when the next shot fires).
var _attack_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("player")
	_weapon_system.arrow_fired.connect(_on_arrow_fired)

# ── Arrow fired callback ───────────────────────────────────────────────────────
func _on_arrow_fired(fire_dir: Vector3) -> void:
	_attack_cooldown = _weapon_system.fire_rate
	_play_arrow_animation(fire_dir)

# ── Arrow animation (8-directional, symmetric via flip_h) ─────────────────────
func _play_arrow_animation(fire_dir: Vector3) -> void:
	# Project world XZ direction onto screen axes.
	var xz := Vector2(fire_dir.x, fire_dir.z)
	var sx  := xz.dot(CAM_RIGHT_XZ)   # > 0 = screen right, < 0 = screen left
	var sy  := xz.dot(CAM_UP_XZ)      # > 0 = screen up,    < 0 = screen down

	# Mirror left-side directions: flip and treat as equivalent right-side angle.
	var flip := sx < 0.0
	var ax   : float = abs(sx)
	var angle := atan2(sy, ax)  # angle from horizontal, positive = upward

	var anim: StringName
	if angle > deg_to_rad(67.5):
		anim = &"top-arrow"
	elif angle > deg_to_rad(22.5):
		anim = &"top-right-arrow"
	elif angle > deg_to_rad(-22.5):
		anim = &"right-arrow"
	elif angle > deg_to_rad(-67.5):
		anim = &"bottom-right-arrow"
	else:
		anim = &"bottom-arrow"

	_anim_sprite.flip_h = flip
	_anim_sprite.play(anim)

# ── Walk animation (4-directional input maps to isometric screen directions) ──
# With this camera:
#   Input RIGHT → upper-right on screen → top-right-walk
#   Input DOWN  → lower-right on screen → bottom-right-walking
#   Input LEFT  → lower-left  on screen → bottom-right-walking  + flip_h
#   Input UP    → upper-left  on screen → top-right-walk        + flip_h
func _play_walk_animation(input_dir: Vector2) -> void:
	var anim: StringName
	var flip := false

	if input_dir.x > 0:      # RIGHT key
		anim = &"top-right-walk"
	elif input_dir.x < 0:    # LEFT key
		anim = &"bottom-right-walking"
		flip = true
	elif input_dir.y > 0:    # DOWN key
		anim = &"bottom-right-walking"
	else:                    # UP key
		anim = &"top-right-walk"
		flip = true

	_anim_sprite.flip_h = flip
	if _anim_sprite.animation != anim:
		_anim_sprite.play(anim)

func _physics_process(delta: float) -> void:
	# ── Gravity ───────────────────────────────────────────────────────────────
	if not is_on_floor():
		velocity += get_gravity() * delta

	# ── Movement ──────────────────────────────────────────────────────────────
	var input_dir: Vector2 = _input_manager.movement_direction
	var direction := Vector3(input_dir.y, 0.0, -input_dir.x).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		rotation.y = atan2(-direction.x, -direction.z)
		_weapon_system.set_firing_enabled(false)
		_attack_cooldown = 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)
		_weapon_system.set_firing_enabled(true)

	move_and_slide()

	# ── Animation ─────────────────────────────────────────────────────────────
	if _attack_cooldown > 0.0:
		_attack_cooldown -= delta
		# Arrow animation is already playing; let it run.
	elif direction != Vector3.ZERO:
		_play_walk_animation(input_dir)
	else:
		_anim_sprite.flip_h = false
		if _anim_sprite.animation != &"default":
			_anim_sprite.play(&"default")

# Called by enemy arrows (hit_group "player") when the king is hit
func take_damage(amount: int) -> void:
	print("[King] Took damage: ", amount)

# Triggered when a coin enters the MagnetZone pickup radius
func _on_magnet_zone_area_entered(area: Area3D) -> void:
	if area.is_in_group("coin"):
		area.player_target = self
