extends Area3D

@export var tower_scene: PackedScene # Drag your Tower.tscn here in the inspector
@export var cost: int = 2 # Coins required to build the tower on this spot

func _ready():
	print("[BuildSpot] _ready called. monitoring=", monitoring, " tower_scene=", tower_scene)
	print("[BuildSpot] Collision layer=", collision_layer, " mask=", collision_mask)
	# Connect the body entered signal via code
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	print("[BuildSpot] body_entered fired! body=", body.name, " groups=", body.get_groups())
	# Check if the thing that stepped on the spot is the Player
	if body.is_in_group("player"):
		print("[BuildSpot] Player detected — calling build_tower()")
		build_tower()
	else:
		print("[BuildSpot] Body is NOT in 'player' group — ignoring.")

func build_tower():
	if tower_scene == null:
		print("[BuildSpot] ERROR: No Tower Scene assigned to Build Spot!")
		return

	# Check if player can afford this tower
	if not EventBus.try_spend(cost):
		print("[BuildSpot] Cannot build — player needs %d coins." % cost)
		return

	print("[BuildSpot] Spawning tower at ", global_position)
	# 1. Create the tower
	var new_tower = tower_scene.instantiate()
	
	# 2. Add it to the main game world
	get_tree().current_scene.add_child(new_tower)
	
	# 3. Move the tower to exactly where this build spot is
	new_tower.global_position = global_position
	
	print("[BuildSpot] Tower spawned successfully. Deleting build spot.")
	# 4. Optional: Play a "poof" particle effect or sound here
	
	# 5. Delete the build spot so the player can't build 2 towers in the same place
	queue_free()