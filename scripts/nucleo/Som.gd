extends Node
## Efeitos e música (arquivos criados por ferramentas/gera_sons.py). No iPhone o som só começa depois do primeiro toque.

const VOZES: int = 10
var _vozes: Array[AudioStreamPlayer] = []
var _vez: int = 0
var _sons: Dictionary = {}
var _calma: AudioStreamPlayer
var _luta: AudioStreamPlayer
var _tensao: float = 0.0
var tensao_alvo: float = 0.0
var _volume_musica: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOZES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_vozes.append(p)
	_calma = _musica("musica_vila")
	_luta = _musica("musica_luta")


func _musica(nome: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	var s := load("res://assets/sons/%s.wav" % nome) as AudioStreamWAV
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.data.size() / 2)
	p.stream = s
	p.set_meta("nome", nome)
	p.volume_db = -60.0
	add_child(p)
	return p


## Troca o par de músicas (passeio e luta) quando muda de lugar.
func lugar(calma: String, luta: String) -> void:
	var tocando: bool = _calma.playing
	if (_calma.get_meta("nome") as String) != calma:
		_calma.queue_free()
		_calma = _musica(calma)
		if tocando:
			_calma.play()
	if (_luta.get_meta("nome") as String) != luta:
		_luta.queue_free()
		_luta = _musica(luta)
		if tocando:
			_luta.play()


func comeca_musica() -> void:
	if not _calma.playing:
		_calma.play()
		_luta.play()
	_volume_musica = 1.0


func toca(nome: String, volume_db: float = 0.0, tom: float = 1.0) -> void:
	if not _sons.has(nome):
		_sons[nome] = load("res://assets/sons/%s.wav" % nome)
	var p: AudioStreamPlayer = _vozes[_vez]
	_vez = (_vez + 1) % VOZES
	p.stream = _sons[nome] as AudioStream
	p.volume_db = volume_db - 4.0
	p.pitch_scale = tom * randf_range(0.95, 1.05)
	p.play()


func _process(delta: float) -> void:
	_tensao = move_toward(_tensao, tensao_alvo, delta * 0.7)
	_calma.volume_db = linear_to_db(maxf(_volume_musica * (1.0 - _tensao * 0.75) * 0.5, 0.001))
	_luta.volume_db = linear_to_db(maxf(_volume_musica * _tensao * 0.55, 0.001))
