extends CharacterBody3D

# ── Movement ──────────────────────────────────────────────────────────────────
@export var speed: float = 0.5               # ← TWEAK: king movement speed

# ── Modular sub-systems ───────────────────────────────────────────────────────
# After adding InputManager and WeaponSystem nodes as children of this node
# in the scene tree, they are wired automatically by path.
@onready var _input_manager: InputManager = $InputManager
@onready var _weapon_system: WeaponSystem = $WeaponSystem
@onready var _anim_player: AnimationPlayer = $King_Final_Animated/AnimationPlayer

var _is_attacking: bool = false

func _ready() -> void:
	add_to_group("player")
	$King_Final_Animated.rotation.y = PI  # Model faces +Z; flip so it faces movement direction
	_weapon_system.arrow_fired.connect(_on_arrow_fired)
	_anim_player.animation_finished.connect(_on_animation_finished)

func _on_arrow_fired() -> void:
	_is_attacking = true
	_anim_player.play("Great Sword Attack (1)")

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Great Sword Attack (1)":
		_is_attacking = false

func _physics_process(delta: float) -> void:
	# ── Gravity ───────────────────────────────────────────────────────────────
	if not is_on_floor():
		velocity += get_gravity() * delta

	# ── Movement from InputManager ────────────────────────────────────────────
	# input_manager.movement_direction is a normalized Vector2 updated every frame.
	# X → world X (strafe), Y → world Z (forward/back) for top-down 3D.
	var input_dir: Vector2 = _input_manager.movement_direction
	var direction := Vector3(input_dir.y, 0.0, -input_dir.x).normalized()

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

	# ── Animation ─────────────────────────────────────────────────────────────
	if not _is_attacking:
		if direction != Vector3.ZERO:
			if _anim_player.current_animation != "Walking_001":
				_anim_player.play("Walking_001")
		else:
			if _anim_player.current_animation != "Breathing Idle (1)_001":
				_anim_player.play("Breathing Idle (1)_001")

# Called by enemy arrows (hit_group "player") when the king is hit
func take_damage(amount: int) -> void:
	print("[King] Took damage: ", amount)
	# Optional: reduce health, trigger animation, game-over logic here

# Triggered when a coin enters the MagnetZone pickup radius
func _on_magnet_zone_area_entered(area: Area3D) -> void:
	if area.is_in_group("coin"):
		area.player_target = self
