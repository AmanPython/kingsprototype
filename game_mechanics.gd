extends Node3D

var total_gold: int = 0

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	EventBus.gold_collected.connect(_on_gold_collected)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_on_viewport_size_changed()

func _on_gold_collected(amount: int) -> void:
	total_gold += amount
	print("[GameMechanics] Gold: ", total_gold)
	# TODO: forward to HUD label once a UI node is added

func _on_viewport_size_changed() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.y > size.x:
		# Portrait mode: keep width so the path stays fully in view horizontally
		camera.keep_aspect = Camera3D.KEEP_WIDTH
	else:
		# Landscape mode: keep height (default Godot behaviour)
		camera.keep_aspect = Camera3D.KEEP_HEIGHT

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass # Enemy movement is handled by enemy.gd via PathFollow3D.progress
