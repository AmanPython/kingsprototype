extends Area3D

@export var speed: float = 15.0 # ← TWEAK THIS: increase to make the arrow reach the enemy faster
@export var damage: int = 10

# Set by ArrowShooter.shoot() — which group this arrow deals damage to.
# Tower arrows use "enemy", King arrows use "player".
@export var hit_group: String = "enemy"

# Set by ArrowShooter.shoot() — the arrow will home in on this node
var target: Node3D = null

func _ready():
	# Connect the Area3D body_entered signal to detect hitting an enemy
	body_entered.connect(_on_body_entered)
	# Connect the timer to delete the arrow after a few seconds
	$DestroyTimer.timeout.connect(queue_free)

func _physics_process(delta):
	# Homing logic: if the target is still alive, steer toward it
	if is_instance_valid(target):
		# Aim at the enemy's chest (offset up slightly to hit the body, not the feet)
		var aim_pos = target.global_position + Vector3(0, 0.786, 0)
		var target_transform = global_transform.looking_at(aim_pos, Vector3.UP)
		# Smoothly rotate toward the target each frame
		global_transform = global_transform.interpolate_with(target_transform, 10.0 * delta)

	# Always move forward along the arrow's local -Z axis
	position += global_transform.basis.z * -speed * delta

func _on_body_entered(body):
	# Ignore anything that is NOT in our designated hit group.
	# This means the arrow passes through the king, ground, walls, etc.
	if not body.is_in_group(hit_group):
		return
	print("[Arrow] Hit target: ", body.name, " groups=", body.get_groups())
	if body.has_method("take_damage"):
		body.take_damage(damage)
	queue_free() # Destroy the arrow