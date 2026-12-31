class_name Poder
extends Node3D
## Poderes (botão roxo) e especiais (botão dourado) dos quatro heróis. Cada um vive sozinho na cena até acabar.
## Chefe não é puxado, preso nem erguido: só leva o dano.

const DURA: Dictionary = {"valete": 3.0, "mago": 3.4, "trovao": 3.2, "flamejante": 3.6} # especial, em segundos
const INTRO: Dictionary = {"valete": 1.25, "mago": 1.6, "trovao": 1.4, "flamejante": 1.25} # cena do herói se concentrando
const ESPECIAIS: Array[String] = ["baralho", "runona", "tempestade", "fenix"]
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
var _espera: float = 0.0 # quanto falta da cena de concentração
var _gelados: Array[Sombra] = [] # inimigos parados durante essa cena
var _cam_de := Vector3.ZERO
var _cam_para := Vector3.ZERO
var _mira := Vector3.ZERO
var _vitima: Sombra # quem a câmera mostra levando o golpe
var _vitima_p := Vector3.ZERO
var _vitima_t: float = 1.0
var _lento: bool = false
var _luz: OmniLight3D # luz de cinema: acompanha quem está em cena
var _placas: Array[Node3D] = []
var _aura: MeshInstance3D # círculo atrás do Mago


static func solta(heroi: Heroi, qual: String, quem: Sombra) -> Poder:
	var p := Poder.new()
	p.h = heroi
	p.jogo = heroi.jogo
	p.tipo = qual
	p.alvo = quem
	p._dir = heroi.frente()
	heroi.jogo.add_child(p)
	p.global_position = heroi.global_position
	if qual in ESPECIAIS:
		p._concentra()
	else:
		p.call("_comeca_" + qual)
	return p


func _physics_process(dt: float) -> void:
	if _espera > 0.0:
		if h.vida <= 0 or jogo.estado == "cena":
			_fim()
			return
		_espera -= dt
		_cena_concentra(INTRO[h.quem] - _espera, dt)
		if _espera <= 0.0:
			_degela()
			for n in _coisas:
				n.queue_free()
			_coisas.clear()
			Som.fala(h.quem, "especial")
			global_position = h.global_position
			_tomada = -1
			call("_comeca_" + tipo)
		return
	t += dt
	if h.vida <= 0 or jogo.estado == "cena": # a história não espera o golpe acabar
		_fim()
		return
	call("_" + tipo, dt)
	if _filma and is_inside_tree() and not is_queued_for_deletion():
		_camera_golpe(dt)


func _fim() -> void:
	set_physics_process(false)
	queue_free()


func _exit_tree() -> void:
	_degela()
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
	if _filma:
		jogo.cine = false
		if is_instance_valid(jogo.tico):
			jogo.tico.visible = true
			jogo.tico.global_position = h.global_position - h.frente() * 1.5 + Vector3(0, 2.2, 0)
		for n in _placas:
			if is_instance_valid(n):
				n.visible = true
		if is_instance_valid(jogo.toque):
			jogo.toque.modulate.a = 1.0
		if jogo.estado != "cena":
			jogo.camera.fov = 62.0
			jogo.camera.solta = false


# ------------------------------------------------------------------ cinema dos especiais

## O tempo para: a câmera vai ao rosto do herói enquanto ele junta a força.
func _concentra() -> void:
	_espera = INTRO[h.quem]
	_filma = true
	jogo.cine = true
	jogo.camera.solta = true
	jogo.toque.modulate.a = 0.0
	jogo.hud.avisa("", 0.0)
	jogo.hud.grita(str(Classe.DADOS[h.quem]["grito"]), Classe.cor(h.quem))
	for s in jogo.sombras:
		if is_instance_valid(s) and s.is_physics_processing() and s.global_position.distance_to(h.global_position) < 45.0:
			s.set_physics_process(false)
			_gelados.append(s)
	_penumbra(0.3)
	jogo.tico.visible = false
	for n in jogo.find_children("*", "Label3D", true, false):
		if (n as Node3D).visible:
			(n as Node3D).visible = false
			_placas.append(n)
	_luz = OmniLight3D.new()
	_luz.light_color = Classe.cor(h.quem).lerp(Color.WHITE, 0.45)
	_luz.omni_range = 7.0
	_luz.light_energy = 1.6
	add_child(_luz)
	Som.fala(h.quem, "intro")
	Som.toca("para_tempo", -7.0, 0.7)
	Som.toca("carrega", -2.0, 1.0)
	match h.quem:
		"valete":
			_coisas.append(Multi.carta(self, 2, Vector3.ZERO, Vector3.ZERO, 0.55))
		"mago":
			for k in 2:
				_coisas.append(Multi.circulo(self, k, 0.1, [Multi.JADE, Multi.AMBAR][k], [1.6, -1.1][k], 1.0))
		"trovao":
			_coisas.append(Multi.halo(self, Vector3.ZERO, 0.6, Multi.RAIO, 0.8))
		_:
			for i in 8:
				_coisas.append(Multi.chama(self, Vector3.ZERO, 0.5, 0.8, i * 1.7))


func _degela() -> void:
	for s in _gelados:
		if is_instance_valid(s):
			s.set_physics_process(true)
	_gelados.clear()


func _cena_concentra(u: float, dt: float) -> void:
	var k: float = u / float(INTRO[h.quem])
	var f: Vector3 = h.frente()
	var lado: Vector3 = f.cross(Vector3.UP)
	var o: Vector3 = h.global_position
	var solta: float = smoothstep(0.7, 0.86, k)
	match h.quem:
		"valete":
			_coisas[0].global_position = h.boneco.mao("D") + Vector3(0, 0.2, 0) + f * 0.04
			_coisas[0].rotation = Vector3(0, h.boneco.rotation.y + PI + 0.5 * sin(u * 5.0) * (1.0 - solta), 0.2 + 14.0 * solta * k)
			if fmod(u, 0.1) < dt:
				Efeito.faisca(jogo, h.boneco.mao("D"), [Multi.ROSA, Multi.CIANO][int(u * 10.0) % 2], 3)
		"mago":
			var meio: Vector3 = (h.boneco.mao("D") + h.boneco.mao("E")) * 0.5 + f * 0.16
			for i in 2:
				_coisas[i].global_position = meio + f * 0.05 * i
				_coisas[i].look_at(meio + f * 3.0)
				_coisas[i].scale = Vector3.ONE * maxf(0.01, (0.55 + 0.25 * i) * smoothstep(0.0, 0.5, k) * (1.0 + 1.4 * solta))
				if solta > 0.0: # no fim os círculos passam para trás dele
					_coisas[i].global_position = (meio + f * 0.05 * i).lerp(o + Vector3(0, 1.5, 0) - f * (0.5 + 0.2 * i), solta)
		"trovao":
			var alto: Vector3 = h.boneco.mao("D") if k > 0.75 else o + Vector3(0, 0.9, 0)
			_coisas[0].global_position = alto
			_coisas[0].scale = Vector3.ONE * (1.2 + 2.2 * k + 0.4 * sin(u * 50.0))
			h.boneco.sopra = Vector3(randf_range(-9, 9), 16, randf_range(-9, 9)) * k
			if fmod(u, 0.11) < dt:
				var q := Vector3(randf_range(-0.7, 0.7), randf_range(0.1, 1.7), randf_range(-0.7, 0.7))
				Efeito.raio(jogo, o + q, o + Vector3(-q.x, 1.9 - q.y, -q.z), 0.3)
			if k > 0.8 and _tomada < 9:
				_tomada = 9
				Efeito.raio(jogo, alto + Vector3(0.6, 12.0, 0.4), alto, 2.2)
				Som.toca("relampago", 0.0, 1.0)
				jogo.camera.treme(0.4)
		_:
			h.boneco.sopra = Vector3(0, 14, 0) * k - f * 5.0
			for i in 8:
				var a: float = u * 2.6 + TAU * i / 8.0
				var r: float = lerpf(1.5, 0.95, k) + 0.7 * solta
				_coisas[i].global_position = o + Vector3(cos(a) * r, -0.05, sin(a) * r)
				_coisas[i].scale = Vector3.ONE * maxf(0.001, smoothstep(0.0, 0.3, k - 0.03 * i) * (0.55 + 0.35 * k))
	# de perto, no rosto, por baixo; no fim a câmera recua e mostra o corpo inteiro
	if _cam_de == Vector3.ZERO:
		_lado_cam = -1.0 if _folga_cam(o + Vector3(0, 1.4, 0), o + f * 3.4 - lado * 1.4 + Vector3(0, 1.0, 0)) >= _folga_cam(o + Vector3(0, 1.4, 0), o + f * 3.4 + lado * 1.4 + Vector3(0, 1.0, 0)) else 1.0
	var rosto: Vector3 = h.boneco.cabeca()
	_luz.global_position = rosto + f * 1.6 + lado * _lado_cam * -1.1 + Vector3(0, 0.7, 0)
	var longe: float = smoothstep(0.58, 0.82, k)
	var de: Vector3 = (rosto + f * lerpf(1.25, 1.02, k) + lado * _lado_cam * 0.42 + Vector3(0, -0.12, 0)).lerp(o + f * 3.4 + lado * _lado_cam * 1.4 + Vector3(0, 0.55, 0), longe)
	var para: Vector3 = (rosto + Vector3(0, -0.12, 0)).lerp(o + Vector3(0, 1.05, 0), longe)
	_poe_camera(de, para, lerpf(38.0, 52.0, longe), dt)


## Quanto do caminho entre o assunto e a câmera está livre (1 = tudo).
func _folga_cam(foco: Vector3, de: Vector3) -> float:
	var b: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(foco, de, 1))
	var k: float = 1.0 if b.is_empty() else foco.distance_to(b["position"]) / foco.distance_to(de)
	for o in jogo.mundo.obstaculos:
		var c := Vector2(o.x, o.y)
		var p2 := Vector2(foco.x, foco.z)
		if c.distance_to(p2) > o.z + 0.3 and c.distance_to(Geometry2D.get_closest_point_to_segment(c, p2, Vector2(de.x, de.z))) < o.z + 0.35:
			k = minf(k, 0.55)
	return k


func _poe_camera(de: Vector3, para: Vector3, campo: float, dt: float) -> void:
	var b: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(para, de, 1))
	if not b.is_empty():
		de = para.lerp(b["position"], 0.88)
	var chao: float = Mundo.altura(de.x, de.z)
	if chao > -20.0:
		de.y = maxf(de.y, chao + 0.3)
	_cam_de = de
	_cam_para = para
	jogo.camera.fov = campo
	jogo.camera.look_at_from_position(de, para)
	jogo.camera.sacode(dt)


## Um lugar para filmar em volta do assunto, sem parede nem árvore no meio. `rumo` é o ângulo preferido.
func _angulo(foco: Vector3, rumo: float, longe: float, alto: float) -> float:
	var melhor: float = rumo
	var nota: float = -1.0
	for x: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]:
		var a: float = rumo + x
		var f: float = _folga_cam(foco, foco + Vector3(sin(a) * longe, alto, cos(a) * longe)) - 0.02 * absf(x)
		if f > nota + 0.08:
			nota = f
			melhor = a
	return melhor


## Tomadas de cada especial: [começa, qual]. heroi = ele no meio da magia; alvo = o inimigo levando; tudo = de longe, a explosão.
const TOMADAS: Dictionary = {
	"baralho": [[0.0, "heroi"], [0.95, "alvo"], [2.02, "tudo"]],
	"runona": [[0.0, "heroi"], [1.0, "alvo"], [2.12, "tudo"]],
	"tempestade": [[0.0, "heroi"], [0.85, "alvo"], [1.85, "tudo"]],
	"fenix": [[2.3, "alvo"], [2.8, "tudo"]],
}
const PANCADA: Dictionary = {"baralho": 1.35, "runona": 1.7, "tempestade": 0.95, "fenix": 2.3} # hora em que o tempo quase para


func _camera_golpe(dt: float) -> void:
	if jogo.estado != "jogo":
		return
	var qual: String = ""
	var n: int = -1
	var desde: float = 0.0
	for i in (TOMADAS[tipo] as Array).size():
		var c: Array = TOMADAS[tipo][i]
		if t >= float(c[0]):
			qual = c[1]
			n = i
			desde = c[0]
	if n < 0:
		return # a fênix abre com as tomadas dela
	if _vitima == null and _vitima_p == Vector3.ZERO:
		_acha_vitima()
	if qual == "alvo" and _vitima_p == Vector3.ZERO: # golpe no vazio: mostra de longe
		qual = "tudo"
	var u: float = t - desde
	var o: Vector3 = h.global_position
	var meio: Vector3 = o if tipo == "tempestade" else _centro
	var rumo: float = atan2(_centro.x - o.x, _centro.z - o.z) if tipo != "tempestade" else atan2(h.frente().x, h.frente().z)
	if _vitima_p != Vector3.ZERO and tipo == "tempestade":
		rumo = atan2(_vitima_p.x - o.x, _vitima_p.z - o.z)
	var troca: bool = _tomada != 10 + n
	_tomada = 10 + n
	match qual:
		"heroi": # por baixo, com o céu atrás
			if troca:
				_lado_cam = _angulo(o + Vector3(0, 1.6, 0), rumo + 0.45, 3.6, -0.9)
			var a: float = _lado_cam + 0.22 * u
			_poe_camera(o + Vector3(sin(a) * (3.4 + 0.7 * u), 0.55, cos(a) * (3.4 + 0.7 * u)), o + Vector3(0, 1.45 + 0.6 * u, 0), 58.0, dt)
			_luz.global_position = _cam_de.lerp(o, 0.4) + Vector3(0, 1.4, 0)
			if tipo == "runona":
				if _aura == null:
					_aura = Multi.circulo(self, 0, 3.6, Multi.JADE, 2.0)
				_aura.scale = Vector3.ONE * maxf(0.01, 3.6 * smoothstep(0.0, 0.35, u))
				_aura.global_position = h.boneco.cabeca() - (_cam_de - o).normalized() * 0.8
				_aura.look_at(_aura.global_position + (_aura.global_position - _cam_de))
		"alvo": # o rosto do inimigo quando leva
			var foi: bool = is_instance_valid(_vitima) and _vitima.viva()
			if foi:
				_vitima_p = Tiro.peito(_vitima)
			var tam: float = _vitima_t
			var longe: float = 2.7 + 1.7 * tam
			if troca:
				_lado_cam = _angulo(_vitima_p, atan2(o.x - _vitima_p.x, o.z - _vitima_p.z) + 0.6, longe, 0.1 * tam)
				_mira = _vitima_p
				if _aura != null:
					_aura.visible = false
				if foi and _vitima.nome_chefe == "": # vira o rosto para quem atacou
					_vitima.rotation.y = atan2(-(o.x - _vitima_p.x), -(o.z - _vitima_p.z))
			_mira = _mira.lerp(_vitima_p, 1.0 - exp(-9.0 * dt))
			var a: float = _lado_cam - 0.28 * u
			longe *= 1.0 - 0.1 * u
			_poe_camera(_mira + Vector3(sin(a) * longe, (1.3 if tipo == "fenix" else -0.1) * tam, cos(a) * longe), _mira + Vector3(0, 0.18 * tam, 0), 50.0, dt)
			_luz.global_position = _cam_de.lerp(_mira, 0.35) + Vector3(0, 1.2 * tam, 0)
			_luz.omni_range = 5.0 + 3.0 * tam
			if not _lento and t >= float(PANCADA[tipo]):
				_lento = true
				if foi:
					_vitima.tranco((_vitima_p - o) * Vector3(1, 0, 1))
					Efeito.faisca(jogo, _vitima_p, Classe.cor(h.quem), 30)
				jogo.devagar(0.22, 0.5)
		_: # de longe, por trás do herói
			if troca:
				_lado_cam = _angulo(o + Vector3(0, 1.6, 0), rumo + PI - 0.35, 6.4, 1.6)
			var a: float = _lado_cam + 0.1 * u
			var r: float = 5.4 + 1.3 * u
			_poe_camera(o + Vector3(sin(a) * r, 2.5 + 0.4 * u, cos(a) * r), o.lerp(meio, 0.5) + Vector3(0, 1.4, 0), 62.0, dt)


func _acha_vitima() -> void:
	var c: Vector3 = h.global_position if tipo == "tempestade" else _centro
	var l: Array[Sombra] = _vivas(c, 14.0 if tipo == "tempestade" else 7.5)
	if l.is_empty():
		return
	l.sort_custom(func(a: Sombra, b: Sombra) -> bool: return a.global_position.distance_squared_to(c) - a.tamanho * 40.0 < b.global_position.distance_squared_to(c) - b.tamanho * 40.0)
	_vitima = l[0]
	_vitima_p = Tiro.peito(_vitima)
	_vitima_t = _vitima.tamanho_na_tela()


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
				(s as Sombra).global_position = de + Vector3(0.05 * sin(t * 40.0), 2.7 * sobe, 0)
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


# ------------------------------------------------------------------ segundo golpe do Valete: o bastão bate e o som corre até os inimigos

const SOM_V := 14.0 # rapidez da onda
const SOM_R := 11.5 # até onde ela vai
const SOM_A := 1.15 # meia abertura do leque
var _im: ImmediateMesh


func _luz_solta(caminho: String) -> ImmediateMesh:
	var im := ImmediateMesh.new()
	var n := MeshInstance3D.new()
	n.mesh = im
	n.top_level = true
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = 40.0
	var m := ShaderMaterial.new()
	m.shader = load(caminho)
	n.material_override = m
	add_child(n)
	n.global_transform = Transform3D.IDENTITY
	return im


func _comeca_onda() -> void:
	_centro = _chao(h.global_position + _dir * 0.9)
	if is_instance_valid(alvo) and alvo.viva():
		var q: Vector3 = alvo.global_position - _centro
		q.y = 0.0
		if q.length() > 0.5:
			_dir = q.normalized()
	_im = _luz_solta("res://assets/shaders/onda.gdshader")
	Som.toca("onda", 3.0)
	Som.toca("quebra", -5.0, 0.6)
	jogo.camera.treme(0.7)
	Efeito.poeira(jogo, _centro, 22, 3.4)
	Efeito.faisca(jogo, _centro + Vector3(0, 0.2, 0), Multi.ROSA, 14)
	Efeito.faisca(jogo, _centro + Vector3(0, 0.2, 0), Multi.CIANO, 14)
	h.boneco.sopra = -_dir * 40.0 + Vector3(0, 12, 0)
	jogo.bateu_no_chao(_centro)


func _onda(_dt: float) -> void:
	_im.clear_surfaces()
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var base: float = atan2(_dir.x, _dir.z)
	var viva: bool = false
	for k in 5: # cinco batidas: vermelha, azul, vermelha...
		var r: float = (t - 0.115 * k) * SOM_V + 0.5
		if r < 0.5 or r > SOM_R:
			continue
		viva = true
		var some: float = (1.0 - smoothstep(SOM_R * 0.55, SOM_R, r)) * (1.0 - 0.13 * k)
		var cor: Color = Multi.ROSA if k % 2 == 0 else Multi.CIANO
		var alta: float = (1.75 - 0.16 * k) * (0.45 + 0.55 * smoothstep(0.5, 3.0, r))
		var ant: Array = []
		for i in 37:
			var u: float = i / 36.0 * 2.0 - 1.0
			var d := Vector3(sin(base + u * SOM_A), 0, cos(base + u * SOM_A))
			var pe: Vector3 = _chao(_centro + d * r) + Vector3(0, 0.07, 0)
			var atras: Vector3 = _chao(_centro + d * maxf(0.2, r - 1.3)) + Vector3(0, 0.07, 0)
			var c := Color(cor, some * (1.0 - pow(absf(u), 4.0)))
			var agora: Array = [pe, pe + Vector3(0, alta, 0) + d * 0.25, atras, u * SOM_A * maxf(2.0, r) * 0.5, c]
			if i > 0:
				_quadra(ant[0], agora[0], agora[1], ant[1], ant[3], agora[3], 0.0, 1.0, ant[4], c)
				_quadra(ant[0], agora[0], agora[2], ant[2], ant[3], agora[3], 1.001, 2.0, ant[4], c)
			ant = agora
		if k == 0 and fmod(t, 0.05) < _dt:
			var a: float = base + randf_range(-0.8, 0.8)
			Efeito.poeira(jogo, _chao(_centro + Vector3(sin(a), 0, cos(a)) * r), 5, 2.0)
		for s in _vivas(_centro, minf(r + 0.5, SOM_R)): # a crista passou por ele
			var q: Vector3 = s.global_position - _centro
			q.y = 0.0
			if q.length() > 2.2 and absf(angle_difference(base, atan2(q.x, q.z))) > SOM_A:
				continue
			var levou: int = _tocou.get(s, 0)
			if levou > k:
				continue
			_tocou[s] = k + 1
			if k in [0, 3]:
				Efeito.faisca(jogo, Tiro.peito(s), cor, 14)
				Som.toca("acerto", -4.0, 0.7)
				jogo.camera.treme(0.25)
				_fere(s, (3 if k == 0 else 2) + (1 if k == 0 and h.sabe(3) else 0), q.normalized() * (9.0 if k == 0 else 5.0))
	if not viva: # superfície vazia não pode
		for i in 3:
			_im.surface_add_vertex(_centro)
	_im.surface_end()
	for s: Variant in _tocou: # quem levou a onda vibra por dentro
		if is_instance_valid(s) and (s as Sombra).viva():
			(s as Sombra)._corpo.position.x = 0.07 * sin(t * 95.0) * (1.0 - smoothstep(0.7, 1.1, t))
	if _fez < 4 and t > 0.12 * _fez:
		jogo.jornada.bate(_centro + _dir * (1.6 + 2.4 * _fez), Vector3.ZERO, 2.0, -1.0)
		_fez += 1
	if t > 1.35:
		_fim()


func _quadra(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua: float, ub: float, va: float, vb: float, ca: Color, cb: Color) -> void:
	for v: Array in [[a, ua, va, ca], [b, ub, va, cb], [c, ub, vb, cb], [a, ua, va, ca], [c, ub, vb, cb], [d, ua, vb, ca]]:
		_im.surface_set_color(v[3])
		_im.surface_set_uv(Vector2(v[1], v[2]))
		_im.surface_add_vertex(v[0])


## Deita o disco no chão, acompanhando a ladeira.
func _deita(n: Node3D, p: Vector3, tam: float, alto: float = 0.1) -> void:
	var e: float = 1.0
	var x: Vector3 = _chao(p + Vector3(e, 0, 0)) - _chao(p - Vector3(e, 0, 0))
	var z: Vector3 = _chao(p + Vector3(0, 0, e)) - _chao(p - Vector3(0, 0, e))
	var cima: Vector3 = z.cross(x).normalized()
	x = x.normalized()
	n.global_transform = Transform3D(Basis(x, x.cross(cima) * -1.0, cima) * Basis.from_scale(Vector3.ONE * maxf(0.001, tam)), _chao(p) + cima * alto)


func _portal(cor: Color, cor2: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = QuadMesh.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/portal.gdshader")
	m.set_shader_parameter("cor", cor)
	m.set_shader_parameter("cor2", cor2)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.top_level = true
	add_child(n)
	n.scale = Vector3.ONE * 0.001
	return n


# ------------------------------------------------------------------ segundo golpe do Mago: abre o chão, eles caem num portal e despencam de outro no céu

const CEU := 6.8 # altura do portal de cima
const BATE_CHAO := 1.12
var _caem: Array = []


func _comeca_abismo() -> void:
	Som.toca("portal", 0.0, 0.7)
	_centro = _chao(alvo.global_position) if is_instance_valid(alvo) else _onde(5.0)
	if is_instance_valid(alvo) and alvo.nome_chefe != "": # chefão não cabe no portal: correntes de runa saem de vários e o puxam para baixo
		tipo = "correntes"
		_comeca_correntes()
		return
	_coisas = [_portal(Multi.JADE, Multi.AMBAR), _portal(Multi.JADE, Multi.AMBAR)]
	for k in 2:
		var c := Multi.circulo(self, 0, 0.01, Multi.AMBAR, [0.9, -0.9][k], 0.9)
		c.top_level = true
		_coisas.append(c)


func _abismo(dt: float) -> void:
	if t < 0.2 and is_instance_valid(alvo) and alvo.viva():
		_centro = _chao(_centro.lerp(alvo.global_position, 1.0 - exp(-14.0 * dt)))
	var a: float = smoothstep(0.02, 0.24, t) * (1.0 - smoothstep(0.72, 0.92, t))
	var b: float = smoothstep(0.5, 0.7, t) * (1.0 - smoothstep(1.1, 1.3, t))
	_deita(_coisas[0], _centro, 5.4 * a, 0.12)
	_deita(_coisas[2], _centro, 6.9 * a, 0.16)
	for k in 2:
		var n: Node3D = _coisas[1 + 2 * k]
		n.global_position = _centro + Vector3(0, CEU + 0.05 * k, 0)
		n.scale = Vector3.ONE * maxf(0.001, [5.4, 6.9][k] * b)
		n.rotation_degrees.x = 90.0
	if _fez == 0 and t > 0.22:
		_fez = 1
		jogo.camera.treme(0.3)
		Som.toca("fenda", -3.0, 0.8)
		for s in _vivas(_centro, 2.7):
			if _prende(s):
				_caem.append([s, s.global_position, randf_range(0.0, 0.07)])
	for c: Array in _caem:
		if not is_instance_valid(c[0]):
			continue
		var s: Sombra = c[0]
		if not s.viva() or not _presos.has(s):
			continue
		var de: Vector3 = c[1]
		var u: float = t - 0.24 - float(c[2])
		var x: Vector3 = de.lerp(_centro, 0.45 * smoothstep(0.0, 0.4, u))
		for i in s._br.size(): # se debate
			s._br[i].rotation.x = 2.4 + 0.7 * sin(t * 26.0 + i * 2.0)
		if t < 0.74: # afunda
			s.global_position = Vector3(x.x, de.y - 16.0 * maxf(0.0, u) * maxf(0.0, u), x.z)
			s._corpo.rotation.x = -0.7 * smoothstep(0.0, 0.3, u)
			s.visible = s.global_position.y > de.y - 3.4
		else: # e despenca do céu
			var q: float = clampf((t - 0.74 - float(c[2])) / (BATE_CHAO - 0.74 - float(c[2])), 0.0, 1.0)
			s.global_position = Vector3(x.x, lerpf(_centro.y + CEU - 0.6, de.y, q * q), x.z)
			s._corpo.rotation.x = lerpf(2.6, 1.5, q)
			s.visible = q > 0.02
	if _fez == 1 and t > BATE_CHAO:
		_fez = 2
		Som.toca("fenda", 2.0, 0.6)
		Som.toca("quebra", 0.0, 0.6)
		jogo.camera.treme(0.8)
		Efeito.rachadura(jogo, _centro, Multi.JADE)
		Efeito.poeira(jogo, _centro, 30, 4.2)
		for c: Array in _caem:
			if is_instance_valid(c[0]) and _presos.has(c[0]):
				var s: Sombra = c[0]
				s.visible = true
				s._corpo.rotation.x = 0.0
				_larga(s)
				_fere(s, 5 if h.sabe(3) else 4, Vector3.ZERO)
				_tocou[s] = t
		for s in _vivas(_centro, 3.6): # quem está perto leva com eles em cima
			if not _tocou.has(s):
				_fere(s, 4, (s.global_position - _centro).normalized() * 7.0)
		jogo.jornada.bate(_centro, Vector3.ZERO, 3.0, -1.0)
	if t > 1.4:
		_fim()


static var _elo: TorusMesh


func _comeca_correntes() -> void:
	if _elo == null:
		_elo = TorusMesh.new()
		_elo.inner_radius = 0.075
		_elo.outer_radius = 0.135
		_elo.rings = 10
		_elo.ring_segments = 5
	var tam: float = alvo.tamanho
	for i in 6:
		var a: float = TAU * i / 6.0 + 0.3
		var p := _portal(Multi.JADE, Multi.AMBAR)
		var d := Vector3(cos(a), 0, sin(a))
		var pe: Vector3 = _chao(_centro + d * (2.6 + 1.5 * tam))
		if i % 2 == 1: # um sim, um não, no ar
			pe += Vector3(0, 3.4 + tam, 0)
			p.global_position = pe
			p.look_at(_centro + Vector3(0, 1.0 + tam, 0), Vector3.UP)
		p.set_meta("pe", pe)
		_coisas.append(p)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _elo
		mm.instance_count = 30
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.top_level = true
		n.material_override = Mundo.luz(Multi.AMBAR if i % 2 == 0 else Multi.JADE, 1.4)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.extra_cull_margin = 20.0
		add_child(n)
		n.global_transform = Transform3D.IDENTITY
		_coisas.append(n)


func _correntes(_dt: float) -> void:
	if not is_instance_valid(alvo) or not alvo.viva():
		_fim()
		return
	var abre: float = smoothstep(0.0, 0.22, t) * (1.0 - smoothstep(1.3, 1.55, t))
	var vai: float = smoothstep(0.2, 0.5, t) * (1.0 - smoothstep(1.2, 1.4, t))
	var puxa: float = 1.0 if (t > 0.5 and t < 0.68) or t > 1.0 else 0.0
	for i in 6:
		var p: Node3D = _coisas[i * 2]
		var pe: Vector3 = p.get_meta("pe")
		if i % 2 == 0:
			_deita(p, pe, 2.3 * abre, 0.12)
		else:
			p.scale = Vector3.ONE * maxf(0.001, 2.3 * abre)
		var mm: MultiMesh = (_coisas[i * 2 + 1] as MultiMeshInstance3D).multimesh
		var fim: Vector3 = Tiro.peito(alvo) + Vector3(sin(i * 2.1), cos(i * 1.7), cos(i * 2.1)) * 0.35 * alvo.tamanho
		var reta: Vector3 = fim - pe
		var olha := Basis.looking_at(reta.normalized(), Vector3.UP if absf(reta.normalized().y) < 0.95 else Vector3.RIGHT)
		for k in 30:
			var u: float = k / 29.0
			var barriga: float = sin(u * PI) * (0.55 * (1.0 - puxa) + 0.05 * sin(t * 80.0 + k)) # frouxa cai, puxada estica e treme
			var b: Basis = olha * Basis(Vector3.BACK, PI * 0.5 * (k % 2))
			mm.set_instance_transform(k, Transform3D((b * Basis.from_scale(Vector3(1.0, 1.0, 1.5))) if u <= vai else Basis.from_scale(Vector3.ONE * 0.0001), pe + reta * u - Vector3(0, barriga, 0)))
	if _fez < 2 and t > [0.52, 1.02][_fez]:
		_fez += 1
		Som.toca("corrente", 2.0, 0.7)
		Som.toca("fenda", -1.0, 0.7)
		jogo.camera.treme(0.6)
		Efeito.poeira(jogo, _centro, 18, 3.4)
		Efeito.faisca(jogo, Tiro.peito(alvo), Multi.AMBAR, 22)
		_fere(alvo, (5 if h.sabe(3) else 4) if _fez == 1 else 2, Vector3.ZERO)
	if t > 1.6:
		_fim()


# ------------------------------------------------------------------ segundo golpe da Trovão: chama o raio do céu, molda uma lança e arremessa

const LARGA_LANCA := 0.5
var _alvo_p := Vector3.ZERO
var _voou: float = 0.0


func _comeca_lanca() -> void:
	var n := Node3D.new()
	n.top_level = true
	add_child(n)
	for k in 3: # três desenhos do mesmo raio, que se revezam
		var f := Forma.new()
		Multi.raio(f, Vector3(0, 0, 1.25), Vector3(0, 0, -1.25), 0.03, 11 + k * 7, Multi.RAIO, 2)
		f.osso(Vector3(0, 0, 1.0), Vector3(0, 0, -1.5), 0.035, 0.008, Color(0.9, 0.97, 1.0), Forma.BRILHO)
		f.no(n, false)
	n.scale = Vector3.ONE * 0.01
	_coisas.append(n)
	_coisas.append(Multi.halo(jogo, h.boneco.mao("D"), 0.4, Multi.RAIO, 1.0))
	Som.toca("relampago", 1.0, 1.1)
	jogo.camera.treme(0.45)


func _lanca(dt: float) -> void:
	var n: Node3D = _coisas[0]
	var luz: Node3D = _coisas[1]
	for k in 3:
		(n.get_child(k) as Node3D).visible = int(t * 30.0) % 3 == k
	var palma: Vector3 = h.boneco.mao("D")
	if is_instance_valid(alvo) and alvo.viva():
		_alvo_p = Tiro.peito(alvo)
	elif _alvo_p == Vector3.ZERO:
		_alvo_p = _chao(h.global_position + _dir * 9.0)
	if t < LARGA_LANCA: # o céu descarrega na mão dela e a lança cresce
		if _fez < 4 and t > 0.075 * _fez:
			_fez += 1
			Efeito.raio(jogo, palma + Vector3(randf_range(-2.5, 2.5), 11.0, randf_range(-2.5, 2.5)), palma, 1.3)
			h.boneco.sopra = Vector3(randf_range(-14, 14), 12, randf_range(-14, 14))
		var g: float = smoothstep(0.05, 0.36, t)
		n.scale = Vector3.ONE * maxf(0.01, g * 1.15)
		n.global_position = palma
		n.look_at(_alvo_p + Vector3(0.001, 0, 0))
		n.scale = Vector3.ONE * maxf(0.01, g * 1.15)
		luz.global_position = palma
		luz.scale = Vector3.ONE * (0.4 + 1.7 * g)
		_centro = palma
		return
	if _voou == 0.0:
		Som.toca("lanca", 2.0, 0.8)
		Som.toca("raio", 0.0, 0.7)
		h.boneco.sopra = -_dir * 46.0
	if _fez < 10:
		_voou += dt * 38.0
		var falta: float = _centro.distance_to(_alvo_p)
		var p: Vector3 = _centro.lerp(_alvo_p, minf(1.0, _voou / maxf(0.1, falta)))
		n.look_at_from_position(p, _alvo_p + (_alvo_p - _centro).normalized())
		n.scale = Vector3.ONE * 1.35
		luz.global_position = p
		Efeito.faisca(jogo, p, Multi.RAIO, 3)
		if _voou >= falta:
			_fez = 10
			n.visible = false
			luz.visible = false
			var chao: Vector3 = _chao(_alvo_p)
			Efeito.raio(jogo, chao + Vector3(0.4, 12.0, 0.3), chao, 2.6)
			Efeito.rachadura(jogo, chao, Multi.RAIO)
			Efeito.poeira(jogo, chao, 22, 3.8)
			Efeito.faisca(jogo, _alvo_p, Multi.RAIO, 34)
			Som.toca("relampago", 3.0, 0.75)
			jogo.camera.treme(0.8)
			jogo.jornada.bate(chao, Vector3.ZERO, 2.6, -1.0)
			_centro = _alvo_p
			_voou = t
			var perto: Array[Sombra] = _vivas(_alvo_p, 5.5)
			perto.sort_custom(func(a: Sombra, b: Sombra) -> bool: return a.global_position.distance_squared_to(_alvo_p) < b.global_position.distance_squared_to(_alvo_p))
			for i in mini(5, perto.size()):
				_caem.append(perto[i])
			if not _caem.is_empty():
				_choca(0)
		return
	var vez: int = _fez - 9 # depois pula de um inimigo para o outro
	if vez < _caem.size() and t > _voou + 0.13 * vez:
		_fez += 1
		if is_instance_valid(_caem[vez]) and (_caem[vez] as Sombra).viva():
			_choca(vez)
	for i in mini(_caem.size(), _fez - 9): # quem levou fica estalando
		var s: Variant = _caem[i]
		if is_instance_valid(s) and (s as Sombra).viva() and randf() < dt * 13.0:
			var o: Vector3 = Tiro.peito(s)
			var q := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.6 * (s as Sombra).tamanho
			Efeito.raio(jogo, o + q, o - q, 0.35)
	if t > _voou + 0.85 and vez >= _caem.size():
		luz.queue_free()
		_fim()


func _choca(i: int) -> void:
	var s: Sombra = _caem[i]
	var p: Vector3 = Tiro.peito(s)
	if i > 0:
		for k in 2:
			Efeito.raio(jogo, _centro, p, 1.1 - 0.4 * k)
		Efeito.faisca(jogo, p, Multi.RAIO, 16)
		Som.toca("raio", -2.0, 0.9 + 0.1 * i)
		jogo.camera.treme(0.25)
	_centro = p
	var d: Vector3 = s.global_position - h.global_position
	d.y = 0.0
	_fere(s, (5 if h.sabe(3) else 4) if i == 0 else 3, d.normalized() * 5.0)


# ------------------------------------------------------------------ segundo golpe da Flamejante: ergue todo mundo com a mente, choca um no outro e esmaga no chão

const JUNTA := 0.82 # choca no ar
const ESMAGA := 1.16
const ALTO_M := 4.1


func _comeca_mente() -> void:
	Som.toca("magia", 0.0, 0.45)
	Som.toca("portal", -4.0, 0.6)
	_im = _luz_solta("res://assets/shaders/fita.gdshader")
	var chefe: bool = is_instance_valid(alvo) and alvo.nome_chefe != ""
	_centro = _chao(alvo.global_position if is_instance_valid(alvo) else h.global_position + _dir * 6.0)
	if not chefe:
		var perto: Array[Sombra] = _vivas(_centro, 4.6)
		for s in perto:
			if _caem.size() < 4 and _prende(s):
				_caem.append(s)
				s.set_meta("de", s.global_position)
	for i in 3 if _caem.is_empty() else 0: # chefe é pesado demais: ela arranca três rochas do chão
		var n := Node3D.new()
		n.top_level = true
		add_child(n)
		var f := Forma.new()
		f.pedra(i, Vector3(0.62, 0.5, 0.58), Vector3.ZERO, Color(0.13, 0.09, 0.085))
		f.pedra(i + 2, Vector3(0.44, 0.62, 0.44), Vector3(0.12, 0.05, 0.1), Color(0.17, 0.1, 0.085), Vector3(20, 40, 0))
		for k in 5: # rachaduras acesas
			var a: float = k * 1.25
			f.osso(Vector3(cos(a) * 0.55, -0.34, sin(a) * 0.55), Vector3(cos(a + 0.5) * 0.53, 0.38, sin(a + 0.5) * 0.53), 0.045, 0.02, Color(1.0, 0.35, 0.05), Forma.NEON)
		f.no(n)
		var lado: Vector3 = _dir.cross(Vector3.UP) * (i - 1) * 2.3
		n.global_position = _chao(h.global_position + _dir * (1.9 - 0.5 * absf(i - 1.0)) + lado) - Vector3(0, 1.3, 0)
		n.set_meta("de", n.global_position)
		Efeito.poeira(jogo, _chao(n.global_position), 9, 2.4)
		_coisas.append(n)
	for i in 14: # terra e cascalho sobem junto
		var n := Node3D.new()
		n.top_level = true
		add_child(n)
		var f := Forma.new()
		f.pedra(i % 3, Vector3.ONE * randf_range(0.07, 0.2), Vector3.ZERO, Color(0.42, 0.33, 0.26))
		f.no(n, false)
		var a: float = i * 2.4
		n.global_position = _chao(_centro + Vector3(cos(a), 0, sin(a)) * (0.7 + 0.17 * i))
		n.set_meta("de", n.global_position)
		n.set_meta("cascalho", true)
		_coisas.append(n)


func _mente(dt: float) -> void:
	var sobe: float = smoothstep(0.0, 0.6, t)
	var cai: float = pow(clampf((t - ESMAGA + 0.13) / 0.13, 0.0, 1.0), 2.0)
	h.boneco.sopra = h.boneco.sopra.lerp(Vector3(0, 13, 0) - _dir * 12.0, 0.4) if t < ESMAGA else h.boneco.sopra
	var palma: Vector3 = h.boneco.mao("D")
	var pontas: Array[Vector3] = []
	var vivos: int = 0
	for i in _caem.size():
		if not is_instance_valid(_caem[i]) or not _presos.has(_caem[i]):
			continue
		var s: Sombra = _caem[i]
		vivos += 1
		if _fez == 2:
			continue
		var de: Vector3 = s.get_meta("de")
		var a: float = TAU * i / _caem.size() + t * 1.6
		var roda: Vector3 = Vector3(cos(a), 0, sin(a)) * 2.1 if _caem.size() > 1 else Vector3.ZERO
		var junto: float = smoothstep(JUNTA - 0.14, JUNTA, t) # vão todos para o meio de uma vez
		var onde: Vector3 = de.lerp(_centro + roda, sobe).lerp(_centro + roda.normalized() * 0.45, junto)
		var alto: float = ALTO_M * sobe * (1.0 - cai) + 0.12 * sin(t * 7.0 + i * 2.0) * sobe * (1.0 - cai)
		s.global_position = Vector3(onde.x + 0.035 * sin(t * 47.0 + i), lerpf(de.y, _centro.y, junto) + alto, onde.z)
		s._corpo.rotation = Vector3(0.6 * sin(t * 3.0 + i), t * (1.2 + i), 0.5 * cos(t * 2.6 + i)) * sobe
		for k in s._br.size(): # se debate no ar
			s._br[k].rotation.x = 1.4 + 0.9 * sin(t * 19.0 + k * 2.4 + i)
		pontas.append(Tiro.peito(s))
	if vivos == 0 and not _caem.is_empty() and _fez < 2:
		_fez = 2
	if _caem.is_empty(): # as rochas rodam em volta dela e saem uma por uma
		if is_instance_valid(alvo) and alvo.viva():
			_centro = _chao(alvo.global_position)
		for i in 3:
			var n: Node3D = _coisas[i]
			var solta_em: float = 0.72 + 0.2 * i
			var topo: Vector3 = (n.get_meta("de") as Vector3) + Vector3(0, 4.2 + 0.35 * sin(t * 6.0 + i), 0)
			if t < solta_em:
				n.global_position = (n.get_meta("de") as Vector3).lerp(topo, smoothstep(0.0, 0.55, t)) + Vector3(0.03 * sin(t * 50.0), 0, 0)
				n.rotation += Vector3(0.9, 1.4, 0.4) * dt
				pontas.append(n.global_position)
			elif n.visible:
				var u: float = (t - solta_em) / 0.17
				var fim: Vector3 = Tiro.peito(alvo) if is_instance_valid(alvo) else _centro
				n.global_position = topo.lerp(fim, minf(1.0, u * u))
				if u >= 1.0:
					n.visible = false
					_explosao(fim, 2.4)
					Efeito.poeira(jogo, fim, 12, 3.4)
					Som.toca("quebra", 0.0, 0.7 + 0.1 * i)
					jogo.camera.treme(0.45)
					for s in _vivas(fim, 1.6):
						_fere(s, (2 if i == 2 or h.sabe(3) else 1), Vector3.ZERO)
					jogo.jornada.bate(_centro, Vector3.ZERO, 2.2, -1.0)
	for n in _coisas:
		if n.has_meta("cascalho"):
			var de: Vector3 = n.get_meta("de")
			var alto: float = (0.5 + 2.6 * fposmod(de.x * 7.3 + de.z * 3.1, 1.0)) * sobe * (1.0 - cai)
			n.global_position = de + Vector3(0, alto - 0.3 * smoothstep(ESMAGA + 0.1, ESMAGA + 0.35, t), 0)
			n.rotation += Vector3(1.3, 0.8, 1.1) * dt
	if _fez >= 2:
		pontas.clear()
	_fios(palma, pontas)
	if _fez == 0 and t > JUNTA:
		_fez = 1
		if _caem.size() > 1:
			var meio: Vector3 = _centro + Vector3(0, ALTO_M + 0.9, 0)
			Efeito.faisca(jogo, meio, FOGO, 30)
			Efeito.estouro(jogo, meio, 1.7, FOGO)
			Som.toca("estouro", 0.0, 0.7)
			jogo.camera.treme(0.4)
			for s: Variant in _caem.duplicate():
				if is_instance_valid(s) and _presos.has(s):
					_fere(s, 1, Vector3.ZERO)
	if _fez == 1 and t > ESMAGA:
		_fez = 2
		if not _caem.is_empty():
			Som.toca("fenda", 3.0, 0.6)
			Som.toca("quebra", 0.0, 0.7)
			Efeito.rachadura(jogo, _centro, FOGO)
			Efeito.poeira(jogo, _centro, 32, 4.6)
			Efeito.faisca(jogo, _centro + Vector3(0, 0.4, 0), FOGO, 34)
			jogo.camera.treme(0.9)
			for s: Variant in _caem.duplicate():
				if is_instance_valid(s) and _presos.has(s):
					(s as Sombra)._corpo.rotation = Vector3.ZERO
					_larga(s)
					_fere(s, 5 if h.sabe(3) else 4, Vector3.ZERO)
			for s in _vivas(_centro, 3.0):
				if not _caem.has(s):
					_fere(s, 2, Vector3.ZERO)
			jogo.jornada.bate(_centro, Vector3.ZERO, 2.8, -1.0)
	if t > ESMAGA + 0.35:
		_fim()


## Fios de brasa que ligam a mão dela a cada coisa erguida.
func _fios(de: Vector3, pontas: Array[Vector3]) -> void:
	_im.clear_surfaces()
	if pontas.is_empty():
		return
	var olho: Vector3 = jogo.camera.global_position
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var forca: float = smoothstep(0.05, 0.3, t)
	for p in pontas:
		var reta: Vector3 = p - de
		var lado: Vector3 = reta.cross(Vector3.UP).normalized()
		for k in 3:
			var ant: Array = []
			for i in 17:
				var u: float = i / 16.0
				var onda: float = sin(u * PI)
				var c: Vector3 = de + reta * u + (lado * sin(u * 7.0 - t * 11.0 + k * 2.1) + Vector3.UP * cos(u * 6.0 - t * 9.0 + k * 2.1)) * onda * 0.24 + Vector3.UP * onda * 0.5
				var b: Vector3 = (c - olho).cross(reta).normalized() * (0.07 + 0.07 * u)
				var agora: Array = [c - b, c + b, u, Color(1.0, 0.34 + 0.2 * k, 0.07, forca * (0.35 + 0.65 * u))]
				if i > 0:
					_quadra(ant[0], agora[0], agora[1], ant[1], ant[2], agora[2], 0.0, 1.0, ant[3], agora[3])
				ant = agora
	_im.surface_end()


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
	n.position.y = 8.6
	n.scale = Vector3.ONE * 0.01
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
	if jogo.estado != "jogo" or t >= 2.3:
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
	cam.fov = 62.0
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
