extends Node
## Confere cada movimento sozinho: pulo, rolamento, escudo, golpes, espada que volta e Golpe da Fenda.

var j: Jogo
var erros: int = 0


func ok(nome: String, certo: bool, valor: Variant = "") -> void:
	print("MEDIDA ", "ok    " if certo else "ERRO  ", nome, " ", valor)
	if not certo:
		erros += 1


func quadros(n: int) -> void:
	for i in n:
		await get_tree().physics_frame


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
	h.olha(Vector3.FORWARD) # para o norte: Sombra não cruza o riacho
	s.global_position = h.global_position + h.frente() * 6.5
	v = s.vida
	Controle.aperta("lancar")
	await quadros(24)
	ok("espada saiu da mão", not h.tem_espada())
	await quadros(90)
	ok("espada acertou de longe e voltou", h.tem_espada() and s.vida < v, v - s.vida)
	s.global_position = h.global_position - h.frente() * 2.5
	v = s.vida
	Controle.aperta("pular")
	await quadros(18)
	Controle.aperta("atacar")
	await quadros(60)
	ok("Golpe da Fenda acerta em volta", v - s.vida == 3, v - s.vida)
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
	Jogo.destino = {"ir": "runas", "heroi": "teo", "continua": false}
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
	# ---- Vale
	j.queue_free()
	await quadros(3)
	Jogo.destino = {"ir": "muro", "heroi": "nara", "continua": false}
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
	ok("montou na Trovoada", h.montaria != null and j.toque.botoes()["atacar"][2] == "INVESTIR")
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
	for i in 12:
		j.hud.avanca()
		await quadros(12)
	Controle.mover_toque = Vector2(0, -1)
	await quadros(150)
	ok("Trovoada para antes da lava", h.montaria != null and h.global_position.z > Mundo.riacho(0) + 7.0 and h.global_position.z < Mundo.riacho(0) + 9.0, h.global_position)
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
	print("MEDIDA total de erros: ", erros)
	get_tree().quit(1 if erros > 0 else 0)
