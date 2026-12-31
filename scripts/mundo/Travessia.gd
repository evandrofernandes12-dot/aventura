class_name Travessia
extends Node3D
## O pedaço comprido que vem antes da trilha de cada época, em três partes:
## emboscada grande → três Âncoras da Fenda bem guardadas → o Vigia. A forma do chão fica em Chegada.gd (no futuro, em Futuro.gd).

enum { EMBOSCADA, ANCORAS, VIGIA, PASSOU } # fica gravado: só acrescentar no fim
const GOLPES: int = 5 # quantos golpes uma âncora aguenta
## Medidas do vale e das ilhas: onde nasce, meio e raio da emboscada, cortinas, âncoras (afastado, z) e o Vigia.
const VALE: Dictionary = {"nasce": [318.0, 265.0, 200.0], "praca": [286.0, 12.0], "cortinas": [266.0, 202.0, 166.0], "ancoras": [[-5, 235], [6, 222], [-4, 210]], "vigia": [184.0, 12.0]}
const ILHAS: Dictionary = {"nasce": [274.0, 262.5, 201.0], "praca": [270.5, 9.0], "cortinas": [261.0, 199.4, 162.0], "ancoras": [[-6, 242], [6, 236], [-4, 208]], "vigia": [172.0, 10.5]}

var jogo: Jogo
var jornada: Jornada
var etapa: int = PASSOU
var vigia: Vigia
var _onda: int = 0
var _pausa: float = 1.5
var _meus: Array[Sombra] = []
var _ancoras: Array[Node3D] = []
var _raiva: float = 2.0
var _t: float = 0.0


static func medidas() -> Dictionary:
	return ILHAS if Mundo.regiao == 4 else VALE


static func _p(z: float, x: float = 0.0) -> Vector2:
	return Vector2(Chegada.eixo(z) + x, z)


func ligada() -> bool:
	return etapa < PASSOU


func nasce() -> Vector2:
	return _p(medidas()["nasce"][etapa])


func cortina() -> float:
	return medidas()["cortinas"][etapa]


func monta() -> void:
	if not ligada():
		return
	for i in range(etapa, 3):
		jornada._cortinas[3 + i] = jornada._cortina(medidas()["cortinas"][i])
	_comeca()


func _comeca() -> void:
	_meus.clear()
	var r4: bool = Mundo.regiao == 4
	match etapa:
		EMBOSCADA:
			if not r4: # batedores antes da praça
				for q: Array in [[-3.0, 307.0], [3.0, 304.0]]:
					_poe(_p(q[1], q[0]), Vector4(_p(q[1]).x, q[1], 7.5, 0), false)
		ANCORAS:
			for i in 3:
				_ancora(i)
				var c: Vector2 = _p(medidas()["ancoras"][i][1], medidas()["ancoras"][i][0])
				var onde := Vector4(lerpf(c.x, _p(c.y).x, 0.5), c.y, 7.0, 0) if not r4 else Vector4(0, 239 if i < 2 else 208, 9.5, 0)
				for k in 2 if i < 2 or r4 else 3:
					_poe(c + Vector2(2.6 if k % 2 == 0 else -2.6, 2.4 - 1.5 * k), onde, k == 0 and i > 0)
		VIGIA:
			var v: Array = medidas()["vigia"]
			var c: Vector2 = _p(v[0])
			vigia = Vigia.new()
			vigia.jogo = jogo
			vigia.ilha = Vector4(c.x, c.y, v[1], 0)
			vigia.indice = 61
			vigia.voz = ["", "sombra_avisa", "raptor", "mumia", "drone"][Mundo.regiao]
			vigia.position = Mundo.no_chao(c.x, c.y)
			vigia.rotation.y = PI
			jogo.add_child(vigia)
			jogo.sombras.append(vigia)


func _poe(p: Vector2, onde: Vector4, grande: bool) -> Sombra:
	var s: Sombra = jornada.bicho(p, onde, grande)
	if s.get_script() == Sombra and _meus.size() % 3 == 1: # no gelo, nem todos atiram de longe
		s.gelo = false
	_meus.append(s)
	return s


func vivos() -> int:
	return _meus.filter(func(s: Variant) -> bool: return is_instance_valid(s) and (s as Sombra).viva()).size()


func faltam() -> int:
	return _ancoras.size()


func mais_perto() -> Sombra:
	var m: Sombra = null
	var h: Vector3 = jogo.heroi.global_position
	for s: Variant in _meus:
		if is_instance_valid(s) and (s as Sombra).viva() and (m == null or (s as Sombra).global_position.distance_to(h) < m.global_position.distance_to(h)):
			m = s
	return m


func objetivo() -> String:
	match etapa:
		EMBOSCADA:
			return "Atravesse e vença a emboscada" if Mundo.regiao != 4 else "Vença a emboscada na ilha"
		ANCORAS:
			return "Quebre as Âncoras da Fenda  (%d de 3)" % (3 - faltam()) if faltam() > 0 else "Vença os guardas que restam"
		VIGIA:
			return "Vença: %s" % Vigia.APELIDOS[Mundo.regiao]
	return ""


func dica() -> String:
	return ["Vença a emboscada para passar", "Quebre as três âncoras para passar", "Vença o Vigia para passar"][etapa]


func meta() -> Vector3:
	match etapa:
		EMBOSCADA:
			var p: Vector2 = _p(medidas()["praca"][0])
			return Vector3(p.x, 1, p.y)
		ANCORAS:
			if faltam() == 0:
				var s: Sombra = mais_perto()
				return s.global_position if s != null else Vector3.INF
			var m := Vector3.INF
			for n in _ancoras:
				if m == Vector3.INF or n.position.distance_to(jogo.heroi.global_position) < m.distance_to(jogo.heroi.global_position):
					m = n.position
			return m
	var c: Vector2 = _p(medidas()["vigia"][0])
	return Vector3(c.x, 1, c.y)


## Alguém da travessia caiu. Devolve true se era o Vigia.
func sumiu(s: Sombra) -> bool:
	if s is Vigia:
		vigia = null
		var p: Vector3 = s.global_position
		for i in 5:
			jogo._solta_coleta("lasca", p + Vector3(cos(i * 1.25), 0, sin(i * 1.25)) * 1.4)
		jogo._solta_coleta("coracao", p)
		jogo._solta_coleta("coracao", p + Vector3(0.8, 0, 0))
		jornada.premio(12, 1)
		_passa("O Vigia caiu!  +1 Engrenagem Dourada")
		return true
	return false


func _passa(texto: String) -> void:
	jornada._abre(3 + etapa)
	etapa += 1
	jogo.heroi.cura(4)
	Som.toca("vitoria", -4.0)
	jogo.hud.avisa(texto, 3.2)
	_comeca()
	if etapa == PASSOU and Mundo.regiao != 4: # mais três no caminho até o buraco
		for sx: float in [-3.0, 0.0, 3.0]:
			jornada.bicho(_p(146.0, sx), Vector4(_p(146.0).x, 146.0, 8.0, 0), sx == 0.0)
	jogo._atualiza_objetivo()
	jogo._grava()


# ------------------------------------------------------------------ âncoras

func _ancora(i: int) -> void:
	var q: Array = medidas()["ancoras"][i]
	var n := Node3D.new()
	var c: Vector2 = _p(q[1], q[0])
	n.position = Mundo.no_chao(c.x, c.y)
	n.set_meta("vida", GOLPES)
	add_child(n)
	var f := Forma.new()
	var pedra := Color(0.1, 0.085, 0.13)
	for k in 7: # garras de pedra cravadas no chão
		var a: float = TAU * k / 7.0
		var d := Vector3(cos(a), 0, sin(a))
		f.osso(d * 1.15 + Vector3(0, -0.3, 0), d * 0.85 + Vector3(0, 1.0 + 0.25 * (k % 3), 0), 0.24, 0.15, pedra.lightened(0.05 * (k % 2)))
		f.osso(d * 0.85 + Vector3(0, 1.0 + 0.25 * (k % 3), 0), d * 0.35 + Vector3(0, 1.9 + 0.3 * (k % 3), 0), 0.15, 0.02, pedra)
	f.no(n)
	var gira := Node3D.new()
	gira.name = "Gira"
	gira.position.y = 2.0
	n.add_child(gira)
	f = Forma.new()
	f.osso(Vector3.ZERO, Vector3(0, 1.7, 0), 0.42, 0.02, Color(0.42, 0.16, 0.85), Forma.BRILHO)
	f.osso(Vector3.ZERO, Vector3(0, -1.5, 0), 0.42, 0.02, Color(0.3, 0.1, 0.66), Forma.BRILHO)
	for k in 5:
		var a: float = TAU * k / 5.0
		var p := Vector3(cos(a) * 0.8, sin(k * 2.2) * 0.6, sin(a) * 0.8)
		f.osso(p + Vector3(0, 0.26, 0), p - Vector3(0, 0.26, 0), 0.1, 0.01, Color(0.5, 0.25, 0.95), Forma.BRILHO)
	f.no(gira, false)
	var luz := MeshInstance3D.new() # feixe que se vê de longe
	var cl := CylinderMesh.new()
	cl.top_radius = 0.9
	cl.bottom_radius = 0.3
	cl.height = 22.0
	cl.radial_segments = 12
	cl.rings = 0
	luz.mesh = cl
	luz.position.y = 13.0
	luz.material_override = Mundo.luz(Color(0.5, 0.2, 1.0), 0.9, 0.22)
	luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(luz)
	var corpo := StaticBody3D.new()
	corpo.collision_layer = 1
	corpo.collision_mask = 0
	var cs := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = 0.95
	s.height = 4.0
	cs.shape = s
	cs.position.y = 2.0
	corpo.add_child(cs)
	n.add_child(corpo)
	_ancoras.append(n)


## Golpe do herói. Devolve true se pegou numa âncora.
func bate(de: Vector3, dir: Vector3, alcance: float, cos_min: float) -> bool:
	for n: Node3D in _ancoras.duplicate():
		if jornada._pega(n.position + Vector3(0, 1.0, 0), de, dir, alcance + 0.9, cos_min):
			var v: int = int(n.get_meta("vida")) - 1
			n.set_meta("vida", v)
			Efeito.faisca(jogo, n.position + Vector3(0, 2.0, 0), Color(0.65, 0.35, 1.0), 16)
			Som.toca("acerto", -2.0, 0.6)
			jogo.camera.treme(0.12)
			if v <= 0:
				_quebra(n)
			return true
	return false


func _quebra(n: Node3D) -> void:
	_ancoras.erase(n)
	Som.toca("fenda", 0.0, 0.9)
	Som.toca("quebra", 0.0, 0.6)
	jogo.camera.treme(0.6)
	Efeito.faisca(jogo, n.position + Vector3(0, 2.0, 0), Color(0.65, 0.35, 1.0), 60)
	Efeito.poeira(jogo, n.position, 18, 3.4)
	for i in 3:
		jogo._solta_coleta("lasca", n.position + Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 1.6)
	jogo._solta_coleta("coracao", n.position + Vector3(0, 0, 1.8))
	jornada.premio(4, 0)
	jogo.hud.avisa("Âncora quebrada!  Faltam %d" % faltam() if faltam() > 0 else "As três âncoras caíram!", 2.6)
	var z: float = n.position.z # quem estava preso nela sai com raiva
	var meio := Vector4(lerpf(n.position.x, _p(z).x, 0.5), z, 8.5, 0) if Mundo.regiao != 4 else Vector4(0, 239 if z > 220.0 else 208, 9.5, 0)
	for i in 2 + Nivel.n / 2:
		var a: float = TAU * i / 3.0 + 0.6
		var s: Sombra = _poe(Vector2(meio.x, meio.y) + Vector2.from_angle(a) * 4.0, meio, i == 0 and faltam() == 0)
		s._muda("nota")
	n.queue_free()
	jogo._atualiza_objetivo()


# ------------------------------------------------------------------ cada quadro

func anima(dt: float) -> void:
	if not ligada():
		return
	_t += dt
	for n in _ancoras:
		var g: Node3D = n.get_node("Gira")
		g.rotation.y += dt * 1.3
		g.position.y = 2.0 + 0.12 * sin(_t * 1.8 + n.position.z)
	var h: Heroi = jogo.heroi
	if jogo.estado != "jogo" or h.vida <= 0:
		return
	match etapa:
		EMBOSCADA:
			var pr: Array = medidas()["praca"]
			if h.global_position.z > float(pr[0]) + float(pr[1]) * 0.7 and _onda == 0:
				return
			if vivos() > 0:
				return
			_pausa -= dt
			if _pausa > 0.0:
				return
			_pausa = 1.2
			if _onda < 3:
				_leva()
			else:
				_passa("Caminho aberto")
		ANCORAS:
			if faltam() == 0 and vivos() == 0:
				_passa("Caminho aberto")
				return
			_raiva -= dt
			for n in _ancoras: # a âncora se defende de quem chega perto
				if _raiva <= 0.0 and n.position.distance_to(h.global_position) < 6.0:
					_raiva = 4.8 * Nivel.descanso()
					Perigo.nasce(jogo, h.global_position, "fenda", 0.0, 1.25)
					if Nivel.n > 0:
						Perigo.nasce(jogo, h.global_position + h.velocity * Vector3(0.8, 0, 0.8), "fenda", 0.35, 1.25)


func _leva() -> void:
	_onda += 1
	var pr: Array = medidas()["praca"]
	var c: Vector2 = _p(pr[0])
	Som.toca("rainha", -6.0, 1.0)
	jogo.hud.avisa(["", "Emboscada!", "Eles são muitos!", "A última leva!"][_onda], 2.2)
	var quantos: int = Nivel.onda(3) + (1 if _onda == 2 and Mundo.regiao > 1 else 0)
	for i in quantos:
		var a: float = TAU * (i + 0.5) / quantos + _onda
		var s: Sombra = _poe(c + Vector2.from_angle(a) * float(pr[1]) * 0.62, Vector4(c.x, c.y, float(pr[1]), 0), i < _onda - 1)
		Efeito.poeira(jogo, s.position, 12, 2.2)
