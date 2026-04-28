extends CharacterBody3D

@export var speed: float = 0.3 # ← TWEAK THIS: increase to make the enemy walk faster
@export var max_health: int = 30
@export var attack_range: float = 1.5 # distance to king at which the enemy stops and attacks
@export var coin_scene: PackedScene # Drag Coin.tscn here in the Inspector
var current_health: int
var _active_anim: String = ""

@onready var _anim_player: AnimationPlayer = $Enemy_Final_Animated/AnimationPlayer

func _ready():
	current_health = max_health
	$Enemy_Final_Animated.rotation.y = PI  # Model faces +Z; flip so it faces movement direction
	_anim_player.animation_finished.connect(_on_animation_finished)
	_play_anim("Walking")

func _on_animation_finished(anim_name: StringName) -> void:
	# If the animation that just ended is still the intended one, replay it (looping)
	if anim_name == _active_anim:
		_anim_player.play(_active_anim)

func _physics_process(delta):
	# ── Gravity (floor-following, same as the king) ────────────────────────────
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.y = 0.0
	# PathFollow3D handles lateral movement – zero out X/Z so move_and_slide
	# only applies the gravity correction.
	velocity.x = 0.0
	velocity.z = 0.0
	move_and_slide()

	# ── Check king proximity ───────────────────────────────────────────────────
	var in_attack_range := false
	var players := get_tree().get_nodes_in_group("player")
	if not players.is_empty():
		var king := players[0] as Node3D
		if king and global_position.distance_to(king.global_position) <= attack_range:
			in_attack_range = true

	# ── Move along Path3D only while outside attack range ─────────────────────
	if not in_attack_range:
		var parent = get_parent()
		if parent is PathFollow3D:
			parent.progress += speed * delta

	# ── Animation ─────────────────────────────────────────────────────────────
	if in_attack_range:
		_play_anim("Great Sword Attack")
	elif speed > 0.0:
		_play_anim("Walking")
	else:
		_play_anim("Breathing Idle (1)")

func _play_anim(anim_name: String) -> void:
	if _active_anim != anim_name:
		_active_anim = anim_name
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