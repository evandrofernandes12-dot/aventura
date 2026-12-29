class_name Rex
extends Sombra
## Rei Dentada, o T-Rex enfeitiçado. Quando corre, saia da frente: ele bate nas pedras e fica tonto.
## No fim a coleira da Rainha quebra e ele volta a ser manso.

const PARADO: Array[String] = ["preso", "puxa", "ruge", "espera"] # antes da luta
const PELE := Color(0.62, 0.24, 0.2)
var manso: bool = false
var preso: bool = false # acorrentado até a muralha cair
var correntes: Correntes
var _boca := Node3D.new()
var _rabo: Array[Node3D] = []
var _coleira: MeshInstance3D
var _reto := Vector3.FORWARD
var _ultimo: String = ""


func _ready() -> void:
	tamanho = 2.6
	vida = 26
	vida_max = vida
	nome_chefe = "REI DENTADA"
	casa = global_position
	estado = "morre" if manso else "preso" if preso else "espera"
	t = 9.0 if manso else 0.0
	add_child(_corpo)
	var claro := Color(0.95, 0.78, 0.55)
	var f := Forma.new()
	f.bola(1.3, Vector3(0, 2.9, 0.1), PELE, Vector3(0.8, 0.9, 1.35))
	f.bola(1.2, Vector3(0, 2.68, -0.05), claro, Vector3(0.74, 0.84, 1.3))
	f.osso(Vector3(0, 3.2, -1.0), Vector3(0, 4.05, -1.75), 0.82, 0.6, PELE)
	for i in 8: # listras e espinhos nas costas
		var z: float = -1.0 + i * 0.36
		var y: float = 4.02 - 0.1 * absf(i - 3.0)
		f.bola(0.34, Vector3(0, y - 0.14, z), PELE.darkened(0.45), Vector3(2.2, 0.5, 0.42))
		f.cil(0.16, 0.0, 0.5, Vector3(0, y + 0.18, z), Color(0.98, 0.72, 0.25), Vector3(14, 0, 0), Forma.FOSCO, 6)
	f.no(_corpo)
	f = Forma.new() # coleira com o relógio sem ponteiros da Rainha
	f.anel(0.55, 0.8, Vector3(0, 3.72, -1.45), Boneco.VIOLETA, Vector3(42, 0, 0), Forma.BRILHO)
	f.cil(0.42, 0.42, 0.14, Vector3(0, 3.12, -1.98), Boneco.LATAO, Vector3(62, 0, 0), Forma.METAL, 18)
	f.cil(0.32, 0.32, 0.17, Vector3(0, 3.12, -2.0), Color(0.75, 0.45, 1.0), Vector3(62, 0, 0), Forma.BRILHO, 18)
	_coleira = f.no(_corpo)
	_coleira.visible = not manso
	var pai: Node3D = _corpo
	for i in 3:
		var r := Node3D.new()
		r.position = Vector3(0, 2.95, 1.3) if i == 0 else Vector3(0, -0.02, 1.15)
		pai.add_child(r)
		_rabo.append(r)
		f = Forma.new()
		f.osso(Vector3(0, 0, -0.15), Vector3(0, 0, 1.2), [0.78, 0.5, 0.28][i], [0.5, 0.28, 0.04][i], PELE.darkened(0.08 * i))
		f.no(r)
		pai = r
	_cab.position = Vector3(0, 4.35, -1.95)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.bola(0.72, Vector3(0, 0.05, 0), PELE, Vector3(0.92, 0.9, 1.0))
	f.caixa(Vector3(0.95, 0.62, 1.35), Vector3(0, 0.02, -0.85), PELE.lightened(0.05), Vector3(6, 0, 0), 0.26)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.4, 0.55, -0.1), Vector3(sx * 0.42, 0.5, -0.62), 0.16, 0.1, PELE.darkened(0.3))
		f.bola(0.06, Vector3(sx * 0.2, 0.25, -1.5), Color(0.15, 0.06, 0.06))
		for k in 6:
			f.cil(0.0, 0.075, 0.26, Vector3(sx * 0.4, -0.34, -0.4 - k * 0.19), Color(1, 0.98, 0.9), Vector3.ZERO, Forma.FOSCO, 5)
	for k in 3:
		f.cil(0.0, 0.075, 0.26, Vector3((k - 1) * 0.22, -0.32, -1.46), Color(1, 0.98, 0.9), Vector3.ZERO, Forma.FOSCO, 5)
	f.no(_cab)
	_boca.position = Vector3(0, -0.24, -0.1)
	_cab.add_child(_boca)
	f = Forma.new()
	f.caixa(Vector3(0.82, 0.26, 1.25), Vector3(0, -0.14, -0.68), claro.darkened(0.12), Vector3.ZERO, 0.12)
	f.caixa(Vector3(0.55, 0.1, 0.95), Vector3(0, 0.0, -0.68), Color(0.85, 0.3, 0.38), Vector3.ZERO, 0.04)
	for sx: float in [-1.0, 1.0]:
		for k in 5:
			f.cil(0.06, 0.0, 0.2, Vector3(sx * 0.34, 0.05, -0.35 - k * 0.2), Color(1, 0.98, 0.9), Vector3.ZERO, Forma.FOSCO, 5)
	f.no(_boca)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.15, Vector3(sx * 0.56, 0.32, -0.42), Color(0.8, 0.45, 1.0) if not manso else Color(1.0, 0.85, 0.3), Vector3(0.6, 1.0, 1.1), Vector3.ZERO, Forma.BRILHO)
	_olhos = f.no(_cab, false)
	for sx: float in [-1.0, 1.0]:
		var b := Node3D.new()
		b.position = Vector3(sx * 0.62, 3.05, -1.2)
		_corpo.add_child(b)
		_br.append(b)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.12, -0.4, -0.15), 0.17, 0.12, PELE)
		f.osso(Vector3(sx * 0.12, -0.4, -0.15), Vector3(sx * 0.02, -0.52, -0.55), 0.12, 0.09, PELE)
		for k in 2:
			f.cil(0.05, 0.0, 0.2, Vector3(sx * 0.02 + (k - 0.5) * 0.13, -0.58, -0.68), Color(1, 0.95, 0.8), Vector3(-120, 0, 0), Forma.FOSCO, 5)
		f.no(b)
		var p := Node3D.new()
		p.position = Vector3(sx * 0.78, 2.7, 0.3)
		_corpo.add_child(p)
		_pe.append(p)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.1, -1.05, -0.4), 0.7, 0.42, PELE)
		f.osso(Vector3(sx * 0.1, -1.05, -0.4), Vector3(sx * 0.1, -1.85, 0.3), 0.38, 0.24, PELE.darkened(0.08))
		f.osso(Vector3(sx * 0.1, -1.85, 0.3), Vector3(sx * 0.1, -2.5, 0.0), 0.25, 0.27, PELE.darkened(0.15))
		for k in 3:
			f.osso(Vector3(sx * 0.1, -2.5, 0.0), Vector3(sx * 0.1 + (k - 1) * 0.34, -2.56, -0.62), 0.2, 0.13, PELE.darkened(0.15))
			f.cil(0.12, 0.0, 0.32, Vector3(sx * 0.1 + (k - 1) * 0.38, -2.58, -0.82), Color(1, 0.95, 0.8), Vector3(-95, 0, 0), Forma.FOSCO, 6)
		f.no(p)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)
	if preso:
		correntes = Correntes.new()
		add_child(correntes)
		var onde: Array[Vector3] = []
		for q: Vector3 in [Vector3(-6.4, 4.4, 1.6), Vector3(6.4, 4.4, 1.6), Vector3(-4.6, 0.9, 4.4), Vector3(4.6, 0.9, 4.4)]: # duas na coleira, duas nas patas
			onde.append(Mundo.no_chao(global_position.x + q.x, global_position.z + q.z) + Vector3(0, q.y, 0))
		correntes.monta(onde, _onde_prende)


func _onde_prende(i: int) -> Vector3:
	if i < 2:
		return _corpo.to_global(Vector3(0.62 if i == 0 else -0.62, 3.6, -1.5))
	return _pe[1 if i == 2 else 0].to_global(Vector3(0.1 if i == 2 else -0.1, -2.25, -0.1))


func arrebenta(i: int) -> void:
	if is_instance_valid(correntes):
		correntes.arrebenta(i, jogo)
		jogo.camera.treme(0.7)


## Fim da cena: solto, de pé, esperando na arena.
func solta() -> void:
	for i in 4:
		arrebenta(i)
	jogo.camera._treme = 0.0
	preso = false
	_muda("espera")


func alerta() -> bool:
	return viva() and estado not in PARADO


func aberto() -> bool:
	return estado == "tonta"


func _raiva() -> float:
	return 1.0 if vida * 2 > vida_max else 1.25


func _physics_process(dt: float) -> void:
	t += dt
	_espera -= dt
	var h: Heroi = jogo.heroi
	var para: Vector3 = h.global_position - global_position
	para.y = 0
	var d: float = para.length()
	var dir: Vector3 = para.normalized()
	var baixo: float = h.global_position.y - global_position.y
	var pode: bool = h.livre and h.vida > 0 and Vector2(h.global_position.x, h.global_position.z).distance_to(Mundo.CIRCULO) < 19.0
	var rv: float = _raiva()
	var alvo := Vector3.ZERO
	match estado:
		"espera":
			if pode and jogo.fase == Jogo.REX:
				_muda("acorda")
				Som.toca("rex", 2.0)
				jogo.camera.treme(0.8)
				jogo.hud.avisa("REI DENTADA", 2.6)
		"acorda":
			_vira(para, dt, 2.0)
			if t > 1.9:
				_espera = 0.3
				_muda("anda")
		"anda":
			_vira(para, dt, 3.2 * rv)
			if pode:
				if d > 4.0:
					alvo = dir * 3.0 * rv
				if _espera <= 0.0:
					_escolhe(d, frente().dot(dir))
			else:
				var volta: Vector3 = casa - global_position
				volta.y = 0
				if volta.length() > 1.5:
					alvo = volta.normalized() * 2.6
		"morde":
			if t < 0.6:
				_vira(para, dt, 4.0)
			elif not _acertou and t > 0.78:
				_acertou = true
				Som.toca("quebra", -5.0, 1.8)
				if d < 5.2 and frente().dot(dir) > 0.55 and baixo < 3.2:
					h.recebe(2, global_position)
			alvo = frente() * (5.0 if t > 0.66 and t < 0.86 else 0.0)
			if t > 1.45:
				_descansa(0.8)
		"mira": # raspa o pé e trava a direção antes de correr
			if t < 0.95 / rv:
				_vira(para, dt, 6.0)
				_reto = frente()
			if fmod(t, 0.4) < dt:
				Efeito.poeira(jogo, global_position + Vector3(0, 0.1, 0) - frente(), 5, 1.6)
				Som.toca("pouso", 0.0, 0.6)
			if t > 1.25 / rv:
				_muda("corre")
				Som.toca("rex", -4.0, 1.25)
		"corre":
			alvo = _reto * 14.5
			if not _acertou and d < 2.5 and baixo < 2.6:
				_acertou = true
				h.recebe(2, global_position - _reto)
			if fmod(t, 0.24) < dt:
				jogo.camera.treme(0.16)
				Som.toca("pouso", 2.0, 0.55)
			var c := Vector2(global_position.x, global_position.z) - Mundo.CIRCULO
			if c.length() > 11.8 and c.dot(Vector2(_reto.x, _reto.z)) > 0.0:
				_vel = -_reto * 3.0
				_muda("tonta")
				Som.toca("quebra", 1.0)
				jogo.camera.treme(0.7)
				Efeito.poeira(jogo, global_position + _reto * 1.8, 16, 3.0)
				jogo.hud.avisa("Ele bateu na pedra! Ataque!", 1.8)
			elif t > 2.6:
				_descansa(0.6)
		"cauda":
			if not _acertou and t > 0.55:
				_acertou = true
				Som.toca("corte_forte", 1.0, 0.55)
				if d < 5.0 and baixo < 0.9: # pulando, passa por baixo
					h.recebe(2, global_position)
			if t > 0.45 and t < 0.95:
				rotation.y += dt * TAU / 0.5
			if t > 1.35:
				_descansa(0.8)
		"pedras":
			if not _acertou and t > 0.7:
				_acertou = true
				Som.toca("rex", 1.0, 0.9)
				jogo.camera.treme(0.6)
				for i in 5 if rv < 1.1 else 8:
					var q := Vector2(h.global_position.x, h.global_position.z)
					if i > 0:
						q += Vector2.from_angle(randf() * TAU) * randf_range(2.4, 6.5)
					q = Mundo.CIRCULO + (q - Mundo.CIRCULO).limit_length(13.0)
					Pedregulho.cai(jogo, q.x, q.y, i * 0.22)
			if t > 2.3:
				_descansa(0.5)
		"tonta":
			if t > 3.0:
				_descansa(0.5)
		"morre":
			if t < 9.0 and t > 2.6 and not manso:
				manso = true
				jogo.sombra_sumiu(self)
			if d < 2.0:
				h.global_position.x = global_position.x + dir.x * 2.0
				h.global_position.z = global_position.z + dir.z * 2.0
			_anima(dt)
			return
	_vel = _vel.move_toward(alvo, (55.0 if estado == "corre" else 16.0) * dt)
	var p: Vector3 = global_position + _vel * dt
	var c := Vector2(p.x, p.z) - Mundo.CIRCULO
	c = Mundo.CIRCULO + c.limit_length(12.2)
	global_position = Mundo.no_chao(c.x, c.y)
	if d < 1.7 and d > 0.01 and h.acao != "rolar" and baixo < 3.0:
		h.global_position.x = global_position.x + dir.x * 1.7
		h.global_position.z = global_position.z + dir.z * 1.7
	_anima(dt)


## Nunca repete o mesmo ataque, para o jogador ver todos.
func _escolhe(d: float, de_frente: float) -> void:
	var a: String = "mira"
	if d < 5.0 and de_frente < 0.2:
		a = "cauda"
	elif d < 5.0:
		a = "morde" if _ultimo != "morde" else ["cauda", "mira"][randi() % 2]
	elif _ultimo == "mira":
		a = "pedras"
	_ultimo = a
	_muda(a)
	Som.toca("sombra_avisa", -1.0, 0.5)


func _descansa(tempo: float) -> void:
	_espera = tempo / _raiva()
	_muda("anda")


func _anima(dt: float) -> void:
	_anda += _vel.length() * dt * (0.95 if estado != "corre" else 0.75)
	var s: float = sin(_anda)
	var tempo: float = Time.get_ticks_msec() * 0.001
	var forca: float = clampf(_vel.length() / 3.0, 0.0, 1.0)
	var inc: float = 0.03 * sin(tempo * 1.7)
	var y: float = 0.13 * absf(cos(_anda)) * forca
	var boca: float = 0.12 + 0.05 * sin(tempo * 1.7)
	var cx: float = 0.0
	var cy: float = 0.14 * sin(tempo * 0.9)
	var olho: float = 1.0
	var rabo: float = 0.16 * sin(tempo * 1.6) + 0.1 * s
	var rapido: float = 9.0
	match estado:
		"preso":
			y = -1.4 + 0.05 * sin(tempo * 1.6)
			inc = -0.1
			cx = -0.5
			cy = 0.0
			boca = 0.05
			olho = 0.12
		"puxa": # joga o corpo para os lados e para trás, brigando com as correntes
			var k: float = smoothstep(0.0, 0.8, t)
			y = -1.4 * (1.0 - k) - 0.35 * k * maxf(0.0, sin(t * 4.2))
			inc = 0.24 * k * sin(t * 4.2)
			_corpo.rotation.z = 0.13 * k * sin(t * 2.6)
			_corpo.position.x = 0.35 * k * sin(t * 2.6)
			cy = 0.6 * k * sin(t * 3.4)
			cx = 0.12 * sin(t * 5.0)
			boca = 0.35 + 0.35 * absf(sin(t * 2.1))
			olho = 1.5
			rabo = 0.5 * sin(t * 5.0)
			_pe[0].position.z = 0.3 - 0.3 * k * maxf(0.0, sin(t * 2.6))
			_pe[1].position.z = 0.3 - 0.3 * k * maxf(0.0, -sin(t * 2.6))
			rapido = 12.0
		"ruge":
			var k: float = smoothstep(0.0, 0.45, t)
			inc = 0.34 - 0.62 * k + 0.02 * sin(t * 50.0)
			cx = 0.35 - 0.1 * k + 0.05 * sin(t * 44.0)
			cy = 0.16 * sin(t * 2.4)
			boca = 1.05 * smoothstep(0.1, 0.4, t) * (1.0 - smoothstep(2.4, 2.8, t))
			olho = 1.7
			rapido = 12.0
		"acorda":
			var k: float = smoothstep(0.1, 0.7, t)
			y = -0.3 * sin(k * PI)
			inc = 0.3 * k
			cx = 0.3 * k
			boca = 0.85 * smoothstep(0.5, 0.8, t)
			olho = 1.5
		"morde":
			inc = 0.3 if t < 0.72 else -0.42
			boca = 0.95 if t < 0.8 else 0.02
			cx = 0.2 if t < 0.72 else -0.1
			olho = 1.5
			rapido = 10.0 if t < 0.72 else 26.0
		"mira":
			inc = -0.24
			cx = 0.18
			boca = 0.4
			olho = 1.7
			_pe[0].rotation.x = 0.5 * sin(t * 15.0)
		"corre":
			inc = -0.26
			cx = 0.22
			boca = 0.8
			olho = 1.7
		"cauda":
			inc = 0.1
			rabo = -0.7 if t < 0.45 else 0.5
			cy = 0.5 if t < 0.45 else -0.4
			rapido = 14.0
		"pedras":
			inc = 0.42 if t < 1.5 else 0.0
			cx = 0.45 if t < 1.5 else 0.0
			boca = 0.95 if t > 0.6 and t < 1.6 else 0.2
		"tonta":
			y = -0.75
			inc = -0.16
			cy = 0.5 * sin(t * 5.0)
			cx = -0.3
			boca = 0.45
			olho = 0.35
		"morre":
			y = -1.35 * smoothstep(0.4, 1.4, t)
			inc = 0.05
			cx = -0.12 + 0.05 * sin(tempo)
			boca = 0.1
			olho = 1.0 if manso else 0.1
			rabo = 0.3 * sin(tempo * 2.4) if manso else 0.0
	var a: float = 1.0 - exp(-rapido * dt)
	if estado != "puxa":
		_corpo.rotation.z = lerpf(_corpo.rotation.z, 0.0, a)
		_corpo.position.x = lerpf(_corpo.position.x, 0.0, a)
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inc, a)
	_corpo.position.y = lerpf(_corpo.position.y, y, a)
	_cab.rotation.x = lerpf(_cab.rotation.x, cx - inc * 0.6, a)
	_cab.rotation.y = lerpf(_cab.rotation.y, cy, a)
	_boca.rotation.x = lerpf(_boca.rotation.x, -boca, a)
	_olhos.scale = _olhos.scale.lerp(Vector3(1, olho, 1), a)
	for r in _rabo:
		r.rotation.y = lerpf(r.rotation.y, rabo, a)
	for i in 2:
		_br[i].rotation.x = 0.15 * sin(tempo * 3.0 + i)
		if estado != "mira":
			var dobra: float = -y * 0.42 # agachado, dobra as pernas
			_pe[i].rotation.x = lerpf(_pe[i].rotation.x, s * (1.0 if i == 0 else -1.0) * 0.6 * forca + dobra, a)


func apanha(dano: int, _empurra: Vector3) -> void:
	if not viva() or estado in PARADO or estado == "acorda":
		return
	var antes: int = vida
	vida = maxi(0, vida - (dano * 2 if aberto() else 1))
	Som.toca("acerto", 0.0, 0.7)
	Efeito.faisca(jogo, global_position + Vector3(0, 2.2, 0) + frente(), Color(1.0, 0.75, 0.3) if aberto() else Boneco.VIOLETA.lightened(0.3), 16)
	_pisca()
	jogo.camera.treme(0.15)
	for limite: int in [18, 9]:
		if antes > limite and vida <= limite:
			jogo._solta_coleta("coracao", global_position + frente() * 3.0)
			jogo._solta_coleta("coracao", global_position + frente() * 3.0 + Vector3(1, 0, 0))
	if vida <= 0:
		_vel = Vector3.ZERO
		_muda("morre")
		_coleira.visible = false
		Som.toca("escudo", 2.0, 0.6)
		Efeito.faisca(jogo, global_position + Vector3(0, 3.6, 0) + frente() * 1.5, Boneco.VIOLETA.lightened(0.2), 50)
