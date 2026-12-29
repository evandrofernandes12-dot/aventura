class_name Subida
extends Node3D
## Parte 6 em ação: quatro Selos do Tempo (um por época, cada um pede a magia aprendida lá), a escadaria e a Rainha.

const NOMES: Array[String] = ["do Norte", "do Vale", "do Deserto", "do Amanhã"]
const DICAS: Array[String] = ["O selo está lá no alto: PULE e VOE até ele!", "Quebre a pedra: PULE e ATAQUE no ar!", "Levante o ESCUDO: a luz limpa o espelho!", "PULE e aperte ROLAR no ar para atravessar!"]
static var viu: bool = false # já assistiu à entrada da Rainha nesta partida
var jogo: Jogo
var selos: Array[Node3D] = []
var _tampas: Dictionary = {} # o que esconde cada selo
var _cupula: Node3D
var _degraus: Node3D
var _dica: float = 0.0
var _girando: Array[Node3D] = []


func monta(mortas: int) -> void:
	for i in 8:
		if mortas & (1 << i):
			continue
		var q: Vector4 = Torre.ILHAS[i / 2 + 2]
		var c: Vector3 = Torre.selo(i / 2)
		var s: Sombra = [Sombra, Raptor, Mumia, Drone][i / 2].new()
		s.jogo = jogo
		s.indice = i
		s.ilha = q
		var grande: bool = i % 2 == 1
		s.tamanho = 1.3 if grande else 1.0
		s.vida = 7 if grande else 4
		if i / 2 == 0:
			s.gelo = true
		if s is Mumia:
			(s as Mumia).chacal = grande
		if s is Drone:
			(s as Drone).centro = c
		s.position = c + Vector3(5.2 if grande else -5.2, 0, 1.5)
		s.rotation.y = PI
		jogo.add_child(s)
		jogo.sombras.append(s)
	for i in 4:
		_faz_selo(i)
	if jogo.fase >= Jogo.RAINHA:
		ergue_escada(false)
	else:
		_cupula = Amanha.parede(self, Vector3(Torre.ARENA.x, 0, Torre.ARENA.y), 18.4, 24.0, Amanha.CUPULA, Boneco.VIOLETA)
	if jogo.fase < Jogo.FIM_JOGO:
		var r := Rainha.new()
		r.jogo = jogo
		r.position = Torre.trono() + Vector3(0, 0, 2.6)
		r.rotation.y = PI
		jogo.add_child(r)
		jogo.sombras.append(r)
		jogo.chefe = r
	_voando()


## Pedaços de relógio e de mundo boiando em volta da torre.
func _voando() -> void:
	for i in 12:
		var n := Node3D.new()
		add_child(n)
		var f := Forma.new()
		var cor: Color = [Torre.OURO, Boneco.VIOLETA.lightened(0.2), Color(0.5, 0.42, 0.7)][i % 3]
		match i % 4:
			0: # engrenagem
				f.anel(1.0, 1.7, Vector3.ZERO, cor, Vector3(90, 0, 0), Forma.METAL)
				for k in 10:
					var a: float = TAU * k / 10.0
					f.caixa(Vector3(0.4, 0.5, 0.5), Vector3(cos(a), sin(a), 0) * 1.8, cor, Vector3(0, 0, rad_to_deg(a)), 0.05, Forma.METAL)
			1: # ponteiro perdido
				f.osso(Vector3(0, -2.2, 0), Vector3(0, 1.6, 0), 0.16, 0.2, Torre.OURO, Forma.METAL)
				f.cil(0.6, 0.0, 1.4, Vector3(0, 2.2, 0), Torre.OURO, Vector3.ZERO, Forma.METAL, 4)
			2: # telhado de casa arrancado
				f.caixa(Vector3(2.4, 1.6, 2.4), Vector3.ZERO, Color(0.9, 0.84, 0.72))
				f.cil(2.2, 0.05, 1.7, Vector3(0, 1.6, 0), [Color(0.8, 0.3, 0.25), Color(0.2, 0.45, 0.65)][(i / 4) % 2], Vector3(0, 45, 0), Forma.FOSCO, 4)
				f.pedra(0, Vector3(1.8, 0.9, 1.8), Vector3(0, -1.1, 0), Color(0.45, 0.36, 0.44))
			_: # pedra com cristal
				f.pedra(i % 3, Vector3(1.5, 1.1, 1.3), Vector3.ZERO, Color(0.36, 0.3, 0.52))
				f.cil(0.4, 0.0, 1.8, Vector3(0.2, 1.4, 0), Boneco.VIOLETA.lightened(0.2), Vector3(0, 0, -10), Forma.BRILHO, 6)
		f.no(n, false)
		n.scale = Vector3.ONE * (1.0 + 0.25 * (i % 3))
		_girando.append(n)


func pego(i: int) -> bool:
	return jogo.selos & (1 << i) != 0


func pegos() -> int:
	var q: int = 0
	for i in 4:
		q += 1 if pego(i) else 0
	return q


func guardas(i: int) -> bool:
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and s.nome_chefe == "" and s.indice / 2 == i:
			return true
	return false


## Selo que falta, mais perto do herói (null = já tem todos).
func proximo() -> Node3D:
	var m: Node3D = null
	for n in selos:
		if pego(int(n.get_meta("i"))):
			continue
		if m == null or n.position.distance_to(jogo.heroi.global_position) < m.position.distance_to(jogo.heroi.global_position):
			m = n
	return m


func _faz_selo(i: int) -> void:
	var c: Vector3 = Torre.selo(i)
	var cor: Color = Torre.LUZ[i]
	var n := Node3D.new()
	add_child(n)
	n.position = c
	n.set_meta("i", i)
	selos.append(n)
	if pego(i):
		Amanha.raio_de_luz(n, cor)
		return
	var g := Node3D.new() # medalhão
	g.name = "Selo"
	n.add_child(g)
	g.position.y = 6.2 if i == 0 else 1.5
	var f := Forma.new()
	f.cil(0.62, 0.62, 0.12, Vector3.ZERO, Boneco.LATAO, Vector3(90, 0, 0), Forma.METAL, 24)
	f.cil(0.5, 0.5, 0.16, Vector3.ZERO, cor, Vector3(90, 0, 0), Forma.BRILHO, 24)
	for k in 12:
		var a: float = TAU * k / 12.0
		f.cil(0.07, 0.0, 0.24, Vector3(sin(a), cos(a), 0) * 0.72, Boneco.LATAO, Vector3(0, 0, -rad_to_deg(a)), Forma.METAL, 5)
	f.caixa(Vector3(0.09, 0.36, 0.2), Vector3(0, 0.15, 0), Color(0.15, 0.08, 0.25), Vector3.ZERO, 0.0)
	f.caixa(Vector3(0.09, 0.28, 0.2), Vector3(0.1, -0.05, 0), Color(0.15, 0.08, 0.25), Vector3(0, 0, 60), 0.0)
	f.no(g, false)
	var tampa: Node3D = null
	match i:
		0: # aros de vento mostrando o caminho para cima
			tampa = Node3D.new()
			f = Forma.new()
			for k in 3:
				f.anel(0.9 + 0.2 * k, 1.0 + 0.2 * k, Vector3(0, 1.4 + k * 1.5, 0), cor, Vector3.ZERO, Forma.BRILHO)
			f.no(tampa, false)
			n.add_child(tampa)
		1: # presa numa pedra rachada
			tampa = Node3D.new()
			f = Forma.new()
			for k in 5:
				var a: float = TAU * k / 5.0
				f.pedra(k % 3, Vector3(0.85, 1.25, 0.85), Vector3(cos(a) * 0.75, 1.0, sin(a) * 0.75), Color(0.52, 0.42, 0.38).darkened(0.06 * (k % 2)), Vector3(0, k * 70, 0))
				f.osso(Vector3(cos(a + 0.6) * 1.35, 0.3, sin(a + 0.6) * 1.35), Vector3(cos(a + 0.4) * 1.05, 1.9, sin(a + 0.4) * 1.05), 0.07, 0.02, cor, Forma.BRILHO)
			f.pedra(1, Vector3(0.9, 0.7, 0.9), Vector3(0, 2.2, 0), Color(0.5, 0.4, 0.36))
			f.no(tampa)
			n.add_child(tampa)
		2: # espelho escurecido
			tampa = Node3D.new()
			f = Forma.new()
			f.bola(1.05, Vector3(0, 1.5, 0), Color(0.09, 0.07, 0.14), Vector3.ONE, Vector3.ZERO, Forma.METAL)
			for k in 3:
				f.anel(1.12, 1.2, Vector3(0, 1.5, 0), Deserto.OURO, Vector3(60 * k, 40 * k, 0), Forma.METAL)
			f.no(tampa)
			n.add_child(tampa)
			f = Forma.new()
			f.cil(0.9, 0.6, 0.5, Vector3(0, 0.25, 0), Color(0.93, 0.78, 0.52))
			f.no(n)
		3:
			tampa = Amanha.parede(self, c, Amanha.RAIO, 7.0, Amanha.BARREIRA, Color(0.7, 0.35, 1.0))
	if i == 1 or i == 2: # pedra e espelho são duros
		var corpo := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var cil := CylinderShape3D.new()
		cil.radius = 1.4 if i == 1 else 1.0
		cil.height = 6.0
		cs.shape = cil
		cs.position.y = 3.0
		corpo.add_child(cs)
		tampa.add_child(corpo)
	_tampas[i] = tampa


func anima(dt: float) -> void:
	_dica -= dt
	var tm: float = Time.get_ticks_msec() * 0.001
	for i in _girando.size():
		var a: float = tm * 0.025 * (1.0 if i % 2 == 0 else -1.0) + i * TAU / 12.0
		var r: float = 48.0 + 7.0 * (i % 4)
		_girando[i].position = Vector3(cos(a) * r, 6.0 + 5.0 * (i % 5) + sin(tm * 0.6 + i) * 1.5, -22.0 + sin(a) * r)
		_girando[i].visible = _girando[i].position.distance_to(jogo.camera.global_position) > 26.0 # não tapa a câmera
		_girando[i].rotation = Vector3(0.3 * sin(tm * 0.3 + i), tm * 0.2 + i, tm * 0.12 * (1 if i % 2 == 0 else -1))
	for n in selos:
		var g := n.get_node_or_null("Selo") as Node3D
		if g != null:
			g.rotation.y = tm * 1.6
	var h: Heroi = jogo.heroi
	if jogo.estado != "jogo" or h.vida <= 0:
		return
	if jogo.fase == Jogo.RAINHA and h.global_position.z < Torre.TOPO.z - 3.0 and h.global_position.y > 9.0 and h.is_on_floor() and jogo.chefe != null and jogo.chefe.estado == "dorme":
		_entrada()
		return
	if jogo.fase != Jogo.SELOS:
		return
	var p: Node3D = proximo()
	if p == null:
		return
	var i: int = p.get_meta("i")
	var c: Vector3 = p.position
	if h.global_position.y < c.y - 1.0:
		return
	var d: float = Vector2(h.global_position.x - c.x, h.global_position.z - c.z).length()
	if d > 7.5:
		return
	if guardas(i):
		if d < 3.4:
			_avisa("Vença os guardas do selo primeiro!")
		return
	var g := p.get_node("Selo") as Node3D
	var toca: float = g.global_position.distance_to(h.global_position + Vector3(0, 0.9, 0))
	if (i == 0 and toca < 2.1) or (i == 3 and d < 1.8):
		pega(i)
	elif d < 6.0:
		_avisa(DICAS[i])


func _avisa(texto: String) -> void:
	if _dica <= 0.0:
		_dica = 5.0
		jogo.hud.avisa(texto, 2.6)


## Golpe da Fenda perto da pedra do Vale.
func bateu(p: Vector3) -> void:
	if jogo.fase == Jogo.SELOS and not pego(1) and not guardas(1) and Vector2(p.x - Torre.selo(1).x, p.z - Torre.selo(1).z).length() < 5.0: # vale também de cima da pedra
		Som.toca("quebra", 1.0, 0.9)
		Efeito.poeira(jogo, Torre.selo(1) + Vector3(0, 1, 0), 24, 3.0)
		pega(1)


## Espelho do Deserto ao alcance da luz do escudo (INF = nenhum).
func espelho(p: Vector3) -> Vector3:
	return Torre.selo(2) if jogo.fase == Jogo.SELOS and not pego(2) and not guardas(2) and p.distance_to(Torre.selo(2)) < 6.5 else Vector3.INF


func pega(i: int) -> void:
	var n: Node3D = selos[i]
	jogo.selos |= 1 << i
	if _tampas.get(i) != null:
		(_tampas[i] as Node3D).queue_free()
		_tampas.erase(i)
	var g := n.get_node("Selo") as Node3D
	Efeito.faisca(jogo, g.global_position, Torre.LUZ[i], 50)
	g.name = "Pego"
	var t: Tween = create_tween().set_parallel()
	t.tween_property(g, "position:y", 11.0, 0.9).set_ease(Tween.EASE_IN)
	t.tween_property(g, "scale", Vector3.ONE * 0.05, 0.9)
	t.chain().tween_callback(g.queue_free)
	Amanha.raio_de_luz(n, Torre.LUZ[i])
	Som.toca("selo")
	jogo.camera.treme(0.25)
	jogo.heroi.cura(3)
	jogo.cacos = pegos()
	if jogo.cacos < 4:
		jogo.hud.avisa("Selo %s aberto!  %d de 4" % [NOMES[i], jogo.cacos], 2.6)
		jogo._atualiza_objetivo()
		jogo._grava()
		return
	jogo.fase = Jogo.RAINHA
	jogo._atualiza_objetivo()
	jogo._grava()
	Controle.limpa()
	var a := Vector3(0, 4.0, 4.0)
	Cena.roda(jogo, [
		{"dur": 2.2, "de": Vector3(-5.0, 4.6, 12.0), "ate": Vector3(-2.0, 4.2, 9.0), "olha": Vector3(0, 6.0, -20.0), "olha2": Vector3(0, 7.0, -30.0), "fov": 62.0},
		{"dur": 3.6, "de": a, "ate": Vector3(0, 13.5, -22.0), "olha": Vector3(0, 6.0, -20.0), "olha2": Vector3(0, 12.5, -60.0), "fov": 60.0},
	], [
		[0.5, func() -> void:
			ergue_escada(true)
			jogo.camera.treme(0.4)],
		[2.6, func() -> void:
			Som.toca("quebra", -2.0, 1.4)
			if _cupula != null:
				_cupula.queue_free()
				_cupula = null],
	], func() -> void:
		if not Torre.escada:
			ergue_escada(false)
		if _cupula != null:
			_cupula.queue_free()
			_cupula = null
		jogo._fala([["Tico", "Os quatro selos! E olhe: uma escada feita de HORAS. Ela sobe até o topo da torre!"],
			["Tico", "Ela sai da praça do meio, ao norte. Lá em cima está a Rainha."],
			["Tico", "Eu estou com medo. Mas estou com medo DO SEU LADO. É bem diferente."]]), null)


func ergue_escada(festa: bool) -> void:
	if Torre.escada:
		return
	Torre.escada = true
	_degraus = Node3D.new()
	add_child(_degraus)
	var a: Vector3 = Torre.PE
	var b: Vector3 = Torre.TOPO
	var inc: float = rad_to_deg(atan2(b.y - a.y, a.z - b.z))
	for i in 24:
		var p: Vector3 = a.lerp(b, (i + 0.5) / 24.0)
		var f := Forma.new()
		f.caixa(Vector3(4.6, 0.26, 1.36), Vector3(0, -0.14, 0), Torre.PEDRA.lightened(0.08 * (i % 2)), Vector3(inc, 0, 0), 0.08)
		for sx: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.16, 0.1, 1.3), Vector3(sx * 2.15, 0.02, 0), Boneco.LATAO, Vector3(inc, 0, 0), 0.0, Forma.METAL)
			if i % 3 == 1:
				f.cil(0.0, 0.16, 0.26, Vector3(sx * 2.3, 0.75, 0), Torre.LUZ[(i / 3) % 4], Vector3.ZERO, Forma.BRILHO, 6)
				f.cil(0.16, 0.0, 0.44, Vector3(sx * 2.3, 1.1, 0), Torre.LUZ[(i / 3) % 4], Vector3.ZERO, Forma.BRILHO, 6)
		f.caixa(Vector3(0.12, 0.04, 0.8), Vector3(0, 0.02, 0), Boneco.VIOLETA.lightened(0.2), Vector3(inc, 0, 0), 0.0, Forma.BRILHO)
		var n := Node3D.new()
		_degraus.add_child(n)
		f.no(n)
		n.position = p
		if festa: # cada degrau chega voando
			n.position = p + Vector3((14.0 if i % 2 == 0 else -14.0), -10.0, 0)
			n.scale = Vector3.ONE * 0.05
			var t: Tween = create_tween().set_parallel()
			t.tween_property(n, "position", p, 0.7).set_delay(0.09 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			t.tween_property(n, "scale", Vector3.ONE, 0.5).set_delay(0.09 * i)
			if i % 4 == 0:
				t.tween_callback(func() -> void: Som.toca("selo", -8.0, 0.8 + i * 0.03)).set_delay(0.09 * i)
	var corpo := StaticBody3D.new()
	_degraus.add_child(corpo)
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(4.8, 0.6, a.distance_to(b) + 0.9)
	cs.shape = s
	corpo.add_child(cs)
	cs.transform = Transform3D(Basis.looking_at(b - a), (a + b) * 0.5 - Vector3(0, 0.31, 0))


# ------------------------------------------------------------------ cenas da Rainha

func _comeca_luta(r: Rainha) -> void:
	r.global_position = r.casa + Vector3(0, 0, -4)
	r._muda("flutua")
	Som.toca("rainha", 2.0)
	jogo.hud.avisa("RAINHA SEM HORA", 2.6)


func _entrada() -> void:
	var r := jogo.chefe as Rainha
	if viu:
		_comeca_luta(r)
		return
	viu = true
	var o: Vector3 = Torre.trono()
	var c: Vector3 = r.casa + Vector3(0, 0, -4)
	Controle.limpa()
	Cena.roda(jogo, [
		{"dur": 2.8, "de": o + Vector3(-7.5, 1.6, 15.0), "ate": o + Vector3(-3.0, 1.8, 11.0), "olha": o + Vector3(0, 5.0, 0), "olha2": o + Vector3(0, 3.6, 1.0), "fov": 60.0},
		{"dur": 2.6, "de": o + Vector3(2.2, 2.0, 8.0), "ate": o + Vector3(1.2, 3.4, 6.4), "olha": o + Vector3(0, 2.0, 2.6), "olha2": o + Vector3(0, 4.0, 2.6), "fov": 48.0},
		{"dur": 3.6, "de": c + Vector3(-2.6, 0.7, 8.4), "ate": c + Vector3(-1.2, 1.1, 7.0), "olha": c + Vector3(0, 2.6, 0), "olha2": c + Vector3(0, 3.0, 0), "fov": 56.0},
	], [
		[1.2, func() -> void: Som.toca("rainha", 0.0, 0.8)],
		[3.0, func() -> void:
			r._muda("cena")
			Efeito.faisca(jogo, r.global_position + Vector3(0, 2.4, 0), Boneco.VIOLETA.lightened(0.3), 40)],
		[5.4, func() -> void:
			r.global_position = c
			r._muda("cena")
			r.t = 1.2
			Som.toca("fenda", 0.0, 0.7)
			jogo.camera.treme(0.6)
			Efeito.faisca(jogo, c + Vector3(0, 2.0, 0), Boneco.VIOLETA.lightened(0.3), 60)],
		[6.2, func() -> void:
			Som.toca("rainha", 3.0, 0.9)
			jogo.hud.titulo = "RAINHA SEM HORA"],
	], func() -> void:
		r.global_position = c
		r._muda("dorme")
		jogo.camera._treme = 0.0
		jogo._fala([["Rainha Sem Hora", "Vila. Gelo. Dentes. Areia. Amanhã. Você atravessou tudo só para chegar... aqui."],
			["Rainha Sem Hora", "Sabe por que o relógio da sua vila não tem ponteiros? Porque EU arranquei."],
			["Rainha Sem Hora", "Se a hora não passa, ninguém vai embora. Ninguém envelhece. Ninguém... diz adeus."],
			["Tico", "Bzzt... Ela parece triste. Mas o mundo inteiro está preso nessa tristeza!"],
			["Rainha Sem Hora", "Pois fique também, viajante. PARA SEMPRE."]],
			func() -> void: _comeca_luta(r)), r)


## Vencida: a coroa cai, os anos voltam e ela é só a Aurora.
func despedida() -> void:
	var r := jogo.chefe as Rainha
	var c: Vector3 = r.global_position
	var f: Vector3 = r.frente()
	var l: Vector3 = f.cross(Vector3.UP)
	var velha: Array[Boneco] = [null]
	var vira: Callable = func() -> void: # troca a Rainha pela Aurora no meio do clarão
		if velha[0] != null:
			return
		var b := Boneco.new()
		jogo.add_child(b)
		b.monta("aurora")
		b.global_position = c
		b.rotation.y = r.rotation.y
		b.set_meta("nome", "Aurora")
		b.set_meta("giro", b.rotation.y)
		b.set_meta("lugar", c)
		jogo.aldeoes.append(b)
		velha[0] = b
		r.visible = false
		r.set_physics_process(false)
	var h: Heroi = jogo.heroi
	h.velocity = Vector3.ZERO
	h.global_position = Mundo.no_chao(c.x + f.x * 3.2 - l.x * 1.7, c.z + f.z * 3.2 - l.z * 1.7) + Vector3(0, 0.1, 0)
	h.olha(-f)
	Cena.roda(jogo, [
		{"dur": 3.0, "de": c + f * 5.5 + l * 2.4 + Vector3(0, 1.0, 0), "ate": c + f * 4.4 + l * 1.6 + Vector3(0, 1.3, 0), "olha": c + Vector3(0, 2.0, 0), "olha2": c + Vector3(0, 1.8, 0), "fov": 52.0},
		{"dur": 2.4, "de": c + f * 3.2 - l * 1.2 + Vector3(0, 3.0, 0), "ate": c + f * 2.6 - l * 0.8 + Vector3(0, 3.0, 0), "olha": c + Vector3(0, 2.6, 0), "fov": 50.0},
		{"dur": 3.4, "de": c + f * 4.2 + l * 2.0 + Vector3(0, 1.5, 0), "ate": c + f * 3.0 + l * 1.5 + Vector3(0, 1.4, 0), "olha": c + Vector3(0, 1.1, 0), "fov": 48.0},
	], [
		[0.2, func() -> void: Som.toca("rainha", 1.0, 0.7)],
		[1.4, func() -> void:
			Som.toca("quebra", -3.0, 1.8)
			Efeito.faisca(jogo, c + Vector3(0, 3.2, 0), Boneco.LATAO, 24)],
		[3.4, func() -> void:
			Som.toca("coroa")
			jogo.camera.treme(0.5)
			if r.boneco.mostrador != null:
				r.boneco.mostrador.visible = false
			for k in 5:
				Efeito.faisca(jogo, c + Vector3(randf_range(-1, 1), 1.6 + k * 0.5, randf_range(-1, 1)), Boneco.LATAO, 22)],
		[4.7, func() -> void: Efeito.faisca(jogo, c + Vector3(0, 1.8, 0), Color(1.0, 0.92, 0.75), 90)],
		[5.3, vira],
		[5.6, func() -> void: Som.toca("caco", -2.0, 0.7)],
	], func() -> void:
		vira.call()
		jogo.sombras.erase(r)
		jogo.chefe = null
		r.queue_free()
		jogo._fala([["Aurora", "Minhas mãos... estão velhas. Então os anos ainda existiam. Estavam só esperando."],
			["Aurora", "Meu nome é Aurora. Meu pai construiu o relógio da vila. Ele adoeceu numa noite de inverno."],
			["Aurora", "Pedi só mais uma hora com ele. Uma. Subi na torre e arranquei os ponteiros."],
			["Aurora", "A hora não passou. Ele não partiu... e também não acordou. Nunca mais. E eu continuei segurando."],
			["Tico", "Bzzt... Parar o tempo não guardou ninguém. Só parou."],
			["Aurora", "Eu tinha uma irmãzinha, sabia? Ela fazia bolo de fubá. Odila. Deve ter me esquecido."],
			["Tico", "ODILA?! A VOVÓ ODILA?! Ela está ESPERANDO você!"],
			["Aurora", "...Então tome. São os ponteiros. Deixe a hora passar, viajante. Eu estou pronta."]],
			_ceu_abre), r)


func _ceu_abre() -> void:
	var alto := Vector3(0, 12.0, -46.0)
	Cena.roda(jogo, [
		{"dur": 4.6, "de": alto + Vector3(0, 0, 8), "ate": alto + Vector3(0, 3, 2), "olha": Vector3(0, 40, -190), "olha2": Vector3(0, 66, -190), "fov": 70.0},
		{"dur": 4.0, "de": Vector3(26, 26, 40), "ate": Vector3(12, 22, 52), "olha": Vector3(0, 4, 0), "olha2": Vector3(0, 6, -14), "fov": 62.0},
	], [
		[0.4, func() -> void:
			Som.toca("fenda", 2.0, 0.6)
			jogo.camera.treme(0.7)
			jogo.mundo.fecha_ceu(4.0)],
		[3.0, func() -> void: Som.toca("vitoria")],
		[4.8, func() -> void:
			for i in 4:
				Efeito.faisca(jogo, Torre.selo(i) + Vector3(0, 3, 0), Torre.LUZ[i], 40)
			jogo.hud.titulo = "O TEMPO VOLTOU A ANDAR"],
	], func() -> void:
		jogo._fala([["Tico", "Tique... taque... Você ouviu? É o SEGUNDO mais bonito que eu já escutei!"],
			["Aurora", "Faz tanto tempo que eu não descia. Vocês... me levam para casa?"]],
			func() -> void: jogo.viaja("festa", true)), null)
