class_name Guardiao
extends Sombra
## Guardião do Futuro: um relógio voador. Os ponteiros são raios que giram rente ao chão (pule ou use o Impulso);
## depois ele esquenta, cai e fica aberto. O plasma volta no escudo, e o esmagão abre uma onda.

var _raios: Array[MeshInstance3D] = []
var _eixo := Node3D.new()
var _ang: float = 0.0
var _sentido: float = 1.0
var _aneis: Array[Node3D] = []
var _miolo: MeshInstance3D
var _sombra_chao: MeshInstance3D
var _onda_no: MeshInstance3D
var _onda: float = -1.0
var _onda_c := Vector3.ZERO
var _onda_bateu: bool = false
var _ultimo: String = ""
var _tiros: int = 0
var _alto: float = 0.6
var _n: int = 2 # ponteiros desta vez
var _virou: bool = false


func _ready() -> void:
	tamanho = 2.2
	vida = Nivel.chefe(40)
	vida_max = vida
	nome_chefe = "GUARDIÃO DO FUTURO"
	voz = "guardiao"
	casa = global_position
	estado = "dorme"
	add_child(_corpo)
	var casco := Color(0.27, 0.22, 0.45)
	var f := Forma.new()
	f.bola(1.35, Vector3.ZERO, Futuro.BRANCO, Vector3(1, 1, 0.92))
	f.bola(1.3, Vector3(0, 0, 0.16), casco, Vector3(1.03, 1.03, 0.95), Vector3.ZERO, Forma.METAL)
	f.cil(1.12, 1.12, 0.3, Vector3(0, 0, -1.02), Boneco.LATAO, Vector3(90, 0, 0), Forma.METAL, 32)
	f.cil(0.98, 0.98, 0.32, Vector3(0, 0, -1.05), Color(0.12, 0.09, 0.24), Vector3(90, 0, 0), Forma.FOSCO, 32)
	for i in 12:
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.09, 0.26 if i % 3 == 0 else 0.14, 0.06), Vector3(sin(a) * 0.82, cos(a) * 0.82, -1.22), Futuro.CIANO, Vector3(0, 0, -rad_to_deg(a)), 0.0, Forma.BRILHO)
	for i in 5: # coroa da Rainha
		var a: float = -0.9 + i * 0.45
		f.cil(0.17, 0.0, 0.75 - 0.12 * absf(i - 2.0), Vector3(sin(a) * 0.95, 1.05 + cos(a) * 0.45, 0), Boneco.LATAO, Vector3(0, 0, -rad_to_deg(a) * 0.6), Forma.METAL, 6)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 1.2, -0.1, 0), Vector3(sx * 1.9, -0.55, -0.1), 0.26, 0.2, casco)
		f.osso(Vector3(sx * 1.9, -0.55, -0.1), Vector3(sx * 1.7, -1.3, -0.5), 0.24, 0.32, Futuro.BRANCO)
		for k in 3:
			f.cil(0.0, 0.1, 0.45, Vector3(sx * 1.7 + (k - 1) * 0.2, -1.65, -0.6), Boneco.LATAO, Vector3(-15, 0, 0), Forma.METAL, 6)
	f.cil(0.08, 0.6, 0.7, Vector3(0, -1.5, 0.1), Futuro.CIANO, Vector3.ZERO, Forma.BRILHO, 12)
	f.no(_corpo)
	f = Forma.new()
	f.bola(0.4, Vector3(0, 0, -1.2), Futuro.ROSA, Vector3(1, 1, 0.4), Vector3.ZERO, Forma.BRILHO)
	_olhos = f.no(_corpo, false)
	f = Forma.new()
	f.caixa(Vector3(0.1, 0.62, 0.05), Vector3(0, 0.36, 0), Color(1, 0.95, 1), Vector3.ZERO, 0.0, Forma.BRILHO)
	f.caixa(Vector3(0.1, 0.42, 0.05), Vector3(0.2, -0.1, 0), Color(1, 0.95, 1), Vector3(0, 0, 65), 0.0, Forma.BRILHO)
	_miolo = f.no(_corpo, false)
	_miolo.position.z = -1.4
	for i in 2: # aros que giram em volta
		var n := Node3D.new()
		_corpo.add_child(n)
		f = Forma.new()
		f.anel(2.0 + i * 0.32, 2.14 + i * 0.32, Vector3.ZERO, [Futuro.ROSA, Futuro.CIANO][i], Vector3.ZERO, Forma.BRILHO)
		for k in 4:
			f.bola(0.17, Vector3(cos(k * PI * 0.5), 0, sin(k * PI * 0.5)) * (2.07 + i * 0.32), Boneco.LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
		f.no(n, false)
		_aneis.append(n)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
	_miolo.material_override = Mundo.luz(Color(1.0, 0.28, 0.12), 1.3, 0.9)
	Fera.veste(self, "guardiao", {"corpo": _corpo, "anel0": _aneis[0], "anel1": _aneis[1]}, {"fica": [_miolo], "olho": Vector3(0, 0, -0.86), "rumo": Vector3(0, 0, -1), "brilho": 1.5, "redondo": 1.0, "polido": 1.0})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)
	_faz_raios(Futuro.ROSA, Futuro.CIANO)


func _faz_raios(cor: Color, cor_onda: Color) -> void:
	_eixo.top_level = true
	add_child(_eixo)
	for i in 3:
		var c := CylinderMesh.new()
		c.top_radius = 0.2
		c.bottom_radius = 0.2
		c.height = 13.6
		c.radial_segments = 8
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.material_override = Mundo.luz(cor, 1.6, 0.9)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var braco := Node3D.new()
		braco.add_child(mi)
		mi.rotation_degrees.x = 90
		mi.position.z = -7.6
		_eixo.add_child(braco)
		_raios.append(mi)
	_sombra_chao = _aro(0.0, 1.0, Color(1.0, 0.25, 0.4), 0.4)
	_onda_no = _aro(0.9, 1.0, cor_onda, 0.85)


func _aro(dentro: float, fora: float, cor: Color, alfa: float) -> MeshInstance3D:
	var t2 := TorusMesh.new()
	t2.inner_radius = dentro
	t2.outer_radius = fora
	t2.rings = 40
	t2.ring_segments = 5
	var n := MeshInstance3D.new()
	n.mesh = t2
	n.material_override = Mundo.luz(cor, 1.3, alfa)
	n.top_level = true
	n.visible = false
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


func alerta() -> bool:
	return viva() and estado != "dorme"


func aberto() -> bool:
	return estado == "tonta" or estado == "preso"


func _furia() -> bool:
	return terco() > 0


func _physics_process(dt: float) -> void:
	t += dt
	var h: Heroi = jogo.heroi
	var hp: Vector3 = h.global_position
	var para := Vector3(hp.x - global_position.x, 0, hp.z - global_position.z)
	var d: float = para.length()
	var pode: bool = h.livre and h.vida > 0 and Vector2(hp.x, hp.z).distance_to(Mundo.CIRCULO) < 16.0
	var rv: float = _pressa()
	var alvo := Vector3.ZERO
	match estado:
		"dorme":
			if pode and jogo.fase == Jogo.GUARDIAO:
				_muda("acorda")
				Som.toca("guardiao", 1.0)
				jogo.camera.treme(0.5)
				jogo.hud.avisa("GUARDIÃO DO FUTURO", 2.6)
		"acorda":
			_vira(para, dt, 3.0)
			if t > 2.0:
				_muda("flutua")
		"flutua":
			_vira(para, dt, 4.0)
			if not pode:
				alvo = (casa - global_position).limit_length(1.0) * 4.0
			else:
				if d > 6.5:
					alvo = para.normalized() * 3.2
				if t > 1.3 / rv:
					_escolhe()
		"vai": # volta ao meio para abrir os ponteiros
			alvo = ((casa - global_position) * 4.0).limit_length(7.0)
			_vira(para, dt, 4.0)
			if t > 0.9 and global_position.distance_to(casa) < 0.4:
				_muda("ponteiros")
				_n = 3 if _furia() else 2
				_ang = rotation.y + PI / _n # nunca nasce em cima do herói
				_sentido = 1.0 if randf() < 0.5 else -1.0
				Som.toca("raio", -2.0)
		"ponteiros":
			if t > 0.9:
				_ang += _sentido * _giro_raio(terco() == 2 or Nivel.n == 2) * rv * dt
				_corta_com_raios(h)
			if t > 6.4:
				Som.toca("guardiao", -2.0, 0.6)
				jogo.hud.avisa("Ele esquentou demais! Ataque!", 1.8)
				_muda("tonta")
		"plasma":
			_vira(para, dt, 7.0)
			if t > 0.6 + _tiros * 0.45 and _tiros < (3 if not _furia() else 5):
				_tiros += 1
				if terco() == 2 and _tiros % 2 == 0: # leque
					for k in [-0.32, 0.32]:
						Gelo.atira(jogo, self, global_position + Vector3(0, 2.6, 0) + frente() * 1.6, 12.5, 0.36, false, k)
				Gelo.atira(jogo, self, global_position + Vector3(0, 2.6, 0) + frente() * 1.6, 12.5, 0.36)
			if t > 3.1:
				_muda("flutua")
		"sobe":
			alvo = para * 5.0 if t < 1.05 / rv else Vector3.ZERO
			alvo = alvo.limit_length(9.0)
			if t > 1.35 / rv:
				_muda("preso")
				Som.toca("fenda", 1.0, 0.8)
				jogo.camera.treme(0.55)
				Efeito.poeira(jogo, global_position, 18, 3.4)
				_onda = 1.2
				_onda_c = global_position
				_onda_bateu = false
				if d < 2.5 and hp.y - global_position.y < 2.5:
					h.recebe(2, global_position)
					_onda_bateu = true
		"orbital": # feixes caem do céu atrás do herói
			_vira(para, dt, 4.0)
			if t > 0.5 + _tiros * 0.42 / rv and _tiros < 5 + 2 * terco() + Nivel.n:
				_tiros += 1
				var q: Vector3 = hp + h.velocity * Vector3(1, 0, 1) * (0.5 if _tiros % 2 == 0 else 0.0)
				if Vector2(q.x, q.z).distance_to(Mundo.CIRCULO) < 14.5:
					Perigo.nasce(jogo, q, "luz", 0.0, 0.95)
			if t > 1.6 + (5 + 2 * terco() + Nivel.n) * 0.42 / rv:
				_muda("flutua")
		"preso":
			if _combo > 0 and t > 0.55: # sobe de novo
				_combo -= 1
				_muda("sobe")
			elif t > 2.2 * Nivel.aberto():
				_muda("flutua")
		"tonta":
			if t > 3.4 * Nivel.aberto():
				_muda("flutua")
		"morre":
			if fmod(t, 0.22) < dt and t < 2.4:
				Efeito.faisca(jogo, global_position + Vector3(randf_range(-1.6, 1.6), randf_range(0.6, 3.2), randf_range(-1.6, 1.6)), [Futuro.CIANO, Futuro.ROSA][randi() % 2], 16)
				Som.toca("acerto", -4.0, 0.7)
			if t > 2.8:
				jogo.sombra_sumiu(self)
				queue_free()
				return
	_move_onda(dt, h)
	_vel = _vel.move_toward(alvo, 26.0 * dt)
	var c := (Vector2(global_position.x + _vel.x * dt, global_position.z + _vel.z * dt) - Mundo.CIRCULO).limit_length(11.5) + Mundo.CIRCULO
	global_position = Mundo.no_chao(c.x, c.y)
	if viva() and _alto < 2.2 and d < 1.8 and d > 0.01 and h.acao not in ["rolar", "impulso"] and hp.y - global_position.y < 3.2:
		h.global_position.x = global_position.x + para.x / d * 1.8
		h.global_position.z = global_position.z + para.z / d * 1.8
	_anima(dt)


## Velocidade dos ponteiros. Bravo, ele freia no meio e volta ao contrário.
func _giro_raio(vira: bool) -> float:
	if not vira or t < 3.0:
		return 1.0
	if t < 3.5:
		if not _virou:
			_virou = true
			_sentido = -_sentido
			Som.toca("guardiao", -6.0, 1.6)
		return 0.0
	return 1.0


func _corta_com_raios(h: Heroi) -> void:
	var p := Vector2(h.global_position.x - global_position.x, h.global_position.z - global_position.z)
	if h.global_position.y - global_position.y > 0.62:
		return
	for i in _n:
		var a: float = _ang + TAU * i / _n
		var dir := Vector2(-sin(a), -cos(a))
		var longe: float = p.dot(dir)
		if longe > 0.8 and longe < 14.4 and absf(p.cross(dir)) < 0.42:
			h.recebe(2, global_position)


func _escolhe() -> void:
	var l: Array[String] = ["vai", "plasma", "sobe"]
	if terco() > 0 or Nivel.n > 0:
		l.append("orbital")
	l.erase(_ultimo)
	_ultimo = l[randi() % l.size()] if _ultimo != "" else "vai"
	_tiros = 0
	_virou = false
	_combo = terco() if _ultimo == "sobe" else 0
	_muda(_ultimo)
	Som.toca("guardiao", -5.0, 1.3)


func _move_onda(dt: float, h: Heroi) -> void:
	_onda_no.visible = _onda > 0.0
	if _onda <= 0.0:
		return
	_onda += dt * 9.0
	_onda_no.global_position = _onda_c + Vector3(0, 0.25, 0)
	_onda_no.scale = Vector3(_onda, 2.6, _onda)
	var d: float = Vector2(h.global_position.x - _onda_c.x, h.global_position.z - _onda_c.z).length()
	if not _onda_bateu and absf(d - _onda) < 0.5 and h.global_position.y - _onda_c.y < 0.55:
		_onda_bateu = true
		h.recebe(2, _onda_c)
	if _onda > 14.0:
		_onda = -1.0


func _anima(dt: float) -> void:
	var tm: float = Time.get_ticks_msec() * 0.001
	var y: float = 2.7 + 0.18 * sin(tm * 1.8)
	var inc: float = -0.03 * _vel.length()
	var lado: float = 0.05 * sin(tm * 1.3)
	var gira: float = 1.4
	var olho: float = 1.0
	var rapido: float = 6.0
	match estado:
		"dorme":
			y = 1.5
			olho = 0.15
			gira = 0.2
		"acorda":
			olho = 1.7
			gira = 6.0
			lado = 0.1 * sin(t * 40.0)
		"vai", "ponteiros":
			y = 2.1
			gira = 9.0
			olho = 1.4
		"plasma", "orbital":
			inc = 0.15
			olho = 1.3 + 0.3 * sin(t * 14.0)
			gira = 5.0
		"sobe":
			y = 7.5
			gira = 12.0
			rapido = 5.0
		"preso":
			y = 1.35
			rapido = 30.0
			inc = 0.1 * sin(t * 24.0) * maxf(0.0, 0.5 - t)
			olho = 0.7
			gira = 0.3
		"tonta":
			y = 1.35
			rapido = 9.0
			lado = 0.16 + 0.05 * sin(t * 7.0)
			olho = 0.3
			gira = 0.3
			if fmod(t, 0.3) < dt:
				Efeito.poeira(jogo, global_position + Vector3(0, 2.6, 0), 4, 0.8)
		"morre":
			y = lerpf(1.6, 5.0, smoothstep(0.0, 2.6, t))
			gira = 20.0
			_corpo.scale = Vector3.ONE * maxf(0.02, 1.0 - smoothstep(1.9, 2.8, t))
			_corpo.rotation.y += dt * t * 8.0
	var a: float = 1.0 - exp(-rapido * dt)
	_alto = lerpf(_alto, y, a)
	_corpo.position.y = _alto
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inc, a)
	_corpo.rotation.z = lerpf(_corpo.rotation.z, lado, a)
	_olhos.scale = _olhos.scale.lerp(Vector3(olho, olho, 1), a)
	_miolo.rotation.z -= dt * gira * 0.5
	for i in 2:
		_aneis[i].rotation += Vector3(0.6 + i * 0.3, 1.0, 0.4 - i * 0.7) * gira * dt * 0.5
	_eixo.global_position = global_position + Vector3(0, 0.5, 0)
	_eixo.rotation.y = _ang
	var pronto: bool = estado == "ponteiros" and t > 0.9
	for i in 3:
		(_raios[i].get_parent() as Node3D).rotation.y = TAU * i / _n
		_raios[i].visible = estado == "ponteiros" and i < _n
		var g: float = (1.0 + 0.2 * sin(tm * 30.0)) if pronto else 0.18
		_raios[i].scale = Vector3(g, 1, g)
	_sombra_chao.visible = estado == "sobe"
	_sombra_chao.global_position = global_position + Vector3(0, 0.12, 0)
	var s: float = 2.5 * smoothstep(0.0, 0.9, t)
	_sombra_chao.scale = Vector3(maxf(s, 0.01), 0.02, maxf(s, 0.01))


func apanha(dano: int, _empurra: Vector3) -> void:
	if not viva() or estado in ["dorme", "acorda"] or (estado == "sobe" and _alto > 3.5):
		return
	var antes: int = vida
	vida = maxi(0, vida - (dano * 2 if aberto() else 1))
	Som.toca("acerto", 0.0, 0.8)
	Efeito.faisca(jogo, global_position + Vector3(0, _alto, 0) + frente() * 1.2, Futuro.CIANO if aberto() else Color(0.8, 0.8, 1.0), 16)
	_pisca()
	jogo.camera.treme(0.15)
	_coracoes(antes)
	if vida <= 0:
		_onda = -1.0
		_muda("morre")
		Som.toca("guardiao", 2.0, 0.5)


func devolvida() -> void:
	apanha(3, Vector3.ZERO)
	if viva() and estado == "plasma" and _tiros >= 3: # a última pedrada derruba
		_muda("tonta")
		jogo.hud.avisa("Tiro devolvido! Ele caiu!", 1.6)


func foco_final() -> Vector3:
	return _corpo.global_position + Vector3(0, 0.6, 0)


func epitafio() -> String:
	return "DESLIGADO"
