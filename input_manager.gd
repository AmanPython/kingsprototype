extends Node
class_name InputManager

## Normalized movement direction read by the Player each frame.
## X maps to world-X (left/right), Y maps to world-Z (forward/back).
var movement_direction: Vector2 = Vector2.ZERO

func _process(_delta: float) -> void:
	movement_direction = _get_input_direction()

func _get_input_direction() -> Vector2:
	var dir := Vector2.ZERO

	# ── Virtual Joystick + Keyboard / Gamepad ────────────────────────────────
	# The VirtualJoystick plugin (on GameMechanics CanvasLayer) has
	# use_input_actions = true, so it fires the built-in ui_left/right/up/down
	# actions — the same ones the keyboard/arrow keys use.
	# No custom Input Map entries are needed.
	dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if dir == Vector2.ZERO:
		return Vector2.ZERO

	# ── Snap to 4 cardinal directions ─────────────────────────────────────────
	# Pick the dominant axis and discard the other, giving clean 4-way movement.
	return _snap_to_4_directions(dir)

## Returns the nearest cardinal direction (UP / DOWN / LEFT / RIGHT).
## The dominant axis (largest absolute value) wins.
func _snap_to_4_directions(dir: Vector2) -> Vector2:
	if abs(dir.x) >= abs(dir.y):
		return Vector2(sign(dir.x), 0.0)
	else:
		return Vector2(0.0, sign(dir.y))
