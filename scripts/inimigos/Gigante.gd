class_name Gigante
extends Sombra
## Gigante de Gelo, o chefão do Norte. Soca o chão (pule a onda!) e fica com os punhos presos: é a hora de atacar.
## A bola de gelo pode ser devolvida com o escudo, e isso o deixa tonto.

const PEDRA_G := Color(0.27, 0.33, 0.5)
var _onda: float = -1.0
var _onda_no: MeshInstance3D
var _onda_centro := Vector3.ZERO
var _onda_bateu: bool = false
var _nucleo: MeshInstance3D
var _tiros: int = 0
var _cravou: int = 0


func _ready() -> void:
	tamanho = 2.6
	vida = Nivel.chefe(30)
	vida_max = vida
	nome_chefe = "GIGANTE DE GELO"
	casa = global_position
	estado = "dorme"
	add_child(_corpo)
	var branco: Color = Neve.BRANCO
	var gelo: Color = Neve.GELO
	var f := Forma.new()
	f.pedra(0, Vector3(1.55, 1.5, 1.15), Vector3(0, 2.75, 0), PEDRA_G, Vector3(0, 20, 0))
	f.pedra(2, Vector3(1.1, 0.8, 0.9), Vector3(0, 1.75, 0), PEDRA_G.darkened(0.12))
	for sx: float in [-1.0, 1.0]:
		f.pedra(1, Vector3(0.85, 0.68, 0.8), Vector3(sx * 1.4, 3.65, 0), PEDRA_G.lightened(0.08))
		f.pedra(1, Vector3(0.78, 0.34, 0.74), Vector3(sx * 1.4, 4.12, 0), branco)
		for k in 3: # cristais nos ombros
			f.cil(0.2, 0.0, 1.0 + 0.3 * k, Vector3(sx * (1.15 + k * 0.33), 4.5, 0.15 - k * 0.12), gelo, Vector3(-12, 0, -sx * (6 + k * 16)), Forma.METAL, 5)
	f.anel(0.42, 0.62, Vector3(0, 2.85, -1.02), Boneco.LATAO, Vector3(82, 0, 0), Forma.METAL)
	f.no(_corpo)
	f = Forma.new()
	f.bola(0.42, Vector3(0, 2.85, -1.0), Boneco.VIOLETA, Vector3(1, 1, 0.45), Vector3.ZERO, Forma.BRILHO)
	_nucleo = f.no(_corpo, false)
	_cab.position = Vector3(0, 4.0, -0.55)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.pedra(1, Vector3(0.66, 0.62, 0.62), Vector3(0, 0.25, 0), PEDRA_G.lightened(0.12))
	f.caixa(Vector3(0.95, 0.2, 0.3), Vector3(0, 0.5, -0.48), branco, Vector3(8, 0, 0), 0.08)
	for i in 7: # barba de gelo
		f.cil(0.0, 0.13, 0.95 - 0.13 * absf(i - 3.0), Vector3(-0.42 + i * 0.14, -0.42 + 0.05 * absf(i - 3.0), -0.42), gelo if i % 2 == 0 else branco, Vector3(-8, 0, (i - 3) * 5), Forma.FOSCO, 5)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.5, 0.55, 0), Vector3(sx * 1.05, 0.85, -0.05), 0.2, 0.15, Color(0.85, 0.8, 0.7))
		f.osso(Vector3(sx * 1.05, 0.85, -0.05), Vector3(sx * 1.1, 1.55, -0.25), 0.15, 0.02, Color(0.95, 0.92, 0.85))
	f.no(_cab)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.13, Vector3(sx * 0.25, 0.27, -0.55), Color(0.4, 0.9, 1.0), Vector3(1.3, 0.7, 0.6), Vector3(0, 0, sx * 16), Forma.BRILHO)
	_olhos = f.no(_cab, false)
	for sx: float in [-1.0, 1.0]:
		var b := Node3D.new()
		b.position = Vector3(sx * 1.65, 3.55, 0)
		_corpo.add_child(b)
		_br.append(b)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.3, -1.15, -0.1), 0.4, 0.32, PEDRA_G)
		f.osso(Vector3(sx * 0.3, -1.15, -0.1), Vector3(sx * 0.15, -2.1, -0.5), 0.36, 0.42, PEDRA_G.lightened(0.05))
		f.pedra(0, Vector3(0.72, 0.68, 0.72), Vector3(sx * 0.12, -2.5, -0.6), gelo.darkened(0.15), Vector3(0, 30, 0), Forma.METAL)
		f.no(b)
		var p := Node3D.new()
		p.position = Vector3(sx * 0.62, 1.4, 0)
		_corpo.add_child(p)
		_pe.append(p)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.08, -1.0, 0), 0.46, 0.38, PEDRA_G.darkened(0.08))
		f.caixa(Vector3(0.9, 0.42, 1.15), Vector3(sx * 0.08, -1.2, -0.12), PEDRA_G.lightened(0.06), Vector3.ZERO, 0.12)
		f.no(p)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
	Fera.veste(self, "gigante", {"corpo": _corpo, "cab": _cab, "braco_e": _br[0], "braco_d": _br[1], "perna_e": _pe[0], "perna_d": _pe[1]}, {"solta": true, "escama": "casca", "tamanho": 0.55, "fino": -9.0, "relevo": 1.1, "tinta": Color(0.8, 0.85, 0.95), "fonte": Vector4(0, 2.93, -0.8, 1.5), "olho": Vector3(0.17, 4.37, -0.9), "rumo": Vector3(0.3, 0.0, -1.0), "brilho": 1.8})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)
	_onda_no = MeshInstance3D.new()
	var t2 := TorusMesh.new()
	t2.inner_radius = 0.9
	t2.outer_radius = 1.0
	t2.rings = 40
	t2.ring_segments = 5
	_onda_no.mesh = t2
	_onda_no.material_override = Mundo.luz(Color(0.45, 0.85, 1.0), 1.4, 0.85)
	_onda_no.top_level = true
	_onda_no.visible = false
	add_child(_onda_no)


func alerta() -> bool:
	return viva() and estado != "dorme"


func aberto() -> bool: # hora em que os golpes valem em dobro
	return estado == "preso" or estado == "tonta"


func _raiva() -> float: # com pouca vida fica mais rápido
	return _pressa()


func _physics_process(dt: float) -> void:
	t += dt
	_espera -= dt
	var h: Heroi = jogo.heroi
	var para: Vector3 = h.global_position - global_position
	para.y = 0
	var d: float = para.length()
	var pode: bool = h.livre and h.vida > 0 and Vector2(h.global_position.x, h.global_position.z).distance_to(Mundo.CIRCULO) < 19.0
	var rv: float = _raiva()
	var alvo := Vector3.ZERO
	match estado:
		"dorme":
			if pode and jogo.fase == Jogo.GIGANTE:
				_muda("acorda")
				Som.toca("rugido", 2.0)
				jogo.camera.treme(0.7)
				jogo.hud.avisa("GIGANTE DE GELO", 2.6)
		"acorda":
			_vira(para, dt, 2.0)
			if t > 1.7:
				_muda("anda")
				_espera = 0.4
		"anda":
			_vira(para, dt, 3.0 * rv)
			if pode:
				if d > 3.6:
					alvo = para.normalized() * 2.3 * rv
				if _espera <= 0.0:
					if (terco() > 0 or Nivel.n > 0) and _cravou <= 0 and randf() < 0.45:
						_cravou = 2
						_muda("crava")
					elif d > 7.5:
						_muda("atira")
					elif d < 4.3 and randf() < 0.4:
						_muda("varre")
					else:
						_muda("soca")
					_cravou -= 1
					_combo = 1 if terco() == 2 or terco() == 1 and Nivel.n > 0 else 0
					_tiros = 0
					Som.toca("sombra_avisa", -1.0, 0.55)
			else:
				var volta: Vector3 = casa - global_position
				if volta.length() > 1.5:
					alvo = volta.normalized() * 2.0
		"soca":
			_vira(para, dt, 2.5)
			if t > 1.0 / rv:
				_muda("preso")
				Som.toca("fenda", 1.0, 0.8)
				jogo.camera.treme(0.55)
				_onda = 0.8
				_onda_bateu = false
				_onda_centro = global_position + frente() * 2.0
				Efeito.poeira(jogo, _onda_centro, 14, 3.0)
				if h.global_position.distance_to(_onda_centro) < 2.1:
					h.recebe(2, global_position)
					_onda_bateu = true
				if terco() > 0: # a segunda onda vem logo atrás
					Onda.solta(jogo, _onda_centro, 8.5, Neve.GELO, 0.7)
		"crava": # fileira de gelo que rasga o chão até o herói
			_vira(para, dt, 3.0 if t < 0.6 else 0.0)
			if not _acertou and t > _bate() + 0.09: # os dois punhos batem no chão, e só então o gelo sai de baixo deles
				_acertou = true
				var punho: Vector3 = global_position + frente() * 2.3
				punho.y = Mundo.altura(punho.x, punho.z)
				Som.toca("fenda", 2.0, 0.7)
				Som.toca("quebra", -2.0, 0.6)
				jogo.camera.treme(0.75)
				Efeito.poeira(jogo, punho, 20, 3.6)
				Efeito.rachadura(jogo, punho, Neve.GELO)
				Efeito.faisca(jogo, punho + Vector3(0, 0.3, 0), Neve.GELO, 24)
				if h.global_position.distance_to(punho) < 2.1:
					h.recebe(2, global_position)
				for k in [0.0] if terco() == 0 and Nivel.n < 2 else [-0.45, 0.0, 0.45]:
					for i in 7:
						var q: Vector3 = global_position + frente().rotated(Vector3.UP, k) * (3.4 + i * 1.6)
						if Vector2(q.x, q.z).distance_to(Mundo.CIRCULO) < 13.5:
							Perigo.nasce(jogo, q, "gelo", i * 0.09, 0.55, 1.15)
			if t > 2.1:
				_descansa(0.6)
		"preso":
			if t > 2.3 * Nivel.aberto():
				_descansa(0.9)
		"varre":
			if t < 0.6:
				_vira(para, dt, 3.0)
			elif not _acertou and t > 0.68:
				_acertou = true
				Som.toca("corte_forte", 1.0, 0.6)
				if d < 4.7 and frente().dot(para.normalized()) > 0.05 and h.global_position.y - global_position.y < 2.4:
					h.recebe(2, global_position)
			if t > 1.25:
				if _combo > 0 and d < 6.0:
					_combo -= 1
					_muda("varre")
				else:
					_descansa(0.8)
		"atira":
			_vira(para, dt, 4.0)
			if _tiros <= terco() and t > 0.85 + _tiros * 0.5:
				_tiros += 1
				Gelo.atira(jogo, self, global_position + Vector3(0, 4.4, 0) + frente() * 1.2, 12.0 * rv, 0.55)
			if t > 1.35 + 0.5 * terco():
				_descansa(1.0)
		"tonta":
			if t > 2.8 * Nivel.aberto():
				_descansa(0.6)
		"morre":
			_corpo.position.y = lerpf(0.0, -4.5, smoothstep(1.0, 3.0, t))
			if fmod(t, 0.35) < dt:
				Efeito.faisca(jogo, global_position + Vector3(randf_range(-1.5, 1.5), randf_range(1, 4), randf_range(-1.5, 1.5)), Neve.GELO, 14)
				Som.toca("acerto", -4.0, 0.6)
			if t > 3.0:
				jogo.sombra_sumiu(self)
				queue_free()
				return
	_move_onda(dt)
	_vel = _vel.move_toward(alvo, 12.0 * dt)
	var p: Vector3 = global_position + _vel * dt
	var c := Vector2(p.x, p.z) - Mundo.CIRCULO
	c = Mundo.CIRCULO + c.limit_length(11.0)
	p = Mundo.no_chao(c.x, c.y)
	global_position = p
	if viva() and d < 1.75 and d > 0.01 and h.acao != "rolar": # é grande: empurra o herói para fora
		var fora: Vector3 = global_position + para.normalized() * 1.75
		h.global_position.x = fora.x
		h.global_position.z = fora.z
	_anima(dt)


## Hora em que os punhos descem no golpe dos espinhos.
func _bate() -> float:
	return 0.85 / _raiva()


func _descansa(tempo: float) -> void:
	_espera = tempo / _raiva()
	_muda("anda")


func _move_onda(dt: float) -> void:
	_onda_no.visible = _onda > 0.0
	if _onda <= 0.0:
		return
	_onda += dt * 8.5
	_onda_no.global_position = _onda_centro + Vector3(0, 0.25, 0)
	_onda_no.scale = Vector3(_onda, 2.6, _onda)
	var h: Heroi = jogo.heroi
	var d: float = Vector2(h.global_position.x - _onda_centro.x, h.global_position.z - _onda_centro.z).length()
	if not _onda_bateu and absf(d - _onda) < 0.5 and h.global_position.y - Mundo.altura(h.global_position.x, h.global_position.z) < 0.55:
		_onda_bateu = true
		h.recebe(2, _onda_centro)
	if _onda > 12.5:
		_onda = -1.0


func _anima(dt: float) -> void:
	_anda += _vel.length() * dt * 1.5
	var s: float = sin(_anda)
	var forca: float = clampf(_vel.length() / 2.0, 0.0, 1.0)
	var inc: float = 0.03 * sin(Time.get_ticks_msec() * 0.002)
	var be: float = 0.15
	var bd: float = 0.15
	var y: float = 0.1 * absf(cos(_anda)) * forca
	var gy: float = 0.08 * s * forca
	var olho: float = 1.0
	var cab: float = 0.0
	var rapido: float = 9.0
	match estado:
		"dorme":
			inc = -0.5
			be = -0.1
			bd = -0.1
			y = -1.2
			olho = 0.05
		"acorda":
			var k: float = smoothstep(0.2, 0.9, t)
			inc = lerpf(-0.5, 0.25, k)
			y = lerpf(-1.2, 0.0, k)
			be = -0.9 * k
			bd = -0.9 * k
			olho = 1.6
			cab = 0.12 * sin(t * 40.0) * k
		"soca", "crava":
			inc = 0.28
			be = 2.7
			bd = 2.7
			olho = 1.8
			if estado == "crava" and t > _bate(): # desce com tudo e fica com os punhos cravados
				inc = -0.62 + 0.02 * sin(t * 26.0)
				be = 1.05
				bd = 1.05
				y = -0.45
				rapido = 26.0
		"preso":
			inc = -0.62 + 0.03 * sin(t * 22.0)
			be = 1.05
			bd = 1.05
			y = -0.45
			olho = 0.6
			rapido = 22.0
		"varre":
			if t < 0.6:
				gy = -0.75
				bd = 1.2
			else:
				gy = 0.95
				bd = 1.45
				rapido = 18.0
			inc = -0.12
		"atira":
			bd = 2.9 if t < 0.85 else 0.7
			inc = 0.16 if t < 0.85 else -0.25
			rapido = 9.0 if t < 0.85 else 20.0
		"tonta":
			inc = 0.12 * sin(t * 6.0)
			cab = 0.4 * sin(t * 6.0)
			y = -0.35
			olho = 0.3
		"morre":
			inc = 0.3
			be = -0.8
			bd = -0.8
			olho = 0.2
	var a: float = 1.0 - exp(-rapido * dt)
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inc, a)
	_corpo.rotation.y = lerpf(_corpo.rotation.y, gy, a)
	if estado != "morre":
		_corpo.position.y = lerpf(_corpo.position.y, y, a)
	_cab.rotation.z = lerpf(_cab.rotation.z, cab, a)
	_br[0].rotation.x = lerpf(_br[0].rotation.x, be - s * 0.3 * forca, a)
	_br[1].rotation.x = lerpf(_br[1].rotation.x, bd + s * 0.3 * forca, a)
	for i in 2:
		_pe[i].rotation.x = s * (1.0 if i == 0 else -1.0) * 0.5 * forca
	_olhos.scale = _olhos.scale.lerp(Vector3(1, olho, 1), a)
	var pulsa: float = 1.0 + (0.35 * absf(sin(t * 9.0)) if aberto() else 0.0)
	_nucleo.scale = Vector3(pulsa, 1.0, 1.0)


func apanha(dano: int, _empurra: Vector3) -> void:
	if not viva() or estado in ["dorme", "acorda"]:
		return
	var antes: int = vida
	vida = maxi(0, vida - (dano * 2 if aberto() else 1))
	Som.toca("acerto", 0.0, 0.7)
	Efeito.faisca(jogo, global_position + Vector3(0, 2.4, 0) + frente(), Boneco.VIOLETA.lightened(0.3) if aberto() else Neve.GELO, 16)
	_pisca()
	jogo.camera.treme(0.15)
	_coracoes(antes)
	if vida <= 0:
		_onda = -1.0
		_muda("morre")
		Som.toca("rugido", 2.0, 0.75)


func devolvida() -> void:
	apanha(2, Vector3.ZERO)
	if viva():
		_muda("tonta")
		jogo.hud.avisa("O Gigante ficou tonto! Ataque!", 2.0)


func foco_final() -> Vector3:
	return global_position + Vector3(0, 3.1, 0) * (0.4 + 0.6 * _corpo.scale.y)


func tamanho_na_tela() -> float:
	return 3.0


func epitafio() -> String:
	return "VOLTOU A SER GELO"
