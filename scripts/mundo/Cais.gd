class_name Cais
extends Abismo
## O Porto Sem Volta em ação: junta as peças da Máscara das Profundezas antes de descer para o Mar Sombrio.
## Aproveita do Abismo os guardas, as ondas e os braços do Kraken que saem da água.

enum { VILA, ESTALEIRO, QUEBRAMAR, FAROL, PRONTO } # fica gravado em "mascara": só acrescentar no fim
const TRECHOS: Array[String] = ["VILA DOS PESCADORES", "ESTALEIRO", "QUEBRA-MAR", "FAROL"]
const GUARDAS: Array = [
	[["a", 3, 14, 11, false], ["a", -4, 4, 11, false], ["h", 5, -6, 11, false], ["a", -3, -14, 11, true]],
	[["c", 0, -50, 12, false], ["a", -4, -62, 12, false], ["h", 5, -68, 12, false], ["a", 3, -80, 12, false], ["c", -3, -88, 12, true]],
	[["a", 0, -118, 9, false], ["h", 1, -128, 9, false], ["a", -1, -140, 9, false], ["c", 0, -152, 9, false]],
	[]]
const LUGAR: Array = [[5.5, -22.0], [-1.5, -94.0], [2.6, -161.0], [0.0, -199.0]]
const FAZ: Array[String] = ["PEGAR", "PEGAR", "GIRAR", "PEGAR"]
const PECA: Array[String] = ["visor de mergulho", "cilindro de ar", "manivela da ponte", "filtro de ar"]
const BRACOS: Array = [[-10.5, -124.0, 13.0], [10.5, -139.0, 13.0], [-10.5, -154.0, 13.0]] # afastado, z, alcance
var _bau_farol := Vector2.ZERO # de onde saiu a última peça
var _raio: float = 5.0
var _facho: Node3D


func monta() -> void:
	if etapa >= PRONTO:
		etapa = VILA
	for i in 3:
		_portoes.append(_portao(i) if i >= etapa else null)
	for q: Array in BRACOS:
		var b := Tentaculo.new()
		b.jogo = jogo
		b.base = Vector3(Porto.eixo(q[1]) + float(q[0]), Porto.MARE - 1.0, q[1])
		b.frente_dele = Vector3(-signf(q[0]), 0, 0.2).normalized()
		add_child(b)
		_bracos.append([b, float(q[2]) + 4.0, 0.0])
	_facho = jogo.mundo.get_node("Facho")
	_comeca_parte(false)


func inicio() -> Vector3:
	var z: float = Porto.COMECO[mini(etapa, FAROL)]
	return Mundo.no_chao(Porto.eixo(z), z) + Vector3(0, 0.3, 0)


func _comeca_parte(_festa: bool) -> void:
	_ligados = 0
	_onda = 0
	_esperando = false
	_guardas.clear()
	if etapa >= PRONTO:
		return
	for q: Array in GUARDAS[etapa]:
		bicho(q[0], Vector2(Porto.eixo(q[2]) + float(q[1]), q[2]), Vector4(Porto.eixo(q[2]) + float(q[1]) * 0.5, q[2], float(q[3]) + 2.0, 0), q[4])
	if etapa < FAROL:
		_ponto(etapa)
		return
	_capitao = Capitao.new()
	_capitao.jogo = jogo
	_capitao.ilha = Vector4(Porto.ARENA.x, Porto.ARENA.y, 14.5, 0)
	_capitao.indice = 60
	_capitao.voz = "afogado"
	_capitao.position = Mundo.no_chao(Porto.ARENA.x, Porto.ARENA.y - 6.0)
	_capitao.rotation.y = PI
	jogo.add_child(_capitao)
	jogo.sombras.append(_capitao)
	_guardas.append(_capitao)


func reforco(p: Vector3) -> void:
	jogo.hud.avisa("O mar devolveu mais dois!" if Nivel.n < 2 else "O mar devolveu os mortos!", 2.0)
	for sx: float in [-1.0, 1.0] if Nivel.n < 2 else [-1.0, 0.0, 1.0]:
		var s: Sombra = bicho("a", Vector2(p.x + sx * 6.0, p.z), Vector4(Porto.ARENA.x, Porto.ARENA.y, 14.5, 0), false)
		s._muda("nota")


func _onda_em(p: Vector2, tipos: Array) -> void:
	_esperando = true
	Som.toca("afogado", -2.0, 0.7)
	for i in tipos.size(): # saem da água, dos dois lados
		var z: float = p.y + 4.5 - 3.5 * i
		var s: float = 1.0 if i % 2 == 0 else -1.0
		var b: Sombra = bicho(tipos[i], Vector2(Porto.eixo(z) + s * (minf(Porto.largura(z), 7.0) - 0.8), z), Vector4(Porto.eixo(p.y), p.y, 13.0, 0), i == 0)
		Efeito.poeira(jogo, b.position, 14, 2.6)
		b._muda("nota")


func faltam() -> int:
	return 1 - _ligados if etapa < PRONTO else 0


func _confere() -> void:
	jogo._atualiza_objetivo()
	if etapa >= PRONTO or vivos() > 0:
		return
	_esperando = false
	if etapa == FAROL:
		if _pontos.is_empty() or _pontos[-1].get_meta("parte") != FAROL:
			_ponto(FAROL)
			Som.toca("selo", -2.0)
			jogo._atualiza_objetivo()
		return
	if faltam() > 0:
		return
	_abre(etapa)
	etapa += 1
	jogo.jornada.premio(8, 0)
	jogo.heroi.cura(4)
	_comeca_parte(false)
	jogo._atualiza_objetivo()
	jogo._grava()


# ------------------------------------------------------------------ peças da máscara

func _ponto(i: int) -> void:
	var q: Array = LUGAR[i]
	var n := Node3D.new()
	add_child(n)
	n.position = Mundo.no_chao(Porto.eixo(q[1]) + float(q[0]), q[1])
	n.set_meta("acao", FAZ[i])
	n.set_meta("nome", PECA[i])
	n.set_meta("parte", i)
	n.set_meta("feito", false)
	var mexe := Node3D.new()
	mexe.name = "Mexe"
	n.add_child(mexe)
	var f := Forma.new()
	if i == QUEBRAMAR: # cabrestante da ponte
		f.caixa(Vector3(1.7, 0.5, 1.7), Vector3(0, 0.2, 0), Porto.TABUA, Vector3.ZERO, 0.05, Forma.CENA)
		f.cil(0.42, 0.34, 1.1, Vector3(0, 0.95, 0), Porto.FERRO, Vector3.ZERO, Forma.METAL, 12)
		f.no(n)
		f = Forma.new()
		f.cil(0.5, 0.5, 0.22, Vector3(0, 1.58, 0), Porto.TABUA.lightened(0.1), Vector3.ZERO, Forma.CENA, 12)
		for k in 4:
			var d := Vector3(cos(k * PI * 0.5), 0, sin(k * PI * 0.5))
			f.osso(Vector3(0, 1.58, 0), d * 1.35 + Vector3(0, 1.62, 0), 0.07, 0.055, Porto.TABUA.lightened(0.14), Forma.CENA)
		f.no(mexe)
	else: # caixa de mergulhador com a peça em cima
		f.caixa(Vector3(1.2, 0.75, 0.85), Vector3(0, 0.37, 0), Porto.TABUA.lightened(0.04), Vector3.ZERO, 0.04, Forma.CENA)
		for sx: float in [-0.42, 0.42]:
			f.caixa(Vector3(0.1, 0.8, 0.9), Vector3(sx, 0.38, 0), Porto.FERRO, Vector3.ZERO, 0.0, Forma.METAL)
		f.no(n)
		mexe.position = Vector3(0, 1.25, 0)
		Mascara.peca(i if i < FAROL else 2, mexe)
	Multi.halo(n, Vector3(0, 1.3, 0), 1.6, Color(0.4, 0.95, 0.85) if i != QUEBRAMAR else Color(1.0, 0.7, 0.3), 0.4).name = "Halo"
	jogo.mundo._cilindro(n.position.x, n.position.z, 0.7, 1.6)
	_pontos.append(n)


func _usa(n: Node3D) -> void:
	n.set_meta("feito", true)
	_ligados += 1
	jogo.perto_de = null
	var mexe := n.get_node("Mexe") as Node3D
	(n.get_node("Halo") as Node3D).queue_free()
	var p := Vector2(n.position.x, n.position.z)
	jogo.heroi.olha(n.position - jogo.heroi.global_position)
	Efeito.faisca(jogo, n.position + Vector3(0, 1.4, 0), Color(0.4, 0.95, 0.85), 26)
	if etapa == QUEBRAMAR:
		Som.toca("portao", -2.0, 1.2)
		create_tween().tween_property(mexe, "rotation:y", TAU * 1.5, 2.4).set_trans(Tween.TRANS_CUBIC)
		jogo.camera.treme(0.3)
	else:
		Som.toca("missao")
		jogo.hud.avisa("Máscara: %s  (%d de 3)" % [PECA[etapa], mini(etapa, 2) + 1], 2.8)
		var t: Tween = create_tween().set_parallel()
		t.tween_property(mexe, "global_position", jogo.heroi.global_position + Vector3(0, 1.5, 0), 0.5).set_trans(Tween.TRANS_SINE)
		t.tween_property(mexe, "scale", Vector3.ONE * 0.2, 0.5)
		t.chain().tween_callback(func() -> void: mexe.visible = false)
	match etapa:
		VILA:
			_onda_em(p, ["a", "h", "a"] if Nivel.n == 0 else ["a", "h", "a", "a"])
		ESTALEIRO:
			_onda_em(p, ["c", "a", "h"] if Nivel.n == 0 else ["c", "a", "h", "a"])
		QUEBRAMAR:
			_onda_em(p, ["a", "h"] if Nivel.n == 0 else ["a", "h", "a"])
		FAROL:
			_bau_farol = p
			_veste()
			return
	_confere()


## As três peças viram a máscara, e o mar abre caminho.
func _veste() -> void:
	etapa = PRONTO
	jogo._atualiza_objetivo()
	jogo._grava()
	jogo.jornada.premio(20, 1)
	var h: Heroi = jogo.heroi
	h.livre = false
	jogo.toque.visible = false
	Controle.limpa()
	# câmera de cinema: rosto, a máscara encaixa, e abre para o corpo inteiro
	await get_tree().create_timer(0.6).timeout
	h.velocity = Vector3.ZERO
	jogo.cine = true
	jogo.camera.solta = true
	jogo.pet.visible = false
	jogo.hud.avisa("", 0.0)
	var d: Vector3 = h.global_position - Vector3(_bau_farol.x, h.global_position.y, _bau_farol.y) # de costas para o baú
	h.boneco.rotation.y = atan2(-d.x, -d.z)
	var luz := OmniLight3D.new()
	luz.light_color = Color(0.7, 0.88, 0.95)
	luz.light_energy = 1.5
	luz.omni_range = 6.0
	add_child(luz)
	var gira: Tween = create_tween()
	gira.tween_method(_filma.bind(luz), 0.0, 4.6, 4.6)
	await get_tree().create_timer(1.0).timeout
	Mascara.veste(h.boneco)
	Som.toca("escudo", 0.0, 0.7)
	Efeito.faisca(jogo, h.global_position + Vector3(0, 1.6, 0), Color(0.4, 0.95, 0.85), 40)
	await get_tree().create_timer(0.7).timeout
	Som.toca("vitoria")
	h.gesto = "vitoria"
	jogo.hud._titulo_t = 0.0
	jogo.hud.titulo = "MÁSCARA DAS PROFUNDEZAS"
	jogo.hud.subtitulo = "Agora você respira no fundo do mar"
	await gira.finished
	luz.queue_free()
	h.gesto = ""
	jogo.hud.titulo = ""
	jogo.hud.subtitulo = ""
	jogo.cine = false
	jogo.pet.visible = true
	jogo.camera.fov = 62.0
	jogo.camera.solta = false
	jogo.camera.encaixa()
	jogo._fala([["Pet", "Visor, cilindro e filtro. Encaixou tudo. O ar dura pouco: lá embaixo, encha nas bolhas das pedras."],
		["Rainha do Tempo", "O porto inteiro desceu com máscaras iguais a essa. Conte quantos voltaram."]],
		func() -> void:
			_abre_saida()
			jogo._atualiza_objetivo()
			Som.toca("portal")
			jogo.hud.avisa("O caminho para o Mar Sombrio se abriu", 4.0))


func _filma(t: float, luz: OmniLight3D) -> void:
	var h: Heroi = jogo.heroi
	var abre: float = smoothstep(1.5, 2.6, t)
	var a: float = h.boneco.rotation.y + PI + 0.55 - 0.16 * t
	var longe: float = lerpf(1.25, 3.1, abre)
	var foco: Vector3 = h.global_position + Vector3(0, lerpf(1.66, 1.2, abre), 0)
	var de: Vector3 = foco + Vector3(sin(a) * longe, lerpf(0.05, -0.15, abre), cos(a) * longe)
	jogo.camera.fov = 46.0
	jogo.camera.look_at_from_position(de, foco)
	luz.global_position = de + Vector3(0, 1.0, 0)


func _abre_saida() -> void:
	jogo.mundo.abre_portal(Mundo.no_chao(0, Porto.ARENA.y - 9.0), "mar", "MAR SOMBRIO")


# ------------------------------------------------------------------ portões

func _portao(i: int) -> Node3D:
	var z: float = Porto.PORTOES[i]
	var x: float = Porto.eixo(z)
	var l: float = Porto.largura(z) + 1.6
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(x, Mundo.altura(x, z) - 0.4, z)
	var f := Forma.new()
	var k: float = -l
	while k <= l: # estacas com ponta
		var h: float = 4.6 + 0.4 * sin(k * 3.1)
		f.caixa(Vector3(0.4, h, 0.22), Vector3(k, h * 0.5, 0), Porto.TABUA.lightened(0.07 * absf(sin(k * 7.0))), Vector3(0, 0, sin(k * 5.0) * 1.6), 0.02, Forma.CENA)
		f.cil(0.2, 0.0, 0.5, Vector3(k, h + 0.22, 0), Porto.TABUA, Vector3(0, 45, 0), Forma.CENA, 4)
		k += 0.46
	for y: float in [1.1, 3.4]:
		f.caixa(Vector3(l * 2.0, 0.3, 0.16), Vector3(0, y, 0.2), Porto.FERRO, Vector3.ZERO, 0.02, Forma.METAL)
	for s: float in [-1.0, 1.0]:
		for e in 20:
			f.anel(0.1, 0.18, Vector3(-l * 0.8 * s, 3.9, 0.36).lerp(Vector3(l * 0.8 * s, 0.7, 0.36), e / 19.0), Color(0.22, 0.15, 0.11), Vector3(90 if e % 2 == 0 else 0, 35, 40), Forma.METAL)
	f.no(n)
	Multi.halo(n, Vector3(0, 2.3, 0.7), 2.4, Color(0.5, 0.25, 0.9), 0.35)
	var g := Forma.new()
	for s: float in [-1.0, 1.0]:
		g.caixa(Vector3(1.5, 6.4, 1.5), Vector3(x + s * (l + 0.4), n.position.y + 2.6, z), Color.WHITE, Vector3(0, 0, s * 1.5), 0.15)
		g.caixa(Vector3(1.9, 0.5, 1.9), Vector3(x + s * (l + 0.35), n.position.y + 5.9, z), Color.WHITE, Vector3(0, 0, s * 1.5), 0.1)
	g.no(self).material_override = Abissal.pedra(Vector3(0.5, 0.52, 0.52), 0.22)
	return n


func prende(p: Vector3) -> Vector3:
	if etapa < FAROL and _portoes[etapa] != null and p.z < Porto.PORTOES[etapa] + 0.9:
		p.z = Porto.PORTOES[etapa] + 0.9
		if _dica <= 0.0:
			_dica = 4.0
			jogo.hud.avisa("Vença todos para abrir o portão" if faltam() == 0 else "Falta: %s" % PECA[etapa], 2.4)
	return p


# ------------------------------------------------------------------ objetivo

func objetivo() -> String:
	if _esperando and vivos() > 0:
		return "Vença os mergulhadores zumbis  (faltam %d)" % vivos()
	match etapa:
		VILA:
			return "Ache o visor da máscara na vila  (0 de 3)"
		ESTALEIRO:
			return "Ache o cilindro de ar no estaleiro  (1 de 3)"
		QUEBRAMAR:
			return "Atravesse o quebra-mar e gire a manivela" if faltam() > 0 else "Limpe o caminho  (faltam %d)" % vivos()
		FAROL:
			return "Vença o %s e pegue o filtro  (2 de 3)" % Capitao.NOMES[7] if vivos() > 0 else "Pegue o filtro de ar"
	return "Desça para o Mar Sombrio"


func meta() -> Vector3:
	if etapa == PRONTO:
		var t: Node3D = jogo.mundo.portal("mar")
		return t.position if t != null else Vector3.INF
	if faltam() > 0 and not _esperando and proximo() != null:
		return proximo().position
	var s: Sombra = mais_perto()
	return s.global_position if s != null else Vector3.INF


# ------------------------------------------------------------------ cada quadro

func anima(dt: float) -> void:
	_dica -= dt
	_facho.rotation.y += dt * 0.55
	_temporal(dt)
	var h: Heroi = jogo.heroi
	if jogo.estado != "jogo" or h.vida <= 0 or not h.livre:
		return
	_armadilhas(dt, h)
	var n: Node3D = proximo()
	if n == null or _esperando:
		return
	(n.get_node("Mexe") as Node3D).rotation.y += dt * (0.9 if etapa != QUEBRAMAR else 0.0)
	if h.global_position.distance_to(n.position) < 2.8:
		if _perto_dele(n):
			_avisa("Vença quem está por perto primeiro!")
		else:
			jogo.perto_de = n
			if Controle.usou("falar"):
				_usa(n)


## Relâmpago: o cais aparece por um instante.
func _temporal(dt: float) -> void:
	_raio -= dt
	if _raio > 0.0 or jogo.cine:
		return
	_raio = randf_range(7.0, 15.0)
	var t: Tween = create_tween()
	for q: Array in [[2.6, 0.04], [0.9, 0.08], [2.0, 0.05], [1.0, 0.5]]:
		t.tween_method(jogo.mundo._poe_luz, q[0], q[0], 0.01)
		t.tween_interval(q[1])
	Som.toca("relampago", -9.0, randf_range(0.45, 0.6))
