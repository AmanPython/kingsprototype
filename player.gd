extends CharacterBody3D

# ── Movement ──────────────────────────────────────────────────────────────────
@export var speed: float = 5.0               # ← TWEAK: king movement speed

# ── Modular sub-systems ───────────────────────────────────────────────────────
# After adding InputManager and WeaponSystem nodes as children of this node
# in the scene tree, they are wired automatically by path.
@onready var _input_manager: InputManager = $InputManager
@onready var _weapon_system: WeaponSystem = $WeaponSystem

func _physics_process(delta: float) -> void:
	# ── Gravity ───────────────────────────────────────────────────────────────
	if not is_on_floor():
		velocity += get_gravity() * delta

	# ── Movement from InputManager ────────────────────────────────────────────
	# input_manager.movement_direction is a normalized Vector2 updated every frame.
	# X → world X (strafe), Y → world Z (forward/back) for top-down 3D.
	var input_dir: Vector2 = _input_manager.movement_direction
	var direction := Vector3(input_dir.x, 0.0, input_dir.y).normalized()

	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		# Face the direction of travel
		rotation.y = atan2(-direction.x, -direction.z)
		# Moving → disable auto-fire (Archero-style: only shoot when standing still)
		_weapon_system.set_firing_enabled(false)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)
		# Idle → enable auto-fire
		_weapon_system.set_firing_enabled(true)

	move_and_slide()

# Called by enemy arrows (hit_group "player") when the king is hit
func take_damage(amount: int) -> void:
	print("[King] Took damage: ", amount)
	# Optional: reduce health, trigger animation, game-over logic here
