extends CharacterBody3D

# ── Movement ──────────────────────────────────────────────────────────────────
@export var speed: float = 5.0               # ← TWEAK: king movement speed

# ── Shooting ──────────────────────────────────────────────────────────────────
# Preloaded so it works without manual Inspector assignment
var arrow_scene: PackedScene = preload("res://Arrow.tscn")
@export var fire_rate: float = 2.0           # ← TWEAK: seconds between shots

@onready var spawn_point: Node3D = $Marker3D
@onready var fire_timer: Timer = $FireTimer
@onready var detection_zone: Area3D = $Area3D

var enemies_in_range: Array = []
var current_target: Node3D = null

func _ready():
	# King must be in the "player" group so tower arrows don't hurt it
	# (set this in the Node tab in the editor, or uncomment the next line)
	# add_to_group("player")

	# Connect the detection zone to track nearby enemies
	detection_zone.body_entered.connect(_on_detection_body_entered)
	detection_zone.body_exited.connect(_on_detection_body_exited)

	# Start the fire timer
	fire_timer.wait_time = fire_rate
	fire_timer.one_shot = false
	fire_timer.timeout.connect(_on_fire_timer_timeout)
	fire_timer.start()

func _physics_process(delta: float) -> void:
	# ── Gravity ───────────────────────────────────────────────────────────────
	if not is_on_floor():
		velocity += get_gravity() * delta

	# ── Player-controlled left / right movement ───────────────────────────────
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

	# ── Pick the closest valid enemy as the current target ────────────────────
	enemies_in_range = enemies_in_range.filter(func(e): return is_instance_valid(e))
	current_target = enemies_in_range[0] if enemies_in_range.size() > 0 else null

func _on_fire_timer_timeout():
	if current_target == null:
		return
	ArrowShooter.shoot(get_tree(), spawn_point, current_target, arrow_scene, "enemy")
	print("[King] Fired arrow at: ", current_target.name)

func _on_detection_body_entered(body):
	print("[King] DetectionZone body_entered: ", body.name, " groups=", body.get_groups())
	if body.is_in_group("enemy") and body not in enemies_in_range:
		print("[King] Enemy entered range. Total enemies in range: ", enemies_in_range.size() + 1)
		enemies_in_range.append(body)

func _on_detection_body_exited(body):
	print("[King] DetectionZone body_exited: ", body.name, " groups=", body.get_groups())
	enemies_in_range.erase(body)
	print("[King] Enemies remaining in range: ", enemies_in_range.size())

# Called by enemy arrows (hit_group "player") when the king is hit
func take_damage(amount: int):
	print("[King] Took damage: ", amount)
	# Optional: reduce health, trigger animation, game-over logic here
