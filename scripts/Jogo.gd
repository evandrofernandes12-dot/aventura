class_name Jogo
extends Node3D
## Cena principal: menu, Vila dos Tempos Atuais (parte 1), Montanhas do Norte (parte 2), Vale dos Dinossauros (parte 3) Império do Sol Eterno (parte 4) Ilhas do Futuro (parte 5) e Torre da Rainha (parte 6), ligados por portais.
## Atalhos de teste (não aparecem para o jogador): no computador `-- ir=campo`, no navegador `?ir=campo`.
##   ir = menu | vila | campo | circulo | norte | runas | gigante | vale | ovos | muro | rex | deserto | espelhos | templo | futuro | ilhas | guardiao | torre | rainha | festa · heroi = valete | mago | trovao | flamejante · toque = 1 · robo = 1 · foto = arquivo.png

const SOMBRAS: Array[Vector3] = [Vector3(-14, 0, -24), Vector3(17, 0, -34), Vector3(-7, 0, -50)]
const INICIO := Vector3(0, 0.2, 47)
const ALDEOES: Array = [
	["odila", "Vovó Dila", Vector3(-4.6, 0, 37.2), 150.0],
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
const INICIO_VALE := Vector3(0, 0.6, 49)
const ALDEOES_VALE: Array = [
	["kira", "Kira", Vector3(3.4, 0, 31.6), 190.0],
	["grum", "Grum", Vector3(-5.6, 0, 26.2), 240.0],
	["pipo", "Pipo", Vector3(3.6, 0, 20.8), 170.0],
]
const INICIO_DESERTO := Vector3(0, 0.6, 50)
const ALDEOES_DESERTO: Array = [
	["zahra", "Zahra", Vector3(3.4, 0, 31.8), 190.0],
	["habib", "Habib", Vector3(-7.6, 0, 32.2), 240.0],
	["ziza", "Ziza", Vector3(1.4, 0, 19.0), 170.0],
]
const INICIO_FUTURO := Vector3(0, 1.2, 49.5)
const ALDEOES_FUTURO: Array = [
	["iris", "Íris", Vector3(3.8, 0, 31.6), 190.0],
	["zeca", "AJ", Vector3(-10.7, 0, 34.0), 270.0],
	["lumi", "Lumi", Vector3(1.9, 0, 22.6), 170.0],
]
const INICIO_TORRE := Vector3(0, 1.2, 47)
const VISITAS: Array = [ # depois do fim, gente de todas as épocas vem para a festa na vila
	["aurora", "Aurora", Vector3(-6.3, 0, 38.6), 120.0],
	["astrid", "Astrid", Vector3(6.4, 0, 39.6), 60.0],
	["kira", "Kira", Vector3(-6.9, 0, 42.6), 200.0],
	["zahra", "Zahra", Vector3(6.6, 0, 43.4), 20.0],
	["iris", "Íris", Vector3(-3.4, 0, 45.4), 200.0],
]
const LUGARES: Dictionary = {"norte": 1, "runas": 1, "gigante": 1, "volta_norte": 1, "vale": 2, "ovos": 2, "muro": 2, "rex": 2, "volta_vale": 2, "deserto": 3, "espelhos": 3, "templo": 3, "volta_deserto": 3, "futuro": 4, "ilhas": 4, "guardiao": 4, "volta_futuro": 4, "torre": 5, "rainha": 5, "mar": 6, "mar_algas": 6, "mar_navios": 6, "mar_cidade": 6, "mar_fossa": 6, "kraken": 6, "porto": 7, "porto_estaleiro": 7, "porto_quebramar": 7, "porto_farol": 7}
# a ordem fica gravada no progresso: só acrescentar no fim
enum { CONHECER, CACAR, FECHAR, LIVRE, CHEGAR, RUNAS, GIGANTE, FIM, CHEGAR_VALE, OVOS, MURO, REX, FIM_VALE, CHEGAR_DESERTO, ESPELHOS, TEMPLO, FIM_DESERTO, CHEGAR_FUTURO, NUCLEOS, GUARDIAO, FIM_FUTURO, CHEGAR_TORRE, SELOS, RAINHA, FIM_JOGO }

static var destino: Dictionary = {} # para onde ir quando a cena recomeça (portal)
var runas: int = 0 # cada bit é uma runa já pega
var chefe: Sombra
var ovos: int = 0 # cada bit é um ovo já resgatado
var trovoada: Trovoada
var imperio: Imperio # só no deserto
var amanha: Amanha # só no futuro
var subida: Subida # só na torre
var abismo: Abismo # só no fundo do mar
var selos: int = 0 # cada bit é um Selo do Tempo aberto
var nucleos: int = 0 # cada bit é um Núcleo do Tempo ligado
var _filhotes: Array[Trovoada] = []
var _ovos_no: Array[Node3D] = []
var _muro: Node3D
var _dica_ninho: float = 0.0
var _runas_no: Array[Node3D] = []
var _flocos: CPUParticles3D
var espelhos: int = 0 # quantos já levam a luz adiante
var _viajando: bool = false

var cena: Cena # cena de cinema acontecendo agora
var pegadas: Pegadas
var jornada := Jornada.new() # etapas compridas de cada época, vasos e baús
var forja: Forja
var cine: bool = false # câmera de cinema no meio da luta (especial): esconde painel e botões
var estado: String = "menu"
var fase: int = CONHECER
var cacos: int = 0
var mundo := Mundo.new()
var heroi: Heroi
var camera := CameraAventura.new()
var hud := HUD.new()
var toque := Toque.new()
var menu: Menu
var pet := Pet.new()
var sombras: Array[Sombra] = []
var aldeoes: Array[Boneco] = []
var perto_de: Node3D
var _dica_cam: float = 0.0 # segundos andando até aparecer a dica da câmera (uma vez por aparelho)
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


## Câmera lenta curtinha.
func devagar(quanto: float, dura: float) -> void:
	Engine.time_scale = quanto
	get_tree().create_timer(dura, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


func _ready() -> void:
	_le_args()
	Engine.time_scale = 1.0
	Nivel.n = clampi(int(arg("dif")) if arg("dif") != "" else int(Save.le("dificuldade", 0)), 0, 2)
	if arg("foto") != "":
		RenderingServer.render_loop_enabled = false
	get_viewport().size_changed.connect(_resolucao)
	_resolucao()
	var ir: String = arg("ir") if destino.is_empty() else (destino["ir"] as String)
	Mundo.prepara(int(LUGARES.get(ir, 0)))
	var do_salvo: bool = destino["continua"] if not destino.is_empty() else ir in ["", "menu"]
	Mundo.salvo = ir == "festa" or do_salvo and int(Save.le("fase", 0)) >= FIM_JOGO
	Som.lugar(["musica_vila", "musica_neve", "musica_vale", "musica_deserto", "musica_futuro", "musica_torre", "musica_mar", "musica_mar"][Mundo.regiao] if not Mundo.salvo or Mundo.regiao not in [0, 5] else "musica_fim", "musica_luta")
	add_child(mundo)
	add_child(camera)
	camera.make_current()
	for a: Array in [ALDEOES, ALDEOES_NORTE, ALDEOES_VALE, ALDEOES_DESERTO, ALDEOES_FUTURO, [], [], []][Mundo.regiao] + (VISITAS if Mundo.salvo and Mundo.regiao == 0 else []):
		var b := Boneco.new()
		add_child(b)
		b.monta(a[0])
		b.position = Mundo.no_chao(a[2].x, a[2].z)
		b.rotation_degrees.y = a[3]
		b.set_meta("nome", a[1])
		b.set_meta("giro", b.rotation.y)
		b.set_meta("giro_casa", b.rotation.y)
		b.set_meta("lugar", b.position)
		for m in b.find_children("*", "MeshInstance3D", true, false):
			(m as MeshInstance3D).visibility_range_end = 48.0
		aldeoes.append(b)
	add_child(pet)
	pet.visible = false
	var tela := CanvasLayer.new()
	add_child(tela)
	hud.jogo = self
	toque.jogo = self
	tela.add_child(toque)
	tela.add_child(hud)
	toque.visible = false
	_abre_menu(tela)
	if arg("heroi") != "":
		menu._pega(arg("heroi"), false)
	if not destino.is_empty():
		menu.escolhido = Classe.valida(destino["heroi"])
		var continua: bool = destino["continua"]
		destino = {}
		_comeca(continua, ir)
	elif ir != "" and ir != "menu":
		_comeca(false, ir)
	if arg("robo") != "" and ResourceLoader.exists("res://testes/Robo.gd"):
		add_child((load("res://testes/Robo.gd") as GDScript).new() as Node)
		if arg("filme") != "":
			add_child((load("res://testes/Filme.gd") as GDScript).new() as Node)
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
	tela.add_child(menu)
	_monta_vitrine()
	menu.escolheu.connect(func(id: String) -> void:
		var b: Boneco = _vitrine[Classe.TODAS.find(id)]
		Efeito.faisca(self, b.position + Vector3(0, 1.0, 0), Classe.cor(id), 24))
	menu.jogar.connect(func(continua: bool) -> void:
		Som.comeca_musica()
		if continua and int(Save.le("regiao", 0)) > 0:
			Save.grava("heroi", menu.escolhido)
			menu.visible = false
			viaja(["vila", "norte", "vale", "deserto", "futuro", "torre", "mar", "porto"][int(Save.le("regiao", 0))], true)
		elif not continua and Mundo.salvo: # começar de novo: o céu volta a ter a Fenda
			menu.visible = false
			viaja("vila", false)
		else:
			_comeca(continua, "vila"))
	camera.solta = true


## Os quatro heróis do menu, lado a lado.
func _monta_vitrine() -> void:
	for i in 4:
		var b := Boneco.new()
		add_child(b)
		b.monta(Classe.TODAS[i])
		b.position = Mundo.no_chao((i - 1.5) * 1.25, -4.0)
		b.rotation_degrees.y = 190.0 - i * 7.0
		_vitrine.append(b)


func _comeca(continua: bool, lugar: String) -> void:
	camera.h_offset = 0.0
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
		elif Mundo.regiao == 2:
			mortas = int(Save.le("mortas_vale", 0))
			ovos = int(Save.le("ovos", 0))
		elif Mundo.regiao == 3:
			mortas = int(Save.le("mortas_deserto", 0))
			espelhos = int(Save.le("espelhos", 0))
		elif Mundo.regiao == 4:
			mortas = int(Save.le("mortas_futuro", 0))
			nucleos = int(Save.le("nucleos", 0))
		elif Mundo.regiao == 5:
			mortas = int(Save.le("mortas_torre", 0))
			selos = int(Save.le("selos", 0))
	else:
		fase = {"campo": CACAR, "circulo": FECHAR, "norte": CHEGAR, "runas": RUNAS, "gigante": GIGANTE, "vale": CHEGAR_VALE, "ovos": OVOS, "muro": MURO, "rex": REX, "deserto": CHEGAR_DESERTO, "espelhos": ESPELHOS, "templo": TEMPLO, "futuro": CHEGAR_FUTURO, "ilhas": NUCLEOS, "guardiao": GUARDIAO, "torre": CHEGAR_TORRE, "rainha": RAINHA, "festa": FIM_JOGO, "mar": FIM_FUTURO, "mar_algas": FIM_FUTURO, "mar_navios": FIM_FUTURO, "mar_cidade": FIM_FUTURO, "mar_fossa": FIM_FUTURO, "kraken": FIM_FUTURO, "porto": FIM_FUTURO, "porto_estaleiro": FIM_FUTURO, "porto_quebramar": FIM_FUTURO, "porto_farol": FIM_FUTURO}.get(lugar, CONHECER)
		runas = 7 if lugar == "gigante" or Mundo.regiao >= 2 else 0
		ovos = 7 if lugar in ["muro", "rex"] or Mundo.regiao >= 3 else 0
		espelhos = 3 if lugar == "templo" or Mundo.regiao >= 4 else 0
		nucleos = 7 if lugar == "guardiao" or Mundo.regiao >= 5 else 0
	if Mundo.regiao == 1:
		fase = maxi(fase, CHEGAR)
	elif Mundo.regiao == 2:
		fase = maxi(fase, CHEGAR_VALE)
	elif Mundo.regiao == 3:
		fase = maxi(fase, CHEGAR_DESERTO)
	elif Mundo.regiao == 4:
		fase = maxi(fase, CHEGAR_FUTURO)
	elif Mundo.regiao == 5:
		fase = maxi(fase, CHEGAR_TORRE)
	elif Mundo.regiao >= 6:
		fase = maxi(fase, FIM_FUTURO)
	if not continua and lugar == "vila":
		Melhoria.zera()
		Heroi.carga = 0.0
	if lugar in ["circulo", "festa"]:
		mortas = 7
	elif lugar == "guardiao":
		mortas = 63
	elif lugar == "rainha":
		mortas = 255
	cacos = 0
	jornada.jogo = self
	jornada.le(continua)
	add_child(jornada)
	heroi = Heroi.new()
	heroi.jogo = self
	heroi.quem = quem
	add_child(heroi)
	heroi.tem_voo = fase >= RUNAS
	heroi.tem_sol = fase >= ESPELHOS
	heroi.tem_impulso = fase >= NUCLEOS
	var onde_s: Array[Vector3] = [SOMBRAS, SOMBRAS_NORTE, [] as Array[Vector3], [] as Array[Vector3], [] as Array[Vector3], [] as Array[Vector3], [] as Array[Vector3], [] as Array[Vector3]][Mundo.regiao]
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
	elif Mundo.regiao == 2:
		_monta_vale(mortas)
	elif Mundo.regiao == 3:
		_monta_deserto(mortas)
	elif Mundo.regiao == 4:
		_monta_futuro(mortas)
	elif Mundo.regiao == 5:
		_monta_torre(mortas)
	elif Mundo.regiao == 6:
		_monta_mar(continua, lugar)
	elif Mundo.regiao == 7:
		_monta_porto(continua, lugar)
	var onde: Vector3 = {"vila": INICIO, "norte": INICIO_NORTE, "runas": Vector3(3, 0, 20), "gigante": Vector3(0, 0, -46), "volta": Vector3(0, 0, -64), "volta_norte": Vector3(0, 0, -62), "vale": INICIO_VALE, "ovos": Vector3(-3, 0, 19), "muro": Vector3(6, 0, 22), "rex": Vector3(0, 0, -53), "volta_vale": Vector3(0, 0, -57), "deserto": INICIO_DESERTO, "espelhos": Vector3(-3, 0, 16), "templo": Vector3(0, 0, -24), "volta_deserto": Vector3(0, 0, -57), "futuro": INICIO_FUTURO, "ilhas": Vector3(0, 0, 9), "guardiao": Vector3(2.8, 0, -31), "volta_futuro": Vector3(0, 0, -62), "torre": INICIO_TORRE, "rainha": Vector3(0, 0, 4), "festa": Vector3(0, 0, 45.5), "campo": Vector3(-7, 0, -13), "circulo": Vector3(0, 0, -60)}.get(lugar, INICIO)
	heroi.global_position = Vector3(onde.x, maxf(0.0, Mundo.altura(onde.x, onde.z)) + 0.2, onde.z)
	if Chegada.tem() and jornada.na_trilha() and lugar in ["norte", "vale", "deserto", "futuro"]:
		heroi.global_position = jornada.nasce()
	if abismo != null:
		heroi.global_position = abismo.inicio()
	jornada.monta()
	camera.alvo = heroi
	camera.solta = false
	camera.encaixa()
	pet.alvo = heroi
	pet.veste(heroi.quem)
	pet.visible = true
	if Mundo.regiao == 6:
		Mascara.veste(heroi.boneco)
	if Mundo.regiao == 6: # o pet respira dentro de uma bolha
		var bolha := MeshInstance3D.new()
		var bs := SphereMesh.new()
		bs.radius = 0.62
		bs.height = 1.24
		bolha.mesh = bs
		bolha.material_override = Abissal.bolhas(1, 1.0, 1.0, 0.1).mesh.surface_get_material(0)
		bolha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bolha.position.y = 0.17
		pet.add_child(bolha)
	pet.global_position = heroi.global_position + Vector3(2, 3, 0)
	toque.visible = true
	if fase >= LIVRE and Mundo.regiao == 0:
		mundo.fenda_chao.queue_free()
		mundo.fenda_chao = null
		_abre_portal_vila()
	pegadas = Pegadas.new()
	pegadas.jogo = self
	add_child(pegadas)
	estado = "jogo"
	hud.preto = 1.0
	_atualiza_objetivo()
	if Mundo.regiao > 0:
		_grava()
	if lugar == "festa":
		_grava()
		if not Save.le("epilogo", false): # só na primeira vez
			_festa()
	if fase == CHEGAR_TORRE and Mundo.regiao == 5:
		_fala([["Pet", "Sinta o ar. Nada se move aqui. É o lugar onde o tempo parou."],
			["Rainha do Tempo", "Então você veio mesmo. Olhe em volta. Guardei um pedacinho de cada época. Só os bonitos."],
			["Rainha do Tempo", "A escada até mim está trancada por quatro Selos. Um em cada pedaço. Boa sorte, viajante."],
			["Pet", "Cada selo pede uma coisa que você já aprendeu: voar, quebrar, brilhar e atravessar."]],
			func() -> void:
				fase = SELOS
				Som.toca("missao")
				_atualiza_objetivo()
				hud.avisa("Voe até as quatro ilhas e abra os Selos", 4.0)
				_grava())
	if fase == CHEGAR_FUTURO and Mundo.regiao == 4:
		_fala([["Pet", "Carros que voam. Ilhas que flutuam. Este é o futuro que a Rainha escolheu."],
			["Pet", "Não chegue muito na beirada: lá embaixo só tem nuvem. Pule de ilha em ilha até a cidade."]])
	if fase == CHEGAR_DESERTO and Mundo.regiao == 3:
		_fala([["Pet", "Areia até onde a vista alcança. E nenhum sinal de vida."],
			["Pet", "Olhe o céu: aquele sol é um relógio sem ponteiros. Ele parou! Siga as tochas, tem um oásis no fim da trilha."]])
	if fase == CHEGAR_VALE and Mundo.regiao == 2:
		_fala([["Pet", "Que calor. Olhe essas plantas, e aquele vulcão. Chegamos ao Vale dos Dinossauros."],
			["Pet", "Estou vendo fumaça de acampamento lá no fim da trilha. Cuidado com a lava no caminho!"]])
	if fase == CHEGAR and Mundo.regiao == 1:
		_fala([["Pet", "Esse frio corta. Viemos parar nas Montanhas do Norte, na época dos vikings."],
			["Pet", "Tem uma aldeia no fim desta trilha. Quebre os barris no caminho: as Lascas do Tempo melhoram o seu equipamento!"]])
	if arg("cena") != "" and arg("foto") == "" and not continua: # atalho para rever: ?ir=muro&cena=rex ou ?ir=espelhos&cena=naja
		_mostra_cena()
	if lugar == "vila" and not continua:
		_fala([["Pet", "Você acordou. A Fenda puxou nós dois para cá. O relógio da praça parou, e o céu rachou."],
			["Pet", "A Vovó Dila está ao lado da torre do relógio. Vamos falar com ela?"]])


# ------------------------------------------------------------------ história

func _abre_portal_vila() -> void:
	mundo.abre_portal(Mundo.no_chao(Mundo.CIRCULO.x, Mundo.CIRCULO.y - 3.4), "norte", "MONTANHAS DO NORTE")
	if Mundo.salvo:
		mundo.abre_portal(Mundo.no_chao(Mundo.CIRCULO.x + 6.0, Mundo.CIRCULO.y + 1.0), _rumo_mar(), _nome_mar())


func _abre_portal_norte() -> void:
	mundo.abre_portal(Mundo.no_chao(Mundo.CIRCULO.x, Mundo.CIRCULO.y - 8.0), "vale", "VALE DOS DINOSSAUROS")


func _abre_portal_deserto() -> void: # do lado oposto ao Rei Dentada
	mundo.abre_portal(Mundo.no_chao(8.0, -62.0), "deserto", "IMPÉRIO DO SOL ETERNO")


func _abre_portal_futuro() -> void:
	mundo.abre_portal(Mundo.no_chao(8.5, -66.0), "futuro", "ILHAS DO FUTURO")


func _abre_portal_torre() -> void:
	mundo.abre_portal(Mundo.no_chao(0, -78.0), "torre", "TORRE DA RAINHA")


## Do futuro se desce para o fundo do mar; quem já venceu o Kraken vai direto para a torre.
func _abre_portal_fim() -> void:
	if Save.le("mar_feito", false):
		_abre_portal_torre()
	else:
		mundo.abre_portal(Mundo.no_chao(0, -78.0), _rumo_mar(), _nome_mar())


## Sem a máscara, o portal leva primeiro ao porto.
func _rumo_mar() -> String:
	return "mar" if int(Save.le("mascara", 0)) >= Cais.PRONTO or int(Save.le("mar", 0)) > 0 or Save.le("mar_feito", false) else "porto"


func _nome_mar() -> String:
	return "MAR SOMBRIO" if _rumo_mar() == "mar" else "PORTO SEM VOLTA"


func _monta_porto(continua: bool, lugar: String) -> void:
	abismo = Cais.new()
	abismo.jogo = self
	abismo.etapa = int(Save.le("mascara", 0)) if continua else maxi(0, ["porto", "porto_estaleiro", "porto_quebramar", "porto_farol"].find(lugar))
	add_child(abismo)
	abismo.monta()
	if abismo.etapa == 0:
		_fala.call_deferred([["Pet", "O portal da torre está debaixo d'água. Ninguém prende o ar até lá embaixo."],
			["Pet", "Este era o porto dos mergulhadores. Eles usavam máscaras. Se sobrou alguma, está em pedaços por aí."],
			["Rainha do Tempo", "Procure à vontade. Os donos ainda não largaram."]])


func _monta_mar(continua: bool, lugar: String) -> void:
	heroi.tem_voo = true # a barra azul vira o ar
	abismo = Abismo.new()
	abismo.jogo = self
	abismo.etapa = int(Save.le("mar", 0)) if continua else maxi(0, ["mar", "mar_algas", "mar_navios", "mar_cidade", "mar_fossa", "kraken"].find(lugar))
	add_child(abismo)
	abismo.monta()
	if abismo.etapa == 0:
		_fala.call_deferred([["Pet", "O portal da torre foi puxado para cá. Estamos no fundo do mar."],
			["Pet", "Segure PULAR para nadar para cima. A barra azul é o seu ar: encha nas bolhas que saem das pedras."],
			["Rainha do Tempo", "Ninguém desce até aqui e volta. Eu mesma parei de contar os que tentaram."]])


func _monta_torre(mortas: int) -> void:
	if fase >= RAINHA:
		selos = 15
	subida = Subida.new()
	subida.jogo = self
	add_child(subida)
	subida.monta(mortas)
	cacos = subida.pegos()
	if fase >= FIM_JOGO:
		mundo.abre_portal(Mundo.no_chao(0, 36.0), "festa", "VILA DOS TEMPOS ATUAIS")
	_flocos = Neve.flocos() # areia dourada do tempo, subindo
	(_flocos.mesh as SphereMesh).material = Mundo.luz(Color(1.0, 0.78, 0.4), 1.4)
	_flocos.amount = 44
	_flocos.direction = Vector3(0.1, 1, 0.1)
	_flocos.spread = 40.0
	_flocos.initial_velocity_min = 0.3
	_flocos.initial_velocity_max = 1.0
	add_child(_flocos)


## Espelho escuro do Selo do Deserto, se der para limpar com a luz do escudo (INF = não).
func selo_do_sol(p: Vector3) -> Vector3:
	return subida.espelho(p) if subida != null else Vector3.INF


func _venceu_rainha() -> void:
	fase = FIM_JOGO
	hud.muda_objetivo("")
	_grava()
	Som.lugar("musica_fim", "musica_luta")
	Controle.limpa()
	subida.despedida()


## Festa na vila: a última cena e os créditos.
func _festa() -> void:
	var c := Vector3(Mundo.PRACA.x, 0, Mundo.PRACA.y)
	heroi.gesto = "vitoria"
	heroi.boneco.rotation.y = PI
	var linhas: Array = [[1.0, "O relógio da vila voltou a bater", ""], [5.4, "Ninguém ficou parado no tempo", ""], [7.0, "Trilha sonora", "Matthew Pablo, Alexandr Zhelanov, leohpaz"], [8.5, "Trilha sonora", "InspectorJ, Hitctrl, Snabisch, migfus20, nene, HaelDB"], [15.2, "FIM", "Obrigado por jogar!"]]
	var quando: Array = []
	for l: Array in linhas:
		quando.append([l[0], func() -> void:
			hud._titulo_t = 0.0
			hud.titulo = l[1]
			hud.subtitulo = l[2]])
	quando.append([1.2, func() -> void: Som.toca("selo", -2.0, 0.6)])
	quando.append([10.0, func() -> void: hud.mostra_logo(4.6)])
	for k in 6:
		quando.append([10.4 + k * 1.3, func() -> void:
			Efeito.faisca(self, c + Vector3(-9.0 + 3.6 * k, 8.0 + 2.0 * (k % 3), -4.0), Torre.LUZ[k % 4], 50)
			Som.toca("estouro", -12.0, 1.4 + 0.1 * k)])
	quando.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	Cena.roda(self, [
		{"dur": 5.0, "de": c + Vector3(3.0, 5.2, 7.0), "ate": c + Vector3(1.4, 6.6, 5.4), "olha": c + Vector3(0, 6.4, 0), "olha2": c + Vector3(0, 7.0, 0), "fov": 50.0},
		{"dur": 4.6, "de": c + Vector3(-11.0, 2.4, 5.0), "ate": c + Vector3(-8.4, 2.0, 6.6), "olha": c + Vector3(-4.5, 1.2, 0.0), "olha2": c + Vector3(-3.0, 1.2, 2.5), "fov": 52.0},
		{"dur": 5.2, "de": c + Vector3(0, 2.6, 13.6), "ate": c + Vector3(0, 4.0, 17.0), "olha": c + Vector3(0, 2.6, 0), "olha2": c + Vector3(0, 4.0, 0), "fov": 60.0},
		{"dur": 4.8, "de": c + Vector3(0, 9.0, 21.0), "ate": c + Vector3(0, 16.0, 27.0), "olha": c + Vector3(0, 6.0, -6.0), "olha2": c + Vector3(0, 12.0, -40.0), "fov": 62.0},
	], quando, func() -> void:
		heroi.gesto = ""
		hud.subtitulo = ""
		Save.grava("epilogo", true)
		_fala([["Pet", "Conseguimos. E olhe quem veio para a festa: gente de todas as épocas."],
			["Pet", "Os portais se acalmaram. Dá para visitar cada época quando quiser. Vamos falar com a Aurora?"]],
			func() -> void: hud.avisa("Converse com todos e explore à vontade!", 6.0)), null)


func _monta_futuro(mortas: int) -> void:
	if fase >= FIM_FUTURO:
		_abre_portal_fim()
	amanha = Amanha.new()
	amanha.jogo = self
	if fase >= GUARDIAO:
		nucleos = 7
	add_child(amanha)
	amanha.monta(mortas)
	cacos = amanha.ligados()
	_flocos = Neve.flocos() # aqui são vaga-lumes de luz
	(_flocos.mesh as SphereMesh).material = Mundo.luz(Color(0.4, 0.95, 1.0), 1.5)
	_flocos.amount = 40
	_flocos.direction = Vector3(0.2, 1, 0.1)
	_flocos.spread = 60.0
	_flocos.initial_velocity_min = 0.2
	_flocos.initial_velocity_max = 0.7
	add_child(_flocos)


func _monta_deserto(mortas: int) -> void:
	if fase >= FIM_DESERTO:
		_abre_portal_futuro()
	imperio = Imperio.new()
	imperio.jogo = self
	imperio.acesos = 3 if fase >= TEMPLO else mini(espelhos, 2)
	add_child(imperio)
	imperio.monta(mortas)
	cacos = imperio.acesos


## Escudo do Sol: ofusca quem está na frente.
func clarao(p: Vector3, dir: Vector3) -> void:
	if selo_do_sol(p) != Vector3.INF:
		subida.pega(2)
	for s in sombras:
		if is_instance_valid(s) and s.viva():
			var d: Vector3 = s.global_position - p
			d.y = 0
			if d.length() < 7.0 and dir.dot(d.normalized()) > 0.45:
				s.cega()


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
	else:
		_abre_portal_norte()
	_flocos = Neve.flocos()
	add_child(_flocos)


func _monta_vale(mortas: int) -> void:
	for i in Vale.NINHOS.size() * 2: # dois guardas por ninho
		if mortas & (1 << i):
			continue
		var n: Vector2 = Vale.NINHOS[i / 2]
		var s := Raptor.new()
		s.jogo = self
		s.indice = i
		s.vida = 4
		s.position = Mundo.no_chao(n.x + (2.6 if i % 2 == 0 else -2.6), n.y + 2.4)
		add_child(s)
		sombras.append(s)
	for i in Vale.NINHOS.size():
		if ovos & (1 << i):
			continue
		var o := Node3D.new()
		var f := Forma.new()
		f.bola(0.5, Vector3(0, 0.55, 0), Color(0.98, 0.93, 0.8), Vector3(0.85, 1.2, 0.85))
		for k in 9:
			var a: float = k * 2.4
			var y: float = -0.38 + 0.095 * k
			var r: float = 0.425 * sqrt(maxf(0.0, 1.0 - pow(y / 0.6, 2.0)))
			f.bola(0.1, Vector3(cos(a) * r, 0.55 + y, sin(a) * r), Trovoada.PELE.lightened(0.15), Vector3(1, 1.1, 1))
		f.no(o)
		var feixe := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.35
		c.bottom_radius = 0.35
		c.height = 24.0
		c.radial_segments = 10
		feixe.mesh = c
		feixe.position.y = 13.0
		feixe.material_override = Mundo.luz(Color(1.0, 0.8, 0.3), 1.0, 0.2)
		feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		o.add_child(feixe)
		o.position = Mundo.no_chao(Vale.NINHOS[i].x, Vale.NINHOS[i].y) + Vector3(0, 0.1, 0)
		o.set_meta("i", i)
		add_child(o)
		_ovos_no.append(o)
	cacos = 3 - _ovos_no.size()
	trovoada = Trovoada.new()
	add_child(trovoada)
	trovoada.position = Mundo.no_chao(Vale.TOCA.x, Vale.TOCA.y)
	trovoada.rotation_degrees.y = 60.0
	trovoada.set_meta("nome", "Triceratops")
	trovoada.set_meta("acao", "MONTAR")
	if fase >= MURO:
		_nascem()
	if fase < REX:
		_ergue_muro()
	var rex := Rex.new()
	rex.jogo = self
	rex.manso = fase >= FIM_VALE
	rex.preso = fase < REX
	if fase >= FIM_VALE:
		_abre_portal_deserto()
	rex.position = Mundo.no_chao(Mundo.CIRCULO.x, Mundo.CIRCULO.y - 5.0)
	rex.rotation.y = PI
	add_child(rex)
	sombras.append(rex)
	chefe = rex
	_flocos = Neve.flocos() # aqui são brasas do vulcão
	((_flocos.mesh as SphereMesh)).material = Mundo.luz(Color(1.0, 0.6, 0.2), 1.6)
	_flocos.amount = 46
	_flocos.direction = Vector3(0.5, 1, 0.2)
	_flocos.spread = 50.0
	_flocos.initial_velocity_min = 0.4
	_flocos.initial_velocity_max = 1.1
	add_child(_flocos)


func _nascem() -> void:
	for i in 3:
		var b := Trovoada.new()
		b.filhote = true
		b.scale = Vector3.ONE * 0.36
		add_child(b)
		_filhotes.append(b)


func _ergue_muro() -> void:
	_muro = Node3D.new()
	add_child(_muro)
	_muro.position = Vector3(0, 1.0, Vale.MURO_Z)
	var f := Forma.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	for y in 4:
		for x in 6:
			f.pedra((x + y) % 3, Vector3(1.35, 1.2, 1.1), Vector3(-6.0 + x * 2.4 + (y % 2) * 0.9, 0.5 + y * 1.55, rng.randf_range(-0.3, 0.3)), Color(0.6, 0.45, 0.4).darkened(rng.randf() * 0.25), Vector3(0, rng.randf() * 360.0, 0))
	for k in 3: # rachaduras que brilham: "bata aqui"
		f.osso(Vector3(-1.2 + k * 1.2, 1.2, 1.35), Vector3(-0.7 + k * 0.8, 4.2, 1.4), 0.09, 0.03, Color(1.0, 0.75, 0.3), Forma.BRILHO)
	f.no(_muro)
	var veu := MeshInstance3D.new() # feitiço da Rainha: não dá para voar por cima
	var q := QuadMesh.new()
	q.size = Vector2(17, 18)
	veu.mesh = q
	veu.position.y = 14.0
	var m: StandardMaterial3D = Mundo.luz(Boneco.VIOLETA, 1.0, 0.22)
	veu.material_override = m
	veu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_muro.add_child(veu)
	var corpo := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = Vector3(18, 70, 2.2)
	cs.shape = b
	corpo.add_child(cs)
	_muro.add_child(corpo)


## Trovoada correndo com os chifres abaixados.
func investida(p: Vector3, dir: Vector3) -> void:
	for s in sombras:
		if is_instance_valid(s) and s.viva() and s.nome_chefe == "" and s.estado != "apanha" and s.global_position.distance_to(p) < 2.0:
			s.apanha(3, dir * 14.0)
	if _muro != null and p.z < Vale.MURO_Z + 2.6 and p.z > Vale.MURO_Z - 2.0:
		_quebra_muro()


func _quebra_muro() -> void:
	_muro.queue_free()
	_muro = null
	Som.toca("quebra", 3.0, 0.7)
	camera.treme(0.9)
	for i in 16:
		var n := Node3D.new()
		var f := Forma.new()
		f.pedra(i % 3, Vector3.ONE * (0.5 + 0.12 * (i % 5)), Vector3.ZERO, Color(0.6, 0.45, 0.4))
		f.no(n)
		add_child(n)
		n.position = Vector3(-5.0 + (i % 8) * 1.4, 2.0 + (i / 8) * 2.4, Vale.MURO_Z)
		var ate := Vector3(n.position.x * 2.2, 0.4, Vale.MURO_Z - 4.0 - 3.0 * (i % 4))
		var t: Tween = create_tween().set_parallel()
		t.tween_property(n, "position:x", ate.x, 0.9)
		t.tween_property(n, "position:z", ate.z, 0.9)
		t.tween_property(n, "position:y", ate.y, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		t.tween_property(n, "rotation", Vector3(i, i * 2.0, 3), 0.9)
		t.tween_property(n, "scale", Vector3.ONE * 0.01, 0.5).set_delay(1.2)
		t.chain().tween_callback(n.queue_free)
	Efeito.poeira(self, Vector3(0, 2, Vale.MURO_Z), 30, 4.0)
	if fase == MURO:
		fase = REX
		Som.toca("missao")
		_atualiza_objetivo()
		_grava()
		_cena_do_rex()


## O Rei Dentada acorrentado se solta e ruge.
func _cena_do_rex() -> void:
	var r := chefe as Rex
	var o: Vector3 = r.global_position
	Cena.roda(self, [
		{"dur": 2.3, "de": o + Vector3(-9.5, 6.2, 12.5), "ate": o + Vector3(-7.0, 4.0, 10.0), "olha": o + Vector3(0, 2.4, 0), "olha2": o + Vector3(0, 2.2, 0.5), "fov": 52.0},
		{"dur": 2.5, "de": o + Vector3(4.6, 2.6, 6.6), "ate": o + Vector3(3.4, 2.9, 6.2), "olha": o + Vector3(0, 3.3, 1.6), "fov": 50.0},
		{"dur": 1.7, "de": o + Vector3(-7.4, 1.5, 6.6), "ate": o + Vector3(-6.4, 1.2, 7.4), "olha": o + Vector3(0, 3.0, 0.6), "fov": 58.0},
		{"dur": 3.5, "de": o + Vector3(1.0, 1.3, 10.5), "ate": o + Vector3(0.5, 1.7, 7.6), "olha": o + Vector3(0, 3.5, 1.5), "olha2": o + Vector3(0, 4.0, 1.5), "fov": 56.0},
	], [
		[1.1, func() -> void:
			r._muda("puxa")
			Som.toca("rex", -5.0, 0.8)],
		[1.7, func() -> void: Som.toca("corrente", -5.0, 0.8)],
		[2.6, func() -> void: Som.toca("corrente", -3.0, 0.9)],
		[3.3, func() -> void: r.arrebenta(2)],
		[4.3, func() -> void: r.arrebenta(3)],
		[4.9, func() -> void: Som.toca("rex", -3.0, 0.9)],
		[5.7, func() -> void: r.arrebenta(0)],
		[6.1, func() -> void: r.arrebenta(1)],
		[6.6, func() -> void:
			r._muda("ruge")
			Som.toca("grito_rex", 3.0)
			camera.treme(1.3)],
		[7.0, func() -> void:
			hud.titulo = "REI DENTADA"
			camera.treme(1.4)
			Efeito.poeira(self, o + Vector3(0, 0, 1), 20, 3.4)],
		[7.7, func() -> void: camera.treme(1.2)],
	], func() -> void:
		r.solta()
		_fala([["Pet", "A muralha caiu. Boa, Triceratops!"],
			["Pet", "Você ouviu esse grito? O Rei Dentada arrebentou as correntes da Rainha!"],
			["Pet", "Ela tem medo da lava. Desça e atravesse pulando pelas pedras, ou voando."],
			["Pet", "O Rei Dentada corre sempre em linha reta. Fique na frente das pedras da arena e saia na hora: ele bate e fica tonto!"]]), r)


func _vale(dt: float) -> void:
	_flocos.global_position = camera.global_position - camera.global_basis.z * 9.0 - Vector3(0, 2, 0)
	_dica_ninho -= dt
	trovoada.anima(dt)
	var tm: float = Time.get_ticks_msec() * 0.001
	for i in _filhotes.size(): # filhotes correndo em volta do ninho
		var b: Trovoada = _filhotes[i]
		var a: float = tm * 0.8 + i * TAU / 3.0
		var p := Vector2(Vale.TOCA.x + 3.4, Vale.TOCA.y + 1.0) + Vector2(cos(a), sin(a)) * (2.4 + 0.3 * sin(tm + i))
		b.global_position = Mundo.no_chao(p.x, p.y)
		b.rotation.y = -a + PI
		b.vel = 2.0
		b.anima(dt)
	if heroi.montaria == null and estado == "jogo":
		var d: Vector3 = heroi.global_position - trovoada.global_position
		if fase >= MURO and heroi.vida > 0 and d.length() < 3.6 and heroi.acao == "":
			perto_de = trovoada
			if Controle.usou("falar"):
				perto_de = null
				heroi.monta(trovoada)
				hud.avisa("INVESTIR derruba tudo na frente!", 3.0)
				return
		d.y = 0
		if d.length() < 1.5 and d.length() > 0.01 and heroi.global_position.y < trovoada.global_position.y + 2.0:
			heroi.global_position += d.normalized() * (1.5 - d.length())
	for n: Node3D in _ovos_no.duplicate():
		var perto: bool = heroi.global_position.distance_to(n.global_position) < 2.3
		if fase != OVOS or not perto:
			continue
		var i: int = n.get_meta("i")
		var guarda: bool = false
		for s in sombras:
			guarda = guarda or (is_instance_valid(s) and s.viva() and s.nome_chefe == "" and s.indice / 2 == i)
		if guarda:
			if _dica_ninho <= 0.0:
				_dica_ninho = 4.0
				hud.avisa("Vença os raptores deste ninho primeiro!", 2.0)
			continue
		_ovos_no.erase(n)
		ovos |= 1 << i
		cacos += 1
		n.queue_free()
		Som.toca("caco")
		Efeito.faisca(self, n.global_position + Vector3(0, 0.6, 0), Color(1.0, 0.85, 0.4), 22)
		heroi.cura(2)
		hud.avisa("Ovo resgatado  %d de 3" % cacos if cacos < 3 else "Os três ovos! Leve até a Triceratops")
		_atualiza_objetivo()
		_grava()
	if fase == OVOS and cacos >= 3 and estado == "jogo" and heroi.vida > 0 and heroi.global_position.distance_to(trovoada.global_position) < 5.0:
		fase = MURO
		_nascem()
		Som.toca("missao")
		Som.toca("triceratops", -2.0)
		Efeito.faisca(self, trovoada.global_position + Vector3(0, 1.5, 0), Color(1.0, 0.85, 0.4), 40)
		_atualiza_objetivo()
		_grava()
		_fala([["Pet", "As cascas racharam... Nasceram! Três filhotes."],
			["Kira", "Olhe só! A Triceratops nunca deixou ninguém subir nela. Agora ela confia em você."],
			["Pet", "Chegue perto dela e aperte MONTAR. Em cima dela, INVESTIR derruba até a muralha!"]])


func _venceu_rex() -> void:
	fase = FIM_VALE
	_atualiza_objetivo()
	_grava()
	heroi.livre = false
	toque.visible = false
	Controle.limpa()
	Som.toca("vitoria")
	heroi.gesto = "vitoria"
	heroi.boneco.rotation.y = camera.giro + PI
	hud.avisa("O feitiço quebrou! Rei Dentada está livre!", 3.4)
	await get_tree().create_timer(3.2).timeout
	_fala([["Pet", "Os olhos dele mudaram de cor... Ele não era mau! Era a coleira da Rainha."],
		["Rainha do Tempo", "Até o meu bichinho virou seu amigo? Que coisa mais... irritante."],
		["Rainha do Tempo", "Vou esperar você onde o sol nunca se põe. Traga água, viajante. MUITA água."],
		["Pet", "Sol que nunca se põe? Isso me parece um deserto."]],
		func() -> void: 
			_abre_portal_deserto()
			Som.toca("portal")
			hud.avisa("Um novo portal se abriu na arena!", 5.0))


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
	await get_tree().create_timer(0.45).timeout
	hud.preto_alvo = 1.0
	await get_tree().create_timer(0.4).timeout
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
		_fala([["Pet", "As três runas! Elas acordaram alguma coisa... do outro lado do abismo."],
			["Pet", "A ponte caiu, mas agora você tem asas! Pule da beirada e voe até lá."],
			["Pet", "Quando o Gigante socar o chão, PULE a onda. Os punhos dele ficam presos: é a hora de atacar!"]])
	_atualiza_objetivo()
	_grava()


func caiu_no_abismo(p: Vector3) -> void:
	if Mundo.regiao in [4, 5]: # volta para dentro da ilha: na beirada ele cairia de novo sem dar tempo de pular
		for q in Mundo.ilhas():
			var d := Vector2(p.x - q.x, p.z - q.y)
			if d.length() < q.z + 0.4 and absf(p.y - q.w) < 1.5:
				d = d.limit_length(maxf(q.z - 2.6, 0.0))
				p = Vector3(q.x + d.x, q.w, q.y + d.y)
				break
	heroi.global_position = p + Vector3(0, 0.3, 0)
	heroi.velocity = Vector3.ZERO
	heroi.acao = ""
	heroi.folego = Heroi.VOO_TEMPO
	heroi.vida = maxi(1, heroi.vida - Nivel.fere(1))
	Som.toca("derrota", -8.0)
	camera.encaixa()
	hud.avisa(pet.quem() + " puxou você de volta!", 2.0)


func _venceu_naja() -> void:
	fase = FIM_DESERTO
	_atualiza_objetivo()
	_grava()
	heroi.livre = false
	toque.visible = false
	Controle.limpa()
	Som.toca("vitoria")
	heroi.gesto = "vitoria"
	heroi.boneco.rotation.y = camera.giro + PI
	hud.avisa("A Naja virou areia!", 3.4)
	await get_tree().create_timer(3.2).timeout
	_fala([["Pet", "Olhe o sol! Ele tremeu! O tempo está querendo andar de novo!"],
		["Rainha do Tempo", "Vila, gelo, dentes, areia... Você sempre chega. Por quê?"],
		["Rainha do Tempo", "Não importa. No futuro, eu já venci. Quer ver? As ilhas do futuro flutuam sobre o nada."],
		["Pet", "Ilhas que flutuam. Ela está falando do futuro."]],
		func() -> void:
			_abre_portal_futuro()
			Som.toca("portal")
			hud.avisa("Um novo portal se abriu na arena!", 5.0))


func _venceu_guardiao() -> void:
	fase = FIM_FUTURO
	_atualiza_objetivo()
	_grava()
	heroi.livre = false
	toque.visible = false
	Controle.limpa()
	Som.toca("vitoria")
	heroi.gesto = "vitoria"
	heroi.boneco.rotation.y = camera.giro + PI
	hud.avisa("O futuro está livre!", 3.4)
	await get_tree().create_timer(3.2).timeout
	_fala([["Rainha do Tempo", "Não. NÃO! Este era o futuro em que eu vencia! Eu escolhi ele com tanto cuidado..."],
		["Pet", "Então o futuro mudou. Dá para mudar o futuro."],
		["Rainha do Tempo", "Chega de épocas. Você sabe onde eu moro, viajante. A torre no meio de todos os tempos."],
		["Rainha do Tempo", "Suba, se tiver coragem. Lá em cima não existe ontem nem amanhã. Só EU."],
		["Pet", "A torre dela... a gente viu essa torre no horizonte desde o começo. Mas o portal está cheio de água."]],
		func() -> void:
			_abre_portal_fim()
			_atualiza_objetivo()
			Som.toca("portal")
			hud.avisa("Um portal se abriu na arena!", 5.0))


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
	_fala([["Rainha do Tempo", "Meu gigante... derretido por alguém com asas?"],
		["Rainha do Tempo", "Aproveite o voo. Na próxima época, tudo tem dentes. MUITOS dentes."],
		["Pet", "Dentes? Ela está falando de dinossauros."]],
		func() -> void:
			_abre_portal_norte()
			Som.toca("portal")
			hud.avisa("Um novo portal se abriu na arena!", 5.0))


func _atualiza_objetivo() -> void:
	if abismo != null:
		hud.muda_objetivo(abismo.objetivo())
		return
	if jornada.objetivo() != "":
		hud.muda_objetivo(jornada.objetivo())
		return
	if fase >= LIVRE and Mundo.regiao == 0:
		hud.muda_objetivo("Entre no portal do Círculo de Pedra" if fase < FIM_JOGO else "")
		return
	if fase >= FIM and Mundo.regiao == 1:
		hud.muda_objetivo("Entre no portal da arena do Gigante" if fase < FIM_JOGO else "")
		return
	if fase >= FIM_VALE and Mundo.regiao == 2:
		hud.muda_objetivo("Entre no portal da arena do Rei Dentada" if fase < FIM_JOGO else "")
		return
	if fase >= FIM_DESERTO and Mundo.regiao == 3:
		hud.muda_objetivo("Entre no portal da arena da Naja" if fase < FIM_JOGO else "")
		return
	if fase >= FIM_FUTURO and Mundo.regiao == 4:
		hud.muda_objetivo("Entre no portal da arena do Guardião" if fase < FIM_JOGO else "")
		return
	match fase:
		CHEGAR_TORRE, SELOS:
			hud.muda_objetivo("Abra os Selos do Tempo nas ilhas  (%d de 4)" % cacos)
		RAINHA:
			hud.muda_objetivo("Suba a escada das horas e enfrente a Rainha")
		FIM_JOGO:
			hud.muda_objetivo("Volte para a vila pelo portal" if Mundo.regiao == 5 else "")
		CHEGAR:
			hud.muda_objetivo("Fale com Astrid na aldeia")
		RUNAS:
			hud.muda_objetivo("Voe até as ilhas e pegue as runas  (%d de 3)" % cacos)
		GIGANTE:
			hud.muda_objetivo("Voe sobre o abismo e vença o Gigante")
		CHEGAR_VALE:
			hud.muda_objetivo("Fale com Kira no acampamento")
		OVOS:
			hud.muda_objetivo("Resgate os ovos dos ninhos  (%d de 3)" % cacos if cacos < 3 else "Leve os ovos para a Triceratops")
		MURO:
			hud.muda_objetivo("Monte na Triceratops e derrube a muralha")
		REX:
			hud.muda_objetivo("Atravesse a lava e enfrente o Rei Dentada")
		CHEGAR_DESERTO:
			hud.muda_objetivo("Fale com Zahra no oásis")
		ESPELHOS:
			hud.muda_objetivo("Gire os espelhos e leve a luz ao templo  (%d de 3)" % cacos)
		TEMPLO:
			hud.muda_objetivo("Atravesse a avenida e vença a Naja")
		CHEGAR_FUTURO:
			hud.muda_objetivo("Fale com Íris na praça")
		NUCLEOS:
			hud.muda_objetivo("Ligue os Núcleos do Tempo nas ilhas  (%d de 3)" % cacos)
		GUARDIAO:
			hud.muda_objetivo("Siga a ponte de luz e vença o Guardião")
		CONHECER:
			hud.muda_objetivo("Fale com a Vovó Dila na praça")
		CACAR:
			hud.muda_objetivo("Vença as Sombras no campo  (%d de 3)" % cacos)
		FECHAR:
			hud.muda_objetivo("Feche a Fenda no Círculo de Pedra")
		LIVRE:
			hud.muda_objetivo("")


func _grava() -> void:
	var mortas: int = [7, 15, 63, 63, 63, 255, 0, 0][Mundo.regiao]
	for s in sombras:
		if is_instance_valid(s) and s.viva() and s.nome_chefe == "" and not s.extra:
			mortas &= ~(1 << s.indice)
	Save.grava("fase", fase)
	Save.grava(["mortas", "mortas_norte", "mortas_vale", "mortas_deserto", "mortas_futuro", "mortas_torre", "mortas_mar", "mortas_porto"][Mundo.regiao], mortas)
	Save.grava("runas", runas)
	if Mundo.regiao == 2:
		Save.grava("ovos", ovos)
	elif fase < CHEGAR_VALE:
		Save.grava("ovos", 0)
		Save.grava("mortas_vale", 0)
	if Mundo.regiao == 3:
		Save.grava("espelhos", imperio.acesos)
	elif fase < CHEGAR_DESERTO:
		Save.grava("espelhos", 0)
		Save.grava("mortas_deserto", 0)
	if Mundo.regiao == 4:
		Save.grava("nucleos", nucleos)
	elif fase < CHEGAR_FUTURO:
		Save.grava("nucleos", 0)
		Save.grava("mortas_futuro", 0)
	if Mundo.regiao == 5:
		Save.grava("selos", selos)
	elif fase < CHEGAR_TORRE:
		Save.grava("selos", 0)
		Save.grava("mortas_torre", 0)
		Save.grava("epilogo", false)
	if Mundo.regiao == 7:
		Save.grava("mascara", abismo.etapa)
	elif Mundo.regiao == 6:
		Save.grava("mar", abismo.etapa)
		Save.grava("mascara", Cais.PRONTO)
	elif fase < FIM_FUTURO:
		Save.grava("mar", 0)
		Save.grava("mar_feito", false)
		Save.grava("mascara", 0)
	Save.grava("regiao", Mundo.regiao)
	jornada.grava()
	if fase < CHEGAR:
		Save.grava("mortas_norte", 0)


## Lugar para onde o mapa aponta.
func meta() -> Vector3:
	if abismo != null:
		return abismo.meta()
	if jornada.objetivo() != "":
		return jornada.meta()
	if fase >= LIVRE and Mundo.regiao == 0:
		return mundo.portal("norte").position if mundo.portal("norte") != null and fase < FIM_JOGO else Vector3.INF
	if fase >= FIM and Mundo.regiao == 1:
		return mundo.portal("vale").position if mundo.portal("vale") != null and fase < FIM_JOGO else Vector3.INF
	if fase >= FIM_VALE and Mundo.regiao == 2:
		return mundo.portal("deserto").position if mundo.portal("deserto") != null and fase < FIM_JOGO else Vector3.INF
	if fase >= FIM_DESERTO and Mundo.regiao == 3:
		return mundo.portal("futuro").position if mundo.portal("futuro") != null and fase < FIM_JOGO else Vector3.INF
	if fase >= FIM_FUTURO and Mundo.regiao == 4:
		for ir: String in ["porto", "mar", "torre"]:
			if mundo.portal(ir) != null and fase < FIM_JOGO:
				return mundo.portal(ir).position
		return Vector3.INF
	match fase:
		SELOS:
			return subida.proximo().position if subida.proximo() != null else Vector3.INF
		FIM_JOGO:
			return mundo.portal("festa").position if Mundo.regiao == 5 and mundo.portal("festa") != null else Vector3.INF
		NUCLEOS:
			return amanha.proximo().position if amanha.proximo() != null else Vector3.INF
		ESPELHOS:
			return imperio.atual().position if imperio.atual() != null else Vector3.INF
		OVOS:
			if cacos >= 3:
				return trovoada.position
			var m := Vector3.INF
			for n in _ovos_no:
				if m == Vector3.INF or n.position.distance_to(heroi.global_position) < m.distance_to(heroi.global_position):
					m = n.position
			return m
		MURO:
			return trovoada.position if heroi.montaria == null else Vector3(0, 1, Vale.MURO_Z)
		REX, TEMPLO, GUARDIAO, RAINHA:
			return Vector3(Mundo.CIRCULO.x, 3.0, Mundo.CIRCULO.y)
		CHEGAR, CHEGAR_VALE, CHEGAR_DESERTO, CHEGAR_FUTURO:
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
	var falas: Array = []
	for f: Array in lista: # "Pet" vira o nome do bicho deste herói
		falas.append([pet.nome() if f[0] == "Pet" else f[0], f[1]])
	if lista[0][0] == "Pet":
		pet.chama()
	hud.conversa(falas, func() -> void:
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
	if jornada.fala_chefe(b):
		_falando_com = b
		camera.foco = b
		heroi.olha(b.global_position - heroi.global_position)
		return
	_falando_com = b
	camera.foco = b
	heroi.olha(b.global_position - heroi.global_position)
	var n: String = b.get_meta("nome")
	var arma: Dictionary = Classe.DADOS[heroi.quem]
	var nome: String = arma["nome"]
	if fase >= FIM_JOGO and Finais.FALAS.has(b.quem):
		var l: Array = []
		for x: String in Finais.FALAS[b.quem]:
			l.append([n, x])
		_fala(l, func() -> void:
			if heroi.vida < heroi.vida_max():
				heroi.cura(99)
				Som.toca("coracao"))
		return
	match b.quem:
		"odila":
			if fase == CONHECER:
				_fala([[n, "Então você é %s! O relógio me avisou que viria ajuda de outro universo. Você viu o céu? A Rainha do Tempo voltou." % (("a " if arma["ela"] else "o ") + nome)],
					[n, "Ela rasgou o tempo. Todas as épocas do mundo estão se misturando!"],
					[n, "Três Sombras saíram da fenda e tomaram o campo, depois da ponte. Cada uma guarda um Caco do Tempo."],
					[n, str(arma["arma"]) + (" Vá, e volte inteira!" if arma["ela"] else " Vá, e volte inteiro!")],
					["Pet", "Dica: quando os olhos da Sombra brilharem forte, ela vai atacar. Role para o lado ou levante o escudo!"]],
					func() -> void:
						fase = CACAR
						Som.toca("missao")
						_atualiza_objetivo()
						hud.avisa("Atravesse a ponte ao norte")
						_grava())
			elif fase == CACAR:
				_fala([[n, "As Sombras estão no campo, depois da ponte. Siga o caminho de terra."], [n, arma["dica"]]])
			elif fase == FECHAR:
				_fala([[n, "Você está com os três cacos! Leve-os ao Círculo de Pedra, no fim do caminho."], [n, "Pule e, no ar, ataque para baixo. %s fecha a Fenda." % arma["golpe"]]])
			else:
				_fala([[n, "Você fechou a primeira Fenda! No lugar dela nasceu um portal, lá no Círculo de Pedra."], [n, "Ele leva a outra época. Vá com cuidado, e leve um casaco!"]])
		"bento":
			_fala([[n, "Peixe fresco! Quer dizer... hoje pesquei um capacete viking e um ovo de dinossauro."], [n, "Desde que o céu rachou, o rio traz coisas de outros tempos. Tome cuidado lá fora!"]],
				func() -> void:
					if heroi.vida < heroi.vida_max():
						heroi.cura(99)
						Som.toca("coracao")
						hud.avisa("Bento dividiu o almoço: vida cheia!"))
		"astrid":
			if fase == CHEGAR:
				_fala([[n, "Alto lá! Você saiu do anel de luz? Então conhece a Rainha que congelou nosso verão."],
					[n, "Ela acordou um Gigante de Gelo do outro lado do abismo. A ponte caiu, e ninguém chega lá."],
					[n, "Três runas podem chamá-lo para a luta. Estão nas ilhas do céu, onde viking nenhum alcança."],
					[n, "Mas você não é viking! Tome as Asas do Vento. Eram da minha avó, a única que voou."],
					["Pet", "PULE e, no ar, aperte de novo. Segure para subir! As asas cansam: a barra azul mostra o fôlego."]],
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
				_fala([[n, "Você derrubou o Gigante! Hoje tem festa, música e sopa quente. Seu lugar é na ponta da mesa."], [n, "Ah! Na arena dele nasceu outro anel de luz. Dele sai um calor... e uns rugidos."]])
		"ulfo":
			_fala([[n, "Sopa de peixe! Receita secreta: peixe. E sopa."], [n, "Meu barco veio parar no alto da montanha. Um dia eu descubro como descer."]],
				func() -> void:
					if heroi.vida < heroi.vida_max():
						heroi.cura(99)
						Som.toca("coracao")
						hud.avisa("A sopa esquentou você: vida cheia!"))
		"liv":
			if fase >= FIM:
				_fala([[n, "O Gigante virou um montão de gelo! Posso fazer sorvete?"]])
			else:
				_fala([[n, "Sabia que dá para voar e %s lá do alto? Aperte ATACAR voando!" % arma["bater"]], [n, "Quando eu crescer, vou voar também. E ter um dragão."]])
		"kira":
			if fase == CHEGAR_VALE:
				_fala([[n, "Quieto! Você cheira a neve e a relógio. Então veio pelo anel de luz."],
					[n, "Uma rainha pôs uma coleira no Rei Dentada, o nosso guardião. Agora ele destrói tudo."],
					[n, "E as sombras dela vestiram pele de raptor e roubaram os três ovos da Triceratops."],
					[n, "O caminho para o Rei Dentada está fechado por uma muralha. Só a Triceratops tem força para derrubar."],
					["Pet", "Então a gente salva os ovos, ela ajuda a gente! Siga as luzes douradas na selva."]],
					func() -> void:
						fase = OVOS
						Som.toca("missao")
						_atualiza_objetivo()
						hud.avisa("Encontre os três ninhos na selva", 4.0)
						_grava())
			elif fase == OVOS:
				_fala([[n, "Os ninhos ficam embaixo das luzes douradas. São dois raptores em cada um."], [n, "Eles pulam para morder! Levante o escudo na hora do bote, que eles ficam tontos."]])
			elif fase == MURO:
				_fala([[n, "Suba na Triceratops e vá pela trilha até a muralha. Ela sabe o que fazer."]])
			elif fase == REX:
				_fala([[n, "O Rei Dentada só corre reto. Meu pai dizia: não corra dele, corra para o lado."], [n, "Não machuque demais o coitado. Quebre a coleira, e ele volta a ser quem era."]])
			else:
				_fala([[n, "Ouviu esse rugido? É de alegria. O Rei Dentada voltou a cuidar do vale. Obrigada, de coração."]])
		"zahra":
			if fase == CHEGAR_DESERTO:
				_fala([[n, "Água fresca primeiro, perguntas depois. Beba. O oásis está secando, mas ainda dá para um."],
					[n, "Sou Zahra, construí este templo. Uma rainha parou o sol no meio-dia. Nunca mais anoiteceu."],
					[n, "Quem dormia nas pirâmides acordou confuso, e uma Naja gigante guarda o pedaço de tempo que ela roubou."],
					[n, "A porta do templo só abre com a luz do sol. Três espelhos levavam a luz até lá, mas estão tortos."],
					[n, "Tome o Escudo do Sol. Levante perto dos inimigos: o clarão deixa todos tontos!"],
					["Pet", "Siga o raio de luz, vença as múmias e gire os espelhos."]],
					func() -> void:
						fase = ESPELHOS
						heroi.tem_sol = true
						Som.toca("missao")
						Som.toca("sol")
						Efeito.faisca(self, heroi.global_position + Vector3(0, 1.2, 0), Color(1.0, 0.85, 0.4), 40)
						_atualiza_objetivo()
						hud.avisa("Escudo do Sol!  Levante o ESCUDO perto deles", 4.0)
						_grava())
			elif fase == ESPELHOS:
				_fala([[n, "Siga o raio que sai do obelisco. Perto do espelho, aperte GIRAR até a luz seguir adiante."], [n, "As múmias são lentas, mas duras. Quando o clarão pega nelas, seus golpes valem em dobro."]])
			elif fase == TEMPLO:
				_fala([[n, "A porta abriu! Nas pistas de pedra, pare, olhe e corra. Fui eu que fiz... desculpe."], [n, "Quando a areia ferver embaixo de você, saia de cima. É a Naja subindo."]])
			else:
				_fala([[n, "Sentiu? Um ventinho. Faz tempo que não ventava aqui. A água do oásis parou de descer. Obrigada."]])
		"habib":
			_fala([[n, "Tâmaras! Tapetes! Tapetes com cheiro de tâmara! Para você, a primeira é de graça."], [n, "É meio-dia há tanto tempo que já almocei quarenta vezes hoje. Não reclamo."]],
				func() -> void:
					if heroi.vida < heroi.vida_max():
						heroi.cura(99)
						Som.toca("coracao")
						hud.avisa("Habib dividiu as tâmaras: vida cheia!"))
		"ziza":
			if fase >= FIM_DESERTO:
				_fala([[n, "A Naja virou areia? Então o meu castelo de areia pode ser feito de NAJA!"]])
			elif fase == TEMPLO:
				_fala([[n, "A cobra tem um olhar que faz a gente dormir. Mas se ela olhar para o escudo, quem dorme é ela!"]])
			else:
				_fala([[n, "Minha mãe diz que é hora de dormir. Mas olha o sol! Eu ganho sempre essa discussão."], [n, "Os espelhos giram um pouquinho por vez. Eu girei um até ficar tonta. EU, não o espelho."]])
		"iris":
			if fase == CHEGAR_FUTURO:
				_fala([[n, "Não acredito... É você! É VOCÊ! Olhe ali no meio da praça!"],
					[n, "Aquela estátua de luz tem o seu rosto. Dizem que você fechou as fendas, muito tempo atrás."],
					[n, "Só que ontem a lenda começou a apagar. A Rainha mandou drones e trancou os três Núcleos do Tempo."],
					[n, "Sem eles, as ilhas caem, e este futuro nunca acontece. As barreiras param tudo, menos quem for rápido demais."],
					[n, "Tome o Impulso Cometa. Eu inventei lendo sobre VOCÊ. Então... quem inventou primeiro? Deixa para lá."],
					["Pet", "PULE e, no ar, aperte ROLAR: você vira um cometa! Atravessa barreiras e nada te acerta."]],
					func() -> void:
						fase = NUCLEOS
						heroi.tem_impulso = true
						Som.toca("missao")
						Som.toca("impulso")
						Efeito.faisca(self, heroi.global_position + Vector3(0, 1.2, 0), Futuro.CIANO, 40)
						_atualiza_objetivo()
						hud.avisa("Impulso Cometa!  PULE e aperte ROLAR no ar", 4.0)
						_grava())
			elif fase == NUCLEOS:
				_fala([[n, "São três ilhas: uma de cada lado e uma lá na frente. Pule pelas pedrinhas ou voe."], [n, "Vença os drones, pule para dentro da barreira com o Impulso e aperte LIGAR."]])
			elif fase == GUARDIAO:
				_fala([[n, "A ponte de luz acendeu! O Guardião era o nosso relógio. A Rainha virou os ponteiros dele contra nós."], [n, "Os ponteiros passam rente ao chão: PULE. Depois de girar tanto, ele esquenta e cai. É a sua hora."]])
			else:
				_fala([[n, "A lenda voltou a brilhar! E mudou um pouquinho: agora diz que você conversou comigo. Eu estou na LENDA!"]])
		"zeca":
			_fala([[n, "BIP. Cardápio de hoje: sopa azul, sopa rosa ou sopa. Recomendo a azul."], [n, "AJ cozinha há trezentos anos. AJ nunca provou. AJ confia."]],
				func() -> void:
					if heroi.vida < heroi.vida_max():
						heroi.cura(99)
						Som.toca("coracao")
						hud.avisa("A sopa azul brilhou na barriga: vida cheia!"))
		"lumi":
			if fase >= FIM_FUTURO:
				_fala([[n, "O relógio gigante voltou a ser bonzinho? Vou pedir para ele atrasar a hora de dormir!"]])
			elif fase == GUARDIAO:
				_fala([[n, "Quando ele joga bolinhas de luz, dá para rebater com o escudo. Três seguidas e ele cai de bumbum!"]])
			else:
				_fala([[n, "Eu fiz um trabalho da escola sobre você! Tirei nove. Errei a cor do seu cabelo."], [n, "Se cair da ilha, não tem problema: o seu companheiro puxa. Está na página doze."]])
		"grum":
			_fala([[n, "Grum fazer comida! Hoje: fruta. Ontem: fruta. Grum não come amigo dinossauro."], [n, "Pega fruta. Fruta boa."]],
				func() -> void:
					if heroi.vida < heroi.vida_max():
						heroi.cura(99)
						Som.toca("coracao")
						hud.avisa("Grum dividiu as frutas: vida cheia!"))
		"pipo":
			if fase >= FIM_VALE:
				_fala([[n, "Eu fiz carinho no nariz do Rei Dentada! Ele espirrou em mim. Foi o MELHOR dia!"]])
			elif fase >= MURO:
				_fala([[n, "Os filhotes já sabem correr! Dei nome: Faísca, Trovão e... Batata."]])
			else:
				_fala([[n, "Raptor é rápido, mas é bobo! Se ele pular e você sair do lado, ele fica parado olhando."], [n, "Um dia eu vou montar na Triceratops. Ela ainda não sabe disso."]])
		"cora":
			if fase >= LIVRE:
				_fala([[n, "Eu vi daqui! Você pulou e BUM! O chão rachou todinho! Me ensina?"]])
			else:
				_fala([[n, "Oi! Sabia que dá para pular e %s? Eu vi uma heroína fazer isso num livro!" % arma["bater"]], [n, "É só pular e apertar ATACAR lá no alto. Abre uma fenda que derruba todo mundo em volta!"]])


# ------------------------------------------------------------------ luta

## Golpe em arco (cos_min = abertura; -1 = em volta toda).
func golpe(de: Vector3, dir: Vector3, alcance: float, cos_min: float, dano: int, forca: float) -> void:
	jornada.bate(de, dir, alcance, cos_min)
	for s in sombras:
		if not is_instance_valid(s) or not s.viva():
			continue
		var p: Vector3 = s.global_position - de
		if absf(p.y) > 2.6:
			continue
		p.y = 0.0
		if p.length() < alcance + 0.35 * s.tamanho and (cos_min <= -1.0 or p.length() < 0.9 or dir.dot(p.normalized()) > cos_min):
			s.apanha(dano, (p.normalized() if p.length() > 0.01 else dir) * forca)
			heroi.carrega()


func sombra_sumiu(s: Sombra) -> void:
	if s.extra:
		if abismo != null:
			abismo.sumiu(s)
		else:
			jornada.sumiu(s)
		return
	if s.nome_chefe != "":
		jornada.premio(25, 1)
	else:
		for i in 3:
			_solta_coleta("lasca", s.global_position + Vector3(0.6 * i - 0.6, 0, -0.5))
	if s is Gigante:
		_venceu_gigante()
		return
	if s is Rex:
		_venceu_rex()
		return
	if s is Naja:
		_venceu_naja()
		return
	if s is Kraken:
		abismo.venceu()
		return
	if s is Rainha: # antes do Guardião: ela é feita em cima dele
		_venceu_rainha()
		return
	if s is Guardiao:
		_venceu_guardiao()
		return
	if Mundo.regiao > 0:
		if Nivel.solta_coracao(heroi):
			_solta_coleta("coracao", s.global_position)
		_grava()
		return
	if Nivel.solta_coracao(heroi):
		_solta_coleta("coracao", s.global_position + Vector3(0.8, 0, 0.4))
	_solta_coleta("caco", s.global_position)


func _solta_coleta(tipo: String, p: Vector3) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = Mundo.no_chao(p.x, p.z) + Vector3(0, 0.9 if abismo == null else maxf(0.9, p.y - Mundo.altura(p.x, p.z)), 0)
	n.set_meta("tipo", tipo)
	n.set_meta("t", 0.0)
	var f := Forma.new()
	if tipo == "lasca":
		f.cil(0.0, 0.11, 0.2, Vector3(0, -0.1, 0), Color(1.0, 0.75, 0.25), Vector3.ZERO, Forma.BRILHO, 4)
		f.cil(0.11, 0.0, 0.3, Vector3(0, 0.15, 0), Color(1.0, 0.9, 0.5), Vector3.ZERO, Forma.BRILHO, 4)
	elif tipo == "caco":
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
		if t > 0.8 and (d.length() < 2.6 or caco or (n.get_meta("tipo") == "lasca" and d.length() < 7.0)): # o caco sempre vem até o herói
			n.global_position += d.normalized() * minf(dt * (4.0 + t * 6.0), d.length())
		if d.length() < 0.7 and t > 0.8:
			_coletas.erase(n)
			n.queue_free()
			if caco:
				_pegou_caco()
			elif n.get_meta("tipo") == "lasca":
				Melhoria.ganha(1)
				hud.ganhou()
				Som.toca("caco", -13.0, 1.5)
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
		_fala([["Pet", "Os três cacos! Eles estão apontando para o Círculo de Pedra, no fim do caminho."],
			["Pet", "Chegando lá, PULE e aperte ATACAR no ar. O golpe no chão fecha a Fenda!"]])
	_atualiza_objetivo()
	_grava()


func bateu_no_chao(p: Vector3) -> void:
	if fase == FECHAR and Vector2(p.x, p.z).distance_to(Mundo.CIRCULO) < 7.5:
		_fecha_fenda()
	if subida != null:
		subida.bateu(p)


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
			["Rainha do Tempo", "Alguém de outro universo, com %s? Venha, então. Tenho todo o tempo do mundo." % Classe.DADOS[heroi.quem]["minha"]],
			["Pet", "Ela viu a gente. E olhe: a Fenda virou um portal. Vamos entrar."]],
			func() -> void:
				_atualiza_objetivo()
				hud.avisa("Fim da primeira parte · entre no portal!", 5.0)))


func pode_forja() -> bool:
	if estado != "jogo" or heroi.vida <= 0 or not heroi.livre or not heroi.is_on_floor() or heroi.montaria != null or heroi.acao != "":
		return false
	for s in sombras:
		if is_instance_valid(s) and s.alerta():
			return false
	return true


func abre_forja() -> void:
	if not pode_forja():
		hud.avisa("A Forja só abre longe dos inimigos", 2.0)
		return
	estado = "forja"
	heroi.livre = false
	toque.solta_tudo()
	toque.visible = false
	hud.visible = false
	forja = Forja.new()
	forja.jogo = self
	hud.get_parent().add_child(forja)


func fechou_forja() -> void:
	estado = "jogo"
	heroi.livre = true
	forja = null
	hud.visible = true
	toque.visible = true
	Controle.limpa()


func heroi_caiu() -> void:
	Som.toca("derrota")
	Controle.limpa()
	hud.avisa("O tempo volta atrás...", 2.4)
	await get_tree().create_timer(2.3).timeout
	for s in sombras:
		if is_instance_valid(s) and s.alerta() and s.nome_chefe != "":
			s.recupera()
	var p := Vector3(0, 1.2, 11.0) if heroi.global_position.z < 5.0 else INICIO
	if Mundo.regiao == 1:
		p = INICIO_NORTE if heroi.global_position.z > 22.0 else (Mundo.no_chao(3, 20) if heroi.global_position.z > -40.0 else Mundo.no_chao(0, -45.5)) + Vector3(0, 0.3, 0)
	elif Mundo.regiao == 2:
		var z: float = heroi.global_position.z
		p = INICIO_VALE if z > 24.0 else Mundo.no_chao(-3, 18) if z > Vale.MURO_Z else Mundo.no_chao(0, -36) if z > -46.0 else Mundo.no_chao(0, -53)
		p.y += 0.3
	elif Mundo.regiao == 3:
		var z: float = heroi.global_position.z
		p = INICIO_DESERTO if z > 24.0 else Mundo.no_chao(-3, 18) if z > Deserto.PORTA_Z else Mundo.no_chao(0, -33) if z > -54.0 else Mundo.no_chao(0, -55.4)
		p.y += 0.3
	elif Mundo.regiao == 4:
		var z: float = heroi.global_position.z
		p = INICIO_FUTURO if z > 16.0 else Mundo.no_chao(0, 9) if z > -36.0 else Mundo.no_chao(0, -53.5)
		p.y += 0.3
	elif Mundo.regiao == 5:
		p = (Mundo.no_chao(0, -40.5) if heroi.global_position.y > 8.5 and heroi.global_position.z < -30.0 else Mundo.no_chao(0, 17)) + Vector3(0, 0.3, 0)
	elif heroi.global_position.z < -46.0:
		p = Mundo.no_chao(4.0, -39.0) + Vector3(0, 0.2, 0)
	if abismo != null:
		p = abismo.inicio()
		abismo.ar = 1.0
	if Chegada.tem() and heroi.global_position.z > 62.0:
		p = jornada.nasce()
	heroi.renasce(p)
	camera.encaixa()


# ------------------------------------------------------------------ cada quadro

func _unhandled_input(ev: InputEvent) -> void:
	if estado == "jogo" and not toque.ativo and ev is InputEventMouseButton and ev.is_pressed() and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (ev as InputEventMouseButton).position.distance_to(HUD.onde_forja(hud.size)) < 44.0:
		abre_forja()
		return
	if estado == "forja" and ev is InputEventKey and ev.is_pressed() and not ev.is_echo() and (ev as InputEventKey).physical_keycode in [KEY_F, KEY_ESCAPE] and forja != null:
		forja.fecha()
		return
	if estado == "cena" and ev.is_pressed() and not ev.is_echo() and cena != null:
		if (ev is InputEventMouseButton and hud.area_pular().grow(16.0).has_point((ev as InputEventMouseButton).position)) or (ev is InputEventKey and (ev as InputEventKey).keycode in [KEY_ESCAPE, KEY_ENTER]):
			cena.pula()
		return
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
			elif b.quem in ["cora", "pipo", "ziza", "lumi"] and d.length() < 11.0 and d.length() > 3.2:
				a = "acena"
			elif b.quem in ["cora", "liv", "pipo", "ziza", "lumi"]: # criança não para quieta
				a = "ri" if fmod(tempo_jogo + b.position.x * 3.0, 16.0) < 6.0 else ""
			elif d.length() > 6.0 and fmod(tempo_jogo * 0.8 + b.position.x, 21.0) < 8.0: # adulto conta um caso
				a = "conversa"
			if d.length() < 5.0:
				giro = atan2(-d.x, -d.z)
		b.rotation.y = lerp_angle(b.rotation.y, giro, 1.0 - exp(-5.0 * dt))
		b.anima(dt, 0.0, true, 0.0, a)
	if estado == "menu":
		var t: float = Time.get_ticks_msec() * 0.001
		var pe: Vector3 = Mundo.no_chao(0, -4.0)
		var olho: float = pe.y + (1.17 if menu.alta() else 0.9)
		camera.h_offset = 0.0 if menu.alta() else -menu.lado() * 4.33 / menu.size.y # a logo fica do lado esquerdo
		camera.look_at_from_position(Vector3(sin(t * 0.25) * 0.1, olho + 0.12, -0.4), Vector3(0, olho, -4.0))
		for b in _vitrine:
			b.anima(dt, 0.0, true, 0.0, "vitoria" if b.quem == menu.escolhido else "")
		return
	tempo_jogo += dt
	pegadas.anima(dt)
	_coleta(dt)
	perto_de = null
	if estado == "jogo" and heroi.vida > 0:
		var menor: float = 3.0
		for b in aldeoes: # fala com quem está mais perto, mas quem tem a missão vem primeiro
			var longe: float = heroi.global_position.distance_to(b.global_position)
			if heroi.montaria != null or b.get_meta("preso", false) or longe >= 3.0:
				continue
			if b == aldeoes[0] and meta().distance_to(b.position) < 0.1:
				longe = -1.0
			if longe < menor:
				menor = longe
				perto_de = b
		if perto_de != null and Controle.usou("falar"):
			_conversa_com(perto_de as Boneco)
	jornada.anima(dt)
	_ameaca(dt)
	if estado == "jogo" and _dica_cam >= 0.0:
		_dica_cam += dt
		if _dica_cam > 3.0:
			_dica_cam = -1.0
			if not Save.le("dica_camera", false):
				Save.grava("dica_camera", true)
				hud.avisa("Arraste do lado direito para girar. Dois toques ali: olhar para o objetivo" if toque.ativo else "Z e C giram a câmera. X olha para o objetivo", 7.0)
	if estado == "jogo" and Controle.usou("olhar"):
		camera.olha_objetivo()
	if estado == "jogo" and Controle.usou("forja"):
		abre_forja()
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
	elif Mundo.regiao == 2:
		_vale(dt)
		if chefe.alerta():
			Som.lugar("musica_vale", "musica_rex")
	elif Mundo.regiao == 3:
		imperio.anima(dt)
		if is_instance_valid(chefe) and chefe.alerta():
			Som.lugar("musica_deserto", "musica_naja")
	elif Mundo.regiao == 4:
		_flocos.global_position = camera.global_position - camera.global_basis.z * 9.0 - Vector3(0, 1, 0)
		amanha.anima(dt)
		if is_instance_valid(chefe) and chefe.alerta():
			Som.lugar("musica_futuro", "musica_guardiao")
	elif Mundo.regiao == 5:
		_flocos.global_position = camera.global_position - camera.global_basis.z * 9.0 - Vector3(0, 1, 0)
		subida.anima(dt)
		if is_instance_valid(chefe) and chefe.alerta():
			Som.lugar("musica_torre", "musica_rainha")
	elif Mundo.regiao == 6:
		abismo.anima(dt)
		if is_instance_valid(chefe) and chefe.alerta():
			Som.lugar("musica_mar", "musica_kraken")
	elif Mundo.regiao == 7:
		abismo.anima(dt)
	if estado == "jogo" and heroi.livre and heroi.vida > 0 and heroi.montaria == null:
		var ir: String = mundo.portal_em(heroi.global_position)
		if ir != "":
			viaja(ir, true)
	Som.tensao_alvo = 1.0 if briga else 0.0
	if fase == FECHAR and Vector2(heroi.global_position.x, heroi.global_position.z).distance_to(Mundo.CIRCULO) < 9.0:
		_dica_golpe -= dt
		if _dica_golpe <= 0.0 and estado == "jogo":
			_dica_golpe = 6.0
			hud.avisa("PULE e aperte ATACAR no ar!", 4.0)


var _perigo_t: float = 8.0


## A Fenda rasga o chão perto do herói enquanto ele explora. Nas aldeias e nas arenas, não.
func _ameaca(dt: float) -> void:
	if abismo != null or Mundo.salvo or estado != "jogo" or not heroi.livre or heroi.vida <= 0 or heroi.montaria != null or (Controle.robo and arg("robo") == ""):
		return
	var p: Vector3 = heroi.global_position
	var solto: bool = (p.z < -4.0 and fase >= CACAR) if Mundo.regiao == 0 else p.z < 15.0 or (Chegada.tem() and jornada.na_trilha() and p.z > 66.0)
	if not solto or Vector2(p.x, p.z).distance_to(Mundo.CIRCULO) < 20.0 or not heroi.is_on_floor():
		return
	_perigo_t -= dt
	if _perigo_t > 0.0:
		return
	_perigo_t = Nivel.ameaca()
	for i in 2 + Nivel.n * 2:
		var q: Vector3 = p + heroi.velocity * Vector3(1, 0, 1) * (1.0 if i > 0 else 0.35)
		if i > 1:
			q += Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))
		var y: float = Mundo.altura(q.x, q.z)
		if y < -0.5 or absf(y - p.y) > 2.0: # nada de abismo nem de telhado
			continue
		if Mundo.regiao == 2:
			Pedregulho.cai(self, q.x, q.z, i * 0.3)
		else:
			Perigo.nasce(self, q, Perigo.da_epoca(), i * 0.3, 1.25)


# ------------------------------------------------------------------ fotos para conferir

func _mostra_cena() -> void:
	if arg("cena") == "rex" and _muro != null:
		_quebra_muro()
	elif arg("cena") == "naja" and imperio != null and imperio.fechada():
		imperio.acesos = 3
		imperio._abre_porta()
	elif arg("cena") == "rainha" and subida != null and chefe != null:
		subida._entrada()
	elif arg("cena") == "ceu" and subida != null:
		chefe.visible = false
		subida._ceu_abre()
	elif arg("cena") == "fim" and subida != null and chefe != null:
		chefe.global_position = (chefe as Rainha).casa
		chefe.estado = "vencida"
		_venceu_rainha()


func _foto() -> void:
	var quando: int = int(arg("quadros")) if arg("quadros") != "" else 60
	if arg("nivel") != "": # foto com equipamento melhorado: nivel=armadura,arma,golpes,lascas,engrenagens
		var nv: PackedStringArray = arg("nivel").split(",")
		for i in 5:
			Save.grava(["nivel_armadura", "nivel_arma", "nivel_golpes", "lascas", "engrenagens"][i], int(nv[i]))
		heroi.equipa()
		heroi.vida = heroi.vida_max()
	if arg("etapa") != "": # foto de uma etapa da Jornada
		jornada.etapa = int(arg("etapa"))
		if jornada.etapa == Jornada.COLETA:
			jornada._monta_coisas()
		elif jornada.etapa == Jornada.CAPITAO:
			jornada._chama_capitao()
		_atualiza_objetivo()
	Subida.viu = arg("chefe") != "" # foto de golpe: pula a entrada da Rainha
	if arg("pos") != "": # pos=x,y,z,giro
		var v: PackedStringArray = arg("pos").split(",")
		heroi.global_position = Vector3(float(v[0]), float(v[1]), float(v[2]))
		camera.giro = deg_to_rad(float(v[3]))
		heroi.olha(Vector3.FORWARD.rotated(Vector3.UP, camera.giro))
		if arg("inclina") != "":
			camera.inclina = float(arg("inclina"))
		camera.encaixa()
	for i in quando:
		await get_tree().physics_frame
		if arg("chefe") != "" and i == quando - int(arg("ha")): # foto do chefe num golpe
			chefe._muda(arg("chefe"))
		if arg("cena") != "" and i == 2: # foto de cena: cena=rex ou cena=naja
			_mostra_cena()
		if arg("anda") != "" and i > quando - int(arg("anda")):
			Controle.mover_toque = Vector2(0.25, -1).normalized()
		if arg("voa") != "" and i > 5:
			if arg("voa") == "2": # batendo asas para subir
				Controle.aperta("pular")
			heroi.acao = "voa"
			heroi.folego = 2.0
			heroi.velocity = heroi.frente() * 5.0 + Vector3(0, 0.6, 0)
		_quadro(1.0 / 60.0)
		if arg("forja") != "" and i == quando - 40:
			estado = "jogo"
			abre_forja()
		if arg("capitao") != "" and i == quando - int(arg("ha")):
			jornada.capitao._muda(arg("capitao"))
		if arg("carga") != "": # foto de especial
			Heroi.carga = 1.0
		if arg("faz") != "" and i == quando - (int(arg("antes")) if arg("antes") != "" else 14):
			for a: String in arg("faz").split("+"):
				Controle.aperta(a)
	if arg("sopet") != "":
		pet.visible = false
		if hud.falando():
			hud.falas.clear()
		estado = "jogo"
	if arg("limpo") != "": # foto de capa, sem painel
		hud.visible = false
		toque.visible = false
	RenderingServer.render_loop_enabled = true
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	print("DESENHO chamadas ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triângulos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	if arg("cam") != "": # foto livre: cam=x,y,z,ax,ay,az,campo
		var q: PackedStringArray = arg("cam").split(",")
		var k3 := Camera3D.new()
		add_child(k3)
		k3.global_position = Vector3(float(q[0]), float(q[1]), float(q[2]))
		k3.look_at(Vector3(float(q[3]), float(q[4]), float(q[5])))
		k3.fov = float(q[6])
		k3.make_current()
		for z in 3:
			await get_tree().process_frame
	if arg("livre") != "":
		chefe._fera.feitico(0.0)
	if arg("perto") != "": # retrato do chefe: perto=osso,x,y,z,dx,dy,dz,campo (medidas do corpo em repouso)
		var q: PackedStringArray = arg("perto").split(",")
		var esq: Skeleton3D = chefe.find_children("*", "Skeleton3D", true, false)[0]
		var o: int = esq.find_bone(q[0])
		var xf: Transform3D = esq.global_transform * esq.get_bone_global_pose(o) * esq.get_bone_global_rest(o).affine_inverse()
		var a := Vector3(float(q[1]), float(q[2]), float(q[3]))
		var k3 := Camera3D.new()
		add_child(k3)
		k3.near = 0.02
		k3.global_position = xf * (a + Vector3(float(q[4]), float(q[5]), float(q[6])))
		k3.look_at(xf * a)
		k3.fov = float(q[7])
		k3.make_current()
		for z in 3:
			await get_tree().process_frame
	if arg("eu") != "": # retrato do herói: eu=dist,altura,lado,campo,altura do alvo
		var q: PackedStringArray = arg("eu").split(",")
		var fr: Vector3 = heroi.frente()
		var k3 := Camera3D.new()
		add_child(k3)
		k3.near = 0.05
		k3.global_position = heroi.global_position + fr * float(q[0]) + Vector3(0, float(q[1]), 0) + fr.cross(Vector3.UP) * float(q[2])
		k3.look_at(heroi.global_position + Vector3(0, float(q[4]), 0))
		k3.fov = float(q[3])
		k3.make_current()
		for z in 3:
			await get_tree().process_frame
	if arg("frente") != "": # frente=dist,altura,lado,campo
		var q: PackedStringArray = arg("frente").split(",")
		var b: Node3D = chefe if chefe != null and arg("bicho") == "" else null
		if arg("bicho") == "2":
			b = jornada.capitao
		elif arg("bicho") == "3":
			for s in sombras:
				if s is Mumia and (s as Mumia).chacal:
					b = s
		for s in sombras: # bicho=Lanterneiro
			if is_instance_valid(s) and (s.get_script() as GDScript).get_global_name() == arg("bicho") and (b == null or s.global_position.distance_to(heroi.global_position) < b.global_position.distance_to(heroi.global_position)):
				b = s
		if b == null:
			for s in sombras:
				if is_instance_valid(s) and (b == null or s.global_position.distance_to(heroi.global_position) < b.global_position.distance_to(heroi.global_position)):
					b = s
		var fr: Vector3 = (b as Sombra).frente()
		var k3 := Camera3D.new()
		add_child(k3)
		k3.global_position = b.global_position + fr * float(q[0]) + Vector3(0, float(q[1]), 0) + fr.cross(Vector3.UP) * float(q[2])
		k3.look_at(b.global_position + Vector3(0, float(q[1]) * (float(q[4]) if q.size() > 4 else 0.85), 0))
		k3.fov = float(q[3])
		k3.make_current()
		for z in 3:
			await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(arg("foto"))
	get_tree().quit()
