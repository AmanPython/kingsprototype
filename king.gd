extends CharacterBody3D

# ── Shooting ─────────────────────────────────────────────────────────────────
@export var arrow_scene: PackedScene          # Drag Arrow.tscn here in the Inspector
@export var fire_rate: float = 2.0            # ← TWEAK: seconds between shots

# ── Left / Right patrol ───────────────────────────────────────────────────────
@export var lateral_speed: float = 0.3        # ← TWEAK: patrol movement speed
@export var patrol_range: float = 0.5         # ← TWEAK: how far left/right from start position

var _patrol_direction: float = 1.0            # 1 = moving right, -1 = moving left
var _start_position: Vector3

@onready var spawn_point: Node3D = $Marker3D  # The Marker3D already in your scene
@onready var fire_timer: Timer = $FireTimer   # Add a Timer node named FireTimer to the scene

func _ready():
	_start_position = global_position

	# Configure and start the fire timer
	fire_timer.wait_time = fire_rate
	fire_timer.one_shot = false
	fire_timer.timeout.connect(_on_fire_timer_timeout)
	fire_timer.start()

func _physics_process(delta):
	# ── Left / Right patrol ──────────────────────────────────────────────────
	var offset = global_position.x - _start_position.x

	# Flip direction when patrol_range limit is reached
	if offset >= patrol_range:
		_patrol_direction = -1.0
	elif offset <= -patrol_range:
		_patrol_direction = 1.0

	velocity.x = _patrol_direction * lateral_speed
	velocity.y = 0.0  # King stays on the ground; remove if you want gravity
	velocity.z = 0.0

	move_and_slide()

func _on_fire_timer_timeout():
	# Find the player each shot (handles respawn / scene changes)
	var player = get_tree().get_first_node_in_group("player")

	# Use the shared ArrowShooter utility — hit_group "player" so these arrows damage the player
	ArrowShooter.shoot(get_tree(), spawn_point, player, arrow_scene, "player")
	print("[King] Fired arrow at player: ", player)
