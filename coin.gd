extends Area3D

@export var value: int = 1
@export var coin_gravity: float = 20.0
@export var floor_y_level: float = 0.2 # How high above Y=0 it floats

var velocity: Vector3 = Vector3.ZERO
var is_on_ground: bool = false
var player_target: Node3D = null # The player, when magnetized

func _ready():
	# 1. Give the coin a random "pop" velocity when it spawns
	var random_x = randf_range(-1.0, 1.0)
	var random_z = randf_range(-1.0, 1.0)
	# Vector points up and slightly to the sides
	var pop_direction = Vector3(random_x, 1.5, random_z).normalized()
	
	# Randomize the pop strength
	var pop_strength = randf_range(4.0, 8.0) 
	velocity = pop_direction * pop_strength

func _process(delta):
	# STATE 1: Magnetized (Flying to player)
	if player_target != null:
		# Fly toward the player smoothly
		global_position = global_position.move_toward(player_target.global_position, delta * 20.0)
		
		# If close enough to player, collect it!
		if global_position.distance_to(player_target.global_position) < 0.5:
			_collect()
		return # Stop running the physics code below

	# STATE 2: Popping out and falling
	if not is_on_ground:
		velocity.y -= coin_gravity * delta # Apply gravity
		global_position += velocity * delta # Move the coin
		
		# Check if it hit the ground
		if global_position.y <= floor_y_level:
			global_position.y = floor_y_level
			is_on_ground = true # Stop physics
	# STATE 3: Idle on ground
	else:
		pass

	# Rotate the coin in all states
	$Coin.rotate_y(delta * 3.0)

func _collect():
	# Tell the global EventBus that we got money!
	EventBus.gold_collected.emit(value)
	
	# Optional: Spawn a little sparkle/particle effect here
	
	# Destroy the coin
	queue_free()
