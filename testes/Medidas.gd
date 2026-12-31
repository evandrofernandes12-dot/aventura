extends Node
## Confere cada movimento sozinho: pulo, rolamento, escudo, golpes, poderes, especiais e Golpe da Fenda.

var j: Jogo
var erros: int = 0


func ok(nome: String, certo: bool, valor: Variant = "") -> void:
	print("MEDIDA ", "ok    " if certo else "ERRO  ", nome, " ", valor)
	if not certo:
		erros += 1


func quadros(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


## Forja: custo, corações, força, golpes novos e volta ao zero; e progresso de versões antigas na Jornada.
func _melhorias(j: Jogo) -> void:
	var h: Heroi = j.heroi
	Melhoria.zera()
	ok("sem lascas não melhora", not Melhoria.compra("arma") and Melhoria.nivel("arma") == 0)
	Melhoria.ganha(1000, 30)
	for t: String in Melhoria.TIPOS:
		for i in 7:
			Melhoria.compra(t)
	ok("melhora até o nível 5 e cobra certo", Melhoria.TIPOS.all(func(t: String) -> bool: return Melhoria.nivel(t) == 5) and Melhoria.lascas() == 1000 - 3 * 270 and Melhoria.engrenagens() == 30 - 24, [Melhoria.lascas(), Melhoria.engrenagens()])
	h.equipa()
	ok("armadura dá cinco corações", h.vida_max() == 20, h.vida_max())
	h._sobra = 0.0
	var soma: int = 0
	for i in 20:
		soma += h.forca(1)
	ok("arma 75% mais forte", absi(soma - 35) <= 1, soma)
	h.vida = h.vida_max()
	Controle.limpa()
	j.chefe.global_position = h.global_position + Vector3(0, 0, 40)
	h.livre = true
	h.velocity = Vector3.ZERO
	h.acao = ""
	h._protegido = 5.0
	await quadros(30)
	Controle.aperta("rolar")
	await quadros(12)
	Controle.aperta("atacar")
	await quadros(6)
	ok("Giro do Tempo sai do rolamento", h.acao == "giro", h.acao)
	await quadros(40)
	Controle.limpa()
	var velha: int = j.fase
	for c: Array in [[2, Jogo.CHEGAR_VALE, -1, Jornada.TRILHA], [2, Jogo.CHEGAR_VALE, Jornada.COLETA, Jornada.COLETA], [2, Jogo.CHEGAR_VALE, Jornada.MISSAO, Jornada.VOLTA], [2, Jogo.OVOS, -1, Jornada.MISSAO], [2, Jogo.MURO, Jornada.CAPITAO, Jornada.CAPITAO], [2, Jogo.REX, -1, Jornada.FEITA]]:
		Mundo.regiao = c[0]
		j.fase = c[1]
		Save.grava("etapa_2", c[2])
		var n := Jornada.new()
		n.jogo = j
		n.le(true)
		ok("jornada continua do lugar certo", n.etapa == c[3], [c, n.etapa])
		n.free()
	Mundo.regiao = 5
	j.fase = velha
	Melhoria.zera()
	h.equipa()


func _toca(a: String, n: int) -> void:
	Controle.aperta(a)
	await quadros(3)
	Controle.solta(a)
	await quadros(n)


## Cada herói: ataque, poder, especial, escudo e Golpe da Fenda.
func _herois(j: Jogo, s: Sombra) -> void:
	var velho: Heroi = j.heroi
	var outra: Sombra = j.sombras[1]
	var lugar: Vector3 = outra.global_position
	var antes: int = outra.vida
	for c: String in Classe.TODAS:
		var h := Heroi.new()
		h.jogo = j
		h.quem = c
		j.add_child(h)
		h.global_position = velho.global_position
		j.heroi = h
		velho.process_mode = Node.PROCESS_MODE_DISABLED
		velho.global_position.x += 40.0
		s.vida = 500
		s.set_physics_process(false)
		outra.vida = 500
		outra.set_physics_process(false)
		Heroi.carga = 0.0
		await quadros(20)
		var frente: Vector3 = h.global_position + Vector3(0, 0, -3.0)
		var v: int = s.vida
		if h.de_longe():
			h.olha(Vector3.FORWARD)
			s.global_position = h.global_position + Vector3(4, 0, 7.0) # atrás: tem que mirar sozinho
			outra.global_position = h.global_position + Vector3(0, 0, -40)
			await _toca("atacar", 75)
			ok(c + " acerta sozinho de longe", v - s.vida == 1 and h.acao == "", v - s.vida)
			v = s.vida
			Controle.aperta("atacar")
			await quadros(150)
			Controle.solta("atacar")
			await quadros(60)
			ok(c + " atira sem parar segurando", v - s.vida >= 4 and v - s.vida <= 7, v - s.vida)
			ok(c + " acertos enchem o especial", Heroi.carga > 0.25 and Heroi.carga < 0.7, Heroi.carga)
			h.olha(Vector3.FORWARD)
			s.global_position = frente
			outra.global_position = frente + Vector3(1.5, 0, 0)
			if c == "mago":
				s.global_position = h.global_position + Vector3(0, 0, -1.6)
				outra.global_position = h.global_position + Vector3(0, 0, 1.6)
			v = s.vida
			await _toca("poder", 20)
			ok(c + " poder recarrega", not h.tem_poder(), h.recarga)
			if c == "mago":
				await quadros(20)
				ok("pedras seguram dois golpes", h.recebe(2, h.global_position - h.frente()) == "escudo" and h.pedras == 1 and h.vida == h.vida_max(), h.pedras)
			await quadros(230)
			ok(c + " poder acerta dois", v - s.vida >= 2 and outra.vida <= 498, [v - s.vida, 500 - outra.vida])
			await quadros(260)
			ok(c + " poder acaba e solta todo mundo", h.poder == null and absf(s.global_position.y - h.global_position.y) < 1.2, [h.poder, s.global_position.y])
		else:
			for n: Array in [[2, "espadas atravessa", 2, 2], [1, "copas cura", 1, 0], [0, "ouros explode", 2, 2], [3, "paus prende", 1, 0]]:
				h.recarga = 0.0
				h.vida = h.vida_max() - 4
				h.olha(Vector3.FORWARD)
				s.estado = "ronda"
				s.global_position = h.global_position + Vector3(0, 0, -4.0)
				outra.global_position = h.global_position + Vector3(0, 0, -6.0)
				v = s.vida
				var w: int = outra.vida
				ok("naipe da vez", h.naipe() == n[0], h.naipe())
				await _toca("poder", 80)
				ok("carta de " + str(n[1]), v - s.vida == n[2] and w - outra.vida == n[3], [v - s.vida, w - outra.vida])
				if n[0] == 1:
					ok("copas devolve meio coração", h.vida == h.vida_max() - 3, h.vida)
				if n[0] == 3:
					ok("paus deixa preso", s.estado == "tonta" and outra.estado == "tonta", [s.estado, outra.estado])
			h.vida = h.vida_max()
		if h.poder != null:
			h.poder._fim()
		s.set_physics_process(false)
		outra.set_physics_process(false)
		h.olha(Vector3.FORWARD)
		s.global_position = h.global_position + Vector3(0, 0, -5.0)
		outra.global_position = h.global_position + Vector3(0, 0, -30.0)
		v = s.vida
		var saida: Vector3 = h.global_position
		await _toca("golpe", 4)
		ok(c + " segundo golpe sai e recarrega", h.acao == "golpe" and not h.tem_golpe(), [h.acao, h.recarga2])
		await quadros(150)
		ok(c + " segundo golpe machuca forte", v - s.vida >= 3 and v - s.vida <= 8, v - s.vida)
		ok(c + " segundo golpe acaba direito", h.acao == "" and h.boneco.visible and h.global_position.distance_to(saida) < 12.0 and absf(s.global_position.y - Mundo.altura(s.global_position.x, s.global_position.z)) < 1.2, [h.acao, h.global_position.distance_to(saida), s.global_position.y])
		h.global_position = saida
		await quadros(5)
		s.set_physics_process(false)
		h.olha(Vector3.FORWARD)
		s.global_position = frente
		outra.global_position = frente + Vector3(4, 0, -2)
		Heroi.carga = 0.5
		await _toca("especial", 5)
		ok(c + " especial só com a barra cheia", h.acao == "")
		h.vida = h.vida_max()
		Heroi.carga = 1.0
		v = s.vida
		var x: int = outra.vida
		await _toca("especial", 20)
		ok(c + " solta o especial", h.acao == "especial" and Heroi.carga == 0.0, [h.acao, Heroi.carga])
		ok(c + " fica protegido no especial", h.recebe(4, h.global_position + h.frente()) == "" and h.vida == h.vida_max())
		h._protegido = 8.0 # quem escapa do especial revida; aqui só interessa o golpe
		await quadros(360)
		ok(c + " especial pega todos em volta", v - s.vida == 6 and x - outra.vida == 6, [v - s.vida, x - outra.vida])
		ok(c + " especial termina limpo", h.acao == "" and h.poder == null and not j.camera.solta and h.boneco.position.y == 0.0 and is_equal_approx(j.mundo._sol.light_energy, j.mundo._claro[0]), [h.acao, j.camera.solta, h.boneco.position.y])
		# contra chefe: não prende, e o dano passa pela couraça
		s.nome_chefe = "TESTE"
		Heroi.carga = 1.0
		h._protegido = 9.0
		s.set_physics_process(false)
		var onde: Vector3 = s.global_position
		await _toca("especial", 170)
		ok(c + " especial não prende chefe", not (is_instance_valid(h.poder) and h.poder._presos.has(s)) and s.global_position.distance_to(onde) < 0.05)
		await quadros(230)
		s.nome_chefe = ""
		h.global_position.y += 0.1
		h._protegido = 0.0
		Controle.aperta("escudo")
		await quadros(8)
		ok(c + " tem escudo", h.recebe(2, h.global_position + h.frente()) == "escudo")
		Controle.solta("escudo")
		await quadros(20)
		s.global_position = h.global_position - h.frente() * 2.5
		v = s.vida
		Controle.aperta("pular")
		await quadros(18)
		Controle.aperta("atacar")
		await quadros(60)
		ok(c + " faz o Golpe da Fenda", v - s.vida == 3, v - s.vida)
		await quadros(40)
		velho.global_position = h.global_position
		h.queue_free()
	outra.vida = antes
	outra.global_position = lugar
	outra.estado = "ronda"
	Heroi.carga = 0.0
	velho.process_mode = Node.PROCESS_MODE_INHERIT
	j.heroi = velho
	await quadros(5)


## O pet de cada herói: é o bicho certo, voa ao lado, acompanha a corrida e assina as dicas.
func _pets(j: Jogo) -> void:
	var h: Heroi = j.heroi
	var inicio: Vector3 = h.global_position
	var quem: String = h.quem
	var bichos: Dictionary = {"valete": "Morcego", "mago": "Coruja", "trovao": "Águia", "flamejante": "Fênix"}
	ok("o pet do herói já está voando", j.pet.visible and j.pet.nome() == bichos[quem], j.pet.nome())
	for c: String in Classe.TODAS:
		j.pet.veste(c)
		h.global_position = inicio + Vector3(0, 0.1, 0)
		h.velocity = Vector3.ZERO
		h.olha(Vector3.FORWARD)
		await quadros(120)
		var d: Vector3 = j.pet.global_position - h.global_position
		ok(bichos[c] + " voa ao lado", j.pet.nome() == bichos[c] and Vector2(d.x, d.z).length() > 0.6 and Vector2(d.x, d.z).length() < 1.6 and d.y > 1.2 and d.y < 2.2, d)
		Controle.mover_toque = Vector2(0, 1)
		var pior: float = 0.0
		for i in 100:
			await quadros(1)
			pior = maxf(pior, j.pet.global_position.distance_to(h.global_position))
		Controle.mover_toque = Vector2.ZERO
		ok(bichos[c] + " acompanha a corrida", pior < 4.5, snappedf(pior, 0.01))
		j._fala([["Pet", "Teste."]])
		ok(bichos[c] + " assina a dica", j.hud.falas[0][0] == bichos[c], j.hud.falas[0][0])
		j.hud.falas = []
		j.hud._depois.call()
	j.pet.veste(quem)
	h.global_position = inicio
	h.velocity = Vector3.ZERO


## Correndo, os braços têm de balançar de verdade: para a frente e para trás, um contra o outro, com o cotovelo vivo.
func _corrida() -> void:
	for c: String in Classe.TODAS:
		var b := Boneco.new()
		add_child(b)
		b.monta(c)
		var fr: Dictionary = {"E": [], "D": []}
		var cot: Array = []
		for i in 150:
			b.anima(1.0 / 60.0, 5.2, true, 0.0)
			if i > 60:
				for l: String in ["E", "D"]:
					fr[l].append(((b.j["braco" + l] as Node3D).quaternion * Vector3.DOWN).z)
				cot.append(rad_to_deg((b.j["anteE"] as Node3D).quaternion.get_angle()))
		var junto: float = 0.0
		for i in cot.size():
			junto += (fr["E"][i] + 0.1) * (fr["D"][i] + 0.1)
		ok(c + " balança os braços ao correr", (fr["E"] as Array).max() > 0.35 and (fr["E"] as Array).min() < -0.25 and junto < 0.0 and (cot.max() as float) - (cot.min() as float) > 20.0, [snappedf(fr["E"].min(), 0.01), snappedf(fr["E"].max(), 0.01), snappedf(junto, 0.1), snappedf(cot.max() - cot.min(), 1.0)])
		b.queue_free()


## O bastão do Valete não pode entrar no corpo: menor distância dele até o tronco e as pernas, parado, andando e correndo.
func _bastao() -> void:
	for vel: float in [1.4, 3.0, 5.2]:
		var b := Boneco.new()
		add_child(b)
		b.monta("valete")
		var caixa := AABB()
		for m: MeshInstance3D in b.espada.find_children("*", "MeshInstance3D", true, false):
			caixa = caixa.merge(m.transform * m.get_aabb())
		var pior: float = 9.0
		var onde: String = ""
		for i in 200:
			b.anima(1.0 / 60.0, vel, true, 0.0)
			b.force_update_transform()
			var de: Vector3 = b.espada.global_transform * Vector3(0, caixa.position.y, 0)
			var ate: Vector3 = b.espada.global_transform * Vector3(0, caixa.end.y, 0)
			if i < 40:
				continue
			for q: Array in [["quadril", "cabeca", 0.17], ["coxaE", "canelaE", 0.1], ["coxaD", "canelaD", 0.1], ["canelaE", "peE", 0.07], ["canelaD", "peD", 0.07]]:
				var r: PackedVector3Array = Geometry3D.get_closest_points_between_segments(de, ate, (b.j[q[0]] as Node3D).global_position, (b.j[q[1]] as Node3D).global_position)
				var d: float = r[0].distance_to(r[1]) - float(q[2])
				if d < pior:
					pior = d
					onde = q[0]
		ok("bastão fora do corpo a %.1f m/s" % vel, pior > 0.02, [snappedf(pior, 0.001), onde])
		b.queue_free()


## A câmera só gira quando o jogador pede: nem andando de lado, nem voando, nem com inimigo perto, e volta igual depois da conversa.
func _camera() -> void:
	var h: Heroi = j.heroi
	var c: CameraAventura = j.camera
	var onde: Vector3 = h.global_position
	for caso: Array in [["de lado", Vector2(1, 0)], ["na diagonal", Vector2(0.6, -0.8)]]:
		h.global_position = onde
		c.giro = 0.4
		c.inclina = -0.5
		Controle.mover_toque = caso[1]
		var maior: float = 0.0
		for i in 240:
			await get_tree().physics_frame
			maior = maxf(maior, absf(angle_difference(0.4, c.giro)) + absf(c.inclina + 0.5))
		ok("câmera não vira sozinha andando " + caso[0], maior < 0.01, snappedf(rad_to_deg(maior), 0.1))
	h.global_position = onde + Vector3(0, 6, 0)
	h.tem_voo = true
	h.acao = "voa"
	c.giro = 0.4
	var gira: float = 0.0
	var ant: float = c.giro
	Controle.mover_toque = Vector2(0.7, -0.7)
	Controle.aperta("pular")
	for i in 180:
		h.folego = 3.0
		await get_tree().physics_frame
		gira += absf(angle_difference(ant, c.giro))
		ant = c.giro
	ok("câmera não gira voando", gira < 0.01 and h.acao == "voa", [snappedf(rad_to_deg(gira), 0.1), h.acao])
	Controle.solta("pular")
	Controle.mover_toque = Vector2.ZERO
	h.acao = ""
	h.global_position = onde
	c.giro = 1.0
	c.inclina = -0.45
	c.foco = j.aldeoes[0]
	await quadros(60)
	c.foco = null
	await quadros(80)
	ok("câmera volta igual depois da conversa", absf(angle_difference(1.0, c.giro)) + absf(c.inclina + 0.45) < 0.03, [c.giro, c.inclina])
	c.olha_objetivo()
	await quadros(60)
	var m: Vector3 = j.meta() - h.global_position
	ok("dois toques olham para o objetivo", j.meta() == Vector3.INF or absf(angle_difference(c.giro, atan2(-m.x, -m.z))) < 0.1, c.giro)
	Controle.giro = Vector2(100, 0)
	var g0: float = c.giro
	await quadros(3)
	ok("arrastar gira a câmera", absf(angle_difference(g0, c.giro)) > 0.3, c.giro - g0)
	c.giro = 0.0
	c.inclina = -0.3
	h.velocity = Vector3.ZERO
	h.global_position = onde
	h.folego = Heroi.VOO_TEMPO
	await quadros(60)


func _ready() -> void:
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	Controle.robo = true
	j._comeca(false, "campo")
	var h: Heroi = j.heroi
	for s in j.sombras: # longe e quietas, para medir em paz
		s.set_physics_process(false)
	await quadros(40)
	ok("herói no chão", h.is_on_floor(), h.global_position)
	await _pets(j)
	await _camera()
	_corrida()
	_bastao()
	await quadros(40)
	var y0: float = h.global_position.y
	Controle.aperta("pular")
	var alto: float = 0.0
	for i in 70:
		await get_tree().physics_frame
		alto = maxf(alto, h.global_position.y - y0)
	ok("altura do pulo", alto > 1.2 and alto < 2.0 and h.is_on_floor(), snappedf(alto, 0.01))
	var p0: Vector3 = h.global_position
	Controle.mover_toque = Vector2(1, 0)
	await quadros(60)
	Controle.mover_toque = Vector2.ZERO
	ok("corrida em 1 s", p0.distance_to(h.global_position) > 4.5, snappedf(p0.distance_to(h.global_position), 0.01))
	await quadros(20)
	p0 = h.global_position
	Controle.aperta("rolar")
	await quadros(15)
	ok("rolando fica protegido", h.acao == "rolar" and h.recebe(2, h.global_position + h.frente()) == "" and h.vida == Heroi.VIDA_MAX)
	await quadros(40)
	ok("rolamento", p0.distance_to(h.global_position) > 2.8 and h.acao == "", snappedf(p0.distance_to(h.global_position), 0.01))
	Controle.aperta("escudo")
	await quadros(8)
	ok("escudo segura pela frente", h.recebe(2, h.global_position + h.frente()) == "escudo" and h.vida == Heroi.VIDA_MAX)
	ok("escudo não segura pelas costas", h.recebe(2, h.global_position - h.frente()) == "acertou" and h.vida == Heroi.VIDA_MAX - 2)
	Controle.solta("escudo")
	await quadros(100)
	var s: Sombra = j.sombras[0]
	s.vida = 50
	s.set_physics_process(true)
	s.casa = Vector3(999, 0, 999) # não persegue
	s.global_position = h.global_position + h.frente() * 1.6
	await quadros(2)
	var v: int = s.vida
	for i in 3:
		Controle.aperta("atacar")
		await quadros(16)
	await quadros(40)
	ok("sequência de 3 golpes tira 4", v - s.vida == 4, v - s.vida)
	s.global_position = h.global_position - h.frente() * 2.5
	v = s.vida
	Controle.aperta("pular")
	await quadros(18)
	Controle.aperta("atacar")
	await quadros(60)
	ok("Golpe da Fenda acerta em volta", v - s.vida == 3, v - s.vida)
	await _herois(j, s)
	await quadros(60)
	# ninguém fica preso dentro de casa, e todo aldeão tem chão embaixo
	for b in j.aldeoes:
		ok("aldeão " + b.quem + " no lugar", absf(b.position.y - Mundo.altura(b.position.x, b.position.z)) < 0.05)
	h.vida = 2
	h._protegido = 0.0
	h.recebe(2, h.global_position + h.frente())
	await quadros(220)
	ok("volta a jogar depois de cair", h.vida == Heroi.VIDA_MAX and h.acao == "")
	# "Continuar" volta na mesma parte, sem as Sombras já vencidas
	Save.grava("fase", Jogo.CACAR)
	Save.grava("mortas", 3)
	j.queue_free()
	await quadros(3)
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	j._comeca(true, "vila")
	await quadros(5)
	ok("continuar do ponto salvo", j.cacos == 2 and j.sombras.size() == 1 and j.fase == Jogo.CACAR and j.estado == "jogo")
	# ---- Norte
	j.queue_free()
	await quadros(3)
	Jogo.destino = {"ir": "runas", "heroi": "mago", "continua": false}
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	h = j.heroi
	for x in j.sombras:
		x.set_physics_process(false)
	await quadros(40)
	ok("chegou no Norte", Mundo.regiao == 1 and h.is_on_floor() and h.tem_voo, h.global_position)
	for b in j.aldeoes:
		ok("aldeão " + b.quem + " no lugar", absf(b.position.y - Mundo.altura(b.position.x, b.position.z)) < 0.05)
	y0 = h.global_position.y
	Controle.aperta("pular")
	await quadros(20)
	Controle.solta("pular")
	Controle.aperta("pular")
	alto = 0.0
	for i in 170:
		await get_tree().physics_frame
		alto = maxf(alto, h.global_position.y - y0)
	Controle.solta("pular")
	var maior: float = 0.0
	for i in Neve.ILHAS:
		maior = maxf(maior, i.y)
	ok("voo alcança a ilha mais alta", alto > maior + 0.8, snappedf(alto, 0.01))
	await quadros(220)
	ok("pousou e recuperou o fôlego", h.is_on_floor() and h.folego > Heroi.VOO_TEMPO - 0.1, snappedf(h.folego, 0.01))
	# voar com o dedo: toca em PULAR, solta, toca de novo e segura
	var bp: Vector2 = j.toque.botoes()["pular"][0]
	y0 = h.global_position.y
	for passo: Array in [[true, 8], [false, 10], [true, 70]]:
		if passo[0]:
			j.toque._encosta(0, bp)
		else:
			j.toque._larga(0)
		await quadros(passo[1])
	ok("voa pelo botão de toque", h.acao == "voa" and h.global_position.y > y0 + 3.0 and j.toque.botoes()["pular"][2] == "VOAR", snappedf(h.global_position.y - y0, 0.01))
	j.toque._larga(0)
	await quadros(250)
	h.global_position = Vector3(0, 2, -26 + 2)
	await quadros(40)
	h.global_position = Vector3(0, 1, Mundo.riacho(0))
	await quadros(100)
	ok("queda no abismo volta para a beirada", h.global_position.y > 0.0 and h.vida >= 1 and absf(h.global_position.z - Mundo.riacho(0)) > 9.0, h.global_position)
	s = j.sombras[0]
	for x in j.sombras: # as outras ficam longe: o escudo vira para a mais próxima
		if x != s:
			x.global_position.x += 60.0
	s.set_physics_process(true)
	s.global_position = h.global_position + Vector3(0, 0, 9)
	h.global_position = Mundo.no_chao(3, 5)
	s.global_position = Mundo.no_chao(3, 11.5)
	h.olha(Vector3.BACK)
	s._espera = 0.0
	s.vida = 9
	Controle.aperta("escudo")
	var volta: bool = false
	for i in 260:
		await get_tree().physics_frame
		volta = volta or s.vida < 9
	Controle.solta("escudo")
	ok("escudo devolve o gelo", volta, s.vida)
	h.vida = Heroi.VIDA_MAX
	h.global_position = Mundo.no_chao(9, 20) + Vector3(0, 0.2, 0)
	await quadros(20)
	var marcas: int = j.pegadas._n
	j.camera.giro = 0.0
	Controle.mover_toque = Vector2(0, -1)
	await quadros(90)
	Controle.mover_toque = Vector2.ZERO
	ok("andar na neve deixa pegadas", Pegadas.chao(h.global_position) == "neve" and j.pegadas._n - marcas >= 4 and j.pegadas._idade.count(Pegadas.DURA) < Pegadas.QUANTAS, j.pegadas._n - marcas)
	# ---- Vale
	j.queue_free()
	await quadros(3)
	Jogo.destino = {"ir": "muro", "heroi": "valete", "continua": false}
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	h = j.heroi
	for x in j.sombras:
		x.set_physics_process(false)
	await quadros(40)
	ok("chegou no Vale", Mundo.regiao == 2 and h.is_on_floor(), h.global_position)
	for b in j.aldeoes:
		ok("aldeão " + b.quem + " no lugar", absf(b.position.y - Mundo.altura(b.position.x, b.position.z)) < 0.05)
	h.global_position = j.trovoada.global_position + Vector3(-2.5, 0.2, 0)
	await quadros(20)
	ok("botão vira MONTAR", j.toque.botoes().has("falar") and j.toque.botoes()["falar"][2] == "MONTAR")
	Controle.aperta("falar")
	await quadros(5)
	ok("montou na Triceratops", h.montaria != null and j.toque.botoes()["atacar"][2] == "INVESTIR")
	h.global_position = Mundo.no_chao(0, -19)
	h.boneco.rotation.y = 0.0
	j.camera.giro = 0.0
	Controle.mover_toque = Vector2(0, -1)
	await quadros(90)
	ok("andar não derruba a muralha", j._muro != null and h.global_position.z > Vale.MURO_Z, h.global_position)
	Controle.aperta("atacar")
	await quadros(40)
	ok("investida derruba a muralha", j._muro == null and j.fase == Jogo.REX)
	Controle.mover_toque = Vector2.ZERO
	var rex := j.chefe as Rex
	ok("Rei Dentada começa acorrentado", j.estado == "cena" and rex.preso and rex.correntes.inteiras() == 4)
	rex.set_physics_process(true)
	await quadros(195)
	ok("correntes arrebentam uma de cada vez", j.camera.solta and rex.correntes.inteiras() == 3, rex.correntes.inteiras())
	await quadros(465)
	ok("cena do Rei Dentada devolve o jogo", j.estado == "conversa" and rex.estado == "espera" and not j.camera.solta and is_equal_approx(j.camera.fov, 62.0), rex.estado)
	rex.set_physics_process(false)
	for i in 12:
		j.hud.avanca()
		await quadros(12)
	Controle.mover_toque = Vector2(0, -1)
	await quadros(150)
	ok("Triceratops para antes da lava", h.montaria != null and h.global_position.z > Mundo.riacho(0) + 7.0 and h.global_position.z < Mundo.riacho(0) + 9.0, h.global_position)
	Controle.mover_toque = Vector2.ZERO
	Controle.aperta("pular")
	await quadros(80)
	ok("desceu", h.montaria == null and h.is_on_floor() and h.boneco.position.y == 0.0)
	h.vida = Heroi.VIDA_MAX
	h.tem_voo = false
	h.global_position = Mundo.no_chao(0, Mundo.riacho(0) + 7.0)
	await quadros(10)
	for q: Vector2 in [Vector2(-0.5, 2.9), Vector2(0.7, 0.0), Vector2(-0.4, -2.9), Vector2(0, -7.0)]: # pedra por pedra
		var ate := Vector3(q.x, 0, Mundo.riacho(0) + q.y)
		Controle.aperta("pular")
		for i in 80:
			var dd: Vector3 = ate - h.global_position
			dd.y = 0
			Controle.mover_toque = Vector2(dd.x, dd.z).limit_length(1.0) if dd.length() > 0.25 else Vector2.ZERO
			await get_tree().physics_frame
	Controle.mover_toque = Vector2.ZERO
	ok("atravessa a lava pulando nas pedras", h.vida == Heroi.VIDA_MAX and h.global_position.z < Mundo.riacho(0) - 5.0, h.global_position)
	h.global_position = Vector3(6, 1, Mundo.riacho(6))
	await quadros(90)
	ok("lava devolve para a margem", h.global_position.y > 0.0 and h.vida == Heroi.VIDA_MAX - 1 and absf(h.global_position.z - Mundo.riacho(h.global_position.x)) >= 5.9, h.global_position)
	# ---- Deserto
	j.queue_free()
	await quadros(3)
	Jogo.destino = {"ir": "espelhos", "heroi": "mago", "continua": false}
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	h = j.heroi
	for x in j.sombras:
		x.set_physics_process(false)
	await quadros(40)
	ok("chegou no Deserto", Mundo.regiao == 3 and h.is_on_floor() and h.tem_sol and h.tem_voo, h.global_position)
	for b in j.aldeoes:
		ok("aldeão " + b.quem + " no lugar", absf(b.position.y - Mundo.altura(b.position.x, b.position.z)) < 0.05)
	for i in 4: # nada na frente da luz
		var a1: Vector3 = Deserto.ponto(i)
		var b1: Vector3 = Deserto.ponto(i + 1)
		var maximo: float = -99.0
		for k in 41:
			var q1: Vector3 = a1.lerp(b1, k / 40.0)
			maximo = maxf(maximo, Mundo.altura(q1.x, q1.z))
		ok("raio %d passa por cima das dunas" % i, maximo < Deserto.ALTO - 0.8, snappedf(maximo, 0.01))
	var e: Espelho = j.imperio.atual()
	h.global_position = Mundo.no_chao(e.position.x + 1.9, e.position.z + 0.8) + Vector3(0, 0.2, 0)
	await quadros(20)
	ok("múmias guardam o espelho", not j.toque.botoes().has("falar"))
	var guarda: Sombra = j.sombras[0]
	h.global_position = Mundo.no_chao(e.position.x + 6.0, e.position.z + 5.0) + Vector3(0, 0.2, 0)
	guarda.global_position = h.global_position + Vector3(0, 0, 3.0)
	await quadros(10)
	Controle.aperta("escudo")
	await quadros(4)
	Controle.solta("escudo")
	ok("clarão deixa tonta e descansa", guarda.estado == "tonta" and h.sol > 4.0, guarda.estado)
	var v0: int = guarda.vida
	guarda.apanha(1, Vector3.ZERO)
	ok("golpe em dobro na múmia tonta", v0 - guarda.vida == 2)
	for x: Sombra in j.sombras.duplicate():
		if x is Mumia:
			j.sombras.erase(x)
			x.queue_free()
	h.global_position = Mundo.no_chao(0, -26) + Vector3(0, 0.2, 0)
	j.camera.giro = 0.0
	Controle.mover_toque = Vector2(0, -1)
	await quadros(90)
	Controle.mover_toque = Vector2.ZERO
	ok("porta do templo fechada", j.imperio.fechada() and h.global_position.z > Deserto.PORTA_Z + 0.5, h.global_position)
	for i in 3:
		e = j.imperio.atual()
		h.global_position = Mundo.no_chao(e.position.x + 1.9, e.position.z + 0.8) + Vector3(0, 0.2, 0)
		await quadros(15)
		ok("botão vira GIRAR no espelho %d" % (i + 1), j.toque.botoes().has("falar") and j.toque.botoes()["falar"][2] == "GIRAR")
		var giros: int = 0
		while giros < 9 and j.imperio.acesos == i:
			Controle.aperta("falar")
			await quadros(2)
			Controle.solta("falar")
			await quadros(50)
			giros += 1
		ok("espelho %d leva a luz adiante" % (i + 1), j.imperio.acesos == i + 1 and giros == [3, 5, 2][i], giros)
	ok("a luz abriu o templo", not j.imperio.fechada() and j.fase == Jogo.TEMPLO and j.estado == "cena")
	await quadros(30)
	j.cena.pula()
	await quadros(5)
	ok("cena não pula antes da hora", j.cena != null)
	await quadros(60)
	j.cena.pula()
	await quadros(40)
	ok("pular a cena deixa a Naja no lugar", j.estado == "conversa" and (j.chefe as Naja).estado == "espera" and not j.camera.solta)
	for i in 12:
		j.hud.avanca()
		await quadros(14)
	h.vida = Heroi.VIDA_MAX
	h.global_position = Vector3(0, 1.2, Deserto.PISTAS[0])
	var levou: bool = false
	for i in 420:
		await get_tree().physics_frame
		levou = levou or h.vida < Heroi.VIDA_MAX
	ok("bola de pedra acerta quem para na pista", levou, h.vida)
	var naja := j.chefe as Naja
	naja.set_physics_process(true)
	h.vida = Heroi.VIDA_MAX
	h._protegido = 0.0
	h.global_position = Mundo.no_chao(0, -66) + Vector3(0, 0.2, 0)
	naja._muda("mira")
	Controle.aperta("escudo")
	for i in 130:
		await get_tree().physics_frame
		if naja.estado == "tonta":
			break
	Controle.solta("escudo")
	ok("escudo devolve o olhar da Naja", naja.estado == "tonta" and h.vida == Heroi.VIDA_MAX, naja.estado)
	# ---- Futuro
	j.queue_free()
	await quadros(3)
	Jogo.destino = {"ir": "ilhas", "heroi": "valete", "continua": false}
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	h = j.heroi
	for x in j.sombras:
		x.set_physics_process(false)
	await quadros(40)
	ok("chegou nas ilhas com Impulso", h.tem_impulso and h.is_on_floor(), h.global_position)
	h.global_position = Vector3(6, 1.2, 9)
	await quadros(20)
	j.camera.giro = 0.0
	h.olha(Vector3.LEFT)
	Controle.aperta("pular")
	await quadros(14)
	ok("botão vira IMPULSO no ar", j.toque.botoes()["rolar"][2] == "IMPULSO")
	p0 = h.global_position
	Controle.aperta("rolar")
	await quadros(22)
	Controle.limpa()
	var foi: float = p0.distance_to(h.global_position)
	ok("impulso no ar", foi > 4.5 and foi < 7.5 and absf(h.global_position.y - p0.y) < 0.5, snappedf(foi, 0.01))
	var n0: Vector3 = Futuro.nucleo(0)
	h.global_position = n0 + Vector3(0, 0.3, 6)
	h.velocity = Vector3.ZERO
	await quadros(20)
	var menor: float = 99.0
	for i in 80:
		j.camera.giro = 0.0
		Controle.mover_toque = Vector2(0, -1)
		await get_tree().physics_frame
		menor = minf(menor, Vector2(h.global_position.x - n0.x, h.global_position.z - n0.z).length())
	ok("barreira segura quem anda", menor > Amanha.RAIO and menor < Amanha.RAIO + 1.0, snappedf(menor, 0.01))
	Controle.mover_toque = Vector2.ZERO
	h.global_position = n0 + Vector3(0, 0.3, 4.6)
	h.velocity = Vector3.ZERO
	h.olha(Vector3.FORWARD)
	await quadros(20)
	Controle.aperta("pular")
	await quadros(14)
	Controle.aperta("rolar")
	await quadros(60)
	Controle.limpa()
	ok("impulso atravessa a barreira", Vector2(h.global_position.x - n0.x, h.global_position.z - n0.z).length() < Amanha.RAIO - 0.3, Vector2(h.global_position.x - n0.x, h.global_position.z - n0.z).length())
	await quadros(3)
	ok("drones trancam o núcleo", j.perto_de == null and j.amanha.guardas(0))
	for x: Sombra in j.sombras.duplicate():
		if x is Drone:
			j.sombras.erase(x)
			x.queue_free()
	for i in 3:
		h.global_position = Futuro.nucleo(i) + Vector3(0, 0.3, 2.1)
		await quadros(20)
		ok("botão vira LIGAR no núcleo %d" % (i + 1), j.toque.botoes().has("falar") and j.toque.botoes()["falar"][2] == "LIGAR")
		if i == 2:
			ok("arena fechada antes dos três", not Futuro.ponte and j.amanha._cupula != null)
		Controle.aperta("falar")
		await quadros(4)
		Controle.limpa()
	ok("três núcleos abrem a ponte de luz", j.fase == Jogo.GUARDIAO and Futuro.ponte and j.nucleos == 7, j.nucleos)
	for i in 12:
		j.hud.avanca()
		await quadros(14)
	for i in 40: # fala do capitão
		if j.estado == "conversa":
			j.hud.avanca()
		await quadros(6)
	h.global_position = Vector3(0, 5.3, -33.0)
	j.camera.giro = 0.0
	await quadros(20)
	Controle.mover_toque = Vector2(0, -1)
	await quadros(60)
	Controle.mover_toque = Vector2.ZERO
	var k: Capitao = j.jornada.capitao
	ok("capitão aparece e fecha a ponte", k != null and h.global_position.z > -34.0, h.global_position.z)
	var antes: Array = [Melhoria.lascas(), Melhoria.engrenagens()]
	k.global_position = Mundo.no_chao(0, 4)
	k._muda("cansa")
	k.apanha(1, Vector3.ZERO)
	ok("cansado, o capitão leva golpe dobrado", k.vida == k.vida_max - 2, k.vida)
	k.apanha(99, Vector3.ZERO)
	for i in 200:
		if j.jornada.etapa == Jornada.FEITA:
			break
		await quadros(2)
	ok("vencer o capitão abre o caminho e dá prêmio", j.jornada.etapa == Jornada.FEITA and Melhoria.lascas() >= antes[0] + 15 and Melhoria.engrenagens() == antes[1] + 1, j.jornada.etapa)
	h.global_position = Vector3(0, 5.3, -35.0)
	await quadros(70)
	Controle.mover_toque = Vector2(0, -1)
	await quadros(200)
	Controle.mover_toque = Vector2.ZERO
	ok("atravessa a ponte de luz a pé", h.global_position.z < -52.0 and h.is_on_floor(), h.global_position)
	h._seguro = Vector3(0.1, 1.0, 159.95) # beiradinha da ilha
	h.global_position = Vector3(0, -30, 150)
	await quadros(30)
	ok("quem cai volta para dentro da ilha, não para a beirada", h.global_position.z > 161.5 and h.is_on_floor(), h.global_position)
	h.vida = Heroi.VIDA_MAX
	h.global_position = Vector3(0, 1.2, 12.5)
	await quadros(30)
	h.global_position = Vector3(18, 0.5, 22)
	await quadros(100)
	ok("cair das ilhas devolve para o chão", h.vida == Heroi.VIDA_MAX - 1 and h.global_position.y > 0.9, h.global_position)
	var g := j.chefe as Guardiao
	h.vida = Heroi.VIDA_MAX
	h.global_position = g.global_position + Vector3(0, 0.2, 6)
	await quadros(20)
	h._protegido = 0.0
	g._muda("ponteiros")
	g.t = 1.0
	g._n = 2
	g._sentido = 1.0
	g._ang = PI - 0.45
	g.set_physics_process(true)
	await quadros(60)
	ok("ponteiro de luz acerta quem fica parado", h.vida == Heroi.VIDA_MAX - 2, h.vida)
	g.set_physics_process(false)
	await quadros(80)
	h.vida = Heroi.VIDA_MAX
	h._protegido = 0.0
	h.global_position = g.global_position + Vector3(0, 0.2, 6)
	h.velocity = Vector3.ZERO
	await quadros(15)
	g._ang = PI - 0.32
	g.t = 1.0
	g.set_physics_process(true)
	Controle.aperta("pular")
	await quadros(42)
	Controle.limpa()
	ok("pular escapa do ponteiro", h.vida == Heroi.VIDA_MAX, h.vida)
	g._muda("plasma")
	g._tiros = 2
	g.t = 1.45
	h.global_position = g.global_position + Vector3(0, 0.2, 7)
	h.olha(Vector3.FORWARD)
	Controle.aperta("escudo")
	for i in 110:
		await get_tree().physics_frame
		if g.estado == "tonta":
			break
	Controle.limpa()
	ok("escudo devolve o plasma e derruba o Guardião", g.estado == "tonta" and h.vida == Heroi.VIDA_MAX, g.estado)
	# ---- Torre
	j.queue_free()
	await quadros(3)
	Jogo.destino = {"ir": "torre", "heroi": "valete", "continua": false}
	j = (load("res://cenas/Jogo.tscn") as PackedScene).instantiate() as Jogo
	add_child(j)
	h = j.heroi
	for x in j.sombras:
		if x != j.chefe:
			x.queue_free()
	j.sombras.assign([j.chefe])
	await quadros(3)
	j.estado = "jogo"
	j.hud.falas.clear()
	j.fase = Jogo.SELOS
	h.livre = true
	ok("torre começa sem escada e com 4 selos fechados", not Torre.escada and j.subida.pegos() == 0 and Mundo.altura(0, -20) < -5.0, Mundo.altura(0, -20))
	h.global_position = Torre.selo(2) + Vector3(0, 0.3, 4)
	await quadros(30)
	Controle.aperta("escudo")
	await quadros(30)
	Controle.solta("escudo")
	ok("luz do escudo abre o selo do Deserto", j.selos == 4, j.selos)
	h.global_position = Torre.selo(1) + Vector3(0, 0.3, 3)
	await quadros(20)
	j.bateu_no_chao(h.global_position)
	ok("golpe no chão abre o selo do Vale", j.selos == 6, j.selos)
	h.global_position = Torre.selo(0) + Vector3(0, 0.3, 0)
	await quadros(30)
	ok("selo do Norte não abre do chão", j.selos == 6, j.selos)
	h.global_position = Torre.selo(0) + Vector3(0, 5.2, 0)
	await quadros(4)
	ok("voando se alcança o selo do Norte", j.selos == 7, j.selos)
	h.global_position = Torre.selo(3) + Vector3(0, 0.3, 0)
	await quadros(4)
	ok("quatro selos erguem a escada", j.fase == Jogo.RAINHA and j.selos == 15, j.selos)
	for i in 700: # cena da escada
		await get_tree().physics_frame
		if j.estado != "cena":
			break
	j.estado = "jogo"
	j.hud.falas.clear()
	h.livre = true
	h.global_position = Torre.PE + Vector3(0, 0.4, 0.5)
	h.velocity = Vector3.ZERO
	Subida.viu = true
	j.camera.giro = 0.0
	for i in 900:
		Controle.mover_toque = Vector2(0, -1)
		await get_tree().physics_frame
		if h.global_position.z < Torre.TOPO.z - 2.0:
			break
	Controle.limpa()
	ok("dá para subir a escada andando", h.global_position.y > 9.5 and h.global_position.z < Torre.TOPO.z - 1.0, h.global_position)
	var q := j.chefe as Rainha
	q.set_physics_process(false)
	q.global_position = q.casa
	h.vida = Heroi.VIDA_MAX
	q._muda("fecha")
	q.t = 0.7
	h.global_position = q.casa + Vector3(0, 0.2, 7)
	h.velocity = Vector3.ZERO
	q._physics_process(0.016)
	ok("Rainha ergue a cúpula", q.estado == "cupula" and q.cupula != null, q.estado)
	q.apanha(5, Vector3.ZERO)
	ok("dentro da cúpula ela não apanha", q.vida == q.vida_max, q.vida)
	h.global_position = q.casa + Vector3(0, 0.2, 2.0)
	q._physics_process(0.016)
	ok("atravessar a cúpula derruba a Rainha", q.estado == "tonta" and q.cupula == null, q.estado)
	q.apanha(5, Vector3.ZERO)
	ok("tonta ela leva golpe dobrado", q.vida == q.vida_max - 10, q.vida)
	h._protegido = 0.0
	h.vida = Heroi.VIDA_MAX
	q._muda("chuva")
	q._faz_caco(h.global_position)
	for i in 80:
		q._cai_chuva(0.016, h)
	ok("caco do céu acerta quem fica parado", h.vida == Heroi.VIDA_MAX - 1 and q._chuva.is_empty(), h.vida)
	await _melhorias(j)
	print("MEDIDA total de erros: ", erros)
	get_tree().quit(1 if erros > 0 else 0)
