extends Control
## Router utama: memuat scene halaman dan memberi transisi fade antar halaman.

var holder: Control
var fade: ColorRect
var current: Node
var busy := false
var pending := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder = Control.new()
	holder.name = "ScreenHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(holder)
	fade = ColorRect.new()
	fade.name = "Fade"
	fade.color = Color("#FFF5E8")
	fade.modulate.a = 0.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fade)
	GameManager.scene_requested.connect(_on_scene_requested)
	AudioManager.play_bgm()
	_swap("main_menu")


func _on_scene_requested(scene_key: String) -> void:
	if busy:
		pending = scene_key
		return
	_transition(scene_key)


func _transition(scene_key: String) -> void:
	busy = true
	AudioManager.play_sfx("page_transition")
	AudioManager.stop_voice()
	fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var out := create_tween()
	out.tween_property(fade, "modulate:a", 1.0, 0.18)
	await out.finished
	_swap(scene_key)
	var back := create_tween()
	back.tween_property(fade, "modulate:a", 0.0, 0.24)
	await back.finished
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	if pending != "":
		var next := pending
		pending = ""
		_transition(next)


func _swap(scene_key: String) -> void:
	if current != null:
		holder.remove_child(current)
		current.queue_free()
		current = null
	var path: String = GameManager.SCENES.get(scene_key, "")
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Gagal memuat scene: %s" % path)
		return
	current = packed.instantiate()
	holder.add_child(current)
