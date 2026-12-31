class_name Naja
extends Sombra
## Naja do Sol Parado: mergulha na areia, brota embaixo do herói e tenta hipnotizar. O escudo devolve o olhar;
## quando erra o bote, fica com a cabeça presa na areia.

const N: int = 18
const COURO := Color(0.96, 0.7, 0.26)
var _base := Vector3.ZERO
var _cabeca := Vector3.ZERO # onde a cabeça está, em metros do mundo
var _alvo := Vector3.ZERO
var _segs: Array[Node3D] = []
var _boca := Node3D.new()
var _monte: MeshInstance3D
var _fora: float = 0.0 # 0 = debaixo da areia, 1 = erguida
var _ultimo: String = ""
var _presa: float = 2.4
var _tiros: int = 0


func _ready() -> void:
	tamanho = 2.2
	vida = Nivel.chefe(30)
	vida_max = vida
	nome_chefe = "NAJA DO SOL PARADO"
	casa = global_position
	_base = casa
	_cabeca = casa - Vector3(0, 3, 0)
	estado = "dorme" if jogo.fase < Jogo.TEMPLO else "espera"
	add_child(_corpo)
	_corpo.top_level = true
	_corpo.global_transform = Transform3D.IDENTITY
	for i in N: # pescoço, do chão até a cabeça
		var s := Node3D.new()
		_corpo.add_child(s)
		_segs.append(s)
		var r: float = lerpf(0.95, 0.52, i / float(N - 1))
		var f := Forma.new()
		var cor: Color = COURO if i % 4 < 2 else Deserto.TURQUESA
		f.bola(r, Vector3.ZERO, cor, Vector3(1.0, 1.0, 0.85))
		f.bola(r * 0.86, Vector3(0, -r * 0.24, 0), Color(1.0, 0.9, 0.66), Vector3(0.9, 1.0, 0.84))
		f.no(s)
	_corpo.add_child(_cab)
	_cab.scale = Vector3.ONE * 1.12
	var f := Forma.new()
	# capuz listrado
	f.bola(1.5, Vector3(0, -0.15, 0.55), COURO, Vector3(1.15, 1.25, 0.24))
	f.bola(1.3, Vector3(0, -0.2, 0.42), Color(0.9, 0.68, 0.38), Vector3(1.08, 1.2, 0.24))
	for i in 5:
		f.caixa(Vector3(1.9 - 0.22 * absf(i - 2.0), 0.16, 0.1), Vector3(0, -1.1 + i * 0.36, 0.13), Deserto.TURQUESA if i % 2 == 0 else Deserto.CORAL, Vector3.ZERO, 0.03)
	f.bola(0.72, Vector3(0, 0.35, -0.1), COURO, Vector3(1.0, 0.8, 1.15))
	f.bola(0.5, Vector3(0, 0.25, -0.85), COURO.lightened(0.06), Vector3(1.0, 0.62, 1.1))
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.6, 0.98, -0.6), Vector3(sx * 0.14, 0.72, -0.95), 0.1, 0.07, COURO.darkened(0.45))
		f.bola(0.03, Vector3(sx * 0.1, 0.3, -1.38), Color(0.45, 0.25, 0.12))
		f.bola(0.27, Vector3(sx * 0.4, 0.62, -0.62), COURO.darkened(0.12), Vector3(0.9, 0.85, 1.0))
		f.cil(0.0, 0.1, 0.5, Vector3(sx * 0.24, -0.16, -1.1), Color(1, 0.98, 0.9), Vector3.ZERO, Forma.FOSCO, 6)
	# coroa com o relógio da Rainha
	f.anel(0.36, 0.5, Vector3(0, 0.92, -0.05), Deserto.OURO, Vector3(-10, 0, 0), Forma.METAL)
	f.cil(0.32, 0.32, 0.12, Vector3(0, 1.22, -0.2), Boneco.LATAO, Vector3(80, 0, 0), Forma.METAL, 16)
	f.cil(0.24, 0.24, 0.15, Vector3(0, 1.22, -0.22), Boneco.VIOLETA, Vector3(80, 0, 0), Forma.BRILHO, 16)
	f.no(_cab)
	_cab.add_child(_boca)
	_boca.position = Vector3(0, 0.05, -0.3)
	f = Forma.new()
	f.bola(0.44, Vector3(0, -0.08, -0.5), Color(1.0, 0.88, 0.62), Vector3(0.95, 0.35, 1.15))
	f.bola(0.34, Vector3(0, 0.02, -0.5), Color(0.8, 0.2, 0.3), Vector3(0.9, 0.3, 1.1))
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(0, 0.05, -0.85), Vector3(sx * 0.1, 0.02, -1.5), 0.04, 0.015, Color(0.85, 0.15, 0.3))
	f.no(_boca)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.2, Vector3(sx * 0.42, 0.64, -0.78), Color(0.75, 0.3, 1.0), Vector3(0.95, 0.9, 0.7), Vector3.ZERO, Forma.BRILHO)
		f.caixa(Vector3(0.05, 0.27, 0.05), Vector3(sx * 0.42, 0.64, -0.92), Color(0.08, 0.02, 0.1), Vector3.ZERO, 0.0)
	_olhos = f.no(_cab, false)
	f = Forma.new()
	f.padrao = Forma.CENA
	f.cil(1.9, 0.5, 0.8, Vector3(0, 0.2, 0), Deserto.AREIA, Vector3.ZERO, Forma.FOSCO, 14)
	for i in 6:
		f.bola(0.45, Vector3(cos(i * 1.05) * 1.3, 0.2, sin(i * 1.05) * 1.3), Deserto.AREIA.darkened(0.08), Vector3(1, 0.7, 1))
	_monte = f.no(_corpo)
	_monte.visible = false
	for m in _cab.find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
	var nos: Dictionary = {"cab": _cab, "boca": _boca}
	for i in N:
		nos["n%d" % i] = _segs[i]
	Fera.veste(self, "naja", nos, {"solta": true, "direto": true, "fica": [_monte], "tamanho": 1.5, "fino": -99.0, "molhado": 0.7, "fonte": Vector4(0, 0.62, -0.4, 0.95), "olho": Vector3(0.33849624060150374, 0.38, -0.66), "rumo": Vector3(1, 0.12, -0.5), "brilho": 1.5})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)
	_anima(1.0)


func alerta() -> bool:
	return viva() and estado not in ["dorme", "nasce", "espera"]


func aberto() -> bool:
	return estado == "tonta"


func _raiva() -> float:
	return _pressa()


func _physics_process(dt: float) -> void:
	t += dt
	var h: Heroi = jogo.heroi
	var heroi_p: Vector3 = h.global_position
	var para := Vector3(heroi_p.x - _base.x, 0, heroi_p.z - _base.z)
	var d: float = para.length()
	var baixo: float = heroi_p.y - Mundo.altura(heroi_p.x, heroi_p.z)
	var pode: bool = h.livre and h.vida > 0 and Vector2(heroi_p.x, heroi_p.z).distance_to(Mundo.CIRCULO) < 14.4
	var rv: float = _raiva()
	match estado:
		"dorme":
			if pode and jogo.fase == Jogo.TEMPLO:
				_muda("acorda")
				Som.toca("quebra", 0.0, 0.6)
				jogo.hud.avisa("NAJA DO SOL PARADO", 2.6)
		"espera": # já saiu da areia e vigia a entrada
			if pode and jogo.fase == Jogo.TEMPLO:
				_muda("ergue")
				t = -0.9
				Som.toca("naja", 1.0)
				jogo.camera.treme(0.3)
				jogo.hud.avisa("NAJA DO SOL PARADO", 2.4)
		"nasce":
			if t < 1.1:
				_treme_areia(dt)
			elif not _acertou:
				_acertou = true
				_brota()
				Efeito.poeira(jogo, _chao(_base) + Vector3(0, 1.5, 0), 26, 5.0)
			if t > 4.6:
				_muda("espera")
		"acorda":
			_treme_areia(dt)
			if t > 1.1 and not _acertou:
				_acertou = true
				_brota()
			if t > 2.9:
				_muda("ergue")
		"ergue":
			_vira(para, dt, 5.0)
			if not pode:
				if t > 2.0:
					_muda("mergulha")
			elif t > 0.7 / rv:
				_escolhe()
		"bote":
			if t < 0.55 / rv:
				_vira(para, dt, 7.0)
				_alvo = _base + para.limit_length(8.5)
			elif t > 0.72 / rv and not _acertou:
				_acertou = true
				Som.toca("quebra", -4.0, 1.5)
				Efeito.poeira(jogo, _chao(_alvo), 14, 2.6)
				jogo.camera.treme(0.35)
				if Vector2(heroi_p.x - _alvo.x, heroi_p.z - _alvo.z).length() < 1.9 and baixo < 2.0 and h.recebe(2, _base) == "acertou":
					_muda("volta")
				elif _combo > 0: # errou de propósito: já dá outro bote
					_combo -= 1
					_muda("bote")
					Som.toca("naja", -3.0, 1.4)
				else:
					_presa = 2.5 * Nivel.aberto()
					_muda("tonta")
					jogo.hud.avisa("Ela ficou presa! Ataque!", 1.6)
		"volta":
			if t > 0.7:
				_muda("mergulha")
		"mira": # olhar que hipnotiza: só o escudo segura
			_vira(para, dt, 6.0)
			if fmod(t, 0.2) < dt:
				Efeito.faisca(jogo, _cabeca + frente() * 0.8 + Vector3(0, 0.5, 0), Color(0.85, 0.5, 1.0), 5)
			if t > 1.7 / rv:
				var r: String = h.recebe(2, _base) if pode else ""
				if r == "escudo":
					cega()
				else:
					_muda("volta")
		"cospe":
			_vira(para, dt, 6.0)
			if t > 0.5 + _tiros * 0.32 and _tiros < 3 + terco():
				_tiros += 1
				Gelo.atira(jogo, self, _cabeca + frente() * 1.3, 12.0, 0.36, true)
			if t > 2.0 + 0.3 * terco():
				_muda("mergulha")
		"mergulha":
			if t < dt * 1.5:
				Efeito.poeira(jogo, _chao(_base), 16, 2.6)
				Som.toca("quebra", -8.0, 1.2)
			if t > 0.6:
				_muda("nada")
		"nada":
			_treme_areia(dt)
			var ate: Vector3 = (heroi_p if pode else casa) - _base
			ate.y = 0
			_base += ate.limit_length(1.0) * 7.0 * rv * dt
			if pode and t > 1.5 / rv and (ate.length() < 2.0 or t > 3.0):
				_muda("aviso")
				for i in terco() + Nivel.n: # a areia sobe em outros lugares também
					var a: float = randf() * TAU
					var q: Vector3 = heroi_p + h.velocity * Vector3(1, 0, 1) * 0.6 if i == 0 else heroi_p + Vector3(cos(a), 0, sin(a)) * randf_range(2.6, 5.5)
					if Vector2(q.x, q.z).distance_to(Mundo.CIRCULO) < 13.0:
						Perigo.nasce(jogo, q, "areia", 0.35 + i * 0.2, 0.9)
		"aviso": # a areia ferve: hora de sair de cima
			_treme_areia(dt)
			if t > 0.75:
				_brota()
				if d < 2.5 and baixo < 1.6:
					h.recebe(2, _base)
				_muda("ergue")
		"tonta":
			if t > _presa:
				_muda("mergulha")
		"morre":
			if fmod(t, 0.16) < dt and t < 2.0:
				Efeito.poeira(jogo, _segs[randi() % N].global_position, 8, 2.0)
			if t > 2.4:
				jogo.sombra_sumiu(self)
				queue_free()
				return
	var c := (Vector2(_base.x, _base.z) - Mundo.CIRCULO).limit_length(11.5) + Mundo.CIRCULO
	_base = Mundo.no_chao(c.x, c.y)
	_anima(dt)
	global_position = _chao(_cabeca) if estado == "tonta" else _base
	if _fora > 0.6 and viva() and h.acao != "rolar" and baixo < 3.0: # não atravessa o corpo
		if d < 1.35 and d > 0.01:
			h.global_position.x = _base.x + para.x / d * 1.35
			h.global_position.z = _base.z + para.z / d * 1.35


func _chao(p: Vector3) -> Vector3:
	return Mundo.no_chao(p.x, p.z)


func _treme_areia(dt: float) -> void:
	if fmod(t, 0.18) < dt:
		Efeito.poeira(jogo, _chao(_base), 5, 1.4)
		Som.toca("pouso", -7.0, 0.6)
		jogo.camera.treme(0.07)


func _brota() -> void:
	Som.toca("naja", 1.0)
	Som.toca("quebra", -3.0, 0.9)
	jogo.camera.treme(0.5)
	Efeito.poeira(jogo, _chao(_base), 24, 3.4)


## Nunca repete o mesmo ataque.
func _escolhe() -> void:
	var l: Array[String] = ["bote", "mira", "cospe"]
	l.erase(_ultimo)
	_ultimo = l[randi() % l.size()] if _ultimo != "" else "bote"
	_tiros = 0
	_combo = mini(2, terco() + (1 if Nivel.n == 2 else 0)) if _ultimo == "bote" else 0
	_muda(_ultimo)
	Som.toca("naja", -4.0, 1.3)
	if _ultimo == "mira":
		jogo.hud.avisa("Olhar hipnótico: levante o ESCUDO!", 1.5)


func cega() -> void:
	if estado != "mira":
		return
	_presa = 3.2 * Nivel.aberto()
	_muda("tonta")
	Som.toca("sol", 0.0)
	jogo.hud.avisa("O escudo devolveu o olhar! Ataque!", 1.6)


func devolvida() -> void:
	apanha(3, Vector3.ZERO)


func _anima(dt: float) -> void:
	var tempo: float = Time.get_ticks_msec() * 0.001
	var fr: Vector3 = frente()
	var lado := Vector3(-fr.z, 0, fr.x)
	var quer: Vector3 = _base + Vector3(0, 3.8, 0) + fr * 1.1 + lado * sin(tempo * 1.7) * 0.5
	var fora: float = 1.0
	var boca: float = 0.1
	var olho: float = 1.0
	var inc: float = -0.1
	var rapido: float = 8.0
	match estado:
		"dorme", "nada", "aviso", "mergulha":
			fora = 0.0
			quer = _base - Vector3(0, 3.0, 0)
			rapido = 7.0
		"nasce": # sobe reta, dá o bote no ar e abre o capuz
			fora = 1.0 if t > 1.1 else 0.0
			quer = _base - Vector3(0, 3, 0)
			if t > 2.3:
				quer = _base + Vector3(0, 3.9, 0) + fr * 1.9 + lado * sin(t * 2.2) * 0.4
			elif t > 1.1:
				quer = _base + Vector3(0, 6.0, 0) - fr * 0.6
			boca = 0.95 if t > 1.9 and t < 3.9 else 0.3
			olho = 1.5
			inc = 0.3 if t < 2.3 else -0.12
			rapido = 5.5
		"acorda":
			fora = 1.0 if t > 1.1 else 0.0
			quer = _base + Vector3(0, 5.0, 0) if t > 1.1 else _base - Vector3(0, 3, 0)
			boca = 0.8
			inc = 0.25
		"bote":
			if t < 0.6:
				quer = _base + Vector3(0, 4.7, 0) - fr * 1.2
				inc = 0.1
			else:
				quer = _chao(_alvo) + Vector3(0, 0.55, 0)
				rapido = 26.0
				inc = -0.5
			boca = 0.95
			olho = 1.5
		"mira":
			quer = _base + Vector3(0, 3.6, 0) + fr * 1.8 + lado * sin(tempo * 5.0) * 0.35
			olho = 1.6 + 0.6 * sin(t * 14.0)
			inc = -0.25
		"cospe":
			quer = _base + Vector3(0, 3.9, 0) + fr * 1.2
			boca = 0.75
		"tonta":
			var onde: Vector3 = _alvo if _ultimo == "bote" else _base + fr * 2.4
			quer = _chao(onde) + Vector3(0, 0.75, 0) + lado * sin(t * 7.0) * 0.2
			olho = 0.35
			boca = 0.4
			inc = -0.35
		"morre":
			quer = _base + Vector3(0, 4.3 - 6.5 * smoothstep(0.6, 2.2, t), 0) + fr
			boca = 0.7
			olho = 0.2
			inc = 0.3
	var a: float = 1.0 - exp(-rapido * dt)
	_fora = lerpf(_fora, fora, 1.0 - exp(-7.0 * dt))
	_cabeca = _cabeca.lerp(quer, a)
	var pe: Vector3 = _base - Vector3(0, 0.6 + 2.6 * (1.0 - _fora), 0)
	var c1: Vector3 = pe + Vector3(0, 3.4 * _fora, 0) - fr * 0.9
	var c2: Vector3 = _cabeca + (Vector3(0, -2.0, 0) - fr * 0.75 if estado != "tonta" else Vector3(0, 1.6, 0) - fr * 1.7)
	for i in N:
		var k: float = i / float(N - 1) * 0.96
		var p: Vector3 = pe.bezier_interpolate(c1, c2, _cabeca, k)
		var q: Vector3 = pe.bezier_interpolate(c1, c2, _cabeca, minf(1.0, k + 0.05))
		_segs[i].global_position = p
		var v: Vector3 = q - p
		if v.length() > 0.001 and absf(v.normalized().dot(fr)) < 0.999: # barriga para a frente
			_segs[i].global_basis = Basis.looking_at(v, fr).orthonormalized()
		_segs[i].visible = p.y > _base.y - 1.2
	_cab.visible = _cabeca.y > _base.y - 1.2
	_cab.global_position = _cabeca
	_cab.rotation = Vector3(lerpf(_cab.rotation.x, inc, a), rotation.y, 0.25 * sin(t * 7.0) if estado == "tonta" else 0.0)
	_boca.rotation.x = lerpf(_boca.rotation.x, -boca, 1.0 - exp(-14.0 * dt))
	_olhos.scale = _olhos.scale.lerp(Vector3(1, olho, 1), 1.0 - exp(-12.0 * dt))
	_monte.visible = estado != "dorme" and estado != "morre"
	_monte.global_position = _chao(_base)
	_monte.scale = Vector3.ONE * (1.0 + (0.12 * sin(t * 40.0) if estado == "aviso" else 0.0))


func apanha(dano: int, _empurra: Vector3) -> void:
	if not viva() or estado in ["dorme", "nasce", "espera", "acorda", "nada", "aviso", "mergulha"]:
		return
	var antes: int = vida
	vida = maxi(0, vida - (dano * 2 if aberto() else 1))
	Som.toca("acerto", 0.0, 0.8)
	Efeito.faisca(jogo, _cabeca if aberto() else _base + Vector3(0, 1.4, 0), Color(1.0, 0.8, 0.35), 16)
	_pisca()
	jogo.camera.treme(0.15)
	_coracoes(antes)
	if vida <= 0:
		_muda("morre")
		Som.toca("naja", 2.0, 0.7)
		Efeito.faisca(jogo, _cabeca, Boneco.VIOLETA.lightened(0.2), 50)


func foco_final() -> Vector3:
	return _cabeca


func epitafio() -> String:
	return "VIROU AREIA"


func tranco(d: Vector3) -> void:
	_cabeca += d.normalized() * 1.5 + Vector3(0, 0.5, 0)
