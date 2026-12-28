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
	print("MEDIDA total de erros: ", erros)
	get_tree().quit(1 if erros > 0 else 0)
