extends CharacterBody3D

@export var speed: float = 0.3 # ← TWEAK THIS: increase to make the enemy walk faster
@export var max_health: int = 30
@export var attack_range: float = 3.0 # distance to king at which the attack animation plays
@export var coin_scene: PackedScene # Drag Coin.tscn here in the Inspector
var current_health: int

@onready var _anim_player: AnimationPlayer = $Enemy_Final_Animated/AnimationPlayer

func _ready():
	current_health = max_health
	$Enemy_Final_Animated.rotation.y = PI  # Model faces +Z; flip so it faces movement direction
	_play_anim("Walking")

func _physics_process(delta):
	# Move the enemy along the Path3D
	# We check if the parent is a PathFollow3D so it knows how to move
	var parent = get_parent()
	if parent is PathFollow3D:
		parent.progress += speed * delta

	# ── Animation ─────────────────────────────────────────────────────────────
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		var king := players[0] as Node3D
		if king and global_position.distance_to(king.global_position) <= attack_range:
			_play_anim("Great Sword Attack")
			return

	if speed > 0.0:
		_play_anim("Walking")
	else:
		_play_anim("Breathing Idle (1)")

func _play_anim(anim_name: String) -> void:
	if _anim_player.current_animation != anim_name:
		_anim_player.play(anim_name)

# The Arrow script calls this function when it hits the enemy
func take_damage(amount: int):
	current_health -= amount
	
	# Optional: Add a flash effect or damage numbers here
	
	if current_health <= 0:
		die()

func die():
	# Spawn coin at enemy's position before removing self
	if coin_scene:
		var coin = coin_scene.instantiate()
		get_tree().current_scene.add_child(coin)
		coin.global_position = global_position
		# Hover 0.6 units above where the enemy was standing.
		coin.floor_y_level = global_position.y + 0.3
	queue_free() # Deletes the enemy