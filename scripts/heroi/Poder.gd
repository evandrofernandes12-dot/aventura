class_name Poder
extends Node3D
## Poderes (botão roxo) e especiais (botão dourado) dos quatro heróis. Cada um vive sozinho na cena até acabar.
## Chefe não é puxado, preso nem erguido: só leva o dano.

const DURA: Dictionary = {"valete": 3.0, "mago": 3.4, "trovao": 3.2, "flamejante": 3.6} # especial, em segundos
const FOGO := Color(1.0, 0.42, 0.08)

var jogo: Jogo
var h: Heroi
var tipo: String
var t: float = 0.0
var alvo: Sombra
var _fez: int = 0
var _presos: Dictionary = {} # Sombra -> de onde saiu
var _coisas: Array[Node3D] = []
var _centro := Vector3.ZERO
var _dir := Vector3.FORWARD
var _filma: bool = false
var _tomada: int = -1
var _lado_cam: float = 0.0
var _escureceu: bool = false
var _tocou: Dictionary = {} # Sombra -> quando as pedras acertaram


static func solta(heroi: Heroi, qual: String, quem: Sombra) -> Poder:
	var p := Poder.new()
	p.h = heroi
	p.jogo = heroi.jogo
	p.tipo = qual
	p.alvo = quem
	p._dir = heroi.frente()
	heroi.jogo.add_child(p)
	p.global_position = heroi.global_position
	p.call("_comeca_" + qual)
	return p


func _physics_process(dt: float) -> void:
	t += dt
	if h.vida <= 0 or jogo.estado == "cena": # a história não espera o golpe acabar
		_fim()
		return
	call("_" + tipo, dt)


func _fim() -> void:
	set_physics_process(false)
	queue_free()


func _exit_tree() -> void:
	for s: Variant in _presos.keys():
		if is_instance_valid(s):
			(s as Sombra).set_physics_process(true)
	if _escureceu:
		jogo.mundo.penumbra(1.0)
	if is_instance_valid(h):
		if h.poder == self:
			h.poder = null
		if tipo == "fenix":
			h.boneco.position.y = 0.0
	if _filma and jogo.estado != "cena":
		jogo.camera.solta = false


# ------------------------------------------------------------------ ferramentas

func _vivas(de: Vector3, raio: float) -> Array[Sombra]:
	var l: Array[Sombra] = []
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and Vector2(s.global_position.x - de.x, s.global_position.z - de.z).length() < raio + 0.4 * s.tamanho and absf(s.global_position.y - de.y) < 7.0:
			l.append(s)
	return l


func _prende(s: Sombra) -> bool:
	if s.nome_chefe != "":
		return false
	if not _presos.has(s):
		_presos[s] = s.global_position
		s.set_physics_process(false)
	return true


func _larga(s: Sombra) -> void:
	if _presos.has(s):
		var p: Vector3 = s.limita(s.global_position)
		s.global_position = Vector3(p.x, (_presos[s] as Vector3).y, p.z)
		_presos.erase(s)
		s.set_physics_process(true)


func _fere(s: Sombra, dano: int, empurra: Vector3) -> void:
	s.apanha(h.forca(dano), empurra)
	if is_instance_valid(s) and not s.viva():
		_larga(s)


func _fere_todas(de: Vector3, raio: float, dano: int, empurra: float) -> int:
	var l: Array[Sombra] = _vivas(de, raio)
	for s in l:
		var d: Vector3 = s.global_position - de
		d.y = 0.0
		_fere(s, dano, d.normalized() * empurra)
	jogo.jornada.bate(de, Vector3.ZERO, raio, -1.0)
	return l.size()


## Onde o especial cai: em cima do inimigo mais perto ou à frente do herói.
func _onde(longe: float = 6.0) -> Vector3:
	var s: Sombra = jogo.mais_perto(h.global_position, 13.0)
	var p: Vector3 = s.global_position if s != null else h.global_position + h.frente() * longe
	return _chao(p)


func _chao(p: Vector3) -> Vector3:
	var c: float = Mundo.altura(p.x, p.z)
	return Vector3(p.x, c if c > -20.0 else h.global_position.y, p.z)


func _penumbra(k: float) -> void:
	_escureceu = true
	jogo.mundo.penumbra(k)


## Aparece e some esticando: serve para material repartido, que não dá para apagar.
static func _entra_sai(n: Node3D, tam: float, a: float, b: float, agora: float) -> void:
	n.scale = Vector3.ONE * maxf(0.001, tam * smoothstep(0.0, 1.0, clampf(agora / a, 0.0, 1.0)) * (1.0 - smoothstep(0.0, 1.0, clampf((agora - b) / 0.35, 0.0, 1.0))))


# ------------------------------------------------------------------ Mago: pedras rúnicas em volta

func _comeca_pedras() -> void:
	Som.toca("selo", -4.0, 1.2)
	h.pedras = 2
	for i in 5:
		_coisas.append(Multi.pedra_runica(self, i, Vector3.ZERO, Vector3.ZERO, 0.01))
	var c := Multi.circulo(self, 0, 3.4, Multi.JADE, 0.5, 0.6)
	c.rotation_degrees.x = -90
	c.position.y = 0.08
	_coisas.append(c)


func _pedras(_dt: float) -> void:
	var dura: float = 9.0 if h.sabe(3) else 7.0
	global_position = h.global_position
	for i in 5:
		var a: float = t * 3.4 + TAU * i / 5.0
		var r: float = 1.45 * smoothstep(0.0, 0.4, t)
		_coisas[i].position = Vector3(cos(a) * r, 1.05 + 0.22 * sin(t * 2.6 + i * 1.7), sin(a) * r)
		_coisas[i].rotation = Vector3(0.2 * sin(t * 2.0 + i), -a - PI / 2, 0.15 * cos(t * 2.3 + i))
		_entra_sai(_coisas[i], 1.35, 0.3 + 0.08 * i, dura - 0.4, t)
	_entra_sai(_coisas[5], 3.4, 0.35, dura - 0.4, t)
	for s in _vivas(h.global_position, 1.75):
		if t - float(_tocou.get(s, -9.0)) > 0.65:
			_tocou[s] = t
			h.acerta_de_longe(s, 1, (s.global_position - h.global_position).normalized() * 6.0)
			Efeito.faisca(jogo, Tiro.peito(s), Multi.JADE, 10)
	jogo.jornada.bate(h.global_position, Vector3.ZERO, 1.3, -1.0)
	if h.pedras <= 0 and t < dura - 0.4: # as duas defesas acabaram
		t = dura - 0.4
	if t > dura:
		h.pedras = 0
		_fim()


# ------------------------------------------------------------------ Trovão: tornado

func _comeca_tornado() -> void:
	Som.toca("asas", 0.0, 0.6)
	Som.toca("impulso", -3.0, 0.6)
	_coisas.append(Multi.tornado(self))
	_centro = _chao(h.global_position + _dir * 1.6)
	global_position = _centro


func _tornado(dt: float) -> void:
	var dura: float = 3.4
	var quer: Vector3 = h.global_position + _dir * 6.5
	if is_instance_valid(alvo) and alvo.viva():
		quer = alvo.global_position if not _presos.has(alvo) else _centro
	_centro = _chao(_centro.move_toward(Vector3(quer.x, _centro.y, quer.z), 8.0 * dt))
	global_position = _centro
	_entra_sai(_coisas[0], 1.0, 0.3, dura - 0.35, t)
	if fmod(t, 0.16) < dt:
		Efeito.poeira(jogo, _centro, 3, 2.6)
		if randf() < 0.45:
			var a: float = randf() * TAU
			Efeito.raio(jogo, _centro + Vector3(0, 3.6, 0), _centro + Vector3(cos(a), 0.2, sin(a)), 0.6)
	if t < dura - 0.4:
		for s in _vivas(_centro, 5.6):
			if not _prende(s):
				continue
			var p: Vector3 = s.global_position - _centro
			p.y = 0.0
			var perto: float = move_toward(p.length(), 0.9, 7.5 * dt)
			p = (p.normalized() if p.length() > 0.05 else Vector3.RIGHT).rotated(Vector3.UP, 7.0 * dt) * perto
			var lim: Vector3 = s.limita(_centro + p)
			s.global_position = Vector3(lim.x, move_toward(s.global_position.y, _centro.y + (1.1 if perto < 1.6 else 0.3), 3.0 * dt), lim.z)
			s.rotation.y += 10.0 * dt
		if t > 0.7 + 0.8 * _fez:
			_fez += 1
			for s in _vivas(_centro, 2.4):
				if s.nome_chefe != "":
					h.acerta_de_longe(s, 1, Vector3.ZERO)
				else:
					_fere(s, 2 if h.sabe(3) and _fez == 3 else 1, Vector3.ZERO)
			jogo.jornada.bate(_centro, Vector3.ZERO, 2.0, -1.0)
	for s: Variant in _presos.keys():
		if not is_instance_valid(s):
			_presos.erase(s)
		elif t >= dura - 0.4:
			_larga(s)
	if t > dura:
		_fim()


# ------------------------------------------------------------------ Flamejante: ergue e arremessa com a mente

func _comeca_ergue() -> void:
	Som.toca("magia", -1.0, 0.55)
	Som.toca("portal", -9.0, 1.4)
	for s in _vivas(h.global_position, 11.5):
		if _presos.size() < 3 and _prende(s):
			_coisas.append(Multi.halo(jogo, Tiro.peito(s), 2.6 * s.tamanho, FOGO, 0.9))
			_coisas[-1].set_meta("quem", s)
	if _presos.is_empty(): # sem ninguém leve por perto: arranca pedras em brasa do chão
		for i in 3:
			var n := Node3D.new()
			add_child(n)
			var f := Forma.new()
			f.pedra(i, Vector3(0.42, 0.36, 0.4), Vector3.ZERO, Color(0.2, 0.12, 0.12))
			f.pedra(i + 1, Vector3(0.3, 0.42, 0.3), Vector3(0.04, 0.02, 0.05), Color(1.0, 0.4, 0.06), Vector3(20, 40, 0), Forma.NEON)
			f.no(n)
			Multi.chama(n, Vector3(0, -0.1, 0), 0.9, 1.1, i * 2.1)
			n.position = (h.frente() * 1.6 + h.frente().cross(Vector3.UP) * (i - 1) * 1.5)
			n.set_meta("de", n.position)
			_coisas.append(n)


func _ergue(dt: float) -> void:
	if _presos.is_empty() and _fez == 0 and not _coisas.is_empty() and _coisas[0].has_meta("de"):
		_pedras_de_fogo(dt)
		return
	var sobe: float = smoothstep(0.1, 0.55, t)
	if t < 0.85:
		for s: Variant in _presos.keys():
			if is_instance_valid(s):
				var de: Vector3 = _presos[s]
				(s as Sombra).global_position = de + Vector3(0.05 * sin(t * 40.0), 1.9 * sobe, 0)
				(s as Sombra).rotation.y += dt * 5.0
	elif t < 1.02: # arremessa todos contra o mesmo lugar
		if _fez == 0:
			_fez = 1
			_centro = Vector3.ZERO
			for s: Variant in _presos.keys():
				if is_instance_valid(s):
					_centro += (_presos[s] as Vector3) / _presos.size()
			_centro += _dir * 1.2
			Som.toca("lanca", 0.0, 0.7)
		for s: Variant in _presos.keys():
			if is_instance_valid(s):
				var p: Vector3 = (s as Sombra).limita(_centro)
				(s as Sombra).global_position = (s as Sombra).global_position.lerp(Vector3(p.x, (_presos[s] as Vector3).y, p.z), 1.0 - exp(-22.0 * dt))
	elif _fez == 1:
		_fez = 2
		var c: Vector3 = _chao(_centro)
		_explosao(c, 3.0)
		for s: Variant in _presos.keys():
			if is_instance_valid(s):
				_larga(s)
				var d: Vector3 = (s as Sombra).global_position - c
				d.y = 0.0
				_fere(s, 4 if h.sabe(3) else 3, d.normalized() * 6.0)
		for s in _vivas(c, 2.6): # quem estava embaixo também leva
			if not _tocou.has(s) and s.nome_chefe != "":
				h.acerta_de_longe(s, 2, Vector3.ZERO)
		jogo.jornada.bate(c, Vector3.ZERO, 3.0, -1.0)
	for n in _coisas:
		var s: Variant = n.get_meta("quem")
		if _fez == 2 or not is_instance_valid(s):
			n.visible = false
		else:
			n.global_position = Tiro.peito(s)
	if t > 1.3:
		for n in _coisas:
			n.queue_free()
		_fim()


func _pedras_de_fogo(dt: float) -> void:
	var foi: bool = true
	for i in _coisas.size():
		var n: Node3D = _coisas[i]
		var parte: float = 0.6 + 0.16 * i
		n.rotation += Vector3(4, 5, 0) * dt
		if t < parte:
			n.position = (n.get_meta("de") as Vector3) + Vector3(0, lerpf(-0.4, 2.3, smoothstep(0.0, 0.5, t)), 0)
			n.scale = Vector3.ONE * smoothstep(0.0, 0.3, t + 0.05)
			foi = false
		elif n.visible:
			foi = false
			if not n.has_meta("vel"):
				var fim: Vector3 = Tiro.peito(alvo) if is_instance_valid(alvo) and alvo.viva() else _chao(h.global_position + _dir * 8.0) + h.frente().cross(Vector3.UP) * (i - 1) * 1.2
				n.set_meta("vel", (fim - n.global_position).normalized() * 24.0)
				n.set_meta("falta", (fim - n.global_position).length())
				Som.toca("lanca", -4.0, 0.8 + 0.1 * i)
			n.global_position += (n.get_meta("vel") as Vector3) * dt
			n.set_meta("falta", float(n.get_meta("falta")) - 24.0 * dt)
			if float(n.get_meta("falta")) <= 0.2:
				n.visible = false
				_explosao(n.global_position, 1.9)
				for s in _vivas(n.global_position, 1.8):
					h.acerta_de_longe(s, 2 if h.sabe(3) else 1, (n.get_meta("vel") as Vector3).normalized() * 4.0)
				jogo.jornada.bate(n.global_position - Vector3(0, 0.8, 0), Vector3.ZERO, 1.6, -1.0)
	if foi or t > 3.0:
		_fim()


func _explosao(c: Vector3, raio: float) -> void:
	Efeito.estouro(jogo, c + Vector3(0, 0.5, 0), raio, FOGO)
	Efeito.faisca(jogo, c + Vector3(0, 0.6, 0), Color(1.0, 0.6, 0.15), 26)
	Efeito.poeira(jogo, c, 8, 2.2)
	Som.toca("estouro", -1.0, 0.8)
	jogo.camera.treme(0.3)


# ------------------------------------------------------------------ especial do Valete: chuva do baralho inteiro

func _comeca_baralho() -> void:
	_centro = _onde()
	_penumbra(0.45)
	Som.toca("missao", -3.0, 1.3)
	for i in 4:
		_coisas.append(Multi.carta(self, i, Vector3.ZERO, Vector3.ZERO, 2.6, false))
		_coisas[-1].visible = false
	for i in 32:
		var n: Node3D = _coisas[i % 4].duplicate() as Node3D
		add_child(n)
		n.visible = true
		var a: float = i * 2.4
		n.set_meta("cai", _chao(_centro + Vector3(cos(a), 0, sin(a)) * sqrt((i + 0.5) / 32.0) * 7.0))
		n.set_meta("quando", 0.95 + 1.2 * fmod(i * 0.618, 1.0))
		_coisas.append(n)


func _baralho(dt: float) -> void:
	var o: Vector3 = h.global_position
	for i in range(4, _coisas.size()):
		var n: Node3D = _coisas[i]
		var q: float = n.get_meta("quando")
		if t < 0.8: # as cartas saem da mão e rodam em volta dele
			var a: float = t * 6.0 + TAU * i / 32.0
			var r: float = 1.9 * smoothstep(0.0, 0.5, t)
			n.global_position = o + Vector3(cos(a) * r, 0.6 + 1.6 * t + 0.35 * sin(a * 3.0), sin(a) * r)
			n.rotation = Vector3(0.2, -a + PI / 2, 0.3 * sin(a * 2.0))
			n.scale = Vector3.ONE * 1.5
		elif t < q: # sobem para o céu
			var de: Vector3 = n.global_position
			n.global_position = de.lerp((n.get_meta("cai") as Vector3) + Vector3(0, 9.0, 0), 1.0 - exp(-7.0 * dt))
			n.rotation += Vector3(5, 3, 7) * dt
			n.scale = Vector3.ONE * 3.6
		else: # e caem rasgando
			var u: float = (t - q) / 0.34
			var c: Vector3 = n.get_meta("cai")
			if u < 1.0:
				n.global_position = c + Vector3(0, lerpf(9.0, 0.36, u), 0)
				n.rotation = Vector3(0, i * 1.3, 0)
			elif not n.has_meta("bateu"):
				n.set_meta("bateu", true)
				n.global_position = c + Vector3(0, 0.36, 0)
				n.rotation = Vector3(0.25 * sin(i * 2.0), i * 1.3, 0.25 * cos(i * 3.0)) # fincada no chão
				Efeito.faisca(jogo, c + Vector3(0, 0.3, 0), Multi.ROSA if i % 4 < 2 else Multi.CIANO, 6)
				if i % 3 == 0:
					Som.toca("corte_forte", -8.0, randf_range(1.2, 1.7))
			elif t > 2.65:
				n.scale = Vector3.ONE * maxf(0.001, 3.6 * (1.0 - (t - 2.65) / 0.3))
	if _fez < 3 and t > 1.35 + 0.5 * _fez:
		_fez += 1
		jogo.camera.treme(0.35)
		Som.toca("estouro", -3.0, 1.2)
		Efeito.estouro(jogo, _centro + Vector3(0, 0.3, 0), 7.5, [Multi.ROSA, Multi.CIANO, Multi.ROSA][_fez - 1])
		_fere_todas(_centro, 8.0, 2, 3.0)
	if t > 2.4 and _escureceu:
		_clareia()
	if t > float(DURA["valete"]):
		_fim()


func _clareia() -> void:
	_escureceu = false
	jogo.mundo.penumbra(1.0, 0.5)


# ------------------------------------------------------------------ especial do Mago: a runa gigante

func _comeca_runona() -> void:
	_centro = _onde()
	global_position = _centro
	_penumbra(0.4)
	Som.toca("fenda", 0.0, 0.7)
	Som.toca("selo", -2.0, 0.6)
	var chao := Multi.circulo(self, 0, 15.0, Multi.JADE, 0.3)
	chao.rotation_degrees.x = -90
	chao.position.y = 0.14
	_coisas.append(chao)
	var olho: float = atan2(jogo.camera.global_position.x - _centro.x, jogo.camera.global_position.z - _centro.z)
	for k in 2: # a runa de luz, com uma segunda camada para dar volume
		var r := Multi.circulo(self, 2, 9.0, [Multi.JADE, Multi.AMBAR][k], 0.0, [1.0, 0.45][k])
		r.rotation.y = olho
		_coisas.append(r)
	_coisas.append(Multi.halo(self, Vector3(0, 3.6, 0), 13.0, Multi.JADE, 0.0))
	for i in 9:
		var a: float = TAU * i / 9.0
		var p := Multi.pedra_runica(self, i, Vector3(cos(a) * 6.4, -1.0, sin(a) * 6.4), Vector3(0, -rad_to_deg(a) + 90, 0), 3.2)
		_coisas.append(p)


func _runona(_dt: float) -> void:
	var sobe: float = smoothstep(0.25, 1.1, t)
	var some: float = 1.0 - smoothstep(2.55, 2.8, t)
	_coisas[0].scale = Vector3.ONE * maxf(0.01, 15.0 * smoothstep(0.0, 0.45, t) * some)
	for k in 2:
		var r: Node3D = _coisas[1 + k]
		var infla: float = 1.0 + 0.55 * smoothstep(2.3, 2.7, t) + 0.05 * k * sin(t * 9.0)
		r.position = Vector3(0, lerpf(-3.8, 3.4, sobe), 0)
		r.scale = Vector3.ONE * maxf(0.01, (6.4 + 0.4 * k) * infla * some)
	((_coisas[3] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("forca", 0.5 * sobe * some)
	for i in range(4, _coisas.size()):
		_coisas[i].position.y = lerpf(-1.0, 1.5 + 0.3 * sin(t * 3.0 + i), smoothstep(0.1 + 0.04 * i, 0.7 + 0.04 * i, t))
		_coisas[i].scale = Vector3.ONE * maxf(0.01, 3.2 * some)
	if t > 0.5 and t < 2.3: # ninguém sai do círculo
		for s in _vivas(_centro, 8.0):
			if _prende(s):
				s.global_position.y = lerpf(s.global_position.y, (_presos[s] as Vector3).y + 0.9 + 0.12 * sin(t * 5.0 + s.global_position.x), 0.12)
	if _fez < 2 and t > 1.2 + 0.5 * _fez:
		_fez += 1
		Som.toca("relampago", -6.0, 0.7)
		jogo.camera.treme(0.25)
		for s in _vivas(_centro, 8.0):
			Efeito.faisca(jogo, Tiro.peito(s), Multi.JADE, 14)
		_fere_todas(_centro, 8.0, 1, 0.0)
	elif _fez == 2 and t > 2.4:
		_fez = 3
		for s: Variant in _presos.keys():
			if is_instance_valid(s):
				_larga(s)
		_presos.clear()
		jogo.camera.treme(0.7)
		Som.toca("estouro", 2.0, 0.6)
		Som.toca("sol", -4.0, 0.8)
		Efeito.estouro(jogo, _centro + Vector3(0, 0.6, 0), 8.5, Multi.JADE)
		Efeito.faisca(jogo, _centro + Vector3(0, 3.0, 0), Multi.AMBAR, 60)
		Efeito.rachadura(jogo, _centro, Multi.JADE)
		_fere_todas(_centro, 8.6, 4, 9.0)
		_clareia()
	if t > float(DURA["mago"]):
		_fim()


# ------------------------------------------------------------------ especial da Trovão: tempestade na tela inteira

func _comeca_tempestade() -> void:
	_penumbra(0.28)
	Som.toca("asas", 0.0, 0.5)
	Som.toca("relampago", -5.0, 0.6)
	var f := Forma.new()
	var r := RandomNumberGenerator.new()
	r.seed = 21
	for i in 54: # teto de nuvens
		var a: float = i * 2.4
		var d: float = sqrt(i / 54.0) * 17.0
		f.bola(r.randf_range(1.6, 2.9), Vector3(cos(a) * d, r.randf_range(-0.5, 0.7) - 0.05 * d, sin(a) * d), Color(0.13, 0.11, 0.3).lerp(Color(0.32, 0.3, 0.56), r.randf()), Vector3(1.4, 0.6, 1.4))
	var n := Node3D.new()
	add_child(n)
	f.no(n, false)
	_coisas.append(n)
	_coisas.append(Multi.tornado(self, 0.55))
	_coisas.append(Multi.halo(self, Vector3(0, 2.4, 0), 5.0, Multi.RAIO, 0.5))


func _tempestade(dt: float) -> void:
	global_position = h.global_position
	_coisas[0].position = Vector3(0, 8.6, 0)
	_coisas[0].rotation.y += 0.5 * dt
	_entra_sai(_coisas[0], 1.0, 0.6, 2.75, t)
	_entra_sai(_coisas[1], 0.55, 0.4, 2.6, t)
	_entra_sai(_coisas[2], 5.0 + 0.8 * sin(t * 30.0), 0.4, 2.6, t)
	if t > 0.55 and t < 2.6 and fmod(t, 0.09) < dt: # raios por toda a tela
		var a: float = randf() * TAU
		var p: Vector3 = _chao(h.global_position + Vector3(cos(a), 0, sin(a)) * randf_range(3.0, 13.0))
		Efeito.raio(jogo, Vector3(p.x + randf_range(-1.5, 1.5), h.global_position.y + 8.0, p.z), p, 1.5)
		if randf() < 0.4:
			Efeito.faisca(jogo, p + Vector3(0, 0.2, 0), Multi.RAIO, 8)
	if _fez < 3 and t > 0.95 + 0.6 * _fez:
		_fez += 1
		jogo.camera.treme(0.5)
		Som.toca("relampago", 0.0, [1.0, 0.85, 0.7][_fez - 1])
		jogo.mundo.penumbra(1.5, 0.0)
		jogo.mundo.penumbra(0.28, 0.25)
		for s in _vivas(h.global_position, 16.0):
			var c: Vector3 = Tiro.peito(s)
			Efeito.raio(jogo, c + Vector3(randf_range(-1, 1), 7.5, randf_range(-1, 1)), c, 1.7)
			Efeito.estouro(jogo, c, 1.6 * s.tamanho, Multi.RAIO)
		_fere_todas(h.global_position, 16.0, 2, 3.0)
	if t > 2.55 and _escureceu:
		_clareia()
	if t > float(DURA["trovao"]):
		_fim()


# ------------------------------------------------------------------ especial da Flamejante: a Fênix de Fogo

func _comeca_fenix() -> void:
	_centro = _onde(8.0)
	_dir = _centro - h.global_position
	_dir.y = 0.0
	_dir = _dir.normalized() if _dir.length() > 0.5 else h.frente()
	h.olha(_dir)
	_penumbra(0.4)
	_filma = true
	jogo.camera.solta = true
	Som.toca("asas", 0.0)
	Som.toca("sol", -4.0, 0.7)
	for i in 10: # anel de fogo que gira com ela
		_coisas.append(Multi.chama(self, Vector3.ZERO, 0.7, 1.0, i * 1.3))
	_coisas.append(Multi.passaro(jogo, 1.5))
	_coisas[-1].visible = false


func _fenix(dt: float) -> void:
	global_position = h.global_position
	var alto: float = 3.6 * smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(3.0, 3.5, t))
	h.boneco.position.y = alto
	h.boneco.rotation.y = atan2(-_dir.x, -_dir.z) + TAU * 3.0 * smoothstep(0.35, 1.25, t)
	var lado: Vector3 = _dir.cross(Vector3.UP)
	var peito: Vector3 = h.global_position + Vector3(0, alto + 1.0, 0)
	for i in 10:
		var a: float = t * 11.0 + TAU * i / 10.0
		var r: float = 1.5 * smoothstep(0.3, 0.7, t)
		_coisas[i].global_position = peito + Vector3(cos(a) * r, -0.9 + 0.17 * i, sin(a) * r)
		_coisas[i].scale = Vector3(0.75, 1.05, 0.75) * maxf(0.001, smoothstep(0.3, 0.6, t) * (1.0 - smoothstep(1.3, 1.6, t)))
	var f: Node3D = _coisas[10]
	if is_instance_valid(f) and t > 1.0 and _fez == 0: # vem por trás, passa por ela e mergulha
		f.visible = true
		if not has_meta("grito"):
			set_meta("grito", true)
			Som.toca("aguia", 2.0, 0.6)
			Som.toca("rugido", -7.0, 1.6)
		var tras: Vector3 = peito - _dir * 13.0 + Vector3(0, 3.0, 0)
		var cima: Vector3 = peito + _dir * 3.0 + Vector3(0, 2.4, 0)
		var u: float = clampf((t - 1.0) / 0.85, 0.0, 1.0)
		var v: float = clampf((t - 1.85) / 0.45, 0.0, 1.0)
		var p: Vector3 = tras.lerp(cima, u) if v <= 0.0 else cima.lerp(_centro + Vector3(0, 0.6, 0), v * v)
		var rumo: Vector3 = (cima - tras) if v <= 0.0 else (_centro - cima + _dir * 2.0) # nunca reto para baixo
		f.global_position = p
		f.look_at(p + rumo, Vector3.UP)
		f.rotate_object_local(Vector3.RIGHT, deg_to_rad(lerpf(-42.0, -72.0, smoothstep(0.0, 0.4, v)))) # cabeça na frente
		var bate: float = 1.0 + 0.16 * sin(t * 15.0)
		f.scale = Vector3(1.5 * bate, 1.5, 1.5) * smoothstep(0.0, 0.25, t - 1.0)
		if fmod(t, 0.05) < dt:
			Efeito.faisca(jogo, p, Color(1.0, 0.55, 0.1), 7)
		if v >= 1.0:
			_fez = 1
			f.queue_free()
			_explosao(_centro, 8.0)
			Efeito.rachadura(jogo, _centro, FOGO)
			Som.toca("estouro", 3.0, 0.5)
			jogo.camera.treme(0.8)
			_fere_todas(_centro, 9.0, 4, 8.0)
			_fogueira()
	elif _fez > 0 and _fez < 3 and t > 2.3 + 0.32 * _fez: # o chão continua queimando
		_fez += 1
		_fere_todas(_centro, 9.0, 1, 1.0)
	if t > 2.9 and _escureceu:
		_clareia()
	_camera_fenix(peito, lado, dt)
	if t > float(DURA["flamejante"]):
		_fim()


func _fogueira() -> void:
	for i in 22:
		var a: float = i * 2.4
		var p: Vector3 = _chao(_centro + Vector3(cos(a), 0, sin(a)) * sqrt(i / 22.0) * 7.5)
		var c := Multi.chama(jogo, Vector3.ZERO, 1.7, 2.3, i * 1.9)
		c.global_position = p - Vector3(0, 0.1, 0)
		var tw: Tween = c.create_tween()
		c.scale = Vector3(0.3, 0.1, 0.3)
		tw.tween_property(c, "scale", Vector3(1.7, 2.4, 1.7), 0.18)
		tw.tween_interval(0.7 + 0.02 * i)
		tw.tween_property(c, "scale", Vector3(0.3, 0.01, 0.3), 0.4)
		tw.tween_callback(c.queue_free)


## Duas tomadas: de frente, com a fênix crescendo atrás dela, e por trás, vendo o mergulho.
func _camera_fenix(peito: Vector3, lado: Vector3, dt: float) -> void:
	if jogo.estado != "jogo":
		return
	var tomada: int = 0 if t < 1.85 else 1
	if _tomada != tomada:
		_tomada = tomada
		_lado_cam = _melhor_lado(lado, tomada)
	var cam: CameraAventura = jogo.camera
	var de: Vector3
	var para: Vector3
	if tomada == 0:
		de = h.global_position + _dir * lerpf(5.2, 7.0, t / 1.85) + lado * _lado_cam + Vector3(0, 1.3, 0)
		para = peito + Vector3(0, 0.3 + 0.5 * t, 0)
	else:
		de = h.global_position - _dir * 5.6 + lado * _lado_cam + Vector3(0, 2.3, 0)
		para = _centro.lerp(peito, 0.55)
	de.y = maxf(de.y, Mundo.altura(de.x, de.z) + 0.5)
	cam.look_at_from_position(de, para)
	cam.sacode(dt)
	cam.giro = atan2(-_dir.x, -_dir.z)


## De que lado filmar para nenhuma árvore ficar na frente.
func _melhor_lado(lado: Vector3, tomada: int) -> float:
	var melhor: float = 2.2
	var folga: float = -1.0
	for x: float in [2.2, -2.2, 0.8, -0.8, 4.0, -4.0]:
		var a: Vector3 = h.global_position + _dir * (6.5 if tomada == 0 else -5.6) + lado * x
		var f: float = 3.0
		for o in jogo.mundo.obstaculos:
			var c := Vector2(o.x, o.y)
			f = minf(f, c.distance_to(Geometry2D.get_closest_point_to_segment(c, Vector2(a.x, a.z), Vector2(h.global_position.x, h.global_position.z))) - o.z)
		if f > folga + 0.3:
			folga = f
			melhor = x
	return melhor
