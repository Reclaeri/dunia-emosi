"""
Generator voice-over Emotion Match (30 file MP3, suara perempuan Indonesia).

Cara pakai (di komputer kamu, perlu internet):
    pip install edge-tts
    python generate_voice.py <path ke folder project Godot>
Contoh:
    python generate_voice.py "D:/Projects/emotion-match"

File disimpan ke res://audio/voice/<folder>/<nama>.mp3 sesuai struktur project.
File yang sudah ada dilewati; tambahkan --overwrite untuk menimpa.
"""
import asyncio
import sys
from pathlib import Path

import edge_tts

VOICE = "id-ID-GadisNeural"   # suara perempuan Indonesia
RATE = "-8%"                  # sedikit lebih pelan untuk anak 3-6 tahun
PITCH = "+4Hz"                # sedikit lebih ceria

LINES = {
    "main_menu": {
        "vo_welcome": "Halo, teman-teman! Selamat datang di Emotion Match!",
        "vo_start_game": "Yuk, kita belajar mengenal berbagai perasaan!",
        "vo_learning_menu": "Ayo pilih emosi yang ingin kamu pelajari!",
        "vo_goodbye": "Sampai jumpa lagi, teman-teman!",
    },
    "emotion_learning": {
        "vo_happy_name": "Senang!",
        "vo_happy_desc": "Senang adalah perasaan bahagia ketika kita mendapatkan sesuatu yang menyenangkan.",
        "vo_sad_name": "Sedih!",
        "vo_sad_desc": "Sedih adalah perasaan saat kita kehilangan sesuatu atau mengalami hal yang tidak menyenangkan.",
        "vo_angry_name": "Marah!",
        "vo_angry_desc": "Marah adalah perasaan ketika sesuatu membuat kita kesal.",
        "vo_scared_name": "Takut!",
        "vo_scared_desc": "Takut adalah perasaan ketika kita merasa khawatir terhadap sesuatu.",
        "vo_surprised_name": "Terkejut!",
        "vo_surprised_desc": "Terkejut adalah perasaan ketika terjadi sesuatu yang tidak kita duga.",
    },
    "gameplay": {
        "vo_guess_expression": "Yuk, tebak ekspresi wajah ini!",
        "vo_match_emotion": "Ayo, cocokkan gambar dengan emosi yang tepat!",
        "vo_recognize_situation": "Perhatikan gambar berikut!",
        "vo_question_emotion": "Menurutmu, anak ini sedang merasa apa?",
        "vo_choose_answer": "Pilih jawaban yang menurutmu benar, ya!",
        "vo_try_again": "Belum tepat, yuk coba lagi!",
        "vo_correct": "Hebat! Jawabanmu benar!",
        "vo_continue": "Bagus sekali! Yuk lanjut ke level berikutnya!",
    },
    "situation": {
        "vo_situation_happy": "Wah, anak ini mendapatkan hadiah! Menurutmu, bagaimana perasaannya?",
        "vo_situation_sad": "Oh tidak! Anak ini kehilangan mainan kesayangannya. Bagaimana perasaannya?",
        "vo_situation_angry": "Mainan anak ini diambil oleh temannya. Bagaimana perasaannya?",
        "vo_situation_scared": "Anak ini mendengar suara petir yang sangat keras. Bagaimana perasaannya?",
        "vo_situation_surprised": "Wah! Anak ini mendapatkan kejutan! Bagaimana perasaannya?",
    },
    "ending": {
        "vo_star_reward": "Yeay! Kamu mendapatkan bintang!",
        "vo_all_complete": "Wah, hebat sekali! Kamu sudah mengenal lima emosi!",
        "vo_play_again": "Ayo bermain lagi dan belajar bersama!",
    },
}


async def main() -> None:
    if len(sys.argv) < 2:
        print(__doc__)
        return
    root = Path(sys.argv[1]) / "audio" / "voice"
    overwrite = "--overwrite" in sys.argv
    done = skipped = 0
    for folder, items in LINES.items():
        out_dir = root / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        for name, text in items.items():
            target = out_dir / f"{name}.mp3"
            if target.exists() and not overwrite:
                skipped += 1
                continue
            await edge_tts.Communicate(text, VOICE, rate=RATE, pitch=PITCH).save(str(target))
            print("OK ", target)
            done += 1
    print(f"Selesai: {done} dibuat, {skipped} dilewati.")


asyncio.run(main())
