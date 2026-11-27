extends RefCounted
## Teks layar untuk setiap rekaman suara (voice-over).
## Ini SATU-SATUNYA tempat teks yang menyertai suara. Setiap kali sebuah voice diputar,
## AudioManager mengirim sinyal voice_started(key) dan layar menampilkan teks key itu dari sini,
## sehingga yang terbaca selalu sama dengan yang terdengar.
##
## >>> Bila isi rekaman berbeda dengan teks di bawah, cukup ubah teksnya di sini. <<<
## Key tanpa rekaman (mis. vo_try_again) tetap punya teks; teks tampil walau suaranya belum ada.

const TEXT := {
	# Menu utama
	"vo_welcome": "Halo! Selamat datang di Emotion Match!",
	"vo_start_game": "Ayo, kita mulai bermain!",
	"vo_learning_menu": "Pilih emosi yang ingin kamu pelajari!",
	"vo_goodbye": "Sampai jumpa lagi ya!",
	# Instruksi misi
	"vo_guess_expression": "Tebak emosi dari ekspresi wajahnya!",
	"vo_question_emotion": "Emosi apa yang sedang ditunjukkan anak ini?",
	"vo_how_feel": "Bagaimana perasaan anak ini?",
	"vo_match_emotion": "Cocokkan gambar dengan perasaannya!",
	"vo_drag_line": "Tarik garis ke perasaan yang cocok!",
	"vo_recognize_situation": "Kenali situasinya, lalu pilih perasaannya!",
	"vo_choose_answer": "Pilih jawabanmu ya!",
	# Umpan balik
	"vo_correct": "Yay, kamu berhasil!",
	"vo_try_again": "Yuk, coba lagi! Kamu pasti bisa.",
	"vo_continue": "Ayo, kita lanjut!",
	"vo_star_reward": "Kamu mendapat bintang!",
	# Narasi situasi (Kenali Situasi) = pertanyaan yang tampil di layar
	"vo_situation_happy": "Menurutmu, anak ini sedang merasa apa?",
	"vo_situation_sad": "Menurutmu, bagaimana perasaan anak ini?",
	"vo_situation_angry": "Bagaimana perasaan anak ketika mainannya diambil?",
	"vo_situation_scared": "Bagaimana perasaan anak ketika mendengar suara petir yang keras?",
	"vo_situation_surprised": "Bagaimana perasaan anak ketika mendapat kejutan?",
	# Urutkan Ceritanya
	"vo_seq_instruction": "Susun gambarnya sesuai urutan cerita!",
	"vo_seq_hint": "Mana yang terjadi lebih dulu?",
	"vo_seq_first": "Pertama",
	"vo_seq_then": "Lalu",
	"vo_seq_last": "Terakhir",
	"vo_seq_correct": "Yay, urutan ceritanya benar!",
	"vo_seq_wrong": "Yuk, coba susun lagi. Mana yang terjadi lebih dulu?",
	# Tirukan Ekspresi (teks layar; samakan dengan isi rekaman vo_mimic_* bila berbeda)
	"vo_mimic_prompt": "Bisakah kamu membuat wajah seperti ini?",
	"vo_mimic_praise": "Bagus sekali! Kamu pandai menirukan!",
	"vo_mimic_done": "Hebat! Kamu sudah menirukan semua emosi!",
	# Ending
	"vo_all_complete": "Kamu sudah menyelesaikan semua aktivitas dan mengenal lima emosi!",
	"vo_play_again": "Ayo, kita main lagi!",
}


## Teks pesan yang tidak punya rekaman (sengaja tanpa suara). Tetap dikelola di satu tempat ini.
const MIMIC_TEXT := {
	"ready": "Dekatkan wajahmu ke kamera ya!",
	"no_camera": "Ayo tirukan! Kalau sudah, tekan Selesai.",
	"loading": "Menyiapkan kamera... tunggu sebentar ya!",
	"denied": "Kamera belum diizinkan. Kita main tanpa kamera ya!",
	"error": "Kamera tidak bisa dipakai. Kita main tanpa kamera!",
	"no_face": "Wajahmu belum terlihat. Dekatkan ke kamera ya!",
	"try": "Ayo tirukan wajahnya! Coba lebih besar lagi!",
	"almost": "Hampir! Sedikit lagi ya!",
	"good": "Bagus! Tahan sebentar ya!",
	"privacy": "Kamera hanya dipakai di sini. Tidak ada foto/video disimpan.",
}


static func mimic(key: String) -> String:
	return String(MIMIC_TEXT.get(key, ""))


## Teks untuk key suara atau path (res://.../vo_xxx). Kosong bila tidak ada teks untuknya.
static func of(key: String) -> String:
	var k := key.get_file().get_basename()
	return String(TEXT.get(k, ""))


static func has(key: String) -> bool:
	return TEXT.has(key.get_file().get_basename())
