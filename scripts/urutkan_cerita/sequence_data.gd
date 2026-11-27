extends RefCounted
## Data aktivitas "Urutkan Ceritanya" (aktivitas ke-5 Belajar Mandiri).
## Memakai lima cerita yang sama dengan "Apa yang Harus Aku Lakukan?":
## langkah 0 = masalah, 1 = tindakan, 2 = penyelesaian.

const ACTIVITY := 4
const COUNT := 5

## Putar suara hint ('Mana yang terjadi lebih dulu?') setelah instruksi. Aktifkan (true) hanya kalau
## file vo_seq_hint.mp3 memang berisi kalimat hint itu, bukan pengulangan instruksi.
const PLAY_HINT := false

const ROOT := "res://assets/apa_yang_harus_aku_lakukan"
const VOICE_ROOT := "res://audio/voice/sequence"

const INSTRUCTION := "Susun gambarnya sesuai urutan cerita!"
const TAP_HINT := "Ketuk gambar untuk menaruhnya di urutan."
const CORRECT_TEXT := "Hebat! Urutan ceritanya sudah benar!"
const WRONG_TEXT := "Yuk, coba susun lagi. Mana yang terjadi lebih dulu?"

const SLOT_NAMES := ["Pertama", "Lalu", "Terakhir"]
const STEP_KINDS := ["problem", "action", "solution"]
const SLOT_VOICES := ["first", "then", "last"]

## Teks narasi per gambar (untuk direkam sebagai vo_seq_0X_1..3.mp3; opsional).
const CAPTIONS := [
	["Menara balok Budi roboh. Budi sedih.", "Nina membantu Budi menyusun balok.", "Budi senang. Mereka bermain lagi."],
	["Dua teman berebut mobil-mobilan.", "Satu teman memberikan gilirannya.", "Mereka bermain bergantian dan tersenyum."],
	["Rani takut mendengar petir.", "Ibu datang menemani Rani.", "Rani merasa tenang dan aman."],
	["Dika duduk sendirian karena malu.", "Sasa menghampiri Dika dan tersenyum.", "Dika bermain bersama teman-teman."],
	["Aldi membuat hadiah untuk Ibu.", "Aldi membawa hadiahnya ke Ibu.", "Ibu bahagia dan mereka berpelukan."],
]


static func image(level: int, step: int) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/illustrations/level_%02d/story_%02d_%s.png" % [ROOT, n, n, STEP_KINDS[clampi(step, 0, 2)]]


## Suara per gambar (opsional). Tanpa ekstensi.
static func piece_voice(level: int, step: int) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/level_%02d/vo_seq_%02d_%d" % [VOICE_ROOT, n, n, clampi(step, 0, 2) + 1]


static func general(name: String) -> String:
	return "%s/vo_seq_%s" % [VOICE_ROOT, name]


static func slot_voice(slot: int) -> String:
	return general(String(SLOT_VOICES[clampi(slot, 0, 2)]))
