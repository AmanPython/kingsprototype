extends CharacterBody3D

@export var speed: float = 3.0 # ← TWEAK THIS: increase to make the enemy walk faster
@export var max_health: int = 30
var current_health: int

func _ready():
	current_health = max_health

func _physics_process(delta):
	# Move the enemy along the Path3D
	# We check if the parent is a PathFollow3D so it knows how to move
	var parent = get_parent()
	if parent is PathFollow3D:
		parent.progress += speed * delta

# The Arrow script calls this function when it hits the enemy
func take_damage(amount: int):
	current_health -= amount
	
	# Optional: Add a flash effect or damage numbers here
	
	if current_health <= 0:
		die()

func die():
	# Optional: Spawn coins or death particles here
	queue_free() # Deletes the enemy