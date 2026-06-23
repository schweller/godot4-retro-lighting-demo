extends Node2D

## Standalone demo for the custom lighting system. Builds a colorful scene,
## a mouse-following player light, a static "light shaft", and a couple of
## obstructors so the dithered fade and line-of-sight shadows are visible.

const LightCompScene := preload("res://light_component.tscn")
const ObstructorScene := preload("res://light_obstructor.tscn")

var _player_light: Node2D

func _ready() -> void:
	# --- Colorful background patches so lit areas show real color. ---
	_add_patch(Rect2(0, 0, 640, 360), Color(0.12, 0.10, 0.18))
	_add_patch(Rect2(120, 130, 300, 200), Color(0.18, 0.30, 0.55)) # "water" pool
	_add_patch(Rect2(60, 40, 90, 90), Color(0.5, 0.25, 0.2))
	_add_patch(Rect2(470, 230, 110, 90), Color(0.25, 0.45, 0.2))
	_add_patch(Rect2(250, 230, 50, 18), Color(0.7, 0.5, 0.45))     # the "log"

	# --- Static light shaft from the top, like the reference. ---
	var shaft := LightCompScene.instantiate()
	shaft.position = Vector2(320, 60)
	shaft.radius = 200.0
	shaft.intensity = 1.0
	shaft.color = Color(0.9, 0.95, 1.0)
	add_child(shaft)

	# --- A warm flickering torch on the left. ---
	var torch := LightCompScene.instantiate()
	torch.position = Vector2(110, 280)
	torch.radius = 110.0
	torch.intensity = 0.9
	torch.color = Color(1.0, 0.7, 0.4)
	torch.flicker = 0.25
	add_child(torch)

	# --- Obstructors that block light (with a matching visible block). ---
	_add_obstructor(Vector2(230, 120), 26.0)
	_add_obstructor(Vector2(410, 170), 30.0)

	# --- Mouse-following player light. ---
	_player_light = LightCompScene.instantiate()
	_player_light.radius = 130.0
	_player_light.intensity = 1.0
	_player_light.position = Vector2(320, 200)
	add_child(_player_light)
	# Little marker so we can see where the player is.
	var marker := ColorRect.new()
	marker.color = Color(0.9, 0.9, 0.9)
	marker.size = Vector2(8, 8)
	marker.position = Vector2(-4, -4)
	_player_light.add_child(marker)

func _process(_delta: float) -> void:
	if _player_light:
		_player_light.position = get_global_mouse_position()

func _add_patch(rect: Rect2, color: Color) -> void:
	var cr := ColorRect.new()
	cr.color = color
	cr.position = rect.position
	cr.size = rect.size
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cr)

func _add_obstructor(pos: Vector2, radius: float) -> void:
	var ob := ObstructorScene.instantiate()
	ob.position = pos
	ob.radius = radius
	add_child(ob)
	var block := ColorRect.new()
	block.color = Color(0.05, 0.05, 0.07)
	block.size = Vector2(radius * 2.0, radius * 2.0)
	block.position = -Vector2(radius, radius)
	ob.add_child(block)
