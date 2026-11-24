Tambahkan file voice-over asli (MP3, OGG, atau WAV) ke subfolder yang sesuai.
Jangan membuat file kosong sebagai pengganti rekaman.

voice/main_menu/
- vo_welcome.mp3
- vo_start_game.mp3
- vo_learning_menu.mp3
- vo_goodbye.mp3

voice/emotion_learning/
- vo_happy_name.mp3, vo_happy_desc.mp3
- vo_sad_name.mp3, vo_sad_desc.mp3
- vo_angry_name.mp3, vo_angry_desc.mp3
- vo_scared_name.mp3, vo_scared_desc.mp3
- vo_surprised_name.mp3, vo_surprised_desc.mp3

voice/gameplay/
- vo_guess_expression.mp3
- vo_match_emotion.mp3
- vo_recognize_situation.mp3
- vo_question_emotion.mp3
- vo_choose_answer.mp3
- vo_try_again.mp3
- vo_correct.mp3
- vo_continue.mp3
- vo_how_feel.mp3        (Tebak Emosi; bila belum ada, memakai vo_question_emotion)
- vo_drag_line.mp3      (Cocokkan Emosi; bila belum ada, memakai vo_match_emotion)

voice/situation/
- vo_situation_happy.mp3
- vo_situation_sad.mp3
- vo_situation_angry.mp3
- vo_situation_scared.mp3
- vo_situation_surprised.mp3

voice/ending/
- vo_star_reward.mp3
- vo_all_complete.mp3
- vo_play_again.mp3

AudioManager menggunakan bus AudioServer terpisah bernama BGM, SFX, dan Voice
(semuanya dikirim ke Master). Jika file belum tersedia, game tetap berjalan dan
pemanggilan audio dilewati tanpa error. Volume Voice dapat diatur terpisah dari
Musik dan Efek Suara melalui halaman Pengaturan.

Audio gameplay yang digunakan project:
bgm/bgm_main_menu.mp3
sfx/sfx_button_click.mp3
sfx/sfx_page_transition.mp3
sfx/sfx_correct_answer.mp3
sfx/sfx_wrong_answer.mp3
