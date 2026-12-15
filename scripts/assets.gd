class_name Assets
extends RefCounted
## Central place for art file paths. Every lookup is optional: when a file is
## missing the game draws a placeholder instead, so you can drop real art into
## assets/ one file at a time. See docs/ASSETS.md for sizes and examples.

const SKY: String = "res://assets/backgrounds/sky.png"
const ROOF: String = "res://assets/building/roof.png"
const GROUND: String = "res://assets/building/ground.png"
const ROOM_EMPTY: String = "res://assets/rooms/room_empty.png"
const ROOM_LOCKED: String = "res://assets/rooms/room_locked.png"

static var _cache: Dictionary = {}


static func texture(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	_cache[path] = tex
	return tex


static func room_level_path(level: int) -> String:
	return "res://assets/rooms/room_lv%d.png" % level


## Tries pets/<type>_<variant>.png first, then pets/<type>.png.
static func pet_texture(pet_type: String, variant: int) -> Texture2D:
	var tex: Texture2D = texture("res://assets/pets/%s_%d.png" % [pet_type, variant])
	if tex == null:
		tex = texture("res://assets/pets/%s.png" % pet_type)
	return tex
