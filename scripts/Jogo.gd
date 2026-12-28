class_name Jogo
extends Node3D
## Cena principal: menu, Vila do Presente (parte 1) e Montanhas do Norte (parte 2), ligadas por portais.
## Atalhos de teste (não aparecem para o jogador): no computador `-- ir=campo`, no navegador `?ir=campo`.
##   ir = menu | vila | campo | circulo | norte | runas | gigante · heroi = nara | teo · toque = 1 · robo = 1 · foto = arquivo.png

const SOMBRAS: Array[Vector3] = [Vector3(-14, 0, -24), Vector3(17, 0, -34), Vector3(-7, 0, -50)]
const INICIO := Vector3(0, 0.2, 47)
const ALDEOES: Array = [
	["odila", "Vovó Odila", Vector3(-4.6, 0, 37.2), 150.0],
	["bento", "Bento", Vector3(10.6, 0, 31.2), 72.0],
	["cora", "Cora", Vector3(3.9, 0, 19.2), 200.0],
]
const SOMBRAS_NORTE: Array[Vector3] = [Vector3(-15, 0, 5), Vector3(15, 0, -3), Vector3(-6, 0, -15), Vector3(9, 0, 3)]
const INICIO_NORTE := Vector3(0, 0.6, 49)
const ALDEOES_NORTE: Array = [
	["astrid", "Astrid", Vector3(3.6, 0, 32.4), 190.0],
	["ulfo", "Ulfo", Vector3(-6.4, 0, 27.5), 230.0],
	["liv", "Liv", Vector3(9.0, 0, 25.0), 140.0],
]
# a ordem fica gravada no progresso: só acrescentar no fim
enum { CONHECER, CACAR, FECHAR, LIVRE, CHEGAR, RUNAS, GIGANTE, FIM }

static var destino: Dictionary = {} # para onde ir quando a cena recomeça (portal)
var runas: int = 0 # cada bit é uma runa já pega
var chefe: Gigante
var _runas_no: Array[Node3D] = []
var _flocos: CPUParticles3D
var _viajando: bool = false

var estado: String = "menu"
var fase: int = CONHECER
var cacos: int = 0
var mundo := Mundo.new()
var heroi: Heroi
var camera := CameraAventura.new()
var hud := HUD.new()
var toque := Toque.new()
var menu: Menu
var tico := Tico.new()
var sombras: Array[Sombra] = []
var aldeoes: Array[Boneco] = []
var perto_de: Node3D
var tempo_jogo: float = 0.0
var _args: Dictionary = {}
var _vitrine: Array[Boneco] = []
var _coletas: Array[Node3D] = []
var _falando_com: Boneco
var _dica_golpe: float = 0.0


func arg(nome: String) -> String:
	return _args.get(nome, "")


func _le_args() -> void:
	var lista: Array = Array(OS.get_cmdline_user_args())
	if OS.has_feature("web"):
		lista = str(JavaScriptBridge.eval("location.search.slice(1)", true)).split("&")
	for a: String in lista:
		var p: PackedStringArray = a.split("=")
		if p.size() == 2:
			_args[p[0]] = p[1]


func _ready() -> void:
	_le_args()
	if arg("foto") != "":
		RenderingServer.render_loop_enabled = false
	get_viewport().size_changed.connect(_resolucao)
	_resolucao()
	var ir: String = arg("ir") if destino.is_empty() else (destino["ir"] as String)
	Mundo.prepara(1 if ir in ["norte", "runas", "gigante"] else 0)
	Som.lugar("musica_neve" if Mundo.regiao == 1 else "musica_vila", "musica_luta")
	add_child(mundo)
	add_child(camera)
	camera.make_current()
	for a: Array in (ALDEOES if Mundo.regiao == 0 else ALDEOES_NORTE):
		var b := Boneco.new()
		add_child(b)
		b.monta(a[0])
		b.position = Mundo.no_chao(a[2].x, a[2].z)
		b.rotation_degrees.y = a[3]
		b.set_meta("nome", a[1])
		b.set_meta("giro", b.rotation.y)
		b.set_meta("lugar", b.position)
		for m in b.find_children("*", "MeshInstance3D", true, false):
			(m as MeshInstance3D).visibility_range_end = 48.0
		aldeoes.append(b)
	add_child(tico)
	tico.visible = false
	var tela := CanvasLayer.new()
	add_child(tela)
	hud.jogo = self
	toque.jogo = self
	tela.add_child(toque)
	tela.add_child(hud)
	toque.visible = false
	_abre_menu(tela)
	if arg("heroi") != "":
		menu.escolhido = arg("heroi")
	if not destino.is_empty():
		menu.escolhido = destino["heroi"]
		var continua: bool = destino["continua"]
		destino = {}
		_comeca(continua, ir)
	elif ir != "" and ir != "menu":
		_comeca(false, ir)
	if arg("robo") != "" and ResourceLoader.exists("res://testes/Robo.gd"):
		add_child((load("res://testes/Robo.gd") as GDScript).new() as Node)
	if arg("foto") != "":
		_foto()


func _resolucao() -> void:
	# telas de celular têm pixels demais: desenha o 3D um pouco menor e amplia (textos continuam nítidos)
	var v: Viewport = get_viewport()
	var maior: float = maxf(DisplayServer.window_get_size().x, DisplayServer.window_get_size().y)
	v.scaling_3d_scale = clampf(1500.0 / maxf(maior, 1.0), 0.55, 1.0)


func _abre_menu(tela: CanvasLayer) -> void:
	estado = "menu"
	menu = Menu.new()
	menu.jogo = self
	for i in 2:
		var b := Boneco.new()
		add_child(b)
		b.monta(["nara", "teo"][i])
		b.position = Mundo.no_chao(-1.25 + i * 2.5, -4.0)
		b.rotation_degrees.y = 172.0 + i * 16.0
		_vitrine.append(b)
	tela.add_child(menu)
	menu.jogar.connect(func(continua: bool) -> void:
		Som.comeca_musica()
		if continua and int(Save.le("regiao", 0)) == 1:
			Save.grava("heroi", menu.escolhido)
			menu.visible = false
			viaja("norte", true)
		else:
			_comeca(continua, "vila"))
	camera.solta = true


func _comeca(continua: bool, lugar: String) -> void:
	var quem: String = menu.escolhido
	Save.grava("heroi", quem)
	for b in _vitrine:
		b.queue_free()
	_vitrine.clear()
	menu.queue_free()
	var mortas: int = 0
	fase = CONHECER
	if continua:
		fase = int(Save.le("fase", CONHECER))
		mortas = int(Save.le("mortas", 0))
		runas = int(Save.le("runas", 0))
		if Mundo.regiao == 1:
			mortas = int(Save.le("mortas_norte", 0))
	else:
		fase = {"campo": CACAR, "circulo": FECHAR, "norte": CHEGAR, "runas": RUNAS, "gigante": GIGANTE}.get(lugar, CONHECER)
		runas = 7 if lugar == "gigante" else 0
	if Mundo.regiao == 1:
		fase = maxi(fase, CHEGAR)
	if lugar == "circulo":
		mortas = 7
	cacos = 0
	heroi = Heroi.new()
	heroi.jogo = self
	heroi.quem = quem
	add_child(heroi)
	heroi.tem_voo = fase >= RUNAS
	var onde_s: Array[Vector3] = SOMBRAS if Mundo.regiao == 0 else SOMBRAS_NORTE
	for i in onde_s.size():
		if mortas & (1 << i):
			cacos += 1
			continue
		var s := Sombra.new()
		s.jogo = self
		s.indice = i
		s.position = Mundo.no_chao(onde_s[i].x, onde_s[i].z)
		s.rotation.y = PI
		s.gelo = Mundo.regiao == 1
		if i == 2: # a do fim é maior
			s.tamanho = 1.4
			s.vida = 8
		add_child(s)
		sombras.append(s)
	if Mundo.regiao == 1:
		_monta_norte()
	var onde: Vector3 = {"vila": INICIO, "norte": INICIO_NORTE, "runas": Vector3(3, 0, 20), "gigante": Vector3(0, 0, -46), "volta": Vector3(0, 0, -64), "campo": Vector3(-7, 0, -13), "circulo": Vector3(0, 0, -60)}.get(lugar, INICIO)
	heroi.global_position = Vector3(onde.x, maxf(0.0, Mundo.altura(onde.x, onde.z)) + 0.2, onde.z)
	camera.alvo = heroi
	camera.solta = false
	camera.encaixa()
	tico.alvo = heroi
	tico.visible = true
	tico.global_position = heroi.global_position + Vector3(2, 3, 0)
	toque.visible = true
	if fase >= LIVRE and Mundo.regiao == 0:
		mundo.fenda_chao.queue_free()
		mundo.fenda_chao = null
		_abre_portal_vila()
	estado = "jogo"
	_atualiza_objetivo()
	if Mundo.regiao == 1:
		_grava()
	if fase == CHEGAR and Mundo.regiao == 1:
		_fala([["Tico", "Brrr-zzt! Que frio! Pulamos para as Montanhas do Norte, na época dos vikings!"],
			["Tico", "Tem uma aldeia logo à frente. Aquela moça de elmo parece ser a chefe."]])
	if lugar == "vila" and not continua:
		_fala([["Tico", "Bzzt! Acordou! O relógio da praça parou, e o céu... o céu rachou!"],
			["Tico", "A Vovó Odila está ao lado da torre do relógio. Vamos falar com ela?"]])


# ------------------------------------------------------------------ história

func _abre_portal_vila() -> void:
	mundo.abre_portal(Mundo.no_chao(Mundo.CIRCULO.x, Mundo.CIRCULO.y - 3.4))


func _monta_norte() -> void:
	for i in Neve.ILHAS.size():
		if runas & (1 << i):
			continue
		var n := Node3D.new()
		var f := Forma.new()
		f.caixa(Vector3(0.62, 0.95, 0.2), Vector3.ZERO, Color(0.42, 0.48, 0.66), Vector3.ZERO, 0.09)
		for lado: float in [-1.0, 1.0]: # cada runa tem um risco diferente
			f.caixa(Vector3(0.09, 0.66, 0.04), Vector3(-0.1, 0, lado * 0.11), Neve.GELO, Vector3.ZERO, 0.0, Forma.BRILHO)
			for k in i + 1:
				f.caixa(Vector3(0.32, 0.08, 0.04), Vector3(0.04, 0.24 - k * 0.2, lado * 0.11), Neve.GELO, Vector3(0, 0, -35), 0.0, Forma.BRILHO)
		f.no(n)
		var feixe := MeshInstance3D.new() # luz para achar de longe
		var c := CylinderMesh.new()
		c.top_radius = 0.35
		c.bottom_radius = 0.35
		c.height = 26.0
		c.radial_segments = 10
		feixe.mesh = c
		feixe.position.y = 13.0
		feixe.material_override = Mundo.luz(Color(0.35, 0.85, 1.0), 1.0, 0.22)
		feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(feixe)
		n.position = Neve.ilha(i) + Vector3(0, 1.25, 0)
		n.set_meta("i", i)
		add_child(n)
		_runas_no.append(n)
	cacos = 3 - _runas_no.size()
	if fase < FIM:
		chefe = Gigante.new()
		chefe.jogo = self
		chefe.position = Mundo.no_chao(Mundo.CIRCULO.x, Mundo.CIRCULO.y - 4.0)
		chefe.rotation.y = PI
		add_child(chefe)
		sombras.append(chefe)
	_flocos = Neve.flocos()
	add_child(_flocos)


## Atravessa o portal: a cena recomeça na outra época.
func viaja(lugar: String, continua: bool) -> void:
	if _viajando:
		return
	_viajando = true
	if heroi != null:
		heroi.livre = false
		_grava()
	toque.visible = false
	Controle.limpa()
	hud.avisa("Viajando no tempo...", 9.0)
	Som.toca("portal")
	destino = {"ir": lugar, "heroi": heroi.quem if heroi != null else menu.escolhido, "continua": continua}
	await get_tree().create_timer(0.7).timeout
	get_tree().reload_current_scene()


func _norte(dt: float) -> void:
	_flocos.global_position = camera.global_position - camera.global_basis.z * 13.0 + Vector3(0, 7, 0)
	for n: Node3D in _runas_no.duplicate():
		n.rotation.y += dt * 1.4
		if fase == RUNAS and heroi.global_position.distance_to(n.global_position) < 1.9:
			_runas_no.erase(n)
			_pegou_runa(n)


func _pegou_runa(n: Node3D) -> void:
	runas |= 1 << int(n.get_meta("i"))
	n.queue_free()
	cacos = 3 - _runas_no.size()
	Som.toca("caco")
	Efeito.faisca(self, n.global_position, Neve.GELO, 24)
	heroi.cura(2)
	hud.avisa("Runa do Gelo  %d de 3" % cacos)
	if cacos >= 3:
		fase = GIGANTE
		Som.toca("missao")
		_fala([["Tico", "As três runas! Elas acordaram alguma coisa... do outro lado do abismo."],
			["Tico", "A ponte caiu, mas agora você tem asas! Pule da beirada e voe até lá."],
			["Tico", "Quando o Gigante socar o chão, PULE a onda. Os punhos dele ficam presos: é a hora de atacar!"]])
	_atualiza_objetivo()
	_grava()


func caiu_no_abismo(p: Vector3) -> void:
	heroi.global_position = p + Vector3(0, 0.3, 0)
	heroi.velocity = Vector3.ZERO
	heroi.acao = ""
	heroi.folego = Heroi.VOO_TEMPO
	heroi.vida = maxi(1, heroi.vida - 1)
	Som.toca("derrota", -8.0)
	camera.encaixa()
	hud.avisa("Tico puxou você de volta!", 2.0)


func _venceu_gigante() -> void:
	fase = FIM
	_atualiza_objetivo()
	_grava()
	heroi.livre = false
	toque.visible = false
	Controle.limpa()
	Som.toca("vitoria")
	heroi.gesto = "vitoria"
	heroi.boneco.rotation.y = camera.giro + PI
	hud.avisa("O Gigante de Gelo caiu!", 3.4)
	await get_tree().create_timer(3.2).timeout
	_fala([["Rainha Sem Hora", "Meu gigante... derretido por uma criança com asas?"],
		["Rainha Sem Hora", "Aproveite o voo. Na próxima época, tudo tem dentes. MUITOS dentes."],
		["Tico", "Bzzt... Dentes? Ela está falando de DINOSSAUROS?!"]],
		func() -> void: hud.avisa("Fim da segunda parte · continue explorando!", 6.0))


func _atualiza_objetivo() -> void:
	if fase >= LIVRE and Mundo.regiao == 0:
		hud.muda_objetivo("Entre no portal do Círculo de Pedra" if fase < FIM else "")
		return
	match fase:
		CHEGAR:
			hud.muda_objetivo("Fale com Astrid na aldeia")
		RUNAS:
			hud.muda_objetivo("Voe até as ilhas e pegue as runas  (%d de 3)" % cacos)
		GIGANTE:
			hud.muda_objetivo("Voe sobre o abismo e vença o Gigante")
		FIM:
			hud.muda_objetivo("")
		CONHECER:
			hud.muda_objetivo("Fale com a Vovó Odila na praça")
		CACAR:
			hud.muda_objetivo("Vença as Sombras no campo  (%d de 3)" % cacos)
		FECHAR:
			hud.muda_objetivo("Feche a Fenda no Círculo de Pedra")
		LIVRE:
			hud.muda_objetivo("")


func _grava() -> void:
	var mortas: int = 7 if Mundo.regiao == 0 else 15
	for s in sombras:
		if is_instance_valid(s) and s.viva() and not s is Gigante:
			mortas &= ~(1 << s.indice)
	Save.grava("fase", fase)
	Save.grava("mortas" if Mundo.regiao == 0 else "mortas_norte", mortas)
	Save.grava("runas", runas)
	Save.grava("regiao", Mundo.regiao)
	if fase < CHEGAR:
		Save.grava("mortas_norte", 0)


## Lugar para onde o mapa aponta.
func meta() -> Vector3:
	if fase >= LIVRE and Mundo.regiao == 0:
		return mundo.portal.position if mundo.portal != null and fase < FIM else Vector3.INF
	match fase:
		CHEGAR:
			return aldeoes[0].position
		RUNAS:
			var m := Vector3.INF
			for n in _runas_no:
				if m == Vector3.INF or n.position.distance_to(heroi.global_position) < m.distance_to(heroi.global_position):
					m = n.position
			return m
		GIGANTE:
			return Vector3(Mundo.CIRCULO.x, 3.0, Mundo.CIRCULO.y)
		CONHECER:
			return aldeoes[0].position
		CACAR:
			var s: Sombra = mais_perto(heroi.global_position, 999.0)
			return s.global_position if s != null else Vector3.INF
		FECHAR:
			return Vector3(Mundo.CIRCULO.x, 3.2, Mundo.CIRCULO.y)
	return Vector3.INF


func mais_perto(p: Vector3, alcance: float) -> Sombra:
	var m: Sombra = null
	for s in sombras:
		if is_instance_valid(s) and s.viva():
			var d: float = s.global_position.distance_to(p)
			if d < alcance:
				alcance = d
				m = s
	return m


func _fala(lista: Array, depois: Callable = Callable()) -> void:
	estado = "conversa"
	heroi.livre = false
	toque.solta_tudo()
	toque.visible = false
	hud.conversa(lista, func() -> void:
		estado = "jogo"
		heroi.livre = true
		heroi.gesto = ""
		camera.foco = null
		_falando_com = null
		toque.visible = true
		Controle.limpa()
		if depois.is_valid():
			depois.call())


func _conversa_com(b: Boneco) -> void:
	_falando_com = b
	camera.foco = b
	heroi.olha(b.global_position - heroi.global_position)
	var n: String = b.get_meta("nome")
	var nome: String = "Nara" if heroi.quem == "nara" else "Téo"
	match b.quem:
		"odila":
			if fase == CONHECER:
				_fala([[n, "%s, minha criança! Você viu o céu? A Rainha Sem Hora voltou." % nome],
					[n, "Ela rasgou o tempo. Todas as épocas do mundo estão se misturando!"],
					[n, "Três Sombras saíram da fenda e tomaram o campo, depois da ponte. Cada uma guarda um Caco do Tempo."],
					[n, "Essa espada nas suas mãos foi quebrada pelo próprio tempo. Só ela pode vencer as Sombras. Vá, e volte inteiro!" if heroi.quem == "teo" else "Essa espada nas suas mãos foi quebrada pelo próprio tempo. Só ela pode vencer as Sombras. Vá, e volte inteira!"],
					["Tico", "Dica: quando os olhos da Sombra brilharem forte, ela vai atacar. Role para o lado ou levante o escudo!"]],
					func() -> void:
						fase = CACAR
						Som.toca("missao")
						_atualiza_objetivo()
						hud.avisa("Atravesse a ponte ao norte")
						_grava())
			elif fase == CACAR:
				_fala([[n, "As Sombras estão no campo, depois da ponte. Siga o caminho de terra."], [n, "Se estiver difícil, lance a espada de longe. Ela sempre volta para você."]])
			elif fase == FECHAR:
				_fala([[n, "Você está com os três cacos! Leve-os ao Círculo de Pedra, no fim do caminho."], [n, "Pule e, no ar, ataque para baixo. O golpe da espada no chão fecha a Fenda."]])
			else:
				_fala([[n, "Você fechou a primeira Fenda! No lugar dela nasceu um portal, lá no Círculo de Pedra."], [n, "Ele leva a outra época. Vá com cuidado, e leve um casaco!"]])
		"bento":
			_fala([[n, "Peixe fresco! Quer dizer... hoje pesquei um capacete viking e um ovo de dinossauro."], [n, "Desde que o céu rachou, o rio traz coisas de outros tempos. Tome cuidado lá fora!"]],
				func() -> void:
					if heroi.vida < Heroi.VIDA_MAX:
						heroi.cura(10)
						Som.toca("coracao")
						hud.avisa("Bento dividiu o almoço: vida cheia!"))
		"astrid":
			if fase == CHEGAR:
				_fala([[n, "Alto lá! Você saiu do anel de luz? Então conhece a Rainha que congelou nosso verão."],
					[n, "Ela acordou um Gigante de Gelo do outro lado do abismo. A ponte caiu, e ninguém chega lá."],
					[n, "Três runas podem chamá-lo para a luta. Estão nas ilhas do céu, onde viking nenhum alcança."],
					[n, "Mas você não é viking! Tome as Asas do Vento. Eram da minha avó, a única que voou."],
					["Tico", "PULE e, no ar, aperte de novo. Segure para subir! As asas cansam: a barra azul mostra o fôlego."]],
					func() -> void:
						fase = RUNAS
						heroi.tem_voo = true
						Som.toca("missao")
						Efeito.faisca(self, heroi.global_position + Vector3(0, 1.2, 0), Color(0.5, 0.95, 1.0), 40)
						_atualiza_objetivo()
						hud.avisa("Asas do Vento!  PULE e segure VOAR", 4.0)
						_grava())
			elif fase == RUNAS:
				_fala([[n, "Procure as luzes azuis que sobem das ilhas. Chegue perto, pule e segure o botão para subir."], [n, "Cuidado com as Sombras geladas: elas atiram! O escudo devolve o gelo na cara delas."]])
			elif fase == GIGANTE:
				_fala([[n, "O chão tremeu: ele acordou! Siga o caminho até o abismo e voe."], [n, "Se ele jogar gelo em você, levante o escudo. Minha avó fazia assim."]])
			else:
				_fala([[n, "Você derrubou o Gigante! Hoje tem festa, música e sopa quente. Seu lugar é na ponta da mesa."]])
		"ulfo":
			_fala([[n, "Sopa de peixe! Receita secreta: peixe. E sopa."], [n, "Meu barco veio parar no alto da montanha. Um dia eu descubro como descer."]],
				func() -> void:
					if heroi.vida < Heroi.VIDA_MAX:
						heroi.cura(10)
						Som.toca("coracao")
						hud.avisa("A sopa esquentou você: vida cheia!"))
		"liv":
			if fase >= FIM:
				_fala([[n, "O Gigante virou um montão de gelo! Posso fazer sorvete?"]])
			else:
				_fala([[n, "Sabia que dá para voar e bater a espada no chão lá do alto? Aperte ATACAR voando!"], [n, "Quando eu crescer, vou voar também. E ter um dragão."]])
		"cora":
			if fase >= LIVRE:
				_fala([[n, "Eu vi daqui! Você pulou e BUM! O chão rachou todinho! Me ensina?"]])
			else:
				_fala([[n, "Oi! Sabia que dá para pular e bater a espada no chão? Eu vi uma heroína fazer isso num livro!"], [n, "É só pular e apertar ATACAR lá no alto. Abre uma fenda que derruba todo mundo em volta!"]])


# ------------------------------------------------------------------ luta

## Golpe em arco (cos_min = abertura; -1 = em volta toda).
func golpe(de: Vector3, dir: Vector3, alcance: float, cos_min: float, dano: int, forca: float) -> void:
	for s in sombras:
		if not is_instance_valid(s) or not s.viva():
			continue
		var p: Vector3 = s.global_position - de
		if absf(p.y) > 2.6:
			continue
		p.y = 0.0
		if p.length() < alcance + 0.35 * s.tamanho and (cos_min <= -1.0 or p.length() < 0.9 or dir.dot(p.normalized()) > cos_min):
			s.apanha(dano, (p.normalized() if p.length() > 0.01 else dir) * forca)


func sombra_sumiu(s: Sombra) -> void:
	if s is Gigante:
		_venceu_gigante()
		return
	if Mundo.regiao == 1:
		_solta_coleta("coracao", s.global_position)
		_grava()
		return
	_solta_coleta("coracao", s.global_position + Vector3(0.8, 0, 0.4))
	_solta_coleta("caco", s.global_position)


func _solta_coleta(tipo: String, p: Vector3) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = Mundo.no_chao(p.x, p.z) + Vector3(0, 0.9, 0)
	n.set_meta("tipo", tipo)
	n.set_meta("t", 0.0)
	var f := Forma.new()
	if tipo == "caco":
		f.cil(0.0, 0.2, 0.34, Vector3(0, -0.17, 0), Color(0.3, 0.9, 1.0), Vector3.ZERO, Forma.BRILHO, 5)
		f.cil(0.2, 0.0, 0.42, Vector3(0, 0.21, 0), Color(0.65, 0.97, 1.0), Vector3.ZERO, Forma.BRILHO, 5)
	else:
		for sx: float in [-1.0, 1.0]:
			f.bola(0.15, Vector3(sx * 0.1, 0.06, 0), Color(1.0, 0.22, 0.35), Vector3(1, 1, 0.7))
			f.osso(Vector3(sx * 0.13, 0.0, 0), Vector3(0, -0.2, 0), 0.11, 0.035, Color(1.0, 0.22, 0.35))
	f.no(n)
	_coletas.append(n)


func _coleta(dt: float) -> void:
	for n: Node3D in _coletas.duplicate():
		var t: float = float(n.get_meta("t")) + dt
		n.set_meta("t", t)
		n.rotation.y += dt * 3.0
		n.position.y += sin(t * 4.0) * dt * 0.3
		var d: Vector3 = heroi.global_position + Vector3(0, 0.9, 0) - n.global_position
		var caco: bool = n.get_meta("tipo") == "caco"
		if t > 0.8 and (d.length() < 2.6 or caco): # o caco sempre vem até o herói
			n.global_position += d.normalized() * minf(dt * (4.0 + t * 6.0), d.length())
		if d.length() < 0.7 and t > 0.8:
			_coletas.erase(n)
			n.queue_free()
			if caco:
				_pegou_caco()
			else:
				heroi.cura(2)
				Som.toca("coracao", -3.0)


func _pegou_caco() -> void:
	cacos += 1
	Som.toca("caco")
	Efeito.faisca(self, heroi.global_position + Vector3(0, 1.2, 0), Color(0.4, 0.95, 1.0), 18)
	hud.avisa("Caco do Tempo  %d de 3" % cacos)
	if cacos >= 3 and fase == CACAR:
		fase = FECHAR
		Som.toca("missao")
		_atualiza_objetivo()
		_fala([["Tico", "Os três cacos! Eles estão apontando para o Círculo de Pedra, no fim do caminho."],
			["Tico", "Chegando lá, PULE e aperte ATACAR no ar. O golpe no chão fecha a Fenda!"]])
	_atualiza_objetivo()
	_grava()


func bateu_no_chao(p: Vector3) -> void:
	if fase == FECHAR and Vector2(p.x, p.z).distance_to(Mundo.CIRCULO) < 7.5:
		_fecha_fenda()


func _fecha_fenda() -> void:
	fase = LIVRE
	hud.avisa("", 0.0)
	hud.muda_objetivo("")
	_grava()
	heroi.livre = false
	toque.visible = false
	Controle.limpa()
	var f: Node3D = mundo.fenda_chao
	mundo.fenda_chao = null
	camera.treme(0.8)
	var t: Tween = create_tween()
	t.tween_interval(0.5)
	t.tween_property(f, "scale", Vector3(0.02, 1.25, 1.0), 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	t.tween_callback(func() -> void:
		Efeito.faisca(self, f.global_position, Color(0.7, 0.95, 1.0), 40)
		Som.toca("vitoria")
		f.queue_free()
		heroi.gesto = "vitoria"
		heroi.boneco.rotation.y = camera.giro + PI
		hud.avisa("A primeira Fenda se fechou!", 3.4))
	t.tween_interval(3.2)
	t.tween_callback(func() -> void:
		_abre_portal_vila()
		Som.toca("portal"))
	t.tween_callback(func() -> void:
		_fala([["???", "Que barulhinho irritante... Quem ousa mexer no MEU tempo?"],
			["Rainha Sem Hora", "Uma criança com a minha espada? Venha, então. Tenho todo o tempo do mundo."],
			["Tico", "Bzzt... Ela viu a gente! E olha: a Fenda virou um portal! Vamos entrar?"]],
			func() -> void:
				_atualiza_objetivo()
				hud.avisa("Fim da primeira parte · entre no portal!", 5.0)))


func heroi_caiu() -> void:
	Som.toca("derrota")
	Controle.limpa()
	hud.avisa("O tempo volta atrás...", 2.4)
	await get_tree().create_timer(2.3).timeout
	var p := Vector3(0, 1.2, 11.0) if heroi.global_position.z < 5.0 else INICIO
	if Mundo.regiao == 1:
		p = INICIO_NORTE if heroi.global_position.z > 22.0 else (Mundo.no_chao(3, 20) if heroi.global_position.z > -40.0 else Mundo.no_chao(0, -45.5)) + Vector3(0, 0.3, 0)
	elif heroi.global_position.z < -46.0:
		p = Mundo.no_chao(4.0, -39.0) + Vector3(0, 0.2, 0)
	heroi.renasce(p)
	camera.encaixa()


# ------------------------------------------------------------------ cada quadro

func _unhandled_input(ev: InputEvent) -> void:
	if estado == "conversa" and ev.is_pressed() and not ev.is_echo():
		if (ev is InputEventMouseButton) or (ev is InputEventKey):
			hud.avanca()


func _process(dt: float) -> void:
	if arg("foto") == "":
		_quadro(dt)


func _quadro(dt: float) -> void:
	for b in aldeoes:
		var a: String = ""
		var giro: float = b.get_meta("giro")
		if heroi != null:
			var d: Vector3 = heroi.global_position - b.global_position
			if b == _falando_com:
				a = "conversa"
			elif b.quem == "cora" and d.length() < 11.0 and d.length() > 3.2:
				a = "acena"
			if d.length() < 5.0:
				giro = atan2(-d.x, -d.z)
		b.rotation.y = lerp_angle(b.rotation.y, giro, 1.0 - exp(-5.0 * dt))
		b.anima(dt, 0.0, true, 0.0, a)
	if estado == "menu":
		var t: float = Time.get_ticks_msec() * 0.001
		camera.look_at_from_position(Vector3(sin(t * 0.25) * 0.35, 2.0, 1.1), Vector3(0, 1.75, -6.0))
		for b in _vitrine:
			b.anima(dt, 0.0, true, 0.0, "vitoria" if b.quem == menu.escolhido else "")
		return
	tempo_jogo += dt
	_coleta(dt)
	perto_de = null
	if estado == "jogo" and heroi.vida > 0:
		for b in aldeoes:
			if heroi.global_position.distance_to(b.global_position) < 3.0:
				perto_de = b
		if perto_de != null and Controle.usou("falar"):
			_conversa_com(perto_de as Boneco)
	for b in aldeoes: # não deixa atravessar as pessoas
		var d: Vector3 = heroi.global_position - b.global_position
		d.y = 0
		if d.length() < 0.7 and d.length() > 0.01:
			heroi.global_position += d.normalized() * (0.7 - d.length())
	var briga: bool = false
	for s in sombras:
		briga = briga or (is_instance_valid(s) and s.alerta())
	if Mundo.regiao == 1:
		_norte(dt)
		var luta_chefe: bool = is_instance_valid(chefe) and chefe.alerta()
		if luta_chefe:
			Som.lugar("musica_neve", "musica_chefe")
	if mundo.portal != null and estado == "jogo" and heroi.livre and heroi.vida > 0:
		var dp: Vector3 = heroi.global_position - mundo.portal.position
		if Vector2(dp.x, dp.z).length() < 1.1 and absf(dp.y) < 2.4:
			viaja("volta" if Mundo.regiao == 1 else "norte", true)
	Som.tensao_alvo = 1.0 if briga else 0.0
	if fase == FECHAR and Vector2(heroi.global_position.x, heroi.global_position.z).distance_to(Mundo.CIRCULO) < 9.0:
		_dica_golpe -= dt
		if _dica_golpe <= 0.0 and estado == "jogo":
			_dica_golpe = 6.0
			hud.avisa("PULE e aperte ATACAR no ar!", 4.0)


# ------------------------------------------------------------------ fotos para conferir

func _foto() -> void:
	var quando: int = int(arg("quadros")) if arg("quadros") != "" else 60
	if arg("pos") != "": # pos=x,y,z,giro
		var v: PackedStringArray = arg("pos").split(",")
		heroi.global_position = Vector3(float(v[0]), float(v[1]), float(v[2]))
		camera.giro = deg_to_rad(float(v[3]))
		heroi.olha(Vector3.FORWARD.rotated(Vector3.UP, camera.giro))
		camera.encaixa()
	for i in quando:
		await get_tree().physics_frame
		if arg("voa") != "" and i > 5:
			heroi.acao = "voa"
			heroi.folego = 2.0
			heroi.velocity = heroi.frente() * 5.0 + Vector3(0, 0.6, 0)
		_quadro(1.0 / 60.0)
		if arg("faz") != "" and i == quando - (int(arg("antes")) if arg("antes") != "" else 14):
			for a: String in arg("faz").split("+"):
				Controle.aperta(a)
	RenderingServer.render_loop_enabled = true
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("DESENHO chamadas ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triângulos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_viewport().get_texture().get_image().save_png(arg("foto"))
	get_tree().quit()
