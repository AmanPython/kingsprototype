# Shared arrow-shooting utility.
# Any script can call: ArrowShooter.shoot(get_tree(), spawn_point, target, arrow_scene, hit_group)
# hit_group controls which group the arrow will deal damage to:
#   "enemy"  → used by Towers   (hurts enemies)
#   "player" → used by the King (hurts the player)
class_name ArrowShooter
extends RefCounted

static func shoot(
		tree: SceneTree,
		spawn_point: Node3D,
		target: Node3D,
		arrow_scene: PackedScene,
		hit_group: String = "enemy"
) -> void:
	if arrow_scene == null or spawn_point == null:
		return
	if target == null or not is_instance_valid(target):
		return

	var arrow = arrow_scene.instantiate()
	tree.current_scene.add_child(arrow)

	# Place the arrow at the spawn point — only copy position so the arrow keeps its own scale
	arrow.global_position = spawn_point.global_position

	# Aim at the target's center — offset is small because the scene is scaled to ~0.1–0.2
	var aim_target = target.global_position + Vector3(0, 0.08, 0)
	arrow.look_at(aim_target, Vector3.UP)

	# Tell the arrow who to home in on and what group it can damage
	arrow.target = target
	arrow.hit_group = hit_group
	print("[ArrowShooter] Arrow spawned at ", spawn_point.global_position, " targeting ", target.name, " hit_group=", hit_group)
