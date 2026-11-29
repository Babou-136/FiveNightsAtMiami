class_name VisionFog
extends Node2D

@export var level_rect := Rect2(-512, -512, 2048, 2048)   # doit couvrir TOUT le niveau (coordonnées monde)
@export_range(0.05, 1.0) var resolution := 0.25           # 0.25 = 1 pixel pour 4 du monde
@export_range(0.0, 1.0) var explored_opacity := 0.6       # noirceur des zones déjà vues (0 = transparent, 1 = noir)
@export var debug_show := false

var _explored: SubViewport    # ce qui a déjà été vu (s'accumule)
var _live: SubViewport        # ce qui est vu en ce moment (effacé à chaque fois)
var _explored_painter: Painter
var _live_painter: Painter
var _explored_last := {}
var _live_state := []

class Painter extends Node2D:
	var polys: Array[PackedVector2Array] = []

	func _draw():
		for poly in polys:
			for i in range(1, poly.size() - 1):
				var a := poly[0]
				var b := poly[i]
				var c := poly[i + 1]
				if absf((b - a).cross(c - a)) < 0.01:
					continue
				draw_colored_polygon(PackedVector2Array([a, b, c]), Color.WHITE)
		polys.clear()

func reset():
	_explored_last.clear()
	_explored_painter.polys.clear()
	_explored_painter.queue_redraw()
	_explored.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	_explored.render_target_update_mode = SubViewport.UPDATE_ONCE

func _make_canvas(clear_mode: SubViewport.ClearMode) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i((level_rect.size * resolution).ceil())
	vp.transparent_bg = true
	vp.render_target_clear_mode = clear_mode
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vp)
	var painter := Painter.new()
	painter.scale = Vector2.ONE * resolution
	painter.position = -level_rect.position * resolution
	vp.add_child(painter)
	return vp

func _ready():
	_explored = _make_canvas(SubViewport.CLEAR_MODE_ONCE)
	_explored_painter = _explored.get_child(0) as Painter
	_live = _make_canvas(SubViewport.CLEAR_MODE_ALWAYS)
	_live_painter = _live.get_child(0) as Painter

	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform sampler2D live_tex : filter_linear;
uniform float explored_opacity = 0.6;

void fragment() {
	float explored = texture(TEXTURE, UV).a;
	float live = texture(live_tex, UV).a;
	float a = mix(1.0, explored_opacity, explored);
	a = mix(a, 0.0, live);
	COLOR = vec4(0.0, 0.0, 0.0, a);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("live_tex", _live.get_texture())
	mat.set_shader_parameter("explored_opacity", explored_opacity)

	var veil := Sprite2D.new()
	veil.texture = _explored.get_texture()
	veil.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	veil.material = mat
	veil.centered = false
	veil.position = level_rect.position
	veil.scale = Vector2.ONE / resolution
	veil.z_index = 100
	add_child(veil)

	if debug_show:
		var layer := CanvasLayer.new()
		var x := 10.0
		for vp in [_explored, _live]:
			var bg := ColorRect.new()
			bg.color = Color(0.3, 0.3, 0.3)
			bg.position = Vector2(x, 10)
			bg.size = Vector2(200, 200)
			layer.add_child(bg)
			var view := TextureRect.new()
			view.texture = vp.get_texture()
			view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			view.stretch_mode = TextureRect.STRETCH_SCALE
			view.position = Vector2(x, 10)
			view.size = Vector2(200, 200)
			layer.add_child(view)
			x += 210.0
		add_child(layer)

func _to_world(cone: VisionCone) -> PackedVector2Array:
	var poly := PackedVector2Array()
	for p in cone.polygon:
		poly.append(cone.to_global(p))
	return poly

# Marque la zone d'un cône comme explorée (définitif)
func explore(cone: VisionCone):
	if cone.polygon.size() < 3:
		return
	var state := [cone.global_position, cone.global_rotation]
	var key := cone.get_instance_id()
	if _explored_last.get(key) == state:    # rien n'a bougé
		return
	_explored_last[key] = state
	_explored_painter.polys.append(_to_world(cone))
	_explored_painter.queue_redraw()
	_explored.render_target_update_mode = SubViewport.UPDATE_ONCE

# Définit ce qui est vu en ce moment (remplace l'état précédent)
func show_live(cones: Array):
	var state := []
	for c in cones:
		state.append([c.global_position, c.global_rotation])
	if state == _live_state:
		return
	_live_state = state
	var polys: Array[PackedVector2Array] = []
	for c in cones:
		if c.polygon.size() >= 3:
			polys.append(_to_world(c))
	_live_painter.polys = polys
	_live_painter.queue_redraw()
	_live.render_target_update_mode = SubViewport.UPDATE_ONCE
