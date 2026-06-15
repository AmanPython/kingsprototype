extends Node3D

var _enemies_spawned: int = 0
var _enemies_killed: int = 0
const MAX_ENEMIES: int = 20

var _enemy_scene: PackedScene = preload("res://Enemy.tscn")
var _spawn_timer: Timer

@onready var camera: Camera3D = $Camera3D
@onready var _path: Path3D = $Path3D2
@onready var _coin_label: Label = $CanvasLayer/CoinLabel
@onready var _house_anim: AnimatedSprite3D = $HouseAnimation

func _ready() -> void:
	EventBus.gold_changed.connect(_on_gold_changed)
	EventBus.enemy_died.connect(_on_enemy_died)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()
	# Start house on the first frame only — animation plays on wave clear.
	_house_anim.stop()
	_house_anim.frame = 0

	# Spawn the first enemy right away, then one every 3 seconds up to MAX_ENEMIES
	_spawn_enemy()
	_spawn_timer = Timer.new()
	_spawn_timer.wait_time = 1.0
	_spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(_spawn_timer)
	_spawn_timer.start()

func _on_spawn_timer_timeout() -> void:
	if _enemies_spawned < MAX_ENEMIES:
		_spawn_enemy()
	else:
		_spawn_timer.stop()

func _spawn_enemy() -> void:
	_enemies_spawned += 1
	var follower := PathFollow3D.new()
	follower.loop = false
	follower.h_offset = 0.07
	_path.add_child(follower)
	var enemy = _enemy_scene.instantiate()
	follower.add_child(enemy)

func _on_enemy_died() -> void:
	_enemies_killed += 1
	if _enemies_killed >= MAX_ENEMIES:
		_house_anim.play("default")

func _on_gold_changed(new_total: int) -> void:
	print("[GameMechanics] Gold: ", new_total)
	_coin_label.text = "\uD83E\uDE99 %d" % new_total

func _on_viewport_size_changed() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.y > size.x:
		# Portrait mode: keep width so the path stays fully in view horizontally
		camera.keep_aspect = Camera3D.KEEP_WIDTH
	else:
		# Landscape mode: keep height (default Godot behaviour)
		camera.keep_aspect = Camera3D.KEEP_HEIGHT

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass # Enemy movement is handled by enemy.gd via PathFollow3D.progress
