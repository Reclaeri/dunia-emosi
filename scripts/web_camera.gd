extends RefCounted
## Jembatan kamera untuk build Web. Kamera dan deteksi wajah (MediaPipe) berjalan di browser
## lewat web/head_include.html; di sini hanya membaca skor ekspresi. Tidak ada foto/video
## yang dikirim atau disimpan. Di luar Web (editor/desktop) semua fungsi aman dan tidak berbuat apa-apa.


static func available() -> bool:
	if not OS.has_feature("web"):
		return false
	return str(JavaScriptBridge.eval("typeof window.EmotionCam", true)) == "object"


static func start() -> void:
	if available():
		JavaScriptBridge.eval("EmotionCam.start()", true)


static func stop() -> void:
	if available():
		JavaScriptBridge.eval("EmotionCam.stop()", true)


## Posisi pratinjau kamera, dalam koordinat panggung 1280x720.
static func place(rect: Rect2) -> void:
	if available():
		JavaScriptBridge.eval("EmotionCam.place(%d,%d,%d,%d)" % [rect.position.x, rect.position.y, rect.size.x, rect.size.y], true)


## {"state": off|loading|ready|denied|error, "face": bool, "s": {blendshape: skor}}
static func read() -> Dictionary:
	if not available():
		return {"state": "off"}
	var parsed: Variant = JSON.parse_string(str(JavaScriptBridge.eval("EmotionCam.json()", true)))
	return parsed if parsed is Dictionary else {"state": "off"}


## Seberapa mirip wajah anak dengan emosi tertentu, 0.0 - 1.0 (1.0 = sudah mirip).
## Urutan emosi: 0 Senang, 1 Sedih, 2 Marah, 3 Takut, 4 Terkejut.
## Rumus sengaja sangat longgar untuk anak kecil: pembagi kecil = bar hijau lebih cepat penuh.
static func emotion_score(emotion: int, s: Dictionary) -> float:
	var raw := 0.0
	match emotion:
		0:
			raw = _avg(s, "mouthSmileLeft", "mouthSmileRight") / 0.3
		1:
			raw = (_avg(s, "mouthFrownLeft", "mouthFrownRight") * 1.2 + _v(s, "browInnerUp") * 0.6) / 0.35
		2:
			raw = (_avg(s, "browDownLeft", "browDownRight") + _avg(s, "noseSneerLeft", "noseSneerRight") * 0.5) / 0.3
		3:
			raw = (_avg(s, "eyeWideLeft", "eyeWideRight") * 0.6 + _v(s, "browInnerUp") * 0.4 + _avg(s, "mouthStretchLeft", "mouthStretchRight") * 0.4) / 0.3
		4:
			raw = (_v(s, "jawOpen") * 0.7 + _avg(s, "eyeWideLeft", "eyeWideRight") * 0.4 + _avg(s, "browOuterUpLeft", "browOuterUpRight") * 0.3) / 0.3
	return clampf(raw, 0.0, 1.0)


static func _v(s: Dictionary, key: String) -> float:
	return float(s.get(key, 0.0))


static func _avg(s: Dictionary, a: String, b: String) -> float:
	return (_v(s, a) + _v(s, b)) * 0.5
