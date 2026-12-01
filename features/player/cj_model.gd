class_name CJModel
extends RefCounted
## Helpers for the cj.glb character, shared by the player and the civilians.

## Makes `cj.glb`'s Mixamo clips play in place and loops the walk and idle.
## The clips move the hips (the idle sits 1.1 m off to the side, the kick travels
## 2 m), so the pelvis' horizontal position is pinned to the walk cycle's.
static func prepare_animations(anim: AnimationPlayer, skeleton: Skeleton3D) -> void:
	if anim.has_meta("cj_prepared"):
		return
	anim.set_meta("cj_prepared", true)
	var walk := anim.get_animation("walking")
	var pelvis_path := NodePath(str(anim.get_node(anim.root_node).get_path_to(skeleton)) + ":pelvis")
	var walk_track := walk.find_track(pelvis_path, Animation.TYPE_POSITION_3D)
	var anchor: Vector3 = walk.track_get_key_value(walk_track, 0) if walk_track >= 0 else Vector3.ZERO
	for anim_name in ["idle_breathe", "flying_kick"]:
		if not anim.has_animation(anim_name):
			continue
		var clip := anim.get_animation(anim_name)
		var track := clip.find_track(pelvis_path, Animation.TYPE_POSITION_3D)
		if track < 0:
			continue
		for k in clip.track_get_key_count(track):
			var p: Vector3 = clip.track_get_key_value(track, k)
			clip.track_set_key_value(track, k, Vector3(anchor.x, anchor.y, p.z))
	walk.loop_mode = Animation.LOOP_LINEAR
	if anim.has_animation("idle_breathe"):
		anim.get_animation("idle_breathe").loop_mode = Animation.LOOP_LINEAR
