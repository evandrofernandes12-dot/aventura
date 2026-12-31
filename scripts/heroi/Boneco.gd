class_name Boneco
extends Node3D
## Pessoa com esqueleto: corpo, roupa e rosto vêm de assets/pessoas (feitos em ferramentas/pessoas) e o andar,
## o correr e o conversar são de gente de verdade (captura de movimento). Frente = -Z. As poses de golpe são
## ângulos em graus por articulação, e cada articulação persegue a pose com suavidade (nada "pula").

const LATAO := Color(0.86, 0.62, 0.26)
const ACO := Color(0.74, 0.78, 0.85)
const FERRO := Color(0.36, 0.33, 0.36) # metal da Rainha
const VIOLETA := Color(0.62, 0.32, 1.0)

const VISUAIS: Dictionary = {
	"valete": {"penteado": "", "heroi": true, "asa": Color(0.12, 0.8, 1.0)},
	"mago": {"penteado": "", "heroi": true, "asa": Color(0.2, 0.95, 0.55)},
	"trovao": {"penteado": "", "heroi": true, "asa": Color(1.0, 0.99, 0.96)},
	"flamejante": {"penteado": "", "heroi": true, "asa": Color(1.0, 0.45, 0.06)},
	"odila": {"pele": Color(0.72, 0.5, 0.36), "cabelo": Color(0.86, 0.86, 0.9), "penteado": "idosa", "roupa": Color(0.36, 0.2, 0.46),
		"manga": Color(0.36, 0.2, 0.46), "calca": Color(0.3, 0.2, 0.3), "bota": Color(0.25, 0.16, 0.14), "olho": Color(0.3, 0.35, 0.5),
		"cilios": true, "saia": Color(0.42, 0.25, 0.52), "avental": Color(0.88, 0.8, 0.62), "oculos": true, "tamanho": 0.92},
	"bento": {"pele": Color(0.42, 0.26, 0.17), "cabelo": Color(0.2, 0.18, 0.18), "penteado": "gorro", "roupa": Color(0.9, 0.86, 0.75),
		"manga": Color(0.2, 0.42, 0.5), "calca": Color(0.25, 0.32, 0.38), "bota": Color(0.85, 0.62, 0.15), "olho": Color(0.25, 0.14, 0.08),
		"barba": true, "avental": Color(0.2, 0.42, 0.5), "tamanho": 1.08, "detalhe": Color(0.75, 0.25, 0.18)},
	"cora": {"pele": Color(0.85, 0.67, 0.55), "cabelo": Color(0.78, 0.33, 0.13), "penteado": "marias", "roupa": Color(0.32, 0.62, 0.42),
		"manga": Color(0.95, 0.9, 0.78), "calca": Color(0.55, 0.38, 0.28), "bota": Color(0.5, 0.27, 0.16), "olho": Color(0.2, 0.5, 0.25),
		"cilios": true, "saia": Color(0.32, 0.62, 0.42), "tamanho": 0.74, "sardas": true},
	"astrid": {"pele": Color(0.86, 0.66, 0.54), "cabelo": Color(0.92, 0.7, 0.32), "penteado": "elmo", "roupa": Color(0.2, 0.42, 0.62),
		"manga": Color(0.88, 0.84, 0.76), "calca": Color(0.36, 0.3, 0.32), "bota": Color(0.45, 0.3, 0.2), "olho": Color(0.2, 0.5, 0.75),
		"cilios": true, "pele_animal": true, "tamanho": 1.04},
	"ulfo": {"pele": Color(0.82, 0.58, 0.46), "cabelo": Color(0.8, 0.32, 0.12), "penteado": "elmo", "roupa": Color(0.5, 0.2, 0.18),
		"manga": Color(0.62, 0.5, 0.38), "calca": Color(0.3, 0.32, 0.4), "bota": Color(0.36, 0.24, 0.17), "olho": Color(0.25, 0.4, 0.25),
		"barba": true, "pele_animal": true, "avental": Color(0.42, 0.28, 0.18), "tamanho": 1.16},
	"liv": {"pele": Color(0.9, 0.7, 0.58), "cabelo": Color(0.95, 0.85, 0.6), "penteado": "marias", "roupa": Color(0.62, 0.3, 0.55),
		"manga": Color(0.93, 0.9, 0.84), "calca": Color(0.4, 0.32, 0.36), "bota": Color(0.5, 0.34, 0.24), "olho": Color(0.35, 0.55, 0.8),
		"cilios": true, "saia": Color(0.62, 0.3, 0.55), "tamanho": 0.74, "sardas": true, "pele_animal": true},
	"kira": {"pele": Color(0.55, 0.35, 0.23), "cabelo": Color(0.72, 0.2, 0.1), "penteado": "selvagem", "roupa": Color(0.88, 0.55, 0.2),
		"manga": Color(0.55, 0.35, 0.23), "calca": Color(0.48, 0.3, 0.2), "bota": Color(0.75, 0.6, 0.42), "olho": Color(0.2, 0.55, 0.3),
		"cilios": true, "pele_animal": true, "saia": Color(0.88, 0.55, 0.2), "tamanho": 1.05},
	"grum": {"pele": Color(0.72, 0.5, 0.36), "cabelo": Color(0.2, 0.13, 0.1), "penteado": "selvagem", "roupa": Color(0.35, 0.5, 0.3),
		"manga": Color(0.72, 0.5, 0.36), "calca": Color(0.42, 0.28, 0.2), "bota": Color(0.6, 0.45, 0.3), "olho": Color(0.3, 0.18, 0.1),
		"barba": true, "avental": Color(0.82, 0.66, 0.42), "tamanho": 1.18},
	"pipo": {"pele": Color(0.42, 0.26, 0.17), "cabelo": Color(0.1, 0.08, 0.09), "penteado": "selvagem", "roupa": Color(0.3, 0.68, 0.7),
		"manga": Color(0.42, 0.26, 0.17), "calca": Color(0.8, 0.62, 0.32), "bota": Color(0.42, 0.26, 0.17), "olho": Color(0.35, 0.2, 0.08),
		"tamanho": 0.72, "sardas": true},
	"zahra": {"pele": Color(0.45, 0.28, 0.18), "cabelo": Color(0.07, 0.05, 0.08), "penteado": "egipcio", "roupa": Color(0.95, 0.92, 0.84),
		"manga": Color(0.45, 0.28, 0.18), "calca": Color(0.9, 0.84, 0.72), "bota": Color(0.8, 0.58, 0.24), "olho": Color(0.12, 0.5, 0.48),
		"cilios": true, "saia": Color(0.95, 0.92, 0.84), "avental": Color(0.08, 0.6, 0.62), "tamanho": 1.06},
	"habib": {"pele": Color(0.66, 0.45, 0.3), "cabelo": Color(0.16, 0.1, 0.09), "penteado": "turbante", "roupa": Color(0.52, 0.2, 0.42),
		"manga": Color(0.95, 0.88, 0.7), "calca": Color(0.85, 0.75, 0.55), "bota": Color(0.45, 0.24, 0.14), "olho": Color(0.3, 0.18, 0.08),
		"barba": true, "avental": Color(0.95, 0.66, 0.2), "tamanho": 1.12, "detalhe": Color(0.9, 0.34, 0.24)},
	"ziza": {"pele": Color(0.5, 0.32, 0.2), "cabelo": Color(0.09, 0.06, 0.08), "penteado": "egipcio", "roupa": Color(0.95, 0.5, 0.25),
		"manga": Color(0.5, 0.32, 0.2), "calca": Color(0.95, 0.85, 0.62), "bota": Color(0.7, 0.48, 0.24), "olho": Color(0.4, 0.25, 0.1),
		"cilios": true, "saia": Color(0.95, 0.5, 0.25), "tamanho": 0.72},
	"iris": {"pele": Color(0.62, 0.42, 0.3), "cabelo": Color(0.1, 0.5, 0.95), "penteado": "neon", "roupa": Color(0.95, 0.95, 1.0),
		"manga": Color(0.95, 0.95, 1.0), "calca": Color(0.3, 0.24, 0.5), "bota": Color(1.0, 0.35, 0.65), "olho": Color(0.5, 0.25, 0.8),
		"cilios": true, "avental": Color(1.0, 0.35, 0.65), "tamanho": 1.05, "detalhe": Color(0.2, 0.92, 1.0)},
	"zeca": {"pele": Color(0.86, 0.9, 0.98), "cabelo": Color(0.4, 0.42, 0.55), "penteado": "robo", "roupa": Color(0.3, 0.62, 0.72),
		"manga": Color(0.7, 0.74, 0.84), "calca": Color(0.42, 0.44, 0.56), "bota": Color(0.3, 0.3, 0.42), "olho": Color(0.1, 0.8, 0.95),
		"avental": Color(1.0, 0.96, 0.9), "tamanho": 1.14, "detalhe": Color(1.0, 0.7, 0.2)},
	"lumi": {"pele": Color(0.9, 0.72, 0.62), "cabelo": Color(1.0, 0.45, 0.75), "penteado": "neon", "roupa": Color(1.0, 0.82, 0.25),
		"manga": Color(0.95, 0.95, 1.0), "calca": Color(0.25, 0.6, 0.75), "bota": Color(0.95, 0.95, 1.0), "olho": Color(0.2, 0.6, 0.5),
		"cilios": true, "sardas": true, "saia": Color(1.0, 0.82, 0.25), "tamanho": 0.72, "detalhe": Color(1.0, 0.82, 0.25)},
	"rainha": {"pele": Color(0.74, 0.72, 0.78), "cabelo": Color(0.06, 0.05, 0.08), "penteado": "rainha", "roupa": Color(0.06, 0.045, 0.085),
		"manga": Color(0.075, 0.055, 0.1), "calca": Color(0.05, 0.04, 0.07), "bota": Color(0.1, 0.09, 0.1), "olho": Color(0.75, 0.3, 1.0),
		"cilios": true, "brava": true, "vestido": Color(0.06, 0.045, 0.085), "detalhe": Color(0.2, 0.02, 0.05), "tamanho": 1.75},
	"aurora": {"pele": Color(0.72, 0.5, 0.36), "cabelo": Color(0.93, 0.93, 1.0), "penteado": "idosa", "roupa": Color(0.62, 0.42, 0.78),
		"manga": Color(0.62, 0.42, 0.78), "calca": Color(0.4, 0.28, 0.5), "bota": Color(0.4, 0.26, 0.2), "olho": Color(0.45, 0.3, 0.6),
		"cilios": true, "vestido": Color(0.62, 0.42, 0.78), "detalhe": Color(0.95, 0.8, 0.45), "tamanho": 0.94},
}

var visual: Dictionary
var quem: String
var giro := Node3D.new()   # gira o corpo inteiro no rolamento
var j: Dictionary = {}     # articulações
var alto: float = 0.9      # altura do quadril
var _esq: Skeleton3D
var _osso: Dictionary = {} # nome -> número do osso
var _rosto: Array[MeshInstance3D] = [] # malhas com as expressões
var _costas := Node3D.new() # onde vão capa, asas e aljava
var _topo := Node3D.new()   # onde vão chapéu, gorro e coroa
var _punho: Dictionary = {} # empunhadura de cada mão
var _garra: Dictionary = {"E": 0.0, "D": 0.0} # mão fechada
var _boca: float = 0.0
var _planta: float = 1.0 # 1 = pés no chão
var _duro: float = 14.0
var _gesto: float = randf_range(3.0, 9.0) # próximo gesto de quem está parado
var _olha := Vector2.ZERO
var _olha_quer := Vector2.ZERO
static var _tecido: StandardMaterial3D
static var _dados: Dictionary = {} # medidas dos esqueletos
static var _mov: Dictionary = {}   # clipes: nome -> {junta: Array[Quaternion]}
var espada: Node3D # o que carrega na mão: bastão do Valete ou cetro da Rainha
var cetro: bool = false # segura sempre em pé
var lado: float = 1.0 # mão que ataca: 1 = direita, -1 = esquerda
var _pedra: Node3D # cristal do cetro
var escudo_luz: MeshInstance3D
var _asas: Array[Node3D] = []
var _pontas: Array[Node3D] = []
var _asa_abre: float = 0.0
var _bate: float = 0.0 # onde está a batida das asas
var _pose: Dictionary = {} # ângulos atuais
var _panos: Array[Array] = []
var _pisca: float = 2.0
var _fase: float = 0.0
var _tempo: float = randf() * 9.0
var _pouso: float = 0.0
var _no_chao: bool = true
var _quadril_y: float = 0.0
var _malhas: Array[MeshInstance3D] = []
signal pisou
var olhar: Variant = null # ponto do mundo que ele encara (inimigo perto); null = olha em volta
var sopra := Vector3.ZERO # força a mais no cabelo e no casaco durante os poderes
var _fio: ShaderMaterial
var _traje: ShaderMaterial
var _molas: Array[Vector3] = [] # meio do cabelo, ponta do cabelo e barra do casaco: posição e rapidez
var _gira_v: Dictionary = {} # rapidez de giro de cada junta, para o corpo ter embalo
var _yaw: float = 0.0
var _yaw_v: float = 0.0
var _vel0: float = 0.0
var _arranca: float = 0.0
var _cansa: float = 0.0
var _resp: float = 0.0
var _alerta: float = 0.0
var _quieto: float = 0.0
var _mania: float = -1.0 # gesto só dele quando está à toa: 0..1
var _luz_mao: Node3D


func monta(id: String) -> void:
	quem = id
	visual = VISUAIS[id]
	scale = Vector3.ONE * float(visual.get("tamanho", 1.0))
	_carrega()
	var o: Dictionary = _dados[id]
	alto = o["quadril"].y
	giro.position.y = alto
	add_child(giro)
	_junta("quadril", giro, Vector3.ZERO)
	_junta("tronco", j["quadril"], o["tronco"])
	_junta("peito", j["tronco"], o["peito"])
	_junta("pescoco", j["peito"], o["pescoco"])
	_junta("cabeca", j["pescoco"], o["cabeca"])
	for l: String in ["E", "D"]:
		_junta("braco" + l, j["peito"], o["ombro" + l] + o["braco" + l])
		_junta("ante" + l, j["braco" + l], o["ante" + l])
		_junta("mao" + l, j["ante" + l], o["mao" + l])
		_junta("coxa" + l, j["quadril"], o["coxa" + l])
		_junta("canela" + l, j["coxa" + l], o["canela" + l])
		_junta("pe" + l, j["canela" + l], o["pe" + l])
		var p := Node3D.new()
		p.position = Vector3(0, -0.085, -0.012)
		(j["mao" + l] as Node3D).add_child(p)
		_punho[l] = p
	_costas.position = Vector3(0, (o["ombroD"] + o["bracoD"]).y - 0.4, -0.005)
	(j["peito"] as Node3D).add_child(_costas)
	_topo.position = CABECA
	_topo.scale = Vector3.ONE * 0.385
	(j["cabeca"] as Node3D).add_child(_topo)
	_veste_corpo(id, o)
	_enfeites()
	if visual.has("heroi"):
		_equipa()
	elif quem == "rainha":
		_faz_cetro()
	for n in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(n as MeshInstance3D)


func _junta(nome: String, pai: Node3D, pos: Vector3) -> void:
	var n := Node3D.new()
	n.name = nome
	n.position = pos
	pai.add_child(n)
	j[nome] = n
	_pose[nome] = Quaternion.IDENTITY


# ------------------------------------------------------------------ modelo

const PASTA := "res://assets/pessoas/"
const CABECA := Vector3(0, 0.085, -0.012) # meio da cabeça, a partir do osso
const MIOLO: Array[String] = ["quadril", "tronco", "cabeca", "bracoE", "bracoD", "anteE", "anteD", "maoE", "maoD", "coxaE", "coxaD", "canelaE", "canelaD", "peE", "peD"]


## Lê uma vez só as medidas dos esqueletos e os movimentos capturados.
static func _carrega() -> void:
	if not _dados.is_empty():
		return
	var d: Dictionary = (load(PASTA + "ossos.json") as JSON).data
	for nome: String in d:
		var o: Dictionary = {}
		for osso: String in d[nome]:
			var v: Array = d[nome][osso]
			o[osso] = Vector3(v[0], v[1], v[2])
		_dados[nome] = o
	d = (load(PASTA + "movimentos.json") as JSON).data
	for nome: String in d:
		var c: Dictionary = {"passada": float(d[nome].get("passada", 0.0)), "fps": float(d[nome].get("fps", 0.0))}
		for junta: String in d[nome]["q"]:
			var qs: Array[Quaternion] = []
			for v: Array in d[nome]["q"][junta]:
				qs.append(_graus(Vector3(v[0], v[1], v[2])))
			c[junta] = qs
			c["n"] = qs.size()
		_mov[nome] = c


static func _graus(v: Vector3) -> Quaternion:
	return Quaternion.from_euler(v * (PI / 180.0))


## Pose de um clipe na posição `x` (em quadros, dá a volta no fim).
static func _clipe(c: Dictionary, junta: String, x: float) -> Quaternion:
	var qs: Array = c[junta]
	var i: int = int(floorf(x))
	return (qs[posmod(i, qs.size())] as Quaternion).slerp(qs[posmod(i + 1, qs.size())], x - i)


func _veste_corpo(arq: String, o: Dictionary) -> void:
	var cena: Node3D = (load(PASTA + arq + ".glb") as PackedScene).instantiate()
	cena.position.y = -alto
	giro.add_child(cena)
	_esq = cena.find_children("*", "Skeleton3D", true, false)[0]
	for osso: String in o:
		var n: int = _esq.find_bone(osso)
		_osso[osso] = n
		_esq.set_bone_pose(n, Transform3D(Basis.IDENTITY, o[osso]))
	_esq.set_bone_pose_scale(_osso["cabeca"], Vector3.ONE * (1.14 if arq in ["valete", "mago"] else 1.08)) # lê melhor na tela pequena
	(j["cabeca"] as Node3D).scale = Vector3.ONE * (1.14 if arq in ["valete", "mago"] else 1.08)
	var pano := StandardMaterial3D.new()
	pano.albedo_texture = load(PASTA + arq + "_corpo.webp")
	pano.albedo_color = Color(0.88, 0.88, 0.88) # a luz do jogo é forte: pele clara não estoura
	pano.roughness = 0.82
	pano.metallic_specular = 0.35
	if visual.has("heroi"): # neon, raio, brasa e runas do traje acendem
		_traje = ShaderMaterial.new()
		_traje.shader = load("res://assets/shaders/traje.gdshader")
		for n: Array in [["tinta", "corpo"], ["luz", "luz"], ["relevo", "relevo"], ["metal", "metal"]]:
			_traje.set_shader_parameter(n[0], load(PASTA + arq + "_" + n[1] + ".webp"))
	_fio = ShaderMaterial.new()
	_fio.shader = load("res://assets/shaders/fio.gdshader")
	_fio.set_shader_parameter("tinta", load(PASTA + arq + "_cabelo.webp"))
	_fio.set_shader_parameter("solto", 0.35 if arq in ["valete", "mago"] else 1.0)
	for n in cena.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.material_override = _fio if String(mi.name) == "cabelo" else _traje if _traje != null and String(mi.name) == "corpo" else pano
		if mi.get_blend_shape_count() > 0:
			_rosto.append(mi)


## O que não veio no modelo: gorro, turbante, tiara, coroa, gola da Rainha.
func _enfeites() -> void:
	var f := Forma.new()
	var cor: Color = visual.get("detalhe", LATAO)
	match String(visual["penteado"]):
		"gorro":
			f.bola(0.3, Vector3(0, 0.1, 0.035), cor, Vector3(0.93, 0.93, 1.1))
			f.anel(0.235, 0.32, Vector3(0, 0.13, 0.015), cor.lightened(0.15), Vector3(-10, 0, 0))
			f.bola(0.07, Vector3(0, 0.39, 0.05), Color(0.95, 0.92, 0.85))
			f.no(_topo)
		"turbante":
			f.bola(0.3, Vector3(0, 0.1, 0.04), cor, Vector3(1.0, 0.95, 1.1))
			for i in 4: # voltas do pano
				f.anel(0.2 - 0.025 * i, 0.345 - 0.03 * i, Vector3(0, 0.17 + 0.065 * i, 0.02), cor.lightened(0.12 * (i % 2)), Vector3(-10 + 7 * i, 0, 9 * (1 if i % 2 == 0 else -1)))
			f.bola(0.05, Vector3(0, 0.22, -0.32), Color(0.1, 0.75, 0.7), Vector3(1, 1.2, 0.6))
			f.osso(Vector3(0, 0.26, -0.31), Vector3(0.03, 0.52, -0.25), 0.035, 0.01, Color(0.98, 0.95, 0.85))
			f.no(_topo)
		"egipcio":
			f.anel(0.255, 0.285, Vector3(0, 0.05, 0.02), LATAO, Vector3(-8, 0, 0), Forma.METAL)
			f.bola(0.045, Vector3(0, 0.095, -0.265), Color(0.1, 0.75, 0.7), Vector3(0.8, 1.3, 0.6))
			f.no(_topo)
		"rainha":
			for i in 9:
				var a: float = TAU * i / 9.0 - PI * 0.5
				var d := Vector3(cos(a), 0, sin(a))
				var sobe: float = 0.42 if i == 0 else 0.3 if i % 2 == 0 else 0.2
				f.osso(Vector3(0, 0.12, 0.03) + d * 0.29, Vector3(0, 0.12 + sobe, 0.03) + d * 0.37, 0.045, 0.006, FERRO, Forma.METAL)
			f.anel(0.26, 0.33, Vector3(0, 0.12, 0.03), FERRO, Vector3.ZERO, Forma.METAL)
			f.bola(0.045, Vector3(0, 0.17, -0.3), VIOLETA.lightened(0.3), Vector3(0.8, 1.3, 0.6), Vector3.ZERO, Forma.BRILHO)
			f.no(_topo)
			f = Forma.new() # gola alta em leque e um relógio sem ponteiros no peito
			for i in 11:
				var a: float = -1.35 + 2.7 * i / 10.0
				var pe := Vector3(sin(a) * 0.13, 0.4, 0.0 + cos(a) * 0.1)
				f.osso(pe, pe + Vector3(sin(a) * 0.17, 0.3, cos(a) * 0.13), 0.042, 0.01, VIOLETA.lerp(cor, 0.5 * (i % 2)))
			for sx: float in [-1.0, 1.0]:
				f.bola(0.085, Vector3(sx * 0.17, 0.425, 0), FERRO, Vector3(1.1, 0.6, 1.1), Vector3(0, 0, sx * -18), Forma.METAL)
				f.osso(Vector3(sx * 0.18, 0.45, 0), Vector3(sx * 0.33, 0.6, 0.02), 0.04, 0.006, FERRO, Forma.METAL)
			f.cil(0.06, 0.06, 0.03, Vector3(0, 0.27, -0.125), FERRO, Vector3(76, 0, 0), Forma.METAL, 20)
			f.cil(0.03, 0.03, 0.036, Vector3(0, 0.27, -0.128), Color(0.4, 0.05, 0.6), Vector3(76, 0, 0), Forma.BRILHO, 20)
			f.no(_costas)


func _equipa() -> void:
	Multi.equipa(self)
	for sx: float in [-1.0, 1.0]: # Asas do Vento: cada herói com a sua cor, só aparecem voando
		_faz_asa(sx)
	var cor: Color = Classe.cor(quem)
	var f := Forma.new() # escudo de luz do bracelete
	f.cil(0.42, 0.42, 0.02, Vector3.ZERO, cor, Vector3(90, 0, 0), Forma.BRILHO, 6)
	f.anel(0.36, 0.44, Vector3.ZERO, Color(0.8, 0.97, 1.0), Vector3(90, 0, 0), Forma.BRILHO)
	escudo_luz = f.no(j["anteE"], false)
	escudo_luz.position = Vector3(-0.02, -0.2, -0.16)
	escudo_luz.transparency = 0.45
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(cor, 0.45)
	escudo_luz.material_override = m
	escudo_luz.scale = Vector3.ONE * 0.01


## Cetro da Rainha: o ponteiro grande que ela arrancou do relógio. Atrás dela flutua o mostrador, vazio.
var mostrador: Node3D


func _faz_cetro() -> void:
	espada = Node3D.new()
	espada.rotation_degrees.x = -90.0
	(_punho["D"] as Node3D).add_child(espada)
	var f := Forma.new()
	f.osso(Vector3(0, -0.62, 0), Vector3(0, 0.8, 0), 0.022, 0.026, FERRO, Forma.METAL)
	f.anel(0.09, 0.13, Vector3(0, 0.93, 0), FERRO, Vector3(90, 0, 0), Forma.METAL)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.02, 1.06, 0), Vector3(sx * 0.13, 1.15, 0), 0.03, 0.02, FERRO, Forma.METAL)
		f.osso(Vector3(sx * 0.13, 1.15, 0), Vector3(0, 1.48, 0), 0.03, 0.006, FERRO, Forma.METAL)
	f.no(espada)
	_pedra = Node3D.new()
	_pedra.position = Vector3(0, 0.93, 0)
	espada.add_child(_pedra)
	f = Forma.new()
	f.bola(0.075, Vector3.ZERO, Color(0.42, 0.06, 0.62), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.no(_pedra, false)
	mostrador = Node3D.new()
	mostrador.position = Vector3(0, 0.62, 0.42)
	_costas.add_child(mostrador)
	f = Forma.new()
	f.anel(0.74, 0.8, Vector3.ZERO, FERRO, Vector3(90, 0, 0), Forma.METAL)
	f.anel(0.56, 0.585, Vector3.ZERO, Color(0.35, 0.06, 0.5), Vector3(90, 0, 0), Forma.BRILHO)
	for i in 12:
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.05, 0.16 if i % 3 == 0 else 0.09, 0.03), Vector3(sin(a), cos(a), 0) * 0.67, Color(0.55, 0.16, 0.75), Vector3(0, 0, -rad_to_deg(a)), 0.0, Forma.BRILHO)
		f.cil(0.035, 0.0, 0.2 if i % 3 == 0 else 0.11, Vector3(sin(a), cos(a), 0) * 0.87, FERRO, Vector3(0, 0, -rad_to_deg(a)), Forma.METAL, 5)
	f.no(mostrador, false)
	_pano(Vector3(0, 0.43, 0.1), 0.36, 0.95, 1.25, visual["detalhe"])
	cetro = true


## Asa de anjo: braço com penas curtas em camadas e a ponta com as penas compridas em leque.
func _faz_asa(sx: float) -> void:
	var asa := Node3D.new()
	asa.position = Vector3(sx * 0.09, 0.37, 0.19)
	_costas.add_child(asa)
	var ponta := Node3D.new()
	ponta.position = Vector3(sx * 0.62, 0.3, 0.05)
	asa.add_child(ponta)
	var branco: Color = visual["asa"]
	var g: int = Forma.FOSCO if quem == "trovao" else Forma.NEON
	var sombra: Color = Color(0.74, 0.84, 1.0) if quem == "trovao" else branco.darkened(0.75) if quem != "flamejante" else Color(0.55, 0.02, 0.02)
	var f := Forma.new()
	f.osso(Vector3.ZERO, Vector3(sx * 0.3, 0.2, 0.02), 0.06, 0.07, branco, g)
	f.osso(Vector3(sx * 0.3, 0.2, 0.02), Vector3(sx * 0.62, 0.3, 0.05), 0.07, 0.06, branco, g)
	for camada in 3: # de trás para a frente: compridas, médias e penugem
		var n: int = [7, 7, 8][camada]
		for i in n:
			var u: float = (i + 0.4) / n
			var p := Vector3(sx * 0.62 * u, 0.06 + 0.25 * sin(u * 1.7), 0.07 - camada * 0.022)
			_pena(f, p, sx * lerpf(4.0, 24.0, u), [lerpf(0.5, 0.74, u), lerpf(0.3, 0.46, u), 0.2][camada], [0.075, 0.07, 0.06][camada], branco.lerp(sombra, [0.4, 0.16, 0.0][camada]).lerp(Color(1, 1, 0.8), 0.0 if quem == "trovao" else 0.22 * camada), g)
	f.no(asa)
	f = Forma.new()
	f.osso(Vector3.ZERO, Vector3(sx * 0.3, 0.02, 0.02), 0.06, 0.035, branco, g)
	for camada in 3:
		var n: int = [8, 7, 6][camada]
		for i in n:
			var u: float = i / float(n - 1)
			var p := Vector3(sx * 0.32 * u, 0.02 - 0.02 * u, 0.02 - camada * 0.022)
			_pena(f, p, sx * lerpf(26.0, 82.0, u), [lerpf(0.78, 1.0, sin(u * 2.4)), lerpf(0.46, 0.55, u), 0.22][camada], [0.075, 0.068, 0.055][camada], branco.lerp(sombra, [0.45, 0.18, 0.0][camada]).lerp(Color(1, 1, 0.8), 0.0 if quem == "trovao" else 0.22 * camada), g)
	f.no(ponta)
	for m in asa.find_children("*", "MeshInstance3D", true, false):
		_malhas.erase(m as MeshInstance3D)
	if quem != "trovao":
		Multi.pluma(asa)
	asa.visible = false
	_asas.append(asa)
	_pontas.append(ponta)


## Pena achatada que nasce em `p` e aponta para baixo, aberta `giro` graus para fora.
static func _pena(f: Forma, p: Vector3, giro: float, comp: float, larg: float, cor: Color, grupo: int = Forma.FOSCO) -> void:
	var d := Vector3(sin(deg_to_rad(giro)), -cos(deg_to_rad(giro)), 0.0)
	f.bola(0.5, p + d * comp * 0.5, cor, Vector3(larg * 2.0, comp, 0.028), Vector3(0, 0, giro), grupo)


var _extras: Array[Node3D] = []


## Melhorias da Forja à mostra: ombreiras, braceletes, joelheiras e cinto; e a arma com lâmina de luz.
func melhora(arma: int, armadura: int) -> void:
	for n in _extras:
		n.queue_free()
	_extras.clear()
	if armadura > 0:
		var brilho: Color = Melhoria.TOM[armadura - 1]
		var tom: Color = brilho.lerp(Color(0.34, 0.35, 0.42), 0.45) # metal escuro com um tom da cor
		var g: int = Forma.METAL
		for lado: String in ["E", "D"]:
			var sx: float = -1.0 if lado == "E" else 1.0
			var f := Forma.new()
			for k in 3: # placas de aço, uma por cima da outra
				f.bola(0.118 - 0.007 * k, Vector3(sx * (0.012 + 0.012 * k), 0.022 - 0.045 * k, 0), tom.darkened(0.1 + 0.12 * k), Vector3(0.82, 0.55, 0.95), Vector3(0, 0, sx * (-34 - 14 * k)), g)
			f.anel(0.07, 0.088, Vector3(sx * 0.012, -0.1, 0), LATAO, Vector3(0, 0, sx * -12), g)
			if armadura >= 4:
				f.bola(0.02, Vector3(sx * 0.05, 0.075, -0.05), brilho, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
				f.cil(0.024, 0.0, 0.12, Vector3(sx * 0.06, 0.105, 0.01), LATAO, Vector3(0, 0, sx * -38), g, 5)
			_extras.append(f.no(j["braco" + lado]))
			if armadura >= 2:
				f = Forma.new()
				f.cil(0.05, 0.062, 0.12, Vector3(0, -0.13, 0), tom, Vector3.ZERO, g, 12)
				f.anel(0.05, 0.066, Vector3(0, -0.08, 0), LATAO, Vector3.ZERO, g)
				_extras.append(f.no(j["ante" + lado]))
		if armadura >= 3: # brasão do relógio no peito
			var f := Forma.new()
			f.cil(0.066, 0.066, 0.03, Vector3(0, 0.28, -0.158), LATAO, Vector3(76, 0, 0), g, 20)
			f.cil(0.05, 0.05, 0.036, Vector3(0, 0.28, -0.161), brilho, Vector3(76, 0, 0), Forma.BRILHO, 20)
			for sx: float in [-1.0, 1.0]:
				f.osso(Vector3(sx * 0.05, 0.3, -0.152), Vector3(sx * 0.15, 0.4, -0.1), 0.018, 0.014, tom, g)
			_extras.append(f.no(_costas))
	if arma > 0: # anéis de luz no bastão ou nos pulsos
		var tom: Color = Melhoria.TOM[arma - 1]
		var f := Forma.new()
		if espada != null:
			for k in 1 + int(arma / 2.0):
				for sy: float in [-1.0, 1.0]:
					f.anel(0.03, 0.05, Vector3(0, sy * (0.1 + k * 0.045), 0), tom, Vector3.ZERO, Forma.BRILHO)
			_extras.append(f.no(espada, false))
			espada.scale = Vector3.ONE * (1.0 + 0.045 * arma)
		else:
			for lado_m: String in ["E", "D"]:
				f = Forma.new()
				for k in 1 + int(arma / 2.0):
					f.anel(0.056, 0.074, Vector3(0, -0.235 + k * 0.026, 0), tom, Vector3.ZERO, Forma.BRILHO)
				_extras.append(f.no(j["ante" + lado_m], false))


## Capa de tecido: uma malha só, com dobras, presa num esqueletinho que balança com atraso.
func _pano(pos: Vector3, cima: float, baixo: float, comp: float, cor: Color, desenho: String = "") -> void:
	const N := 6
	const LARG := 14
	var esq := Skeleton3D.new()
	esq.position = pos
	_costas.add_child(esq)
	for i in N:
		esq.add_bone("p%d" % i)
		if i > 0:
			esq.set_bone_parent(i, i - 1)
		esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, Vector3(0, -comp / N if i > 0 else 0.0, 0)))
	esq.reset_bone_poses()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in N * 2 + 1:
		var fv: float = v / (N * 2.0)
		for u in LARG + 1:
			var fu: float = u / float(LARG) * 2.0 - 1.0
			var x: float = fu * lerpf(cima, baixo, pow(fv, 0.8)) * 0.5
			var volta: float = -fu * fu * lerpf(0.11, 0.05, fv) # abraça as costas
			var dobra: float = sin(fu * 9.5 + 0.6) * lerpf(0.004, 0.026, fv)
			var o: float = clampf(fv * N - 0.5, 0.0, N - 1.0)
			var i: int = mini(int(o), N - 2)
			st.set_bones(PackedInt32Array([i, i + 1, 0, 0]))
			st.set_weights(PackedFloat32Array([1.0 - (o - i), o - i, 0.0, 0.0]))
			st.set_color(cor.darkened(clampf(0.16 - dobra * 7.0 * fv, 0.0, 0.35)))
			st.set_uv(Vector2(fu * 0.5 + 0.5, fv))
			st.add_vertex(Vector3(x, -fv * comp + 0.012 * cos(fu * 9.5) * fv - 0.02 * fu * fu, volta + dobra))
	for v in N * 2:
		for u in LARG:
			var q: int = v * (LARG + 1) + u
			for k: int in [q, q + LARG + 1, q + 1, q + 1, q + LARG + 1, q + LARG + 2]:
				st.add_index(k)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	if _tecido == null:
		_tecido = StandardMaterial3D.new()
		_tecido.vertex_color_use_as_albedo = true
		_tecido.vertex_color_is_srgb = true
		_tecido.roughness = 0.9
		_tecido.metallic_specular = 0.25
		_tecido.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = _tecido
	if desenho != "": # capa de herói: brasão, trama e barra rasgada
		var m := StandardMaterial3D.new()
		m.albedo_texture = load(PASTA + desenho + ".webp")
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.85
		m.metallic_specular = 0.3
		m.emission_enabled = true
		m.emission_texture = load(PASTA + desenho + "_luz.webp")
		m.emission_energy_multiplier = 0.9
		mi.material_override = m
	mi.custom_aabb = AABB(Vector3(-1, -1.5, -1), Vector3(2, 2.5, 3))
	esq.add_child(mi)
	mi.skin = esq.create_skin_from_rest_transforms()
	mi.skeleton = NodePath("..")
	var ang: Array = []
	ang.resize(N)
	ang.fill(0.0)
	_panos.append([esq, ang])


# ------------------------------------------------------------------ movimento

static func _q(t: float, chaves: Array) -> Vector3:
	var a: Array = chaves[0]
	for k: Array in chaves:
		if t <= float(k[0]):
			var span: float = float(k[0]) - float(a[0])
			return k[1] if span <= 0.0 else (a[1] as Vector3).lerp(k[1], smoothstep(0.0, 1.0, (t - float(a[0])) / span))
		a = k
	return a[1]


## `vel` = velocidade no chão (m/s); `acao` = nome da ação; `t` = 0..1 dentro da ação.
func anima(dt: float, vel: float, no_chao: bool, vy: float, acao: String = "", t: float = 0.0, defende: bool = false) -> void:
	_tempo += dt
	var p: Dictionary = {}
	var k: float = clampf(vel / 5.2, 0.0, 1.15)
	var andar: float = smoothstep(0.02, 0.2, k)
	var corre: float = smoothstep(0.36, 0.8, k)
	var rigidez: float = lerpf(9.0, 30.0, andar)
	var c1: Dictionary = _mov["anda"]
	var c2: Dictionary = _mov["corre"]
	var antes: float = _fase
	_fase += vel * dt * TAU / (lerpf(c1["passada"], c2["passada"], corre) * alto * 0.97 * scale.y)
	if no_chao and k > 0.1 and floorf(antes / PI + 0.5) != floorf(_fase / PI + 0.5):
		pisou.emit()
	_cansa = move_toward(_cansa, 1.0 if k > 0.6 or acao != "" else 0.0, dt * (0.22 if k > 0.6 or acao != "" else 0.13))
	_resp += dt * (1.7 + 3.0 * _cansa) # correu ou lutou: respira mais fundo e mais depressa
	var resp: float = sin(_resp) * (1.0 + 1.5 * _cansa)
	var yaw: float = global_rotation.y
	_yaw_v = lerpf(_yaw_v, clampf(angle_difference(_yaw, yaw) / maxf(dt, 0.001), -9.0, 9.0), 1.0 - exp(-9.0 * dt))
	_yaw = yaw
	_arranca = lerpf(_arranca, clampf((vel - _vel0) / maxf(dt, 0.001), -30.0, 30.0), 1.0 - exp(-10.0 * dt))
	_vel0 = vel
	_alerta = move_toward(_alerta, 1.0 if olhar != null and acao == "" and no_chao else 0.0, dt * 3.0)
	if no_chao and not _no_chao:
		_pouso = 1.0
	_no_chao = no_chao
	_pouso = move_toward(_pouso, 0.0, dt * 3.6)

	# parado: respira, troca o peso de perna e olha em volta
	_gesto -= dt
	if _gesto < 0.0:
		_gesto = randf_range(1.8, 5.0)
		_olha_quer = Vector2.ZERO if randf() < 0.45 else Vector2(randf_range(-34.0, 34.0), randf_range(-7.0, 9.0))
	_olha = _olha.lerp(_olha_quer, 1.0 - exp(-3.0 * dt))
	var peso: float = smoothstep(-0.5, 0.5, sin(_tempo * 0.42)) * 2.0 - 1.0
	p["quadril"] = _graus(Vector3(0, 5.0 * peso, 3.2 * peso))
	p["tronco"] = _graus(Vector3(-2.0 + resp * 1.1, -5.0 * peso + _olha.x * 0.18, -4.6 * peso))
	p["cabeca"] = _graus(Vector3(1.5 + _olha.y - resp * 0.6, _olha.x, 1.5 * peso))
	for l: Array in [["E", -1.0], ["D", 1.0]]:
		var lado: float = l[1]
		var solta: float = clampf(-peso * lado, 0.0, 1.0) # a perna que descansa dobra um pouco
		p["coxa" + l[0]] = _graus(Vector3(2.0 + 13.0 * solta, -lado * (8.0 + 5.0 * solta), lado * 5.0 - 3.2 * peso))
		p["canela" + l[0]] = _graus(Vector3(-4.0 - 21.0 * solta, 0, 0))
		p["pe" + l[0]] = _graus(Vector3(2.0 + 8.0 * solta, 0, -lado * 4.0))
		p["braco" + l[0]] = _graus(Vector3(-3.0 + resp * 1.0, lado * 12.0, lado * (9.0 + 0.8 * resp)))
		p["ante" + l[0]] = _graus(Vector3(17.0 + 2.0 * resp, 0, 0))
		p["mao" + l[0]] = _graus(Vector3(4, 0, 0))
	if andar > 0.0: # andar e correr de gente de verdade
		var x: float = _fase / TAU
		for nome: String in MIOLO:
			var q: Quaternion = _clipe(c1, nome, x * c1["n"]).slerp(_clipe(c2, nome, x * c2["n"]), corre)
			p[nome] = (p[nome] as Quaternion).slerp(q, andar)
		p["cabeca"] = (p["cabeca"] as Quaternion).slerp(_graus(Vector3(4, 0, 0)), 0.45 * andar)
		_bracos(p, x, corre, andar)
	_solta = lerpf(_solta, andar * lerpf(0.3, 0.55, corre) if acao == "" and no_chao else 0.0, 1.0 - exp(-8.0 * dt))
	if andar <= 0.0:
		_ombro = {"E": 0.0, "D": 0.0}
	if visual.has("heroi"):
		_vive(p, dt, andar, acao == "" and no_chao and not defende, resp)
	# embalo: deita na curva, joga o peso ao arrancar e ao frear; a cabeça vai na frente
	if no_chao and acao == "":
		var deita: float = clampf(_yaw_v * 2.6, -13.0, 13.0) * andar
		var joga: float = clampf(-_arranca * 0.55, -10.0, 13.0)
		_soma(p, "quadril", Vector3(joga * 0.35, 0, deita * 0.5))
		_soma(p, "tronco", Vector3(joga * 0.65, _yaw_v * 1.4, deita * 0.6))
		_soma(p, "cabeca", Vector3(-joga * 0.6, clampf(_yaw_v * 4.5, -28.0, 28.0), -deita * 0.7))
	if olhar != null and acao in ["", "magia"]: # encara o inimigo
		var q: Vector3 = global_basis.inverse() * ((olhar as Vector3) - (j["cabeca"] as Node3D).global_position)
		var gy: float = clampf(rad_to_deg(atan2(-q.x, -q.z)), -70.0, 70.0)
		var gx: float = clampf(rad_to_deg(atan2(q.y, Vector2(q.x, q.z).length())), -25.0, 30.0)
		_mistura(p, "cabeca", Vector3(gx + 3.0, gy * 0.75, 0), 0.8)
		_soma(p, "tronco", Vector3(0, gy * 0.2, 0))
	if cetro: # segura o cetro na frente do corpo
		p["bracoD"] = _graus(Vector3(8, 6, 20)).slerp(p["bracoD"], 0.3 * andar)
		p["anteD"] = _graus(Vector3(76, 0, 0)).slerp(p["anteD"], 0.15 * andar)
	elif espada != null: # leva o bastão ao lado do corpo, por fora do quadril, com o braço quase esticado
		p["maoD"] = _graus(Vector3(-42.0 + 34.0 * k, 0, 0))
		if andar > 0.0 and no_chao and acao == "":
			var vai: float = cos(_fase - TAU * 0.19)
			p["bracoD"] = (p["bracoD"] as Quaternion).slerp(_graus(Vector3(lerpf(0.0, -10.0, corre) + lerpf(9.0, 17.0, corre) * vai, 0, 20.0 + 2.0 * corre - 2.0 * vai)), andar)
			p["anteD"] = (p["anteD"] as Quaternion).slerp(_graus(Vector3(lerpf(20.0, 34.0, corre) + 9.0 * cos(_fase - TAU * 0.19 - 0.5), 0, 0)), andar)
			var ate: Quaternion = _quat(p, "quadril") * _quat(p, "tronco") * _quat(p, "bracoD") * _quat(p, "anteD")
			var ponta: Vector3 = _graus(Vector3(-15.0 + 4.0 * sin(_fase * 2.0), 5.0, 0)) * Vector3.FORWARD # a ponta fica baixa e firme
			p["maoD"] = (p["maoD"] as Quaternion).slerp(ate.inverse() * _arco(ate * Vector3.FORWARD, ponta) * ate, andar)
	var y: float = 0.0
	var planta: float = 1.0 if no_chao else 0.0
	if _pouso > 0.0:
		var q: float = sin(_pouso * _pouso * PI) * (1.0 - 0.45 * andar)
		for l: String in ["E", "D"]:
			_soma(p, "coxa" + l, Vector3(38.0 * q, 0, 0))
			_soma(p, "canela" + l, Vector3(-70.0 * q, 0, 0))
			_soma(p, "pe" + l, Vector3(30.0 * q, 0, 0))
		_soma(p, "tronco", Vector3(-18.0 * q, 0, 0))

	if not no_chao and acao == "":
		rigidez = 14.0
		var sobe: float = clampf(vy / 7.0, -1.0, 1.0) * 0.5 + 0.5
		p["quadril"] = Vector3(-4, 0, 0)
		p["tronco"] = Vector3(lerpf(-14.0, -4.0, sobe), 6, 0)
		p["cabeca"] = Vector3(lerpf(-14.0, 10.0, sobe), 0, 0)
		p["coxaE"] = Vector3(lerpf(30.0, 74.0, sobe), 0, -4)
		p["canelaE"] = Vector3(lerpf(-30.0, -88.0, sobe), 0, 0)
		p["coxaD"] = Vector3(lerpf(8.0, -18.0, sobe), 0, 4)
		p["canelaD"] = Vector3(lerpf(-20.0, -42.0, sobe), 0, 0)
		p["peE"] = Vector3(-18, 0, 0)
		p["peD"] = Vector3(-32, 0, 0)
		p["bracoE"] = Vector3(lerpf(30.0, 75.0, sobe), 0, lerpf(-72.0, -28.0, sobe))
		p["bracoD"] = Vector3(lerpf(20.0, -30.0, sobe), 0, lerpf(68.0, 30.0, sobe))
		p["anteE"] = Vector3(42, 0, 0)
		p["anteD"] = Vector3(42, 0, 0)

	var rolando: float = 0.0
	match acao:
		"rolar":
			rigidez = 26.0
			var enc: float = smoothstep(0.0, 0.16, t) * (1.0 - smoothstep(0.78, 1.0, t))
			rolando = -TAU * smoothstep(0.04, 0.86, t)
			planta = 0.0
			y = -0.42 * enc
			for n: Array in [["quadril", Vector3(-10, 0, 0)], ["tronco", Vector3(-62, 0, 0)], ["cabeca", Vector3(-42, 0, 0)],
					["coxaE", Vector3(118, 0, -5)], ["coxaD", Vector3(112, 0, 5)], ["canelaE", Vector3(-128, 0, 0)], ["canelaD", Vector3(-124, 0, 0)],
					["bracoE", Vector3(78, 0, -14)], ["bracoD", Vector3(74, 0, 18)], ["anteE", Vector3(85, 0, 0)], ["anteD", Vector3(75, 0, 0)]]:
				_mistura(p, n[0], n[1], enc)
		"corte1": # da direita para a esquerda
			rigidez = 34.0
			_passo(p, t, -1.0)
			p["quadril"] = _q(t, [[0, Vector3(0, -14, 0)], [0.25, Vector3(0, -26, 0)], [0.52, Vector3(-6, 26, 0)], [1, Vector3.ZERO]])
			p["tronco"] = _q(t, [[0, Vector3(0, -18, 0)], [0.25, Vector3(2, -38, 0)], [0.52, Vector3(-14, 42, 0)], [0.75, Vector3(-10, 34, 0)], [1, Vector3.ZERO]])
			p["bracoD"] = _q(t, [[0, Vector3(50, -40, 30)], [0.25, Vector3(78, -88, 12)], [0.52, Vector3(82, 62, 0)], [0.75, Vector3(70, 72, 0)], [1, Vector3(10, 0, 12)]])
			p["anteD"] = _q(t, [[0, Vector3(50, 0, 0)], [0.25, Vector3(62, 0, 0)], [0.45, Vector3(8, 0, 0)], [1, Vector3(20, 0, 0)]])
			p["maoD"] = _q(t, [[0, Vector3(-30, 0, 0)], [0.25, Vector3(-20, 0, 0)], [0.5, Vector3(-66, 0, 0)], [1, Vector3(-30, 0, 0)]])
			p["bracoE"] = Vector3(-24, 0, -42)
			p["anteE"] = Vector3(55, 0, 0)
		"corte2": # volta, da esquerda para a direita
			rigidez = 34.0
			_passo(p, t, 1.0)
			p["quadril"] = _q(t, [[0, Vector3(0, 20, 0)], [0.22, Vector3(0, 28, 0)], [0.5, Vector3(-6, -26, 0)], [1, Vector3.ZERO]])
			p["tronco"] = _q(t, [[0, Vector3(-8, 36, 0)], [0.22, Vector3(-6, 44, 0)], [0.5, Vector3(-12, -40, 0)], [0.75, Vector3(-8, -34, 0)], [1, Vector3.ZERO]])
			p["bracoD"] = _q(t, [[0, Vector3(75, 70, 0)], [0.22, Vector3(92, 76, 0)], [0.5, Vector3(84, -72, 0)], [0.75, Vector3(70, -86, 0)], [1, Vector3(10, 0, 12)]])
			p["anteD"] = _q(t, [[0, Vector3(20, 0, 0)], [0.22, Vector3(66, 0, 0)], [0.44, Vector3(8, 0, 0)], [1, Vector3(20, 0, 0)]])
			p["maoD"] = _q(t, [[0, Vector3(-60, 0, 0)], [0.22, Vector3(-20, 0, 0)], [0.5, Vector3(-68, 0, 0)], [1, Vector3(-30, 0, 0)]])
			p["bracoE"] = Vector3(35, 0, -48)
			p["anteE"] = Vector3(60, 0, 0)
		"corte3": # pancada de cima com as duas mãos
			rigidez = 34.0
			_passo(p, t, -1.0)
			p["tronco"] = _q(t, [[0, Vector3(6, 0, 0)], [0.32, Vector3(22, -8, 0)], [0.52, Vector3(-40, 4, 0)], [0.78, Vector3(-36, 4, 0)], [1, Vector3.ZERO]])
			p["cabeca"] = _q(t, [[0, Vector3.ZERO], [0.32, Vector3(-10, 0, 0)], [0.52, Vector3(26, 0, 0)], [1, Vector3.ZERO]])
			p["bracoD"] = _q(t, [[0, Vector3(90, 0, 10)], [0.32, Vector3(186, 0, -8)], [0.52, Vector3(66, 8, -6)], [0.78, Vector3(60, 8, -6)], [1, Vector3(8, 0, 12)]])
			p["bracoE"] = _q(t, [[0, Vector3(90, 0, -10)], [0.32, Vector3(180, 0, 12)], [0.52, Vector3(66, -18, 6)], [0.78, Vector3(60, -18, 6)], [1, Vector3(3, 0, -11)]])
			p["anteD"] = _q(t, [[0, Vector3(40, 0, 0)], [0.32, Vector3(52, 0, 0)], [0.52, Vector3(6, 0, 0)], [1, Vector3(20, 0, 0)]])
			p["anteE"] = _q(t, [[0, Vector3(40, 0, 0)], [0.32, Vector3(60, 0, 0)], [0.52, Vector3(16, 0, 0)], [1, Vector3(20, 0, 0)]])
			p["maoD"] = _q(t, [[0, Vector3(-10, 0, 0)], [0.32, Vector3(10, 0, 0)], [0.52, Vector3(-52, 0, 0)], [1, Vector3(-30, 0, 0)]])
		"queda": # espada erguida, caindo
			planta = 0.0
			rigidez = 26.0
			p["tronco"] = Vector3(16, 0, 0)
			p["cabeca"] = Vector3(-28, 0, 0)
			p["bracoD"] = Vector3(176, 0, -10)
			p["bracoE"] = Vector3(172, 0, 12)
			p["anteD"] = Vector3(40, 0, 0)
			p["anteE"] = Vector3(46, 0, 0)
			p["maoD"] = Vector3(12, 0, 0)
			p["coxaE"] = Vector3(72, 0, -6)
			p["canelaE"] = Vector3(-105, 0, 0)
			p["coxaD"] = Vector3(30, 0, 6)
			p["canelaD"] = Vector3(-88, 0, 0)
		"impacto": # espada cravada no chão
			rigidez = 40.0
			var a: float = 1.0 - smoothstep(0.6, 1.0, t)
			for n: Array in [["tronco", Vector3(-46, 0, 0)], ["cabeca", Vector3(24, 0, 0)], ["bracoD", Vector3(58, 6, -6)], ["bracoE", Vector3(58, -14, 6)],
					["anteD", Vector3(4, 0, 0)], ["anteE", Vector3(12, 0, 0)], ["maoD", Vector3(-72, 0, 0)],
					["coxaE", Vector3(86, 0, -8)], ["canelaE", Vector3(-92, 0, 0)], ["coxaD", Vector3(6, 0, 8)], ["canelaD", Vector3(-82, 0, 0)], ["peD", Vector3(-30, 0, 0)]]:
				_mistura(p, n[0], n[1], a)
		"magia": # recua e empurra a luz para a frente; troca de mão a cada tiro
			rigidez = 32.0
			var m: String = "D" if lado > 0.0 or cetro else "E"
			var o: String = "E" if m == "D" else "D"
			var e: float = 1.0 if m == "D" else -1.0
			p["tronco"] = _vira(_q(t, [[0, Vector3(4, -14, 0)], [0.32, Vector3(10, -34, 0)], [0.54, Vector3(-16, 26, 0)], [0.75, Vector3(-10, 20, 0)], [1, Vector3.ZERO]]), e)
			p["cabeca"] = _vira(_q(t, [[0, Vector3(0, 10, 0)], [0.32, Vector3(0, 28, 0)], [0.54, Vector3(8, -20, 0)], [1, Vector3.ZERO]]), e)
			p["braco" + m] = _vira(_q(t, [[0, Vector3(40, 0, 20)], [0.32, Vector3(46, -20, 34)], [0.54, Vector3(88, -14, 0)], [0.75, Vector3(80, -10, 0)], [1, Vector3(10, 0, 12)]]), e)
			p["ante" + m] = _q(t, [[0, Vector3(50, 0, 0)], [0.32, Vector3(88, 0, 0)], [0.54, Vector3(8, 0, 0)], [1, Vector3(20, 0, 0)]])
			if not cetro:
				p["mao" + m] = _q(t, [[0, Vector3(4, 0, 0)], [0.32, Vector3(20, 0, 0)], [0.54, Vector3(58, 0, 0)], [0.75, Vector3(50, 0, 0)], [1, Vector3(4, 0, 0)]])
			p["braco" + o] = _vira(_q(t, [[0, Vector3(20, 0, -20)], [0.32, Vector3(64, 0, -10)], [0.54, Vector3(-28, 0, -36)], [1, Vector3(3, 0, -11)]]), e)
		"raio": # cetro para o alto
			rigidez = 26.0
			var sobe: float = smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(0.75, 1.0, t))
			for n: Array in [["tronco", Vector3(12, 0, 0)], ["cabeca", Vector3(18, 0, 0)], ["bracoD", Vector3(168, 0, 8)], ["anteD", Vector3(6, 0, 0)],
					["bracoE", Vector3(62, 0, -58)], ["anteE", Vector3(30, 0, 0)]]:
				_mistura(p, n[0], n[1], sobe)
		"poder":
			rigidez = 28.0
			var sobe: float = smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.78, 1.0, t))
			if quem == "valete": # a mão livre arremessa a carta de lado
				_passo(p, t, 1.0)
				p["tronco"] = _q(t, [[0, Vector3(4, 14, 0)], [0.35, Vector3(8, 40, 0)], [0.56, Vector3(-14, -34, 0)], [1, Vector3.ZERO]])
				p["bracoE"] = _q(t, [[0, Vector3(60, 40, -20)], [0.35, Vector3(80, -60, 0)], [0.56, Vector3(86, 46, -20)], [0.78, Vector3(78, 40, -20)], [1, Vector3(3, 0, -11)]])
				p["anteE"] = _q(t, [[0, Vector3(60, 0, 0)], [0.35, Vector3(104, 0, 0)], [0.56, Vector3(4, 0, 0)], [1, Vector3(20, 0, 0)]])
			elif quem == "flamejante": # mão na testa e a outra ergue
				var ergue: float = lerpf(48.0, 128.0, smoothstep(0.2, 0.5, t)) - 70.0 * smoothstep(0.62, 0.72, t)
				for n: Array in [["tronco", Vector3(-6, 14, 0)], ["cabeca", Vector3(-6, -12, 0)], ["bracoE", Vector3(74, -30, -20)], ["anteE", Vector3(128, 0, 0)], ["bracoD", Vector3(ergue, 0, 14)], ["anteD", Vector3(14, 0, 0)], ["maoD", Vector3(50, 0, 0)]]:
					_mistura(p, n[0], n[1], sobe)
			else: # as duas mãos se abrem para a frente
				for n: Array in [["tronco", Vector3(-10, 0, 0)], ["cabeca", Vector3(8, 0, 0)], ["bracoD", Vector3(80, 0, 26)], ["bracoE", Vector3(80, 0, -26)], ["anteD", Vector3(26, 0, 0)], ["anteE", Vector3(26, 0, 0)],
						["maoD", Vector3(56, 0, 0)], ["maoE", Vector3(56, 0, 0)]]:
					_mistura(p, n[0], n[1], sobe)
		"golpe": # segundo golpe: um jeito para cada herói
			rigidez = 30.0
			match quem:
				"valete": # salta de leve, crava o bastão e fica ajoelhado
					y = 0.55 * sin(PI * clampf((t - 0.16) / 0.3, 0.0, 1.0))
					if t < 0.45:
						var ar: float = smoothstep(0.0, 0.26, t)
						for n: Array in [["tronco", Vector3(20, 0, 0)], ["cabeca", Vector3(-20, 0, 0)], ["bracoD", Vector3(178, 0, -10)], ["bracoE", Vector3(174, 0, 12)], ["anteD", Vector3(44, 0, 0)], ["anteE", Vector3(50, 0, 0)], ["maoD", Vector3(-40, 0, 0)],
								["coxaE", Vector3(64, 0, -6)], ["canelaE", Vector3(-96, 0, 0)], ["canelaD", Vector3(-60, 0, 0)]]:
							_mistura(p, n[0], n[1], ar)
					else:
						rigidez = 46.0
						var fica: float = 1.0 - smoothstep(0.78, 1.0, t)
						for n: Array in [["tronco", Vector3(-46, 0, 0)], ["cabeca", Vector3(26, 0, 0)], ["bracoD", Vector3(58, 6, -6)], ["bracoE", Vector3(58, -14, 6)], ["anteD", Vector3(4, 0, 0)], ["anteE", Vector3(12, 0, 0)], ["maoD", Vector3(-72, 0, 0)],
								["coxaE", Vector3(86, 0, -8)], ["canelaE", Vector3(-92, 0, 0)], ["coxaD", Vector3(6, 0, 8)], ["canelaD", Vector3(-82, 0, 0)], ["peD", Vector3(-30, 0, 0)]]:
							_mistura(p, n[0], n[1], fica)
						var treme: float = sin(_tempo * 88.0) * exp(-(t - 0.45) * 9.0) # o bastão canta: a vibração sobe pelos braços
						for n: String in ["bracoD", "bracoE", "tronco", "cabeca"]:
							_soma(p, n, Vector3(5.0 * treme, 0, 3.0 * treme) * (0.5 if n in ["tronco", "cabeca"] else 1.0))
				"mago": # desenha o portal, empurra o chão para baixo, ergue o outro no céu e puxa tudo de volta
					rigidez = 22.0
					p["tronco"] = _q(t, [[0, Vector3.ZERO], [0.1, Vector3(8, -16, 0)], [0.24, Vector3(-32, 0, 0)], [0.36, Vector3(-26, 0, 0)], [0.6, Vector3(18, 0, 0)], [0.8, Vector3(22, 0, 0)], [0.9, Vector3(-38, 0, 0)], [1, Vector3(-8, 0, 0)]])
					p["cabeca"] = _q(t, [[0, Vector3.ZERO], [0.24, Vector3(8, 0, 0)], [0.6, Vector3(24, 0, 0)], [0.8, Vector3(26, 0, 0)], [0.9, Vector3(18, 0, 0)], [1, Vector3.ZERO]])
					for l: Array in [["E", -1.0], ["D", 1.0]]:
						var e: float = l[1]
						p["braco" + l[0]] = _q(t, [[0, Vector3(20, 0, 14 * e)], [0.1, Vector3(96, 0, 30 * e)], [0.24, Vector3(46, 0, 30 * e)], [0.36, Vector3(42, 0, 40 * e)], [0.6, Vector3(158, 0, 34 * e)], [0.8, Vector3(166, 0, 26 * e)], [0.9, Vector3(40, 0, 12 * e)], [1, Vector3(14, 0, 12 * e)]])
						p["ante" + l[0]] = _q(t, [[0, Vector3(30, 0, 0)], [0.1, Vector3(80, 0, 0)], [0.24, Vector3(8, 0, 0)], [0.6, Vector3(16, 0, 0)], [0.8, Vector3(30, 0, 0)], [0.9, Vector3(6, 0, 0)], [1, Vector3(20, 0, 0)]])
						p["mao" + l[0]] = _q(t, [[0, Vector3.ZERO], [0.24, Vector3(56, 0, 0)], [0.6, Vector3(-30, 0, 0)], [0.9, Vector3(46, 0, 0)], [1, Vector3(4, 0, 0)]])
					var baixa: float = maxf(sin(PI * clampf((t - 0.12) / 0.28, 0.0, 1.0)), sin(PI * clampf((t - 0.82) / 0.18, 0.0, 1.0)))
					for n: Array in [["coxaE", Vector3(52, 0, -12)], ["canelaE", Vector3(-62, 0, 0)], ["peE", Vector3(12, 0, 0)], ["coxaD", Vector3(-4, 0, 14)], ["canelaD", Vector3(-46, 0, 0)], ["peD", Vector3(28, 0, 0)]]:
						_mistura(p, n[0], n[1], baixa)
				"trovao": # sobe no ar com a mão no céu, recebe o raio, arma a lança para trás e arremessa
					rigidez = 24.0
					planta = 0.0 if t < 0.84 else 1.0
					y = 1.45 * smoothstep(0.02, 0.3, t) * (1.0 - smoothstep(0.68, 0.86, t))
					p["tronco"] = _q(t, [[0, Vector3(-20, 0, 0)], [0.2, Vector3(14, 0, 0)], [0.42, Vector3(20, -20, 0)], [0.58, Vector3(18, -46, 0)], [0.67, Vector3(-30, 34, 0)], [0.8, Vector3(-24, 26, 0)], [1, Vector3.ZERO]])
					p["quadril"] = _q(t, [[0, Vector3.ZERO], [0.42, Vector3(4, -14, 0)], [0.58, Vector3(6, -26, 0)], [0.67, Vector3(-14, 16, 0)], [1, Vector3.ZERO]])
					p["cabeca"] = _q(t, [[0, Vector3(20, 0, 0)], [0.2, Vector3(34, 0, 0)], [0.42, Vector3(4, 24, 0)], [0.58, Vector3(-6, 50, 0)], [0.67, Vector3(14, -28, 0)], [1, Vector3.ZERO]])
					p["bracoD"] = _q(t, [[0, Vector3(20, 0, 20)], [0.16, Vector3(172, 0, 12)], [0.4, Vector3(174, 0, 12)], [0.58, Vector3(150, 0, 62)], [0.67, Vector3(78, 0, -8)], [0.8, Vector3(46, 10, -14)], [1, Vector3(4, 0, 12)]])
					p["anteD"] = _q(t, [[0, Vector3(30, 0, 0)], [0.16, Vector3(8, 0, 0)], [0.4, Vector3(14, 0, 0)], [0.58, Vector3(78, 0, 0)], [0.67, Vector3(4, 0, 0)], [1, Vector3(18, 0, 0)]])
					p["bracoE"] = _q(t, [[0, Vector3(10, 0, -20)], [0.2, Vector3(20, 0, -70)], [0.58, Vector3(92, 0, -10)], [0.67, Vector3(-20, 0, -46)], [1, Vector3(3, 0, -11)]])
					p["anteE"] = _q(t, [[0, Vector3(20, 0, 0)], [0.58, Vector3(6, 0, 0)], [0.67, Vector3(60, 0, 0)], [1, Vector3(18, 0, 0)]])
					var ar: float = smoothstep(0.03, 0.18, t) * (1.0 - smoothstep(0.76, 0.9, t))
					for n: Array in [["coxaE", Vector3(48, 0, -5)], ["canelaE", Vector3(-84, 0, 0)], ["peE", Vector3(-34, 0, 0)], ["coxaD", Vector3(-12, 0, 5)], ["canelaD", Vector3(-26, 0, 0)], ["peD", Vector3(-42, 0, 0)]]:
						_mistura(p, n[0], n[1], ar)
					var pousa: float = sin(PI * clampf((t - 0.82) / 0.18, 0.0, 1.0))
					for n: Array in [["coxaE", Vector3(62, 0, -9)], ["canelaE", Vector3(-86, 0, 0)], ["peE", Vector3(24, 0, 0)], ["coxaD", Vector3(20, 0, 10)], ["canelaD", Vector3(-78, 0, 0)], ["peD", Vector3(30, 0, 0)]]:
						_mistura(p, n[0], n[1], pousa)
				_: # Flamejante: dedos na têmpora; a outra mão ergue, fecha (choca) e desce de uma vez
					rigidez = 20.0 if t < 0.74 else 34.0
					var flutua: float = smoothstep(0.08, 0.4, t) * (1.0 - smoothstep(0.76, 0.86, t))
					y = 0.32 * flutua
					planta = 0.0 if flutua > 0.05 else 1.0
					var fica: float = smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(0.9, 1.0, t))
					p["bracoD"] = _q(t, [[0, Vector3(40, 0, 14)], [0.1, Vector3(52, 0, 18)], [0.42, Vector3(138, 0, 26)], [0.58, Vector3(142, 0, 30)], [0.65, Vector3(130, 0, 4)], [0.74, Vector3(168, 0, 14)], [0.84, Vector3(30, 0, 4)], [0.93, Vector3(28, 0, 4)], [1, Vector3(8, 0, 12)]])
					p["anteD"] = _q(t, [[0, Vector3(20, 0, 0)], [0.42, Vector3(10, 0, 0)], [0.58, Vector3(8, 0, 0)], [0.65, Vector3(58, 0, 0)], [0.74, Vector3(20, 0, 0)], [0.84, Vector3(4, 0, 0)], [1, Vector3(18, 0, 0)]])
					p["maoD"] = _q(t, [[0, Vector3.ZERO], [0.4, Vector3(-34, 0, 0)], [0.65, Vector3(20, 0, 0)], [0.84, Vector3(50, 0, 0)], [1, Vector3(4, 0, 0)]])
					var desce: float = smoothstep(0.75, 0.84, t)
					for n: Array in [["tronco", Vector3(12, 14, 0).lerp(Vector3(-40, -10, 0), desce)], ["cabeca", Vector3(16, -10, 0).lerp(Vector3(24, 6, 0), desce)], ["bracoE", Vector3(74, -30, -20)], ["anteE", Vector3(128, 0, 0)]]:
						_mistura(p, n[0], n[1], fica)
					for n: Array in [["coxaE", Vector3(26, 0, -4)], ["canelaE", Vector3(-46, 0, 0)], ["peE", Vector3(-32, 0, 0)], ["coxaD", Vector3(-4, 0, 4)], ["canelaD", Vector3(-14, 0, 0)], ["peD", Vector3(-38, 0, 0)]]:
						_mistura(p, n[0], n[1], flutua)
					for n: Array in [["coxaE", Vector3(58, 0, -9)], ["canelaE", Vector3(-70, 0, 0)], ["peE", Vector3(14, 0, 0)], ["coxaD", Vector3(4, 0, 12)], ["canelaD", Vector3(-54, 0, 0)], ["peD", Vector3(30, 0, 0)]]:
						_mistura(p, n[0], n[1], desce * fica)
		"invoca": # concentra a força antes do especial: um jeito para cada herói
			rigidez = 13.0
			var solta: float = smoothstep(0.7, 0.86, t) # no fim, libera
			match quem:
				"valete": # a carta na frente do rosto, a outra mão para trás; depois atira tudo para o alto
					for n: Array in [["quadril", Vector3(0, -16, 0)], ["tronco", Vector3(-8, -20, 0)], ["cabeca", Vector3(-14, 28, 6)], ["bracoD", Vector3(42, 24, 4).lerp(Vector3(172, 0, 14), solta)], ["anteD", Vector3(104, 0, 0).lerp(Vector3(6, 0, 0), solta)], ["maoD", Vector3(-12, 0, 0)],
							["bracoE", Vector3(-22, 0, -30)], ["anteE", Vector3(44, 0, 0)], ["coxaE", Vector3(26, 0, -10)], ["canelaE", Vector3(-30, 0, 0)], ["coxaD", Vector3(-12, 0, 10)], ["canelaD", Vector3(-20, 0, 0)]]:
						p[n[0]] = n[1]
					p["cabeca"] = (p["cabeca"] as Vector3).lerp(Vector3(20, 10, 0), solta)
				"mago": # as mãos giram uma em volta da outra na frente do peito e se abrem
					var g: float = t * 9.0
					for l: Array in [["E", -1.0], ["D", 1.0]]:
						var e: float = l[1]
						p["braco" + l[0]] = Vector3(52 + 12 * e * sin(g), 30 * e, (10 + 8 * cos(g)) * e).lerp(Vector3(80, 0, 66 * e), solta)
						p["ante" + l[0]] = Vector3(62 + 12 * cos(g + e), 0, 0).lerp(Vector3(20, 0, 0), solta)
						p["mao" + l[0]] = Vector3(-34, 0, 0).lerp(Vector3(-50, 0, 0), solta)
					p["tronco"] = Vector3(-10, 0, 0).lerp(Vector3(12, 0, 0), solta)
					p["cabeca"] = Vector3(-10, 0, 0).lerp(Vector3(14, 0, 0), solta)
				"trovao": # punhos fechados embaixo, corpo curvado; depois o braço no céu
					var treme: float = 1.6 * sin(_tempo * 60.0) * (1.0 - solta)
					for n: Array in [["tronco", Vector3(-14 + treme, 0, 0).lerp(Vector3(16, 0, 0), solta)], ["cabeca", Vector3(4, 0, treme).lerp(Vector3(34, 0, 0), solta)], ["bracoD", Vector3(22, 0, 34).lerp(Vector3(174, 0, 8), solta)], ["bracoE", Vector3(22, 0, -34).lerp(Vector3(-10, 0, -44), solta)],
							["anteD", Vector3(74, 0, 0).lerp(Vector3(4, 0, 0), solta)], ["anteE", Vector3(74, 0, 0).lerp(Vector3(30, 0, 0), solta)], ["coxaE", Vector3(40, 0, -14)], ["canelaE", Vector3(-54, 0, 0)], ["peE", Vector3(14, 0, 0)], ["coxaD", Vector3(8, 0, 14)], ["canelaD", Vector3(-46, 0, 0)], ["peD", Vector3(30, 0, 0)]]:
						p[n[0]] = n[1]
				_: # Flamejante: braços cruzados no peito, cabeça baixa; ergue o rosto e abre
					var ergue: float = smoothstep(0.35, 0.62, t)
					for l: Array in [["E", -1.0], ["D", 1.0]]:
						var e: float = l[1]
						p["braco" + l[0]] = Vector3(48, 46 * e, 6 * e).lerp(Vector3(20, 0, 84 * e), solta)
						p["ante" + l[0]] = Vector3(92, 0, 0).lerp(Vector3(10, 0, 0), solta)
					p["tronco"] = Vector3(-12, 0, 0).lerp(Vector3(14, 0, 0), solta)
					p["cabeca"] = Vector3(-30, 0, 0).lerp(Vector3(4, 0, 0), ergue)
		"especial": # flutua de braços abertos
			rigidez = 16.0
			planta = 0.0
			y = 1.15 * smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(0.82, 1.0, t))
			var bra: float = lerpf(60.0, 138.0, smoothstep(0.1, 0.4, t))
			for n: Array in [["quadril", Vector3(-4, 0, 0)], ["tronco", Vector3(12, 0, 0)], ["cabeca", Vector3(14, 0, 0)], ["bracoD", Vector3(30, 0, bra)], ["bracoE", Vector3(30, 0, -bra)], ["anteD", Vector3(22, 0, 0)], ["anteE", Vector3(22, 0, 0)],
					["coxaE", Vector3(42, 0, -5)], ["canelaE", Vector3(-76, 0, 0)], ["peE", Vector3(-30, 0, 0)], ["coxaD", Vector3(-6, 0, 4)], ["canelaD", Vector3(-16, 0, 0)], ["peD", Vector3(-40, 0, 0)]]:
				p[n[0]] = n[1]
		"impulso": # cometa: corpo esticado, punho na frente
			planta = 0.0
			rigidez = 34.0
			p["quadril"] = Vector3(-74, 0, 0)
			p["tronco"] = Vector3(-6, 0, 0)
			p["cabeca"] = Vector3(62, 0, 0)
			p["bracoD"] = Vector3(168, 0, 4)
			p["bracoE"] = Vector3(-24, 0, -10)
			p["anteD"] = Vector3(4, 0, 0)
			p["coxaE"] = Vector3(-6, 0, -3)
			p["coxaD"] = Vector3(10, 0, 3)
			p["canelaE"] = Vector3(-6, 0, 0)
			p["canelaD"] = Vector3(-34, 0, 0)
		"voa":
			planta = 0.0
			rigidez = 9.0
			p["quadril"] = Vector3(-22.0 - 30.0 * k, 0, sin(_tempo * 2.2) * 5.0)
			p["tronco"] = Vector3(-8, 0, 0)
			p["cabeca"] = Vector3(24.0 + 22.0 * k, 0, 0)
			p["coxaE"] = Vector3(4 + sin(_tempo * 3.0) * 6.0, 0, -5)
			p["coxaD"] = Vector3(-16 - sin(_tempo * 3.0) * 6.0, 0, 5)
			p["canelaE"] = Vector3(-34, 0, 0)
			p["canelaD"] = Vector3(-20, 0, 0)
			p["peE"] = Vector3(-38, 0, 0)
			p["peD"] = Vector3(-38, 0, 0)
			p["bracoE"] = Vector3(30.0 * k, 0, -74 + sin(_tempo * 2.6) * 6.0)
			p["bracoD"] = Vector3(-12, 0, 58)
			p["anteE"] = Vector3(14, 0, 0)
			p["anteD"] = Vector3(10, 0, 0)
			p["maoD"] = Vector3(20, 0, 0)
		"nada": # corpo deitado na água, braçada larga e pernas em tesoura
			planta = 0.0
			rigidez = 8.0
			var b: float = 0.5 + 0.5 * sin(_tempo * (2.6 + 1.6 * k))
			var sobe: float = clampf(vy / 4.0, -0.4, 1.0)
			var deita: float = k * (1.0 - 0.45 * maxf(sobe, 0.0))
			p["quadril"] = Vector3(-14.0 - 58.0 * deita, 0, sin(_tempo * 1.3) * 4.0)
			p["tronco"] = Vector3(-4.0 - 5.0 * b, 0, 0)
			p["cabeca"] = Vector3(10.0 + 46.0 * deita, 0, 0)
			for l: String in ["E", "D"]:
				var lado: float = -1.0 if l == "E" else 1.0
				p["braco" + l] = Vector3(lerpf(lerpf(20.0, 158.0, deita), lerpf(48.0, 62.0, deita), b), 0, lado * lerpf(14.0, 72.0, b))
				p["ante" + l] = Vector3(lerpf(10.0, 38.0, b), 0, 0)
				var pe: float = sin(_tempo * (3.2 + 5.0 * k) + (0.0 if l == "E" else PI))
				p["coxa" + l] = Vector3(6.0 + pe * (15.0 + 7.0 * k), 0, lado * 5.0)
				p["canela" + l] = Vector3(-20.0 - 14.0 * maxf(0.0, -pe), 0, 0)
				p["pe" + l] = Vector3(-42, 0, 0)
		"dano":
			rigidez = 30.0
			var d: float = 1.0 - smoothstep(0.4, 1.0, t)
			_mistura(p, "tronco", Vector3(30, 14, 0), d)
			_mistura(p, "cabeca", Vector3(24, -10, 0), d)
			p["bracoE"] = Vector3(52, 0, -60) * d
			p["bracoD"] = Vector3(46, 0, 60) * d
		"caiu":
			rigidez = 9.0
			planta = 0.0
			y = -(alto - 0.13) * smoothstep(0.0, 0.5, t)
			p["quadril"] = Vector3(78, 0, 0) * smoothstep(0.0, 0.5, t)
			p["bracoE"] = Vector3(20, 0, -80)
			p["bracoD"] = Vector3(20, 0, 80)
		"vitoria":
			p["bracoD"] = Vector3(172, 0, 14)
			p["anteD"] = Vector3(8, 0, 0)
			p["maoD"] = Vector3(-86, 0, 0)
			p["bracoE"] = Vector3(-14, 0, -38)
			p["anteE"] = Vector3(88, 0, 0)
			p["cabeca"] = Vector3(16, 0, 0)
		"monta":
			planta = 0.0
			for l: String in ["E", "D"]:
				var lado: float = -1.0 if l == "E" else 1.0
				p["coxa" + l] = Vector3(64, 0, lado * 42.0)
				p["canela" + l] = Vector3(-62, 0, 0)
				p["braco" + l] = Vector3(44, 0, lado * 12.0)
				p["ante" + l] = Vector3(30, 0, 0)
			p["tronco"] = Vector3(-8, 0, 0)
		"acena": # braço levantado, a mão vai e vem
			_mistura(p, "tronco", Vector3(0, 4, 3), 0.8)
			p["bracoD"] = Vector3(8, 30, 112)
			p["anteD"] = Vector3(0, 0, 58.0 + sin(_tempo * 7.5) * 20.0)
			p["maoD"] = Vector3(0, 0, sin(_tempo * 7.5 - 0.7) * 14.0)
			_mistura(p, "cabeca", Vector3(2, 0, sin(_tempo * 2.0) * 4.0), 0.8)
		"conversa", "ri":
			rigidez = 12.0
			var c: Dictionary = _mov["ri" if acao == "ri" else "conversa" if quem.length() % 2 == 0 else "conversa2"]
			for n: String in ["tronco", "cabeca", "bracoE", "bracoD", "anteE", "anteD", "maoE", "maoD"]:
				p[n] = _clipe(c, n, _tempo * c["fps"])
			p["cabeca"] = (p["cabeca"] as Quaternion).slerp(_graus(Vector3(sin(_tempo * 3.1) * 3.0, 0, 0)), 0.65)
	if defende and acao == "":
		_soma(p, "tronco", Vector3(-8, 24, 0))
		p["cabeca"] = Vector3(4, -20, 0)
		p["bracoE"] = Vector3(66, -40, -14)
		p["anteE"] = Vector3(66, 0, 0)
		p["bracoD"] = Vector3(-18, 0, 34)
		p["anteD"] = Vector3(48, 0, 0)
		_soma(p, "coxaE", Vector3(26, 0, -4))
		_soma(p, "canelaE", Vector3(-34, 0, 0))
		_soma(p, "coxaD", Vector3(-6, 0, 5))
		_soma(p, "canelaD", Vector3(-22, 0, 0))
		_soma(p, "peD", Vector3(20, 0, 0))
	if cetro: # o cetro fica sempre em pé, menos quando empurra a magia
		var inc: float = -8.0
		if acao == "magia":
			inc = _q(t, [[0, Vector3(-8, 0, 0)], [0.32, Vector3(16, 0, 0)], [0.54, Vector3(-52, 0, 0)], [0.75, Vector3(-44, 0, 0)], [1, Vector3(-8, 0, 0)]]).x
		# o punho acompanha até onde um punho de verdade dobra; o resto quem gira é o cajado
		var braco: Quaternion = _quat(p, "quadril") * _quat(p, "tronco") * _quat(p, "bracoD") * _quat(p, "anteD")
		var frente: Vector3 = braco * Vector3.FORWARD # para onde o cajado aponta com a mão reta
		var quer: Vector3 = _graus(Vector3(inc, 0, 0)) * Vector3.UP
		p["maoD"] = braco.inverse() * _arco(frente, quer) * braco

	_duro = rigidez if rigidez > _duro else lerpf(_duro, rigidez, 1.0 - exp(-6.0 * dt))
	var a_k: float = 1.0 - exp(-_duro * dt)
	for nome: String in p:
		if FROUXO.has(nome) and acao != "rolar": # tronco, cabeça e braços têm peso: passam um pouco do ponto e voltam
			_mola(nome, _quat(p, nome), _duro, FROUXO[nome], dt)
		else:
			_pose[nome] = (_pose[nome] as Quaternion).slerp(_quat(p, nome), a_k)
			_gira_v.erase(nome)
	_planta = move_toward(_planta, planta, dt * 7.0)
	_quadril_y = lerpf(_quadril_y, y, a_k)
	_poe_ossos(corre * andar if acao == "" else 0.0)
	giro.rotation.x = rolando
	giro.position.y = alto - (0.24 * sin(clampf(t, 0.0, 1.0) * PI) if acao == "rolar" else 0.0)
	_expressao(dt, acao)
	_detalhes(dt, vel, vy, defende)


static func _quat(p: Dictionary, nome: String) -> Quaternion:
	return p[nome] if p[nome] is Quaternion else _graus(p[nome])


static func _mistura(p: Dictionary, nome: String, alvo: Vector3, peso: float) -> void:
	p[nome] = _quat(p, nome).slerp(_graus(alvo), peso)


## Espelha a pose para a outra mão.
static func _vira(v: Vector3, e: float) -> Vector3:
	return Vector3(v.x, v.y * e, v.z * e)


static func _soma(p: Dictionary, nome: String, mais: Vector3) -> void:
	p[nome] = _quat(p, nome) * _graus(mais)


static func _arco(de: Vector3, para: Vector3) -> Quaternion:
	return Quaternion(Vector3.RIGHT, PI) if de.dot(para) < -0.999 else Quaternion(de, para)


## Passa a pose para as juntas e para o esqueleto, com os pés apoiados no chão.
func _poe_ossos(voo: float) -> void:
	for nome: String in _pose:
		if nome in ["peito", "pescoco"]:
			continue
		var q: Quaternion = _pose[nome]
		if nome == "tronco": # a coluna dobra em dois lugares
			var meio: Quaternion = Quaternion.IDENTITY.slerp(q, 0.5)
			_poe("tronco", meio)
			_poe("peito", meio)
		elif nome == "cabeca":
			_poe("pescoco", Quaternion.IDENTITY.slerp(q, 0.4))
			_poe("cabeca", Quaternion.IDENTITY.slerp(q, 0.6))
		elif nome.begins_with("mao"):
			var ang: float = q.get_angle()
			ang = minf(ang, TAU - ang)
			var u: float = minf(1.0, 0.62 / maxf(ang, 0.001)) * (0.6 if espada != null and ang > 0.3 else 1.0)
			var mao: Quaternion = Quaternion.IDENTITY.slerp(q, u)
			_poe(nome, mao)
			(_punho[nome.right(1)] as Node3D).quaternion = mao.inverse() * q
		else:
			_poe(nome, q)
	# altura: o pé mais baixo encosta no chão
	var baixo: float = 99.0
	var quad: Node3D = j["quadril"]
	for l: String in ["E", "D"]:
		var coxa: Node3D = j["coxa" + l]
		var t: Transform3D = Transform3D(quad.basis, Vector3.ZERO) * coxa.transform * (j["canela" + l] as Node3D).transform
		baixo = minf(baixo, t.origin.y - 0.06)
		t = t * (j["pe" + l] as Node3D).transform
		baixo = minf(baixo, minf((t * Vector3(0, -0.062, 0.045)).y, (t * Vector3(0, -0.062, -0.13)).y))
	var pulo: float = 0.05 * voo * pow(absf(sin(_fase)), 3.0)
	quad.position.y = _quadril_y + (-alto - baixo + pulo) * _planta
	_esq.set_bone_pose_position(_osso["quadril"], Vector3(0, alto + quad.position.y, 0))
	for l: Array in [["E", 1.0], ["D", -1.0]]:
		var g: float = _garra[l[0]]
		var s: float = l[1]
		_esq.set_bone_pose_rotation(_osso["dedos" + l[0]], _graus(Vector3(0, 0, s * lerpf(16.0, 78.0, g))))
		_esq.set_bone_pose_rotation(_osso["pontas" + l[0]], _graus(Vector3(0, 0, s * lerpf(20.0, 95.0, g))))
		_esq.set_bone_pose_rotation(_osso["polegar" + l[0]], _graus(Vector3(0, 0, s * lerpf(0.0, 34.0, g))))


func _poe(nome: String, q: Quaternion) -> void:
	(j[nome] as Node3D).quaternion = q
	_esq.set_bone_pose_rotation(_osso[nome], q)


## Pisca, mexe a boca quando fala e fecha a mão que segura a arma.
func _expressao(dt: float, acao: String) -> void:
	_pisca -= dt
	if _pisca < -0.13:
		_pisca = randf_range(1.6, 4.8)
	var olho: float = 1.0 if acao == "caiu" else clampf(1.0 - absf(_pisca + 0.065) / 0.065, 0.0, 1.0)
	var fala: float = 0.0
	if acao == "conversa":
		fala = clampf(0.35 + 0.45 * sin(_tempo * 13.0) + 0.3 * sin(_tempo * 7.3), 0.0, 1.0)
	elif acao in ["ri", "vitoria", "dano"] or acao.begins_with("corte"):
		fala = 0.55
	_boca = lerpf(_boca, fala, 1.0 - exp(-22.0 * dt))
	for m in _rosto:
		m.set_blend_shape_value(0, olho)
		m.set_blend_shape_value(1, _boca)
	var arma: String = "" if espada == null else "D"
	for l: String in ["E", "D"]:
		var fecha: float = 1.0 if l == arma else _solta # andando, os dedos ficam meio fechados, sem força
		if l != arma and acao in ["corte3", "impacto", "queda", "rolar", "monta", "impulso"]:
			fecha = 0.9
		_garra[l] = lerpf(_garra[l], fecha, 1.0 - exp(-14.0 * dt))


## Passo à frente durante os golpes, para não atacar "colado" no chão.
func _passo(p: Dictionary, t: float, lado: float) -> void:
	var a: float = sin(clampf(t * 1.25, 0.0, 1.0) * PI)
	p["coxaE"] = Vector3(34.0 * a * -lado, 0, -7)
	p["coxaD"] = Vector3(34.0 * a * lado, 0, 7)
	p["canelaE"] = Vector3(-22.0 * a - (24.0 * a if lado > 0.0 else 0.0), 0, 0)
	p["canelaD"] = Vector3(-22.0 * a - (24.0 * a if lado < 0.0 else 0.0), 0, 0)


const FROUXO: Dictionary = {"tronco": [1.7, 0.8], "cabeca": [1.45, 0.72], "bracoE": [1.6, 0.68], "bracoD": [1.6, 0.68], "anteE": [1.4, 0.62], "anteD": [1.4, 0.62], "maoE": [1.25, 0.6], "maoD": [1.25, 0.6]}


## Leva a junta até a pose como uma mola: arranca, passa do ponto e assenta.
func _mola(nome: String, alvo: Quaternion, duro: float, jeito: Array, dt: float) -> void:
	var w: float = minf(duro * float(jeito[0]), 62.0)
	var v: Vector3 = _gira_v.get(nome, Vector3.ZERO)
	var q: Quaternion = _pose[nome]
	var passos: int = clampi(ceili(dt * 120.0), 1, 4)
	var h: float = minf(dt, 0.05) / passos
	for i in passos:
		var e: Quaternion = alvo * q.inverse()
		if e.w < 0.0:
			e = -e
		var falta: Vector3 = Vector3(e.x, e.y, e.z) * 2.0
		v += (falta * w * w - v * 2.0 * float(jeito[1]) * w) * h
		var g: Vector3 = v * h
		var ang: float = g.length()
		if ang > 0.00001:
			q = (Quaternion(g / ang, ang) * q).normalized()
	_pose[nome] = q
	_gira_v[nome] = v


## Braços de quem anda e corre: cada um vai com a perna do outro lado. O ombro puxa, o cotovelo abre quando passa pelo
## quadril e fecha na frente, a mão cruza para dentro e chega por último, solta. JEITO = [amplitude, cotovelo, abertura, mão].
const JEITO: Dictionary = {"valete": [0.95, 0.0, 2.0, 1.0], "mago": [0.78, -8.0, 5.0, 0.8], "trovao": [1.12, 6.0, 0.0, 0.7], "flamejante": [1.0, -3.0, 4.0, 1.35]}
var _ombro: Dictionary = {"E": 0.0, "D": 0.0}
var _solta: float = 0.0

func _bracos(p: Dictionary, x: float, corre: float, andar: float) -> void:
	var g: Array = JEITO.get(quem, [0.9, 0.0, 2.0, 1.0])
	for l: Array in [["E", -1.0], ["D", 1.0]]:
		var lado: float = l[1]
		var c: float = TAU * (x - 0.19) + (PI if lado < 0.0 else 0.0)
		var amp: float = float(g[0]) * (1.0 + 0.07 * sin(_tempo * 1.3 + lado) + (0.05 if lado < 0.0 else 0.0)) # nunca dois passos iguais
		var s: float = sin(c + PI * 0.5 + 0.22 * sin(c)) # vai mais ligeiro do que volta
		var atraso: float = cos(c - 0.45)
		var mao: float = cos(c - 1.05)
		var frente: float = 0.5 + 0.5 * s
		var braco: Vector3 = Vector3(1.0 + 17.0 * s, lado * (10.0 + 7.0 * frente), lado * (7.0 + 2.0 * (1.0 - frente))).lerp(Vector3(-9.0 + 37.0 * s, lado * (2.0 + 10.0 * frente), lado * (12.0 + float(g[2]) + 8.0 * (1.0 - frente))), corre) * Vector3(amp, 1, 1)
		var ante: float = lerpf(17.0 + 11.0 * atraso, 80.0 + float(g[1]) + 19.0 * atraso - 9.0 * cos(2.0 * c - 0.6), corre)
		for n: Array in [["braco", braco, 0.12], ["ante", Vector3(ante, 0, 0), 0.0], ["mao", Vector3(3.0 - 13.0 * mao * float(g[3]), 0, lado * 5.0 * mao), 0.0]]:
			p[n[0] + l[0]] = _graus(n[1]).slerp(p[n[0] + l[0]], lerpf(1.0, n[2], andar))
		_ombro[l[0]] = lerpf(3.0, 9.0, corre) * s * amp * andar
	var vira: float = cos(TAU * (x - 0.19)) * andar * float(g[0])
	var pisa: float = cos(TAU * 2.0 * (x - 0.05)) * andar # duas vezes por ciclo: o corpo cede em cada pisada
	_soma(p, "quadril", Vector3(0, -lerpf(2.0, 5.0, corre) * vira, 0))
	_soma(p, "tronco", Vector3(-3.5 * corre * andar + lerpf(0.6, 2.2, corre) * pisa, lerpf(3.0, 9.0, corre) * vira, lerpf(0.8, 2.6, corre) * vira))
	_soma(p, "cabeca", Vector3(2.5 * corre * andar - lerpf(0.4, 1.5, corre) * pisa, -lerpf(1.0, 4.0, corre) * vira, -lerpf(0.6, 2.0, corre) * vira))


## O que faz cada herói parecer vivo parado: guarda de luta perto de inimigo e um gesto só dele quando está à toa.
func _vive(p: Dictionary, dt: float, andar: float, livre: bool, resp: float) -> void:
	for l: Array in [["E", 1.0], ["D", -1.0]]: # os ombros sobem quando enche o peito
		_esq.set_bone_pose_rotation(_osso["ombro" + l[0]], _graus(Vector3(0, -float(l[1]) * _ombro[l[0]], -float(l[1]) * (0.8 + 1.3 * resp + absf(_ombro[l[0]]) * 0.25))))
	var g: float = _alerta * (1.0 - andar)
	if g > 0.01:
		var ginga: float = sin(_tempo * 3.4)
		for n: Array in [["quadril", Vector3(-3, -18, 1.5 * ginga)], ["tronco", Vector3(-9.0 + 1.5 * ginga, -8, 0)], ["coxaE", Vector3(33.0 + 3.0 * ginga, 0, -9)], ["canelaE", Vector3(-42.0 - 5.0 * ginga, 0, 0)], ["peE", Vector3(10, 0, 5)],
				["coxaD", Vector3(3.0 + 3.0 * ginga, -14, 13)], ["canelaD", Vector3(-32.0 - 5.0 * ginga, 0, 0)], ["peD", Vector3(26, 0, -6)]]:
			_mistura(p, n[0], n[1], g)
		var maos: Array = [["bracoE", Vector3(48.0 + 3.0 * ginga, 0, -24)], ["anteE", Vector3(66, 0, 0)], ["bracoD", Vector3(34.0 - 3.0 * ginga, 0, 22)], ["anteD", Vector3(62, 0, 0)]]
		if quem == "valete":
			maos = [["bracoE", Vector3(40, 0, -30)], ["anteE", Vector3(58, 0, 0)], ["bracoD", Vector3(24.0 - 2.0 * ginga, 0, 26)], ["anteD", Vector3(52, 0, 0)]]
		elif quem == "mago":
			maos = [["bracoE", Vector3(66, 0, -20)], ["anteE", Vector3(34, 0, 0)], ["maoE", Vector3(44, 0, 0)], ["bracoD", Vector3(38, 0, 30)], ["anteD", Vector3(84, 0, 0)], ["maoD", Vector3(30, 0, 0)]]
		for n: Array in maos:
			_mistura(p, n[0], n[1], g)
	_quieto = _quieto + dt if livre and andar < 0.02 and olhar == null else 0.0
	if _mania < 0.0 and _quieto > 4.5:
		_mania = 0.0
	if _mania >= 0.0:
		_mania += dt / 2.8
		if _mania >= 1.0 or _quieto <= 0.0:
			_mania = -1.0
			_quieto = minf(_quieto, -randf_range(2.0, 6.0))
	var u: float = maxf(0.0, _mania)
	var m: float = smoothstep(0.0, 0.2, u) * (1.0 - smoothstep(0.78, 1.0, u))
	if espada != null and quem == "valete": # roda o bastão entre os dedos
		espada.rotation.y = 0.0
		espada.rotation.x = -PI * 0.5 + (TAU * 3.0 * smoothstep(0.15, 0.82, u) if m > 0.0 else 0.0)
	if m > 0.0:
		var g2: Array = []
		match quem:
			"valete":
				g2 = [["bracoD", Vector3(58, 0, 30)], ["anteD", Vector3(50, 0, 0)], ["maoD", Vector3(-10, 0, 0)], ["cabeca", Vector3(-6, -22, 4)], ["bracoE", Vector3(-10, 0, -26)], ["anteE", Vector3(60, 0, 0)]]
			"mago": # faz uma runa girar em cima da palma
				g2 = [["bracoD", Vector3(34, 0, 14)], ["anteD", Vector3(78, 0, 0)], ["maoD", Vector3(-28, 0, 0)], ["cabeca", Vector3(-16, -16, 0)]]
			"trovao": # estala faíscas entre os dedos
				g2 = [["bracoD", Vector3(46, -10, 12)], ["anteD", Vector3(92, 0, 0)], ["maoD", Vector3(16, 0, 0)], ["cabeca", Vector3(-12, -18, -5)], ["bracoE", Vector3(-8, 0, -20)], ["anteE", Vector3(40, 0, 0)]]
			_: # joga o cabelo para trás com a mão
				var jeito: float = smoothstep(0.3, 0.6, u)
				g2 = [["bracoD", Vector3(118.0 - 40.0 * jeito, 0, 26.0 + 46.0 * jeito)], ["anteD", Vector3(118.0 - 60.0 * jeito, 0, 0)], ["cabeca", Vector3(-6.0 + 22.0 * sin(jeito * PI), 14.0 - 34.0 * jeito, 8.0 - 12.0 * jeito)], ["tronco", Vector3(2, 6.0 - 12.0 * jeito, 3)]]
		for n: Array in g2:
			_mistura(p, n[0], n[1], m)
	if quem == "mago":
		if _luz_mao == null:
			_luz_mao = Multi.circulo(self, 1, 0.01, Multi.JADE, 1.6)
			_luz_mao.top_level = true
		_luz_mao.visible = m > 0.02
		_luz_mao.global_position = mao("D") + Vector3(0, 0.16 + 0.02 * sin(_tempo * 3.0), 0)
		_luz_mao.global_rotation = Vector3(-0.75, global_rotation.y + PI, 0)
		_luz_mao.scale = Vector3.ONE * maxf(0.01, 0.42 * m)
	elif quem == "trovao" and m > 0.6 and randf() < dt * 14.0:
		var q := Vector3(randf_range(-1, 1), randf_range(-0.3, 1), randf_range(-1, 1)) * 0.17
		Efeito.raio(get_parent(), mao("D") + q, mao("D") - q * 0.7, 0.14)


## Altura dos olhos, no mundo.
func cabeca() -> Vector3:
	return (j["cabeca"] as Node3D).global_position + (j["cabeca"] as Node3D).global_basis.y.normalized() * 0.1


func mao(l: String) -> Vector3:
	return (_punho[l] as Node3D).global_position


## Cabelo e barra do casaco: pontos que correm atrás do corpo presos por uma mola.
func _balanca(dt: float, vel: float) -> void:
	var cab: Transform3D = (j["cabeca"] as Node3D).global_transform
	var quad: Transform3D = (j["quadril"] as Node3D).global_transform
	var onde: Array[Vector3] = [cab * Vector3(0, -0.05, 0.08), cab * Vector3(0, -0.24, 0.1), quad.origin + Vector3(0, -0.6, 0)]
	if _molas.is_empty() or _molas[0].distance_to(onde[0]) > 3.0:
		_molas = [onde[0], onde[1], onde[2], Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	var inv: Basis = _esq.global_basis.inverse()
	var passos: int = clampi(ceili(dt * 90.0), 1, 4)
	var h: float = minf(dt, 0.05) / passos
	var ar := Vector3(sin(_tempo * 0.9) + 0.5 * sin(_tempo * 2.3), 0, cos(_tempo * 0.7)) * 1.1 + sopra
	var d: Array[Vector3] = []
	for i in 3:
		var w: float = [13.0, 8.0, 8.5][i]
		var v: Vector3 = _molas[3 + i]
		var x: Vector3 = _molas[i]
		for k in passos:
			v += ((onde[i] - x) * w * w - v * 2.0 * 0.32 * w + ar * [0.5, 1.0, 0.8][i]) * h
			x += v * h
		_molas[i] = x
		_molas[3 + i] = v
		var falta: Vector3 = x - onde[i]
		var lim: float = [0.11, 0.2, 0.34][i]
		falta *= lim / (lim + falta.length())
		falta.y = minf(falta.y, 0.03) # não vira para cima do rosto
		d.append(inv * falta)
	var para: Transform3D = _esq.global_transform.affine_inverse()
	var vento: float = clampf(0.25 + vel / 6.0 + sopra.length() * 0.03, 0.0, 1.4)
	_fio.set_shader_parameter("pivo", para * (cab * CABECA))
	_fio.set_shader_parameter("cima", (inv * cab.basis.y).normalized())
	_fio.set_shader_parameter("meio", d[0])
	_fio.set_shader_parameter("ponta", d[1])
	_fio.set_shader_parameter("vento", vento)
	if _traje != null:
		_traje.set_shader_parameter("barra", d[2])
		_traje.set_shader_parameter("eixo", para * quad.origin)
		_traje.set_shader_parameter("vento", vento)
	sopra = sopra.lerp(Vector3.ZERO, 1.0 - exp(-4.0 * dt))


func _detalhes(dt: float, vel: float, vy: float, defende: bool) -> void:
	_balanca(dt, vel)
	if _pedra != null:
		_pedra.rotation.y += dt * 2.2
		_pedra.position.y = 0.93 + 0.012 * sin(_tempo * 2.6)
	var sopro: float = clampf(vel / 5.2, 0.0, 1.7)
	for n in _panos.size():
		var esq: Skeleton3D = _panos[n][0]
		var ang: Array = _panos[n][1]
		# desconta a inclinação das costas: o pano cai para baixo, não acompanha o corpo
		var costas: float = rad_to_deg(asin(clampf(_costas.global_basis.y.normalized().dot(-global_basis.z.normalized()), -1.0, 1.0)))
		for i in ang.size():
			var alvo: float = (-13.0 - 22.0 * sopro if i == 0 else 3.5 - 7.0 * sopro) + clampf(vy, -9.0, 4.0) * (4.0 if i == 0 else 1.0)
			if i == 0:
				alvo += clampf(costas, -10.0, 40.0)
			alvo += sin(_tempo * (2.2 + 5.0 * sopro) - i * 0.8 + n) * (0.8 + 5.0 * sopro)
			ang[i] = lerpf(ang[i], clampf(alvo, -95.0, 30.0 if i == 0 else 9.0), 1.0 - exp(-(10.0 - 1.1 * i) * dt))
			esq.set_bone_pose_rotation(i, Quaternion(Vector3.RIGHT, deg_to_rad(ang[i])))
	if escudo_luz != null:
		var e: float = 1.0 if defende else 0.01
		escudo_luz.scale = Vector3.ONE * lerpf(escudo_luz.scale.x, e, 1.0 - exp(-18.0 * dt))
		escudo_luz.visible = escudo_luz.scale.x > 0.03


## Clarão quando apanha ou fica protegido.
func brilho(m: Material) -> void:
	for mi in _malhas:
		if mi.material_override != _fio: # o cabelo se mexe no desenho: clareia por dentro
			mi.material_overlay = m
	_fio.set_shader_parameter("clarao", 0.0 if m == null else 0.5)


## Some quando a câmera fica colada (parede atrás), para não ver por dentro da cabeça.
func transparency_perto(dist: float) -> void:
	giro.visible = dist > 1.25


## Abre, bate forte quando sobe e plana quando desce.
func asas(dt: float, voando: bool, subindo: bool = false) -> void:
	_asa_abre = move_toward(_asa_abre, 1.0 if voando else 0.0, dt * (3.6 if voando else 3.0))
	_bate += dt * (11.5 if subindo else 4.5)
	var forca: float = 1.0 if subindo else 0.3
	var k: float = _asa_abre * _asa_abre * (3.0 - 2.0 * _asa_abre)
	for i in _asas.size():
		var sx: float = -1.0 if i == 0 else 1.0
		_asas[i].visible = _asa_abre > 0.02
		_asas[i].scale = Vector3.ONE * lerpf(0.25, 1.12, k)
		# fechada: dobrada nas costas; aberta: esticada para os lados
		_asas[i].rotation = Vector3(0.12, -sx * lerpf(1.25, 0.28 + 0.16 * forca * cos(_bate), k), sx * lerpf(-0.5, 0.2 + 0.5 * forca * sin(_bate), k))
		_pontas[i].rotation = Vector3(0, -sx * lerpf(1.3, 0.1, k), sx * lerpf(-1.4, 0.05 + 0.5 * forca * sin(_bate - 0.9), k))
