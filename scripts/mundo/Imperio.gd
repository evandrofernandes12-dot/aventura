class_name Imperio
extends Node3D
## Parte 4 em ação: múmias, espelhos que levam a luz até a porta do templo, bolas de pedra e a Naja.

var jogo: Jogo
var acesos: int = 0 # espelhos já resolvidos (na ordem)
var espelhos: Array[Espelho] = []
var bolas: Array[BolaPedra] = []
var _raios: Array[MeshInstance3D] = []
var _porta: Node3D
var _sem_porta: bool = false # a porta desceu: o último raio não tem mais onde bater
var _dica: float = 0.0
var _po: CPUParticles3D


func monta(mortas: int) -> void:
	for i in Deserto.ESPELHOS.size() * 2: # dois guardas por espelho
		if mortas & (1 << i):
			continue
		var e: Vector2 = Deserto.ESPELHOS[i / 2]
		var s := Mumia.new()
		s.jogo = jogo
		s.indice = i
		s.chacal = i == 5
		s.tamanho = 1.35 if s.chacal else 1.05
		s.vida = 9 if s.chacal else 5
		s.position = Mundo.no_chao(e.x + (2.8 if i % 2 == 0 else -2.8), e.y + 2.2)
		s.rotation.y = PI
		jogo.add_child(s)
		jogo.sombras.append(s)
	for i in Deserto.ESPELHOS.size():
		var e := Espelho.new()
		e.ordem = i
		e.passos = 0 if i < acesos else [3, 5, 2][i]
		add_child(e)
		e.set_meta("nome", "espelho")
		e.set_meta("acao", "GIRAR")
		jogo.mundo._cilindro(e.position.x, e.position.z, 1.1, 40.0) # alto: não serve de degrau para voar por cima do paredão
		espelhos.append(e)
	for i in 4:
		var c := CylinderMesh.new()
		c.top_radius = 0.17
		c.bottom_radius = 0.17
		c.height = 1.0
		c.radial_segments = 8
		var mi := MeshInstance3D.new()
		mi.mesh = c
		mi.material_override = Mundo.luz(Color(1.0, 0.72, 0.2), 1.15, 0.6)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		_raios.append(mi)
	_sem_porta = jogo.fase >= Jogo.TEMPLO
	if jogo.fase < Jogo.TEMPLO:
		_ergue_porta()
	for i in Deserto.PISTAS.size():
		var b := BolaPedra.new()
		b.jogo = jogo
		b.sentido = 1.0 if i % 2 == 0 else -1.0
		b.rapidez = (7.0 + i * 0.5) * [1.1, 1.25, 1.4][Nivel.n]
		b.t = i * 1.7
		add_child(b)
		b.position.z = Deserto.PISTAS[i]
		bolas.append(b)
	if jogo.fase < Jogo.FIM_DESERTO:
		var n := Naja.new()
		n.jogo = jogo
		n.position = Mundo.no_chao(Mundo.CIRCULO.x, Mundo.CIRCULO.y - 4.0)
		n.rotation.y = PI
		jogo.add_child(n)
		jogo.sombras.append(n)
		jogo.chefe = n
	_po = Neve.flocos() # areia dourada no vento
	(_po.mesh as SphereMesh).material = Mundo.luz(Color(1.0, 0.85, 0.5), 1.1)
	_po.amount = 50
	_po.direction = Vector3(1, 0.1, 0.3)
	add_child(_po)


func _ergue_porta() -> void:
	_porta = Node3D.new()
	add_child(_porta)
	_porta.position = Vector3(0, 1.0, Deserto.PORTA_Z)
	var f := Forma.new()
	f.padrao = Forma.CENA
	f.caixa(Vector3(9.4, 7.8, 1.0), Vector3(0, 3.8, 0), Deserto.AREIA.darkened(0.2), Vector3.ZERO, 0.08)
	f.caixa(Vector3(0.16, 7.8, 1.06), Vector3(0, 3.8, 0), Color(0.3, 0.2, 0.16), Vector3.ZERO, 0.0)
	for sx: float in [-1.0, 1.0]:
		for k in 4:
			f.caixa(Vector3(3.6, 0.5, 0.16), Vector3(sx * 2.3, 0.9 + k * 1.9, 0.52), [Deserto.TURQUESA, Deserto.CORAL, Deserto.OURO, Deserto.TURQUESA][k], Vector3.ZERO, 0.04)
	f.cil(1.25, 1.25, 0.3, Vector3(0, 4.4, 0.6), Deserto.OURO, Vector3(90, 0, 0), Forma.METAL, 24)
	f.cil(0.85, 0.85, 0.34, Vector3(0, 4.4, 0.62), Color(0.4, 0.2, 0.5), Vector3(90, 0, 0), Forma.FOSCO, 24)
	f.no(_porta)
	var veu := MeshInstance3D.new() # o vão acima da porta também está fechado
	var q := QuadMesh.new()
	q.size = Vector2(17, 16)
	veu.mesh = q
	veu.position.y = 18.4
	veu.material_override = Mundo.luz(Boneco.VIOLETA, 1.0, 0.16)
	veu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_porta.add_child(veu)
	var corpo := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(10, 60, 1.4)
	cs.shape = b
	cs.position.y = 28.0
	corpo.add_child(cs)
	_porta.add_child(corpo)


func fechada() -> bool:
	return _porta != null


func atual() -> Espelho: # o espelho que está recebendo a luz
	return espelhos[acesos] if acesos < espelhos.size() else null


func _guardas(i: int) -> bool:
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and s.nome_chefe == "" and s.indice / 2 == i:
			return true
	return false


func anima(dt: float) -> void:
	_dica -= dt
	_po.global_position = jogo.camera.global_position - jogo.camera.global_basis.z * 10.0 + Vector3(-6, 1, 0)
	for e in espelhos:
		e.anima(dt)
	var h: Heroi = jogo.heroi
	if jogo.fase == Jogo.ESPELHOS and jogo.estado == "jogo":
		var e: Espelho = atual()
		if e != null and e.passos == 0 and e.parado():
			_acendeu()
		elif h.vida > 0:
			for x in espelhos:
				if x.ordem < acesos or Vector2(h.global_position.x - x.position.x, h.global_position.z - x.position.z).length() > 3.2:
					continue
				var recado: String = ""
				if _guardas(x.ordem):
					recado = "Vença as múmias deste espelho primeiro!"
				elif x.ordem > acesos:
					recado = "A luz ainda não chega neste espelho"
				if recado != "":
					if _dica <= 0.0:
						_dica = 4.0
						jogo.hud.avisa(recado, 2.0)
				elif jogo.perto_de == null and x.passos != 0:
					jogo.perto_de = x
					if Controle.usou("falar"):
						x.gira()
	_luz_do_sol()


func _luz_do_sol() -> void:
	var ligada: bool = jogo.fase >= Jogo.ESPELHOS
	var pulsa: float = 1.0 + 0.12 * sin(Time.get_ticks_msec() * 0.006)
	for i in _raios.size():
		_raios[i].visible = ligada and i <= acesos + 1 and i < 4 and not (i == 3 and _sem_porta)
		if not _raios[i].visible:
			continue
		var a: Vector3 = Deserto.ponto(i)
		var b: Vector3 = Deserto.ponto(i + 1)
		if i == acesos + 1 and i > 0: # ainda torto: mostra para onde o espelho aponta
			b = a + espelhos[i - 1].direcao() * 13.0
		var v: Vector3 = b - a
		_raios[i].position = (a + b) * 0.5
		_raios[i].quaternion = Quaternion(Vector3.UP, v.normalized())
		_raios[i].scale = Vector3(pulsa, v.length(), pulsa)


func _acendeu() -> void:
	acesos += 1
	Som.toca("sol")
	var p: Vector3 = Deserto.ponto(acesos)
	Efeito.faisca(jogo, p, Color(1.0, 0.85, 0.4), 40)
	jogo.heroi.cura(2)
	jogo.cacos = acesos
	if acesos >= 3:
		_abre_porta()
	else:
		jogo.hud.avisa("A luz seguiu adiante!  %d de 3" % acesos, 2.6)
		jogo._atualiza_objetivo()
		jogo._grava()


func _abre_porta() -> void:
	jogo.fase = Jogo.TEMPLO
	jogo._atualiza_objetivo()
	jogo._grava()
	var p: Node3D = _porta
	_porta = null
	var n := jogo.chefe as Naja
	var z: float = Deserto.PORTA_Z
	var e: Vector3 = Deserto.ponto(3)
	var o: Vector3 = n.global_position
	Cena.roda(jogo, [
		{"dur": 2.4, "de": e + Vector3(-3.0, 0.8, 5.0), "ate": e + Vector3(3.0, 0.4, 2.0), "olha": e + Vector3(4.0, 0, -3.0), "olha2": Vector3(0, 5.0, z), "fov": 58.0},
		{"dur": 3.6, "de": Vector3(3.4, 2.3, z + 15.5), "ate": Vector3(0.6, 2.7, z + 10.0), "olha": Vector3(0, 5.2, z), "olha2": Vector3(0, 4.0, z), "fov": 56.0},
		{"dur": 2.0, "de": o + Vector3(-3.6, 2.2, 8.4), "ate": o + Vector3(-2.6, 1.5, 7.6), "olha": o + Vector3(0, 0.6, 0), "olha2": o + Vector3(0, 2.6, 0), "fov": 54.0},
		{"dur": 3.7, "de": o + Vector3(2.4, 1.0, 9.8), "ate": o + Vector3(0.7, 1.7, 8.8), "olha": o + Vector3(0, 3.4, 0), "olha2": o + Vector3(0, 3.5, 0), "fov": 56.0},
	], [
		[0.5, func() -> void:
			Som.toca("sol", 0.0, 0.8)
			Efeito.faisca(jogo, Deserto.ponto(4), Color(1.0, 0.85, 0.4), 40)],
		[1.6, func() -> void:
			Som.toca("quebra", -4.0, 0.5)
			jogo.camera.treme(0.4)],
		[2.6, func() -> void:
			Som.toca("quebra", 2.0, 0.6)
			jogo.camera.treme(0.9)
			for k in 5:
				Efeito.poeira(jogo, Vector3(-4.0 + k * 2.0, 1.3, z + 1.2), 12, 2.6)
			var t: Tween = create_tween()
			t.tween_property(p, "position:y", -9.0, 2.8).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)],
		[3.4, func() -> void:
			_sem_porta = true
			Som.toca("gira", 0.0, 0.5)
			jogo.camera.treme(0.7)],
		[4.3, func() -> void:
			Som.toca("quebra", -1.0, 0.5)
			jogo.camera.treme(0.8)
			Efeito.poeira(jogo, Vector3(0, 1.3, z + 1.2), 26, 3.6)],
		[6.0, func() -> void: n._muda("nasce")],
		[8.3, func() -> void:
			Som.toca("naja", 3.0, 0.85)
			jogo.camera.treme(0.8)
			jogo.hud.titulo = "NAJA DO SOL PARADO"],
	], func() -> void:
		p.queue_free()
		if n.estado != "espera":
			n._muda("espera")
		jogo.camera._treme = 0.0
		jogo._fala([["Tico", "A luz abriu a porta... e acordou a Naja gigante! Você viu o tamanho dela?"],
			["Tico", "Cuidado na avenida: bolas de pedra rolam de um lado para o outro. Espere passar e corra!"],
			["Tico", "A Naja está lá no fim. Se ela te encarar, levante o ESCUDO e devolva o olhar!"]]), n)
