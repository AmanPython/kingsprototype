extends Node3D

@export var arrow_scene: PackedScene # Drag your saved Arrow.tscn into this in the Inspector
@export var rotation_speed: float = 5.0

var enemies_in_range: Array = []
var current_target: Node3D = null

@onready var spawn_point = $Marker3D
@onready var fire_timer = $FireTimer
@onready var detection_zone = $DetectionZone

func _ready():
	print("[Tower] _ready called. arrow_scene=", arrow_scene)
	# Connect signals via code (Production standard)
	detection_zone.body_entered.connect(_on_detection_zone_body_entered)
	detection_zone.body_exited.connect(_on_detection_zone_body_exited)
	fire_timer.timeout.connect(_on_fire_timer_timeout)

func _physics_process(delta):
	_update_target()
	
	if current_target != null:
		# Aim at the target
		# We use a temporary target position so the tower doesn't tilt up/down 
		var target_pos = current_target.global_position
		target_pos.y = global_position.y # Keep tower rotation flat on the Y axis
		
		# Smoothly rotate towards the enemy
		var current_transform = global_transform
		var target_transform = current_transform.looking_at(target_pos, Vector3.UP)
		global_transform = current_transform.interpolate_with(target_transform, rotation_speed * delta)

func _update_target():
	# Clean up array if enemies died while in range
	enemies_in_range = enemies_in_range.filter(func(enemy): return is_instance_valid(enemy))
	
	if enemies_in_range.size() > 0:
		# Target the first enemy that entered the zone
		current_target = enemies_in_range[0]
	else:
		current_target = null

func shoot():
	# Delegate to the shared utility — hit_group "enemy" so these arrows damage enemies
	ArrowShooter.shoot(get_tree(), spawn_point, current_target, arrow_scene, "enemy")
	print("[Tower] Fired arrow at ", current_target)

func _on_fire_timer_timeout():
	print("[Tower] Timer fired. current_target=", current_target)
	if current_target != null:
		shoot()

func _on_detection_zone_body_entered(body):
	print("[Tower] DetectionZone body_entered: ", body.name, " groups=", body.get_groups())
	if body.is_in_group("enemy") and body not in enemies_in_range:
		print("[Tower] Enemy added to range.")
		enemies_in_range.append(body)

func _on_detection_zone_body_exited(body):
	print("[Tower] DetectionZone body_exited: ", body.name, " groups=", body.get_groups())
	if body in enemies_in_range:
		enemies_in_range.erase(body)