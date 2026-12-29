extends Node
## Jogador-robô: joga do começo ao fim usando só os mesmos comandos do jogador.
## Uso: godot --headless --fixed-fps 60 -- robo=1 ir=vila heroi=nara   (sai com 0 se terminou, 1 se falhou)

var j: Jogo
static var t: float = 0.0 # continuam valendo depois do portal
var _rota: int = 0
var _pausa: float = 0.0
var _falou: float = 0.0
var _preso: float = 0.0
var _ant := Vector3.ZERO
static var _tempo_real: int = Time.get_ticks_msec()
static var _fez: Dictionary = {}
var _golpe: float = 0.0
static var _mortes: int = 0
var _vivo: bool = true
var _livre_t: float = 0.0
var _afasta: bool = false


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
		if j.arg("ir") == "menu" and is_instance_valid(j.menu) and not _fez.has("continuar"): # botão Continuar
			_fez["continuar"] = 1
			j.menu.jogar.emit(true)
		return
	t += dt
	_pausa -= dt
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	if not is_finite(p.x + p.y + p.z) or p.y < Mundo.altura(p.x, p.z) - 2.0 or p.y > 60.0:
		return _erro("herói fora do mundo")
	if t > 1100.0:
		return _erro("demorou demais")
	if h.vida <= 0 and _vivo:
		_mortes += 1
		if _mortes > 3:
			return _erro("morreu 4 vezes")
	_vivo = h.vida > 0
	Controle.mover_toque = Vector2.ZERO
	Controle.solta("escudo")
	if h.acao != "voa" and h.is_on_floor():
		Controle.solta("pular")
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
			if j.mundo.fenda_chao != null or _livre_t > 15.0:
				return _erro("fim da parte 1 incompleto")
			if j.mundo.portal("norte") != null and _livre_t > 0.5:
				_anda(j.mundo.portal("norte").position)
		Jogo.CHEGAR, Jogo.CHEGAR_VALE:
			if _anda(j.aldeoes[0].position) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jogo.RUNAS:
			_busca_runa()
		Jogo.GIGANTE:
			_gigante()
		Jogo.FIM:
			_livre_t += dt
			if _livre_t > 20.0:
				return _erro("portal do Vale não abriu")
			var pv: Node3D = j.mundo.portal("vale")
			if pv != null:
				if h.global_position.z > -30.0 and Mundo.regiao == 1: # jogador antigo: volta da aldeia até a arena
					_livre_t = 0.0
				if h.global_position.z > Mundo.riacho(0) - 9.5:
					_gigante()
				else:
					_anda(pv.position)
		Jogo.OVOS:
			var s: Sombra = j.mais_perto(p, 9.0)
			if h.global_position.z > 17.0 and j.cacos < 3:
				_segue(-999.0)
			elif s != null and h.global_position.z < 16.0:
				_luta(dt)
			else:
				_anda(j.meta())
		Jogo.MURO:
			if h.montaria == null:
				if _anda(j.trovoada.global_position) < 3.2 and _pausa <= 0.0:
					Controle.mover_toque = Vector2.ZERO
					_fez["montar"] = 1
					_clica("falar")
					_pausa = 0.5
			else:
				_segue(-999.0)
				if p.z < Vale.MURO_Z + 9.0 and _pausa <= 0.0:
					_clica("atacar")
					_pausa = 1.5
		Jogo.REX:
			if h.montaria != null:
				_clica("pular")
			else:
				_rex()
		Jogo.FIM_VALE:
			_livre_t += dt
			var pd: Node3D = j.mundo.portal("deserto")
			if _livre_t > 25.0:
				return _erro("portal do deserto não abriu")
			if pd != null:
				if p.z > -40.0: # jogador antigo: volta do acampamento até a arena
					_livre_t = 0.0
				if p.z > Mundo.riacho(p.x) - 6.0:
					_gigante()
				else:
					_anda(pd.position)
		Jogo.CHEGAR_DESERTO:
			if _anda(j.aldeoes[0].position) < 2.4:
				Controle.mover_toque = Vector2.ZERO
				if _pausa <= 0.0:
					_clica("falar")
					_pausa = 0.5
		Jogo.ESPELHOS:
			_espelhos(dt)
		Jogo.TEMPLO:
			_avenida()
		Jogo.FIM_DESERTO:
			_livre_t += dt
			if j.hud.objetivo != "":
				return _erro("fim incompleto")
			if _livre_t > 1.0:
				_fim()


func _espelhos(dt: float) -> void:
	var p: Vector3 = j.heroi.global_position
	var e: Espelho = j.imperio.atual()
	if e == null:
		return
	if p.z > 17.0:
		return _segue(-999.0)
	if j.mais_perto(p, 9.0) != null:
		return _luta(dt)
	if _anda(e.position) < 2.9:
		Controle.mover_toque = Vector2.ZERO
		if _pausa <= 0.0 and j.perto_de == e:
			_fez["girar"] = 1
			_clica("falar")
			_pausa = 0.6


func _avenida() -> void:
	var p: Vector3 = j.heroi.global_position
	if p.z < -54.6:
		return _naja()
	if p.z > -31.0:
		return _segue(-999.0)
	for b in j.imperio.bolas:
		if p.z > b.position.z + 2.0 and p.z < b.position.z + 3.4:
			var rel: float = (b.position.x - p.x) * b.sentido # negativo: ainda vem vindo
			if b.visible and rel > -b.rapidez * 1.1 - 2.0 and rel < 2.4:
				return # espera a bola passar
	_anda(Vector3(0, 0, p.z - 4.0))


func _naja() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var n: Naja = j.chefe as Naja
	if not is_instance_valid(n) or not n.viva():
		return
	var foge: Vector3 = p - n.global_position
	foge.y = 0
	var d: float = foge.length()
	var volta: Vector3 = foge.cross(Vector3.UP).normalized() * 3.0
	if Vector2(p.x, p.z).distance_to(Mundo.CIRCULO) > 11.0: # não encosta na beirada
		volta += (Vector3(Mundo.CIRCULO.x, 0, Mundo.CIRCULO.y) - p) * 0.4
	match n.estado:
		"dorme":
			_anda(n.global_position)
		"tonta":
			if d > 2.6:
				_anda(n.global_position)
			elif _pausa <= 0.0:
				_clica("atacar")
				_pausa = 0.2
		"nada", "aviso":
			_anda(p + volta)
			if n.estado == "aviso" and d < 4.0 and _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.7
		"bote":
			_anda(p + volta)
			if n.t > 0.42 and _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.7
		"mira", "cospe":
			_clica("escudo")
		"ergue":
			if d > 8.0:
				_anda(n.global_position)


func _busca_runa() -> void:
	var h: Heroi = j.heroi
	var m: Vector3 = j.meta()
	var s: Sombra = j.mais_perto(h.global_position, 8.0)
	if s != null and h.is_on_floor() and h.global_position.y < m.y - 3.0:
		_luta(0.0)
		return
	var d := Vector2(m.x - h.global_position.x, m.z - h.global_position.z).length()
	if h.global_position.z > 22.0:
		return _segue(-999.0)
	var baixo: bool = h.is_on_floor() and h.global_position.y < m.y - 2.5
	if baixo and d < 5.5:
		_afasta = true
	if _afasta and baixo and d < 7.0: # embaixo da ilha: sai para o lado do meio do campo antes de voar
		_anda(h.global_position + Vector3(-signf(m.x), 0, 0.35))
		return
	_afasta = false
	_voa_para(m, d < 10.0 and h.folego > 3.0)


func _voa_para(m: Vector3, sai: bool) -> void:
	var h: Heroi = j.heroi
	var d: float = _anda(m)
	if h.is_on_floor():
		if sai and h.acao == "":
			_fez["voar"] = 1
			Controle.aperta("pular")
		elif d < 9.0 and not sai:
			Controle.mover_toque = Vector2.ZERO
	elif h.acao == "" and h.velocity.y < 1.0 and h.folego > 0.3:
		Controle.solta("pular")
		Controle.aperta("pular")
	elif h.acao == "voa":
		if h.global_position.y < m.y + 0.4 and d > 4.2:
			Controle.mover_toque *= 0.1 # sobe antes de chegar na beirada
		if h.global_position.y > m.y + 0.9:
			Controle.solta("pular")
		elif not Controle.segurando("pular"):
			Controle.aperta("pular")


func _rex() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	if p.z > Mundo.riacho(p.x) - 6.0:
		return _gigante()
	var r: Rex = j.chefe as Rex
	if not r.viva():
		return
	var d: float = p.distance_to(r.global_position)
	var foge: Vector3 = p - r.global_position
	for n in j.get_children():
		if n is Pedregulho and n.visible and n.global_position.distance_to(p) < 2.2 and _pausa <= 0.0:
			_anda(p + (p - n.global_position) + Vector3(0.1, 0, 0))
			_clica("rolar")
			_pausa = 0.5
			return
	match r.estado:
		"dorme":
			_anda(r.global_position)
		"tonta":
			if d > 3.2:
				_anda(r.global_position)
			elif _pausa <= 0.0:
				_clica("atacar")
				_pausa = 0.2
		"mira", "corre":
			_anda(p + foge.cross(Vector3.UP) * (1.0 if Vector2(p.x, p.z + 68.0).length() < 11.0 else -1.0))
			if r.estado == "corre" and d < 7.0 and _pausa <= 0.0:
				_clica("rolar")
				_pausa = 0.6
		"morde", "cauda":
			_anda(p + foge)
			if _pausa <= 0.0 and h.is_on_floor():
				_clica("rolar" if r.estado == "morde" else "pular")
				_pausa = 0.7
		_:
			if d > 9.0:
				_anda(r.global_position)
			elif d < 6.0:
				_anda(p + foge)


func _gigante() -> void:
	var h: Heroi = j.heroi
	var p: Vector3 = h.global_position
	var beira: float = Mundo.riacho(p.x)
	if p.z > beira - 9.5:
		if p.z > beira + 9.8 or (not h.is_on_floor() and p.z > beira + 9.0 and h.acao == ""):
			if absf(p.x) > 3.0 or p.z > beira + 14.0:
				_segue(-999.0)
			else:
				_anda(Vector3(0, 0, beira + 8.0))
			return
		if h.is_on_floor():
			_fez["voar"] = 1
			Controle.aperta("pular")
		elif h.acao == "" and h.velocity.y < 1.0 and h.folego > 0.3:
			Controle.solta("pular")
			Controle.aperta("pular")
		_anda(Vector3(0, 0, -50 if Mundo.regiao == 1 else -58))
		return
	var g: Gigante = j.chefe as Gigante
	if g == null or not is_instance_valid(g) or not g.viva():
		return
	var d: float = p.distance_to(g.global_position)
	if g.estado == "dorme" or g.estado == "acorda":
		if d > 6.0:
			_anda(g.global_position)
		return
	if g._onda > 0.0 and h.is_on_floor(): # pula a onda
		var o: float = Vector2(p.x - g._onda_centro.x, p.z - g._onda_centro.z).length() - g._onda
		if o > 0.0 and o < 2.0:
			_clica("pular")
			return
	for n in j.get_children():
		if n is Gelo and (n as Gelo).global_position.distance_to(p) < 6.0 and h.acao == "":
			_clica("escudo")
			return
	if g.aberto():
		if d > 3.0:
			_anda(g.global_position)
		elif _pausa <= 0.0:
			_clica("atacar")
			_pausa = 0.2
	elif g.estado == "varre" and d < 5.5 and _pausa <= 0.0 and h.is_on_floor():
		_anda(p + (p - g.global_position))
		_clica("rolar")
		_pausa = 0.6
	elif d < 5.2:
		_anda(p + (p - g.global_position))
	elif d > 9.0:
		_anda(g.global_position)


func _luta(_dt: float) -> void:
	var h: Heroi = j.heroi
	var s: Sombra = j.mais_perto(h.global_position, 999.0)
	if s == null:
		return
	var d: float = h.global_position.distance_to(s.global_position)
	if Mundo.regiao == 0 and h.global_position.z > 1.0:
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
	for a: String in (["atacar", "pular", "rolar", "escudo", "lancar", "falar", "voar", "montar", "girar"] if j.arg("ir") == "vila" else (["continuar"] if j.arg("ir") == "menu" else (["girar"] if j.arg("ir") == "deserto" else ["voar", "montar", "girar"]))):
		if not _fez.has(a):
			return _erro("nunca usou " + a)
	var c := ConfigFile.new()
	c.load(Save.ARQUIVO)
	if int(c.get_value("jogo", "fase", -1)) != Jogo.FIM_DESERTO or (int(c.get_value("jogo", "ovos", 0)) != 7 and j.arg("ir") != "deserto") or int(c.get_value("jogo", "regiao", 0)) != 3 or int(c.get_value("jogo", "espelhos", 0)) != 3:
		return _erro("progresso não foi salvo")
	print("ROBO TERMINOU ", j.heroi.quem, " em ", snappedf(t, 0.1), " s de jogo (", Time.get_ticks_msec() - _tempo_real, " ms), vida ", j.heroi.vida, ", quedas ", _mortes, ", usou ", _fez)
	get_tree().quit(0)
