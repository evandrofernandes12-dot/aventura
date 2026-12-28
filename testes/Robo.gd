extends Node
## Jogador-robô: joga do começo ao fim usando só os mesmos comandos do jogador.
## Uso: godot --headless --fixed-fps 60 -- robo=1 ir=vila heroi=nara   (sai com 0 se terminou, 1 se falhou)

var j: Jogo
var t: float = 0.0
var _rota: int = 0
var _pausa: float = 0.0
var _falou: float = 0.0
var _preso: float = 0.0
var _ant := Vector3.ZERO
var _tempo_real: int = Time.get_ticks_msec()
var _fez: Dictionary = {}
var _golpe: float = 0.0
var _mortes: int = 0
var _vivo: bool = true
var _livre_t: float = 0.0


func _ready() -> void:
	j = get_parent() as Jogo
	Controle.robo = true
	seed(int(j.arg("robo")))


func _erro(m: String) -> void:
	print("ROBO FALHOU: ", m, " | fase ", j.fase, " tempo ", snappedf(t, 0.1), " pos ", j.heroi.global_position)
	get_tree().quit(1)
	set_physics_process(false)


func _anda(p: Vector3) -> float:
	var d: Vector3 = p - j.heroi.global_position
	d.y = 0
	var v: Vector3 = d.normalized().rotated(Vector3.UP, -j.camera.giro)
	Controle.mover_toque = Vector2(v.x, v.z)
	return d.length()


func _clica(a: String) -> void:
	_fez[a] = int(_fez.get(a, 0)) + 1
	Controle.aperta(a)
	if a != "escudo":
		Controle.solta(a)


## Segue o caminho de terra até perto de `z`.
func _segue(z: float) -> void:
	var c: Array[Vector2] = Mundo.CAMINHO
	var h: Vector3 = j.heroi.global_position
	var alvo: Vector2 = c[c.size() - 1]
	for p in c:
		if p.y < h.z - 1.5:
			alvo = p
			break
	if h.z > 34.0 and h.z < 42.0: # contorna a torre do relógio
		alvo = Vector2(4.2, 33.5)
	if z > -900.0 and alvo.y < z:
		alvo.y = z
	_anda(Vector3(alvo.x, 0, alvo.y))


func _physics_process(dt: float) -> void:
	if j.heroi == null:
		return
	t += dt
	_pausa -= dt
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	if not is_finite(p.x + p.y + p.z) or p.y < Mundo.altura(p.x, p.z) - 2.0:
		return _erro("herói fora do mundo")
	if t > 260.0:
		return _erro("demorou demais")
	if h.vida <= 0 and _vivo:
		_mortes += 1
		if _mortes > 3:
			return _erro("morreu 4 vezes")
	_vivo = h.vida > 0
	Controle.mover_toque = Vector2.ZERO
	Controle.solta("escudo")
	if j.estado == "conversa":
		_falou += dt
		if fmod(_falou, 0.3) < dt:
			j.hud.avanca()
		return
	if not h.livre or not _vivo:
		return
	# preso? tenta pular
	if p.distance_to(_ant) < 0.02 and _pausa <= 0.0 and h.acao == "":
		_preso += dt
		if _preso > 1.0:
			_clica("pular")
			_preso = 0.0
	else:
		_preso = 0.0
	_ant = p
	match j.fase:
		Jogo.CONHECER:
			var o: Vector3 = j.aldeoes[0].position
			if _anda(o) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jogo.CACAR:
			_luta(dt)
		Jogo.FECHAR:
			if p.z > -60.0:
				_segue(-999.0)
			elif _anda(Vector3(Mundo.CIRCULO.x, 0, Mundo.CIRCULO.y)) < 3.0:
				Controle.mover_toque = Vector2.ZERO
				if h.is_on_floor() and _pausa <= 0.0 and h.acao == "":
					_clica("pular")
					_pausa = 1.4
				elif not h.is_on_floor() and h.velocity.y < 1.5 and h.acao == "":
					_clica("atacar")
		Jogo.LIVRE:
			_livre_t += dt
			if j.hud.objetivo != "" or j.mundo.fenda_chao != null:
				return _erro("fim incompleto")
			if _livre_t > 1.0:
				_fim()


func _luta(_dt: float) -> void:
	var h: Heroi = j.heroi
	var s: Sombra = j.mais_perto(h.global_position, 999.0)
	if s == null:
		return
	var d: float = h.global_position.distance_to(s.global_position)
	if h.global_position.z > 1.0:
		return _segue(-999.0)
	if d > 9.0:
		_anda(s.global_position)
		if _pausa <= 0.0:
			_pausa = 2.0
			_clica("rolar")
		return
	if h.tem_espada() and not _fez.has("espada%d" % s.indice): # começa cada luta lançando a espada
		if h.acao == "" and h.is_on_floor():
			_fez["espada%d" % s.indice] = 1
			_clica("lancar")
		return
	if s.estado == "arma": # defende uma vez, rola na outra
		if int(s.t * 1000.0) >= 0 and s.indice % 2 == 0:
			_clica("escudo")
		elif s.t > 0.4 and _pausa <= 0.0:
			_anda(h.global_position + (s.global_position - h.global_position).cross(Vector3.UP))
			_clica("rolar")
			_pausa = 0.4
		return
	if s.estado == "bote":
		if s.indice % 2 == 0:
			_clica("escudo")
		return
	if d > 5.0 and h.tem_espada() and _pausa <= 0.0:
		_clica("lancar")
		_pausa = 1.0
	elif d > 2.4:
		_anda(s.global_position)
	elif _pausa <= 0.0 and h.tem_espada():
		if s.estado == "tonta" and h.is_on_floor():
			_clica("pular")
			_pausa = 0.3
		else:
			_clica("atacar")
			_pausa = 0.2


func _fim() -> void:
	set_physics_process(false)
	for a: String in ["atacar", "pular", "rolar", "escudo", "lancar", "falar"]:
		if not _fez.has(a):
			return _erro("nunca usou " + a)
	var c := ConfigFile.new()
	c.load(Save.ARQUIVO)
	if int(c.get_value("jogo", "fase", -1)) != Jogo.LIVRE or int(c.get_value("jogo", "mortas", 0)) != 7:
		return _erro("progresso não foi salvo")
	print("ROBO TERMINOU ", j.heroi.quem, " em ", snappedf(t, 0.1), " s de jogo (", Time.get_ticks_msec() - _tempo_real, " ms), vida ", j.heroi.vida, ", quedas ", _mortes, ", usou ", _fez)
	get_tree().quit(0)
