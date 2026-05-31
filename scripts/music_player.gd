extends Node

var music_node: AudioStreamPlayer
var tween: Tween

func _ready():
	music_node = AudioStreamPlayer.new()
	add_child(music_node)
	music_node.stream = load("res://assets/audio/E. Gadd's Lab - Lofi (From Luigi's Mansion Dark Moon ) [320 kbps].mp3")
	music_node.bus = "Master"
	# Começa silenciado para fazer o Fade In no início do jogo
	music_node.volume_db = -80 
	play_music_with_fade(2.0) # Aparece em 2 segundos

func play_music_with_fade(duration: float = 2.0):
	if not music_node.playing:
		music_node.play()
	
	if tween: tween.kill() # Interrompe um fade anterior se houver
	tween = create_tween()
	
	# Vai do volume atual até 0 dB (volume normal)
	tween.tween_property(music_node, "volume_db", -15.0, duration).set_trans(Tween.TRANS_SINE)

func stop_music_with_fade(duration: float = 2.0):
	if tween: tween.kill()
	tween = create_tween()
	
	# Vai do volume atual até -80 dB (silêncio)
	tween.tween_property(music_node, "volume_db", -80.0, duration).set_trans(Tween.TRANS_SINE)
	
	# Quando o fade terminar, para o áudio de vez
	tween.finished.connect(func(): music_node.stop())
	
	
