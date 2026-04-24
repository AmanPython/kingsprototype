extends Area3D

@export var speed: float = 15.0
@export var damage: int = 10

func _ready():
	# Connect the Area3D body_entered signal to detect hitting an enemy
	body_entered.connect(_on_body_entered)
	# Connect the timer to delete the arrow after a few seconds
	$DestroyTimer.timeout.connect(queue_free)

func _physics_process(delta):
	# Move the arrow forward (-Z axis in local space)
	position += global_transform.basis.z * -speed * delta

func _on_body_entered(body):
	# Check if the thing we hit is in the "enemy" group
	if body.is_in_group("enemy"):
		if body.has_method("take_damage"):
			body.take_damage(damage) # Call your enemy's damage function
		
		# Optional: Spawn a hit particle effect here
		queue_free() # Destroy the arrow