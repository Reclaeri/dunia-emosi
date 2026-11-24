"""Generate the Indonesian Emotion Match voice-over files with Edge TTS.

This creates real MP3 recordings; it does not create empty placeholders.
Run from the project root after installing edge-tts:
    python -m pip install edge-tts
    python tools/generate_voiceover.py
"""

from pathlib import Path
import asyncio

import edge_tts


ROOT = Path(__file__).resolve().parents[1]
VOICE = "id-ID-GadisNeural"
RATE = "-5%"

LINES = {
    "audio/voice/main_menu/vo_welcome.mp3": "Halo, teman-teman! Selamat datang di Emotion Match!",
    "audio/voice/main_menu/vo_start_game.mp3": "Yuk, kita belajar mengenal berbagai perasaan!",
    "audio/voice/main_menu/vo_learning_menu.mp3": "Ayo pilih emosi yang ingin kamu pelajari!",
    "audio/voice/main_menu/vo_goodbye.mp3": "Sampai jumpa lagi, teman-teman!",
    "audio/voice/emotion_learning/vo_happy_name.mp3": "Senang!",
    "audio/voice/emotion_learning/vo_happy_desc.mp3": "Senang adalah perasaan bahagia ketika kita mendapatkan sesuatu yang menyenangkan.",
    "audio/voice/emotion_learning/vo_sad_name.mp3": "Sedih!",
    "audio/voice/emotion_learning/vo_sad_desc.mp3": "Sedih adalah perasaan saat kita kehilangan sesuatu atau mengalami hal yang tidak menyenangkan.",
    "audio/voice/emotion_learning/vo_angry_name.mp3": "Marah!",
    "audio/voice/emotion_learning/vo_angry_desc.mp3": "Marah adalah perasaan ketika sesuatu membuat kita kesal.",
    "audio/voice/emotion_learning/vo_scared_name.mp3": "Takut!",
    "audio/voice/emotion_learning/vo_scared_desc.mp3": "Takut adalah perasaan ketika kita merasa khawatir terhadap sesuatu.",
    "audio/voice/emotion_learning/vo_surprised_name.mp3": "Terkejut!",
    "audio/voice/emotion_learning/vo_surprised_desc.mp3": "Terkejut adalah perasaan ketika terjadi sesuatu yang tidak kita duga.",
    "audio/voice/gameplay/vo_guess_expression.mp3": "Yuk, tebak ekspresi wajah ini!",
    "audio/voice/gameplay/vo_match_emotion.mp3": "Ayo, cocokkan gambar dengan emosi yang tepat!",
    "audio/voice/gameplay/vo_recognize_situation.mp3": "Perhatikan gambar berikut!",
    "audio/voice/gameplay/vo_question_emotion.mp3": "Menurutmu, anak ini sedang merasa apa?",
    "audio/voice/gameplay/vo_choose_answer.mp3": "Pilih jawaban yang menurutmu benar, ya!",
    "audio/voice/gameplay/vo_try_again.mp3": "Belum tepat, yuk coba lagi!",
    "audio/voice/gameplay/vo_correct.mp3": "Hebat! Jawabanmu benar!",
    "audio/voice/gameplay/vo_continue.mp3": "Bagus sekali! Yuk lanjut ke level berikutnya!",
    "audio/voice/gameplay/vo_how_feel.mp3": "Bagaimana perasaan anak ini?",
    "audio/voice/gameplay/vo_drag_line.mp3": "Tarik garis dari gambar ke perasaan yang cocok!",
    "audio/voice/situation/vo_situation_happy.mp3": "Wah, anak ini mendapatkan hadiah! Menurutmu, bagaimana perasaannya?",
    "audio/voice/situation/vo_situation_sad.mp3": "Oh tidak! Anak ini kehilangan mainan kesayangannya. Bagaimana perasaannya?",
    "audio/voice/situation/vo_situation_angry.mp3": "Mainan anak ini diambil oleh temannya. Bagaimana perasaannya?",
    "audio/voice/situation/vo_situation_scared.mp3": "Anak ini mendengar suara petir yang sangat keras. Bagaimana perasaannya?",
    "audio/voice/situation/vo_situation_surprised.mp3": "Wah! Anak ini mendapatkan kejutan! Bagaimana perasaannya?",
    "audio/voice/ending/vo_star_reward.mp3": "Yeay! Kamu mendapatkan bintang!",
    "audio/voice/ending/vo_all_complete.mp3": "Wah, hebat sekali! Kamu sudah mengenal lima emosi!",
    "audio/voice/ending/vo_play_again.mp3": "Ayo bermain lagi dan belajar bersama!",
}


async def generate() -> None:
    for relative_path, text in LINES.items():
        output = ROOT / relative_path
        output.parent.mkdir(parents=True, exist_ok=True)
        communicate = edge_tts.Communicate(text, VOICE, rate=RATE)
        await communicate.save(str(output))
        print(f"Generated {relative_path}")


if __name__ == "__main__":
    asyncio.run(generate())
