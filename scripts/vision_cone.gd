class_name VisionCone
extends Node2D

@export var fov_degrees := 90.0
@export var view_distance := 400.0
@export var ray_count := 200
@export_flags_2d_physics var wall_mask := 4    # couche 3 : murs
@export var compute_polygon := true            # recalculé à chaque frame
@export var debug_draw := false                # le jaune de test

var polygon := PackedVector2Array()    # points en coordonnées locales

func _physics_process(_delta):
	if not compute_polygon:
		return
	_update_polygon()
	if debug_draw:
		queue_redraw()

func _update_polygon():
	var space = get_world_2d().direct_space_state
	var points := PackedVector2Array([Vector2.ZERO])
	var fov := deg_to_rad(fov_degrees)
	for i in ray_count + 1:
		var angle := -fov / 2.0 + fov * i / ray_count
		var dir := Vector2.RIGHT.rotated(angle + global_rotation)
		var target := global_position + dir * view_distance
		var query := PhysicsRayQueryParameters2D.create(global_position, target, wall_mask)
		var hit := space.intersect_ray(query)
		points.append(to_local(hit.position if hit else target))
	polygon = points

func can_see(global_point: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(to_local(global_point), polygon)

func _draw():
	if debug_draw and polygon.size() >= 3:
		draw_colored_polygon(polygon, Color(1, 1, 0, 0.25))
