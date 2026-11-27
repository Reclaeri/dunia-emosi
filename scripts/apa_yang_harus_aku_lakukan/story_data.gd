extends RefCounted
## Data lima cerita "Apa yang Harus Aku Lakukan?".
## Semua konten (narasi, pertanyaan, pilihan, jawaban benar) dan path asset/audio
## diambil dari sini berdasarkan nomor level (0..4), jadi gameplay cukup satu script.

## Indeks aktivitas ini pada SaveManager (aktivitas ke-4 di Belajar Mandiri).
const ACTIVITY := 3
const COUNT := 5

const ROOT := "res://assets/apa_yang_harus_aku_lakukan"
const VOICE_ROOT := "res://audio/voice/story"

const STORIES := [
	{
		"title": "Menara Balok Budi",
		"color": Color("#FFC94A"),
		"narration": "Hari ini, Budi sedang bermain balok bersama Nina. Wah, tidak sengaja menara balok Budi roboh! Budi terlihat sedih.",
		"question": "Menurutmu, apa yang sebaiknya Nina lakukan?",
		"choices": [
			"Membantu Budi membangun menaranya kembali.",
			"Menertawakan Budi karena menaranya roboh.",
			"Meninggalkan Budi sendirian.",
		],
		"correct": 0,
		"solution": "Nina membantu Budi menyusun kembali balok-baloknya. Budi senang dan mereka bermain lagi.",
	},
	{
		"title": "Mainan Bersama",
		"color": Color("#69A9F5"),
		"narration": "Wah, dua teman ini ingin bermain dengan mobil-mobilan yang sama. Mereka jadi berebut mainan. Yuk, kita bantu mereka!",
		"question": "Menurutmu, bagaimana supaya mereka bisa bermain bersama dengan senang?",
		"choices": [
			"Mau bergantian menggunakan mainan.",
			"Merebut mainan dari temannya.",
			"Tidak mau berbagi mainan.",
		],
		"correct": 0,
		"solution": "Kedua anak bermain mobil-mobilan secara bergantian. Mereka tersenyum senang.",
	},
	{
		"title": "Rani Takut Petir",
		"color": Color("#B58BEA"),
		"narration": "Rani sedang bermain di kamarnya. Tiba-tiba, terdengar suara petir yang keras! Rani merasa takut.",
		"question": "Menurutmu, apa yang bisa membantu Rani merasa lebih tenang?",
		"choices": [
			"Membiarkan Rani sendirian.",
			"Menemani dan menenangkan Rani.",
			"Menertawakan Rani yang sedang takut.",
		],
		"correct": 1,
		"solution": "Rani ditemani orang terdekatnya. Rani jadi lebih tenang dan merasa aman.",
	},
	{
		"title": "Teman Baru",
		"color": Color("#FF9991"),
		"narration": "Hari ini Dika datang ke sekolah baru. Dika belum punya teman dan masih malu untuk bermain. Untungnya, ada Sasa yang baik hati!",
		"question": "Menurutmu, bagaimana cara Sasa membuat Dika merasa senang?",
		"choices": [
			"Mengajak Dika bermain bersama.",
			"Membiarkan Dika duduk sendirian.",
			"Mengabaikan Dika dan bermain sendiri.",
		],
		"correct": 0,
		"solution": "Sasa mengajak Dika bermain bersama teman-teman lainnya. Dika senang dan mulai nyaman di sekolah barunya.",
	},
	{
		"title": "Hadiah untuk Ibu",
		"color": Color("#91D65B"),
		"narration": "Aldi ingin memberikan hadiah spesial untuk ibunya. Dengan penuh semangat, Aldi membuat hadiah sendiri. Wah, kira-kira apa yang akan terjadi?",
		"question": "Bagaimana cara Aldi menunjukkan rasa sayangnya kepada Ibu?",
		"choices": [
			"Memberikan hadiah buatan sendiri kepada Ibu.",
			"Menyembunyikan hadiah dan tidak memberikannya.",
			"Membuang hadiah yang sudah dibuat.",
		],
		"correct": 0,
		"solution": "Aldi memberikan hadiah buatannya. Ibu tersenyum bahagia dan mereka berpelukan.",
	},
]

const CHOICE_LETTERS := ["A", "B", "C"]
const CHOICE_COLORS := [Color("#91D65B"), Color("#FF9991"), Color("#B58BEA")]

const CORRECT_TEXT := "Hebat! Kamu memilih tindakan yang baik!"
const WRONG_TEXT := "Yuk, coba pikirkan lagi. Apa yang bisa membantu teman kita?"
const ALL_DONE_TEXT := "Wah, hebat sekali! Kamu sudah membantu semua teman memilih tindakan yang baik!"


static func story(level: int) -> Dictionary:
	return STORIES[clampi(level, 0, COUNT - 1)]


static func title(level: int) -> String:
	return String(story(level)["title"])


static func color(level: int) -> Color:
	return story(level)["color"]


static func correct_index(level: int) -> int:
	return int(story(level)["correct"])


static func problem_image(level: int) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/illustrations/level_%02d/story_%02d_problem.png" % [ROOT, n, n]


static func solution_image(level: int) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/illustrations/level_%02d/story_%02d_solution.png" % [ROOT, n, n]


static func thumbnail(level: int) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/thumbnails/thumb_story_%02d.png" % [ROOT, n]


## part: "intro", "question", "a", "b", atau "c". Tanpa ekstensi (AudioManager mencari .ogg/.mp3/.wav).
static func voice(level: int, part: String) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/level_%02d/vo_story_%02d_%s" % [VOICE_ROOT, n, n, part]


static func choice_voice(level: int, choice: int) -> String:
	return voice(level, String(["a", "b", "c"][clampi(choice, 0, 2)]))


## Gambar pilihan (opsional). Bila file ada, kartu pilihan menampilkan gambar di samping kalimat.
## Nama file: assets/apa_yang_harus_aku_lakukan/choices/story_01_a.png ... story_05_c.png
## (a/b/c = urutan di daftar "choices" pada STORIES, BUKAN posisi tampil karena posisi diacak).
static func choice_image(level: int, choice: int) -> String:
	var n := clampi(level, 0, COUNT - 1) + 1
	return "%s/choices/story_%02d_%s.png" % [ROOT, n, String(["a", "b", "c"][clampi(choice, 0, 2)])]
