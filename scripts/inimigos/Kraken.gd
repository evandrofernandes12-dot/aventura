class_name Kraken
extends Sombra
## O Kraken da Fossa. Os braços desabam e ficam presos: é neles que se bate. Depois de muito apanhar, a cabeça cai
## e fica aberta. Ele também varre o chão (nade para cima), solta tinta e puxa tudo para a boca.

const NOME := "KRAKEN DA FOSSA"
var bracos: Array[Tentaculo] = []
var _k := Vector3.ZERO # onde o corpo fica
var _boca := Node3D.new()
var _ultimo: String = ""
var _dor: int = 0 # quanto o braço já apanhou nesta rodada
var _limite: int = 8
var _tiros: int = 0
var _sobe: float = 0.0 # 0 = escondido no covil
var _tinta: float = 0.0
var _chamou: bool = false
var _tempo: float = 0.0
var _duro: StaticBody3D


func _ready() -> void:
	tamanho = 2.4
	vida = Nivel.chefe(46)
	vida_max = vida
	nome_chefe = NOME
	casa = global_position
	_k = Mundo.no_chao(Abissal.COVIL.x, Abissal.COVIL.y) - Vector3(0, 0.6, 0)
	estado = "dorme"
	rotation.y = PI
	_corpo.top_level = true
	add_child(_corpo)
	_corpo.global_transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * 1.3), _k)
	_corpo.add_child(_cab)
	_cab.position = Vector3(0, 1.6, 0)
	_cab.add_child(_boca)
	_boca.position = Vector3(0, -0.5, -1.9)
	_olhos = MeshInstance3D.new()
	_cab.add_child(_olhos)
	Fera.veste(self, "kraken", {"corpo": _corpo, "cab": _cab, "boca": _boca}, {"pai": _corpo, "escama": "casca", "tamanho": 0.42, "fino": -99.0, "relevo": 1.1, "molhado": 1.0, "tinta": Color(2.6, 2.1, 2.2), "fonte": Vector4(0, 3.6, -1.6, 2.6), "olho": Vector3(1.42, 2.83, -1.62), "rumo": Vector3(0.75, 0.05, -1), "brilho": 1.5})
	_duro = StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var c := CylinderShape3D.new()
	c.radius = 4.3
	c.height = 12.0
	cs.shape = c
	_duro.add_child(cs)
	_duro.position = _k + Vector3(0, 5, 0)
	jogo.mundo.add_child(_duro)
	for q: Array in [[Vector3(-9, 5.5, 9), Color(0.3, 0.8, 0.9), 5.5], [Vector3(8, 3.0, 8), Color(1.0, 0.45, 0.28), 1.8], [Vector3(0, 11, 15), Color(0.4, 0.85, 0.95), 4.0]]: # luz fria de um lado, brasa do outro
		var l := OmniLight3D.new()
		l.light_color = q[1]
		l.light_energy = q[2]
		l.omni_range = 24.0
		l.position = _k + (q[0] as Vector3)
		jogo.mundo.add_child(l)
	for i in 6:
		var b := Tentaculo.new()
		b.jogo = jogo
		var a: float = lerpf(-1.25, 1.25, i / 5.0)
		b.base = Mundo.no_chao(_k.x + sin(a) * 8.6, _k.z + 1.5 + cos(a) * 5.2)
		b.frente_dele = Vector3(sin(a) * 0.4, 0, 1).normalized()
		b.dir = b.frente_dele
		jogo.add_child(b)
		bracos.append(b)
		_malhas.append(b.malha)
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)
	_anima(1.0)


func alerta() -> bool:
	return viva() and estado not in ["dorme", "nasce"]


func preso() -> Tentaculo: # o braço preso mais perto do herói
	var m: Tentaculo = null
	for b in bracos:
		if b.modo == "preso" and (m == null or b.longe(jogo.heroi.global_position) < m.longe(jogo.heroi.global_position)):
			m = b
	return m


func aberto() -> bool:
	return estado == "tonta" or alerta() and preso() != null


func boca() -> Vector3:
	return _k + Vector3(0, 1.8, 5.0)


func _todos_livres() -> bool:
	for b in bracos:
		if not b.livre():
			return false
	return true


func desperta() -> void:
	_muda("nasce")
	for i in 6:
		get_tree().create_timer(0.4 + i * 0.22, false).timeout.connect(bracos[i].ergue)


func _escolhe() -> void:
	var l: Array[String] = ["bate", "varre", "tinta", "suga", "bate"]
	if _ultimo != "bate": # o braço preso é a chance do jogador: aparece bastante
		l = ["bate"]
	else:
		l.erase("bate")
		l.erase("bate")
	_ultimo = l[randi() % l.size()]
	_tiros = 0
	_muda(_ultimo)
	var h: Vector3 = jogo.heroi.global_position
	var rv: float = _pressa()
	match _ultimo:
		"bate":
			var perto: Array[Tentaculo] = bracos.duplicate()
			perto.sort_custom(func(a: Tentaculo, b: Tentaculo) -> bool: return a.base.distance_squared_to(h) < b.base.distance_squared_to(h))
			var n: int = 1 + terco() + (1 if Nivel.n == 2 else 0)
			for i in n:
				var alvo: Vector3 = h + jogo.heroi.velocity * Vector3(1, 0, 1) * (0.35 if i > 0 else 0.0)
				perto[i].bate(alvo - perto[i].base, i * 0.55 / rv, 1.15 * Nivel.aviso() / rv + 0.15, 2.9 * Nivel.aberto())
			Som.toca("kraken", -5.0, 1.3)
		"varre":
			var lado: int = 0 if h.x > _k.x else 5
			var s: float = 1.0 if lado == 0 else -1.0
			bracos[lado].varre(-1.35 * s, 1.35 * s, 1.7 / rv, 1.2 * Nivel.aviso())
			if terco() > 0:
				var b: Tentaculo = bracos[5 - lado]
				get_tree().create_timer(1.5 / rv, false).timeout.connect(func() -> void:
					if estado == "varre":
						b.varre(1.35 * s, -1.35 * s, 1.7 / rv, 1.2 * Nivel.aviso()))
			jogo.hud.avisa("Ele vai varrer o chão: NADE PARA CIMA!", 1.8)
		"tinta":
			_tinta = 6.0
			Som.toca("kraken", -3.0, 1.6)
		"suga":
			jogo.hud.avisa("Ele está puxando a água: nade para longe da boca!", 2.0)
			Som.toca("suga", 0.0)


func _physics_process(dt: float) -> void:
	t += dt
	_tempo += dt
	_tinta = maxf(0.0, _tinta - dt)
	var h: Heroi = jogo.heroi
	var pode: bool = h.livre and h.vida > 0
	var rv: float = _pressa()
	match estado:
		"nasce":
			_sobe = smoothstep(0.6, 3.0, t)
			if t > 4.6 and jogo.cena == null:
				_muda("calma")
		"calma":
			_sobe = 1.0
			if pode and t > 0.9 / rv * Nivel.descanso() + 0.25 and _todos_livres():
				_escolhe()
		"bate", "varre":
			if t > 1.6 and _todos_livres():
				_muda("calma")
		"tinta":
			if t > 0.7 + _tiros * 0.36 / rv and _tiros < 4 + 2 * terco():
				_tiros += 1
				Gelo.atira(jogo, self, boca() + Vector3(randf_range(-1, 1), 0.8, 0), 12.5, 0.42)
			if t > 1.2 + (4 + 2 * terco()) * 0.36 / rv:
				_muda("calma")
		"suga":
			var ate: Vector3 = boca() - h.global_position
			ate.y = 0.0
			if t > 0.8 and t < 3.4 and pode and h.acao != "impulso":
				h.global_position += ate.normalized() * 4.3 * rv * dt
				if fmod(t, 0.08) < dt:
					Efeito.faisca(jogo, h.global_position + Vector3(randf_range(-3, 3), randf_range(0.3, 2.5), randf_range(2, 5)), Color(0.5, 0.9, 0.9), 2)
				if ate.length() < 3.2:
					if h.recebe(3, boca()) == "acertou":
						h._empurrao = Vector3(0, 0, 22)
						Som.toca("kraken", 0.0, 1.5)
						_muda("calma")
			if t > 3.6 and estado == "suga": # engoliu só água
				_cai(3.0)
		"tonta":
			if t > _presa:
				_muda("calma")
				Som.toca("kraken", 0.0, 1.1)
		"morre":
			if fmod(t, 0.25) < dt and t < 3.0:
				Efeito.poeira(jogo, _k + Vector3(randf_range(-4, 4), randf_range(0, 4), 3.5), 12, 3.0)
			_sobe = 1.0 - smoothstep(1.2, 4.2, t)
			if t > 4.4:
				jogo.sombra_sumiu(self)
				queue_free()
				return
	# o alvo dos golpes anda para onde dá para bater
	var p: Vector3 = _k + Vector3(0, 0.6, 5.8)
	if alerta() and estado != "tonta" and preso() != null:
		p = preso().perto(h.global_position)
	global_position = Vector3(p.x, Mundo.altura(p.x, p.z), p.z)
	var sai := Vector2(h.global_position.x - _k.x, h.global_position.z - _k.z)
	if _sobe > 0.5 and sai.length() < 5.3 and sai.length() > 0.01: # não entra no corpo
		sai = sai.normalized() * 5.3
		h.global_position.x = _k.x + sai.x
		h.global_position.z = _k.z + sai.y
	_anima(dt)


var _presa: float = 4.0


func _cai(quanto: float) -> void:
	_presa = quanto * Nivel.aberto()
	_dor = 0
	_muda("tonta")
	for b in bracos:
		if not b.livre():
			b.recolhe()
	Som.toca("kraken", 2.0, 0.8)
	jogo.camera.treme(0.4)
	jogo.hud.avisa("A cabeça caiu! Ataque agora!", 1.8)


func apanha(dano: int, _empurra: Vector3) -> void:
	if not alerta():
		return
	if not aberto():
		Som.toca("escudo", -5.0, 0.6)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.2, 0), Color(0.6, 0.8, 0.8), 6)
		return
	var antes: int = vida
	var tonto: bool = estado == "tonta"
	vida = maxi(0, vida - (dano * 2 if tonto else dano))
	Som.toca("acerto", 0.0, 0.7)
	Efeito.faisca(jogo, global_position + Vector3(0, 1.3, 0), Color(0.35, 0.95, 0.85), 16)
	_pisca()
	jogo.camera.treme(0.15)
	_coracoes(antes)
	if vida <= 0:
		_muda("morre")
		Som.toca("kraken", 3.0, 0.6)
		for b in bracos:
			b.some()
		return
	if not _chamou and vida * 2 < vida_max:
		_chamou = true
		jogo.abismo.reforco(Vector3(0, 0, Abissal.ARENA.y + 6.0))
	if not tonto:
		_dor += dano
		if _dor >= _limite + 2 * Nivel.n:
			_cai(4.6)


func devolvida() -> void:
	if estado != "tonta":
		_dor += 4
		vida = maxi(1, vida - 2)
		_pisca()
		if _dor >= _limite:
			_cai(3.6)


func _anima(dt: float) -> void:
	var resp: float = sin(_tempo * 1.3)
	var y: float = -11.0 * (1.0 - _sobe) + 0.25 * resp
	var inc: float = 0.04 * resp
	var boca_a: float = 0.12 + 0.08 * resp
	var olho: float = 1.0
	var vai: float = 0.0
	match estado:
		"nasce":
			boca_a = 1.0 if t > 2.6 and t < 4.4 else 0.2
			olho = 1.6
			inc = 0.3 * smoothstep(2.4, 2.9, t)
		"bate", "varre":
			olho = 1.6
			inc = -0.1
		"tinta":
			inc = 0.22 if t < 0.6 else -0.12
			boca_a = 0.8
			olho = 1.5
		"suga":
			boca_a = 1.0
			inc = -0.16 + 0.05 * sin(t * 24.0)
			vai = 0.6
			olho = 2.0
		"tonta": # tomba para a frente
			inc = -0.62 + 0.05 * sin(t * 5.0)
			y -= 0.7
			vai = 1.6
			boca_a = 0.7
			olho = 0.3
		"morre":
			inc = -0.7
			boca_a = 0.9
			olho = 0.1
	var a: float = 1.0 - exp(-5.0 * dt)
	_corpo.global_position = Vector3(_k.x, lerpf(_corpo.global_position.y, _k.y + y, a), lerpf(_corpo.global_position.z, _k.z + vai, a))
	var gira: float = clampf((jogo.heroi.global_position.x - _k.x) * 0.02, -0.32, 0.32) if jogo.heroi != null and alerta() else 0.0
	_cab.rotation = Vector3(lerpf(_cab.rotation.x, inc, a), lerpf(_cab.rotation.y, gira, a), 0.03 * sin(_tempo * 0.8))
	_boca.rotation.x = lerpf(_boca.rotation.x, -boca_a * 0.6, 1.0 - exp(-9.0 * dt))
	_olhos.scale = Vector3(1, lerpf(_olhos.scale.y, olho, a), 1)


func foco_final() -> Vector3:
	return Vector3(_corpo.global_position.x, global_position.y + 4.2, _corpo.global_position.z)


func tamanho_na_tela() -> float:
	return 3.6


func epitafio() -> String:
	return "AFUNDOU PARA SEMPRE"
