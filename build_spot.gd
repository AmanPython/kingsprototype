extends Area3D

@export var tower_scene: PackedScene # Drag your Tower.tscn here in the inspector

func _ready():
	# Connect the body entered signal via code
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# Check if the thing that stepped on the spot is the Player
	if body.is_in_group("player"):
		build_tower()

func build_tower():
	if tower_scene == null:
		print("Error: No Tower Scene assigned to Build Spot!")
		return
		
	# 1. Create the tower
	var new_tower = tower_scene.instantiate()
	
	# 2. Add it to the main game world
	get_tree().current_scene.add_child(new_tower)
	
	# 3. Move the tower to exactly where this build spot is
	new_tower.global_position = global_position
	
	# 4. Optional: Play a "poof" particle effect or sound here
	
	# 5. Delete the build spot so the player can't build 2 towers in the same place
	queue_free()