class_name Boneco
extends Node3D
## Personagem articulado feito por código. Frente = -Z. As poses são ângulos em graus por articulação,
## e cada articulação persegue a pose com suavidade (nada "pula" de uma posição para outra).

const LATAO := Color(0.86, 0.62, 0.26)
const ACO := Color(0.74, 0.78, 0.85)
const VIOLETA := Color(0.62, 0.32, 1.0)

const VISUAIS: Dictionary = {
	"nara": {"pele": Color(0.5, 0.33, 0.235), "cabelo": Color(0.14, 0.075, 0.06), "penteado": "coque", "roupa": Color(0.16, 0.25, 0.5),
		"manga": Color(0.16, 0.25, 0.5), "calca": Color(0.82, 0.74, 0.6), "bota": Color(0.42, 0.22, 0.13), "olho": Color(0.5, 0.27, 0.1),
		"cilios": true, "detalhe": Color(0.75, 0.1, 0.17), "heroi": true},
	"teo": {"pele": Color(0.8, 0.6, 0.47), "cabelo": Color(0.08, 0.075, 0.11), "penteado": "espetado", "roupa": Color(0.8, 0.36, 0.14),
		"manga": Color(0.8, 0.36, 0.14), "calca": Color(0.24, 0.3, 0.43), "bota": Color(0.36, 0.2, 0.13), "olho": Color(0.14, 0.44, 0.54),
		"detalhe": Color(0.95, 0.68, 0.14), "heroi": true},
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
	"rainha": {"pele": Color(0.86, 0.8, 0.93), "cabelo": Color(0.3, 0.1, 0.45), "penteado": "rainha", "roupa": Color(0.27, 0.12, 0.46),
		"manga": Color(0.36, 0.17, 0.58), "calca": Color(0.2, 0.1, 0.34), "bota": Color(0.86, 0.62, 0.26), "olho": Color(0.75, 0.3, 1.0),
		"cilios": true, "brava": true, "vestido": Color(0.27, 0.12, 0.46), "detalhe": Color(0.7, 0.12, 0.4), "tamanho": 1.75},
	"aurora": {"pele": Color(0.72, 0.5, 0.36), "cabelo": Color(0.93, 0.93, 1.0), "penteado": "idosa", "roupa": Color(0.62, 0.42, 0.78),
		"manga": Color(0.62, 0.42, 0.78), "calca": Color(0.4, 0.28, 0.5), "bota": Color(0.4, 0.26, 0.2), "olho": Color(0.45, 0.3, 0.6),
		"cilios": true, "vestido": Color(0.62, 0.42, 0.78), "detalhe": Color(0.95, 0.8, 0.45), "tamanho": 0.94},
}

var visual: Dictionary
var quem: String
var giro := Node3D.new()   # gira o corpo inteiro no rolamento
var j: Dictionary = {}     # articulações
var classe: String = "guerreiro"
var espada: Node3D # a arma: espada, arco ou cajado
var _corda: Array[Node3D] = []
var _flecha: Node3D
var _puxa: float = 0.0
var _pedra: Node3D # cristal do cajado
var escudo_luz: MeshInstance3D
var _asas: Array[Node3D] = []
var _pontas: Array[Node3D] = []
var _asa_abre: float = 0.0
var _bate: float = 0.0 # onde está a batida das asas
var _pose: Dictionary = {} # ângulos atuais
var _panos: Array[Array] = []
var _olhos: Node3D
var _pisca: float = 2.0
var _fase: float = 0.0
var _tempo: float = randf() * 9.0
var _pouso: float = 0.0
var _no_chao: bool = true
var _quadril_y: float = 0.0
var _malhas: Array[MeshInstance3D] = []
signal pisou


func monta(id: String, qual: String = "guerreiro") -> void:
	quem = id
	classe = qual
	visual = Classe.veste(VISUAIS[id], id, qual)
	scale = Vector3.ONE * float(visual.get("tamanho", 1.0))
	giro.position.y = 0.8
	add_child(giro)
	_junta("quadril", giro, Vector3.ZERO)
	_junta("tronco", j["quadril"], Vector3(0, 0.06, 0))
	_junta("cabeca", j["tronco"], Vector3(0, 0.53, 0))
	for l: Array in [["E", -1.0], ["D", 1.0]]:
		var s: float = l[1]
		_junta("braco" + l[0], j["tronco"], Vector3(s * 0.255, 0.42, 0))
		_junta("ante" + l[0], j["braco" + l[0]], Vector3(0, -0.25, 0))
		_junta("mao" + l[0], j["ante" + l[0]], Vector3(0, -0.25, 0))
		_junta("coxa" + l[0], j["quadril"], Vector3(s * 0.115, -0.04, 0))
		_junta("canela" + l[0], j["coxa" + l[0]], Vector3(0, -0.34, 0))
		_junta("pe" + l[0], j["canela" + l[0]], Vector3(0, -0.33, 0))
	_corpo()
	_cabeca()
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
	_pose[nome] = Vector3.ZERO


# ------------------------------------------------------------------ modelo

func _corpo() -> void:
	var v: Dictionary = visual
	var pele: Color = v["pele"]
	var roupa: Color = v["roupa"]
	var manga: Color = v["manga"]
	var calca: Color = v["calca"]
	var bota: Color = v["bota"]
	var f := Forma.new()
	f.caixa(Vector3(0.39, 0.2, 0.28), Vector3(0, 0, 0), calca, Vector3.ZERO, 0.08)
	if v.has("vestido"): # saia comprida em camadas, com barra dourada
		var pano: Color = v["vestido"]
		f.cil(0.34, 0.2, 0.34, Vector3(0, -0.12, 0), pano.lightened(0.05), Vector3.ZERO, Forma.FOSCO, 24)
		f.cil(0.5, 0.31, 0.46, Vector3(0, -0.48, 0.02), pano, Vector3.ZERO, Forma.FOSCO, 24)
		f.anel(0.45, 0.525, Vector3(0, -0.7, 0.02), v["detalhe"] if quem == "aurora" else LATAO, Vector3.ZERO, Forma.FOSCO if quem == "aurora" else Forma.METAL)
		f.anel(0.3, 0.355, Vector3(0, -0.28, 0.01), v["detalhe"] if quem == "aurora" else LATAO, Vector3.ZERO, Forma.FOSCO if quem == "aurora" else Forma.METAL)
	elif v.has("saia"):
		f.cil(0.36, 0.2, 0.42, Vector3(0, -0.14, 0), v["saia"], Vector3.ZERO, Forma.FOSCO, 20)
		f.anel(0.33, 0.385, Vector3(0, -0.34, 0), (v["saia"] as Color).lightened(0.25))
	else:
		f.cil(0.265, 0.205, 0.17, Vector3(0, -0.03, 0), roupa.darkened(0.12), Vector3.ZERO, Forma.FOSCO, 20)
	f.no(j["quadril"])

	f = Forma.new()
	f.caixa(Vector3(0.43, 0.46, 0.29), Vector3(0, 0.24, 0), roupa, Vector3.ZERO, 0.12)
	f.caixa(Vector3(0.45, 0.075, 0.32), Vector3(0, 0.045, 0), bota, Vector3.ZERO, 0.03)
	f.caixa(Vector3(0.11, 0.1, 0.04), Vector3(0, 0.045, -0.165), LATAO, Vector3.ZERO, 0.02, Forma.METAL)
	f.cil(0.075, 0.07, 0.14, Vector3(0, 0.5, 0), pele)
	if v.has("avental"):
		f.caixa(Vector3(0.3, 0.36, 0.05), Vector3(0, 0.19, -0.135), v["avental"], Vector3.ZERO, 0.02)
		f.caixa(Vector3(0.32, 0.4, 0.04), Vector3(0, -0.14, -0.27), v["avental"], Vector3(-22, 0, 0), 0.02)
	if quem == "nara":
		f.anel(0.1, 0.215, Vector3(0, 0.47, 0), v["detalhe"], Vector3(4, 0, 0))
		f.bola(0.05, Vector3(0.1, 0.42, -0.155), LATAO, Vector3(1, 1, 0.5), Vector3.ZERO, Forma.METAL)
		f.osso(Vector3(-0.19, 0.42, -0.13), Vector3(0.21, 0.08, -0.16), 0.02, 0.02, bota)
		f.osso(Vector3(-0.19, 0.42, 0.13), Vector3(0.21, 0.08, 0.16), 0.02, 0.02, bota)
		f.caixa(Vector3(0.12, 0.2, 0.24), Vector3(0.27, -0.05, 0.02), bota.lightened(0.16), Vector3.ZERO, 0.04)
		f.caixa(Vector3(0.135, 0.11, 0.26), Vector3(0.273, 0.01, 0.02), bota, Vector3.ZERO, 0.03)
	elif quem == "teo":
		var casaco := Color(0.23, 0.24, 0.3)
		for sx: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.12, 0.5, 0.325), Vector3(sx * 0.172, 0.21, 0), casaco, Vector3.ZERO, 0.05)
		f.caixa(Vector3(0.42, 0.5, 0.05), Vector3(0, 0.21, 0.145), casaco, Vector3.ZERO, 0.02)
		f.anel(0.09, 0.22, Vector3(0, 0.47, 0), v["detalhe"], Vector3(6, 0, 0))
		f.anel(0.08, 0.195, Vector3(0, 0.515, 0), (v["detalhe"] as Color).darkened(0.1), Vector3(-5, 0, 8))
		for i in 3:
			f.anel(0.02, 0.045, Vector3(-0.17 + i * 0.075 - (0.0 if i < 2 else -0.12), 0.0, -0.17), LATAO, Vector3(90, 0, 0), Forma.METAL)
	elif v.has("pele_animal"): # gola de pele do Norte
		for i in 11:
			var a: float = TAU * i / 11.0
			f.bola(0.1, Vector3(cos(a) * 0.18, 0.46, sin(a) * 0.14), Color(0.86, 0.82, 0.78).darkened(0.1 * (i % 2)))
	elif quem == "rainha": # gola alta em leque e um relógio sem ponteiros no peito
		for i in 9:
			var a: float = -1.35 + 2.7 * i / 8.0
			var pe := Vector3(sin(a) * 0.15, 0.44, 0.03 + cos(a) * 0.13)
			f.osso(pe, pe + Vector3(sin(a) * 0.2, 0.36, cos(a) * 0.14), 0.05, 0.012, VIOLETA.lerp(v["detalhe"], 0.5 * (i % 2)))
		for sx: float in [-1.0, 1.0]:
			f.bola(0.115, Vector3(sx * 0.25, 0.43, 0), LATAO, Vector3(1.1, 0.7, 1.1), Vector3(0, 0, sx * -18), Forma.METAL)
			f.osso(Vector3(sx * 0.27, 0.47, 0), Vector3(sx * 0.44, 0.62, 0.02), 0.05, 0.008, LATAO, Forma.METAL)
		f.cil(0.095, 0.095, 0.03, Vector3(0, 0.28, -0.155), LATAO, Vector3(90, 0, 0), Forma.METAL, 20)
		f.cil(0.075, 0.075, 0.036, Vector3(0, 0.28, -0.158), VIOLETA.lightened(0.35), Vector3(90, 0, 0), Forma.BRILHO, 20)
	elif quem == "cora":
		f.caixa(Vector3(0.05, 0.4, 0.31), Vector3(-0.1, 0.27, 0), roupa.lightened(0.2), Vector3.ZERO, 0.02)
		f.caixa(Vector3(0.05, 0.4, 0.31), Vector3(0.1, 0.27, 0), roupa.lightened(0.2), Vector3.ZERO, 0.02)
	elif quem == "bento":
		f.anel(0.09, 0.2, Vector3(0, 0.47, 0), v["detalhe"], Vector3(8, 0, 0))
	elif quem == "odila":
		f.anel(0.1, 0.2, Vector3(0, 0.46, 0), Color(0.75, 0.68, 0.85), Vector3(8, 0, 0))
		f.cil(0.06, 0.06, 0.025, Vector3(0, 0.3, -0.175), LATAO, Vector3(90, 0, 0), Forma.METAL)
		f.cil(0.047, 0.047, 0.03, Vector3(0, 0.3, -0.176), Color(0.95, 0.93, 0.85), Vector3(90, 0, 0))
	f.no(j["tronco"])

	for l: Array in [["E", -1.0], ["D", 1.0]]:
		var s: float = l[1]
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(0, -0.25, 0), 0.092, 0.07, manga)
		f.no(j["braco" + l[0]])
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(0, -0.23, 0), 0.068, 0.052, manga if quem != "teo" else pele)
		if quem == "nara" and s < 0.0:
			f.cil(0.068, 0.08, 0.17, Vector3(0, -0.14, 0), LATAO, Vector3.ZERO, Forma.METAL)
		elif visual.has("heroi"):
			f.cil(0.065, 0.075, 0.13, Vector3(0, -0.16, 0), bota)
		f.no(j["ante" + l[0]])
		f = Forma.new()
		var luva: Color = Color(0.25, 0.17, 0.14) if quem == "teo" else pele
		f.bola(0.075, Vector3(0, -0.04, 0), luva, Vector3(0.8, 1.05, 1.0))
		f.osso(Vector3(-s * 0.03, -0.02, -0.055), Vector3(-s * 0.045, -0.075, -0.075), 0.026, 0.022, pele)
		f.osso(Vector3(0, -0.09, -0.035), Vector3(0, -0.105, 0.03), 0.032, 0.03, pele)
		f.no(j["mao" + l[0]])
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(0, -0.34, 0), 0.105, 0.08, calca)
		f.no(j["coxa" + l[0]])
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(0, -0.28, 0), 0.08, 0.07, calca)
		f.cil(0.085, 0.105, 0.2, Vector3(0, -0.22, 0), bota)
		f.anel(0.08, 0.122, Vector3(0, -0.12, 0), bota.lightened(0.18))
		f.no(j["canela" + l[0]])
		f = Forma.new()
		f.caixa(Vector3(0.165, 0.12, 0.29), Vector3(0, -0.035, -0.05), bota, Vector3.ZERO, 0.055)
		f.caixa(Vector3(0.175, 0.04, 0.3), Vector3(0, -0.085, -0.05), bota.darkened(0.5), Vector3.ZERO, 0.018)
		f.no(j["pe" + l[0]])


func _cabeca() -> void:
	var v: Dictionary = visual
	var pele: Color = v["pele"]
	var cab: Color = v["cabelo"]
	var c := Node3D.new()
	c.position = Vector3(0, 0.255, 0)
	(j["cabeca"] as Node3D).add_child(c)
	var f := Forma.new()
	# cabeça lisa, uma peça só: sem queixo separado (era isso que parecia barba)
	f.bola(0.29, Vector3.ZERO, pele, Vector3(1.0, 1.0, 0.95))
	for sx: float in [-1.0, 1.0]:
		f.bola(0.06, Vector3(sx * 0.285, -0.02, 0.01), pele, Vector3(0.55, 1.0, 0.8))
		f.bola(0.045, Vector3(sx * 0.16, -0.095, -0.209), pele.lerp(Color(0.95, 0.35, 0.3), 0.28), Vector3(1.0, 0.62, 0.2), Vector3(0, -sx * 35, 0)) # bochecha
		var bravo: float = 7.0 if v.has("heroi") else -8.0 # herói decidido, aldeão simpático
		if v.has("brava"): # sobrancelha caída para o meio
			f.osso(Vector3(sx * 0.045, 0.088, -0.279), Vector3(sx * 0.125, 0.128, -0.258), 0.013, 0.016, cab)
			f.osso(Vector3(sx * 0.125, 0.128, -0.258), Vector3(sx * 0.195, 0.162, -0.205), 0.016, 0.006, cab)
		elif v["penteado"] not in ["gorro"]:
			f.caixa(Vector3(0.105, 0.024, 0.03), Vector3(sx * 0.112, 0.122, -0.247), cab if v["penteado"] != "idosa" else Color(0.7, 0.7, 0.74), Vector3(14, -sx * 22, sx * bravo), 0.01)
	f.bola(0.031, Vector3(0, -0.05, -0.283), pele.lightened(0.05), Vector3(1.0, 0.85, 0.9))
	# sorriso leve desenhado sobre a pele
	var ant := Vector3.ZERO
	for i in 7:
		var x: float = -0.05 + 0.1 * i / 6.0
		var y: float = -0.135 + 0.018 * pow(x / 0.05, 2.0) * (-1.0 if v.has("brava") else 1.0)
		var p := Vector3(x, y, -0.95 * sqrt(0.0841 - x * x - y * y) - 0.002)
		if i > 0:
			f.osso(ant, p, 0.007, 0.007, Color(0.42, 0.13, 0.12) if not v.has("brava") else Color(0.55, 0.05, 0.35))
		ant = p
	if v.has("brava"): # sombra nos olhos
		for sx: float in [-1.0, 1.0]:
			f.bola(0.082, Vector3(sx * 0.112, 0.022, -0.222), Color(0.48, 0.2, 0.62), Vector3(0.95, 1.1, 0.5), Vector3(0, -sx * 20, 0))
	if v.has("sardas"):
		for s: Vector2 in [Vector2(-0.13, -0.05), Vector2(-0.17, -0.06), Vector2(-0.15, -0.08), Vector2(0.13, -0.05), Vector2(0.17, -0.06), Vector2(0.15, -0.08)]:
			f.bola(0.008, Vector3(s.x, s.y, -0.95 * sqrt(0.0841 - s.x * s.x - s.y * s.y) - 0.002), Color(0.72, 0.42, 0.28))
	if v.has("oculos"):
		for sx: float in [-1.0, 1.0]:
			f.anel(0.068, 0.084, Vector3(sx * 0.108, -0.005, -0.285), LATAO, Vector3(90, 0, 0), Forma.METAL)
		f.osso(Vector3(-0.03, 0.005, -0.292), Vector3(0.03, 0.005, -0.292), 0.007, 0.007, LATAO, Forma.METAL)
	if v.has("barba"):
		for i in 11:
			var a: float = -1.25 + 2.5 * i / 10.0
			f.bola(0.075, Vector3(sin(a) * 0.23, -0.17 - 0.06 * cos(a), -cos(a) * 0.19 - 0.02), cab)
			f.bola(0.055, Vector3(sin(a) * 0.17, -0.24 - 0.05 * cos(a), -cos(a) * 0.15 - 0.03), cab)
	_cabelo(f, v["penteado"], cab)
	f.no(c)
	# olhos numa peça separada, para piscar
	_olhos = Node3D.new()
	c.add_child(_olhos)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.068, Vector3(sx * 0.108, 0, -0.232), Color(0.98, 0.98, 1.0), Vector3(0.86, 1.18, 0.55), Vector3(0, -sx * 16, 0))
		f.bola(0.045, Vector3(sx * 0.106, -0.004, -0.258), v["olho"], Vector3(0.9, 1.15, 0.5), Vector3(0, -sx * 12, 0))
		f.bola(0.026, Vector3(sx * 0.105, -0.004, -0.275), Color(0.03, 0.02, 0.04), Vector3(0.9, 1.2, 0.5))
		f.bola(0.011, Vector3(sx * 0.105 + 0.014, 0.022, -0.286), Color.WHITE)
		if v.has("cilios"):
			f.osso(Vector3(sx * 0.062, 0.079, -0.26), Vector3(sx * 0.115, 0.083, -0.252), 0.009, 0.01, Color(0.08, 0.04, 0.05))
			f.osso(Vector3(sx * 0.115, 0.083, -0.252), Vector3(sx * 0.178, 0.062, -0.222), 0.01, 0.006, Color(0.08, 0.04, 0.05))
	f.no(_olhos, false)


func _cabelo(f: Forma, estilo: String, cor: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	if estilo == "gorro":
		f.bola(0.3, Vector3(0, 0.1, 0.035), visual["detalhe"], Vector3(1.0, 0.93, 0.93))
		f.anel(0.235, 0.32, Vector3(0, 0.13, 0.015), (visual["detalhe"] as Color).lightened(0.15), Vector3(-10, 0, 0))
		f.bola(0.07, Vector3(0, 0.37, 0.05), Color(0.95, 0.92, 0.85))
		return
	if estilo == "turbante":
		var pano: Color = visual["detalhe"]
		f.bola(0.3, Vector3(0, 0.08, 0.04), pano, Vector3(1.0, 0.95, 0.95))
		for i in 4: # voltas do pano
			f.anel(0.2 - 0.025 * i, 0.34 - 0.03 * i, Vector3(0, 0.15 + 0.065 * i, 0.02), pano.lightened(0.12 * (i % 2)), Vector3(-10 + 7 * i, 0, 9 * (1 if i % 2 == 0 else -1)))
		f.bola(0.05, Vector3(0, 0.2, -0.31), Color(0.1, 0.75, 0.7), Vector3(1, 1.2, 0.6))
		f.osso(Vector3(0, 0.24, -0.3), Vector3(0.03, 0.5, -0.24), 0.035, 0.01, Color(0.98, 0.95, 0.85))
		return
	if estilo == "robo": # tampa de metal, antena e fones
		f.bola(0.3, Vector3(0, 0.06, 0.05), cor, Vector3(1.0, 0.96, 0.95), Vector3.ZERO, Forma.METAL)
		f.anel(0.27, 0.325, Vector3(0, 0.15, 0.03), visual["detalhe"], Vector3(-6, 0, 0))
		f.osso(Vector3(0, 0.33, 0.04), Vector3(0, 0.55, 0.04), 0.02, 0.014, cor, Forma.METAL)
		f.bola(0.055, Vector3(0, 0.58, 0.04), Futuro.ROSA, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
		for sx: float in [-1.0, 1.0]:
			f.cil(0.1, 0.1, 0.09, Vector3(sx * 0.31, 0.0, 0.02), visual["detalhe"], Vector3(0, 0, 90))
			f.cil(0.05, 0.05, 0.11, Vector3(sx * 0.32, 0.0, 0.02), Futuro.CIANO, Vector3(0, 0, 90), Forma.BRILHO)
		return
	f.bola(0.3, Vector3(0, 0.055, 0.05), cor, Vector3(1.0, 0.96, 0.95))
	match estilo:
		"neon": # topete jogado para o lado, com fones de luz
			for i in 9:
				var t: float = i / 8.0
				var d := Vector3(-0.2 + 0.4 * t, 0.24 + 0.06 * sin(t * PI), -0.13 + 0.05 * absf(t - 0.5))
				f.osso(d, d + Vector3(0.13, 0.13 - 0.12 * t, 0.02), 0.095, 0.02, cor.lightened(0.1 * (i % 3)))
			for i in 7:
				var a: float = 0.25 + (PI - 0.5) * i / 6.0
				var d := Vector3(cos(a) * 0.24, 0.0, sin(a) * 0.23 + 0.05)
				f.osso(d, Vector3(d.x * 1.2, -0.23, d.z * 1.25), 0.1, 0.03, cor.darkened(0.08 * (i % 2)))
			f.anel(0.305, 0.345, Vector3(0, 0.03, 0.03), Color(0.95, 0.95, 1.0), Vector3(90, 0, 0))
			for sx: float in [-1.0, 1.0]:
				f.cil(0.095, 0.095, 0.08, Vector3(sx * 0.315, 0.0, 0.02), Color(0.95, 0.95, 1.0), Vector3(0, 0, 90))
				f.cil(0.06, 0.06, 0.1, Vector3(sx * 0.32, 0.0, 0.02), visual["detalhe"], Vector3(0, 0, 90), Forma.BRILHO)
		"elmo":
			f.bola(0.315, Vector3(0, 0.075, 0.025), ACO.darkened(0.12), Vector3(1.0, 0.97, 0.98), Vector3.ZERO, Forma.METAL)
			f.anel(0.255, 0.335, Vector3(0, 0.14, 0.01), LATAO, Vector3(-8, 0, 0), Forma.METAL)
			f.caixa(Vector3(0.05, 0.3, 0.6), Vector3(0, 0.25, 0.02), LATAO, Vector3(-6, 0, 0), 0.02, Forma.METAL)
			for sx: float in [-1.0, 1.0]:
				f.osso(Vector3(sx * 0.27, 0.2, 0.02), Vector3(sx * 0.46, 0.27, 0.0), 0.075, 0.06, Color(0.92, 0.88, 0.78))
				f.osso(Vector3(sx * 0.46, 0.27, 0.0), Vector3(sx * 0.5, 0.52, -0.04), 0.06, 0.01, Color(0.92, 0.88, 0.78))
				if not visual.has("barba"): # tranças compridas
					for i in 6:
						f.bola(0.07 - 0.006 * i, Vector3(sx * (0.25 + 0.012 * i), -0.06 - 0.085 * i, -0.06 - 0.02 * i), cor.darkened(0.08 * (i % 2)))
					f.anel(0.02, 0.05, Vector3(sx * 0.32, -0.53, -0.17), LATAO, Vector3.ZERO, Forma.METAL)
		"coque":
			for i in 34: # cachos em volta, deixando o rosto livre
				var a: float = i * 2.399
				var y: float = -0.06 + 0.33 * i / 33.0
				var r: float = sqrt(maxf(0.0, 0.092 - y * y))
				var p := Vector3(cos(a) * r, y + 0.03, sin(a) * r + 0.045)
				if p.z < -0.08 and p.y < 0.19:
					p.y = 0.2
					p.z = maxf(p.z, -0.17)
				f.bola(snappedf(rng.randf_range(0.062, 0.085), 0.006), p, cor.lightened(rng.randf() * 0.08))
			for i in 16 if classe != "mago" else 0: # o coque não cabe no chapéu
				var a: float = i * 2.399
				var y: float = -1.0 + 2.0 * i / 15.0
				var r: float = sqrt(1.0 - y * y)
				f.bola(0.078, Vector3(cos(a) * r * 0.12, 0.43 + y * 0.1, 0.1 + sin(a) * r * 0.12), cor.lightened(rng.randf() * 0.09))
			f.anel(0.085, 0.14, Vector3(0, 0.315, 0.09), Color(0.9, 0.48, 0.22), Vector3(12, 0, 0), Forma.METAL)
		"espetado":
			for i in 24:
				var a: float = i * 2.399
				var y: float = 0.03 + 0.24 * i / 23.0
				var r: float = sqrt(maxf(0.0, 0.088 - y * y))
				var d := Vector3(cos(a) * r, y, sin(a) * r + 0.03)
				if classe == "mago" and y > 0.12: # debaixo do chapéu
					continue
				if d.z < -0.1:
					d.y = maxf(d.y, 0.2)
				var ponta: Vector3 = d + Vector3(d.x * 0.45, 0.1, 0.07 if d.z > 0.0 else -0.05)
				var mecha: Color = Color(0.92, 0.92, 0.97) if i == 13 or i == 5 else cor.lightened(rng.randf() * 0.05)
				f.osso(d, ponta, 0.075, 0.008, mecha)
		"selvagem": # cabeleira solta com um osso amarrado
			for i in 19:
				var a: float = i * 2.399
				var y: float = -0.05 + 0.3 * i / 18.0
				var r: float = sqrt(maxf(0.0, 0.09 - y * y))
				var d := Vector3(cos(a) * r, y, sin(a) * r + 0.04)
				if d.z < -0.06:
					d.y = maxf(d.y, 0.19)
				var cai: float = -0.14 if d.z > 0.05 else 0.05
				f.osso(d, d + Vector3(d.x * 0.45, cai + rng.randf() * 0.08, 0.09 if d.z > 0.0 else -0.03), 0.095, 0.015, cor.lightened(rng.randf() * 0.1))
			f.osso(Vector3(-0.24, 0.33, 0.02), Vector3(0.24, 0.35, 0.02), 0.03, 0.03, Vale.OSSO)
			for sx: float in [-1.0, 1.0]:
				for k: float in [-1.0, 1.0]:
					f.bola(0.045, Vector3(sx * 0.26, 0.34 + k * 0.03, 0.02), Vale.OSSO)
		"egipcio": # corte reto na altura do ombro, com tiara
			for i in 15:
				var a: float = -0.72 + (PI + 1.44) * i / 14.0
				var p := Vector3(cos(a) * 0.245, 0.1, sin(a) * 0.235 + 0.045)
				f.osso(p, Vector3(p.x * 1.14, -0.3, p.z * 1.1), 0.075, 0.066, cor.lightened(0.05 * (i % 2)))
				f.bola(0.05, Vector3(p.x * 1.14, -0.33, p.z * 1.1), Color(1.0, 0.76, 0.24) if i % 2 == 0 else Color(0.08, 0.62, 0.64))
			for i in 7:
				f.osso(Vector3(-0.18 + i * 0.06, 0.24, -0.16), Vector3(-0.2 + i * 0.066, 0.15, -0.235), 0.05, 0.035, cor)
			f.anel(0.27, 0.32, Vector3(0, 0.2, 0.02), LATAO, Vector3(-8, 0, 0), Forma.METAL)
			f.bola(0.05, Vector3(0, 0.27, -0.27), Color(0.1, 0.75, 0.7), Vector3(0.8, 1.3, 0.6))
		"rainha": # cabelo comprido de prata e coroa de pontas
			for i in 13:
				var a: float = 0.1 + (PI - 0.2) * i / 12.0
				var d := Vector3(cos(a) * 0.24, 0.08, sin(a) * 0.22 + 0.04)
				f.osso(d, Vector3(d.x * 1.25, -0.42, d.z * 1.35 + 0.02), 0.085, 0.06, cor.darkened(0.07 * (i % 2)))
				f.osso(Vector3(d.x * 1.25, -0.42, d.z * 1.35 + 0.02), Vector3(d.x * 1.15, -0.78 + 0.08 * (i % 3), d.z * 1.6), 0.06, 0.012, cor.darkened(0.07 * (i % 2)))
			for i in 9:
				var a: float = PI * i / 8.0
				f.bola(0.075, Vector3(cos(a) * 0.22, 0.13 + sin(a) * 0.09, -0.1 - sin(a) * 0.06), cor)
			for i in 9:
				var a: float = TAU * i / 9.0 - PI * 0.5
				var d := Vector3(cos(a), 0, sin(a))
				var alto: float = 0.36 if i == 0 else 0.26 if i % 2 == 0 else 0.18
				f.osso(Vector3(0, 0.23, 0.02) + d * 0.235, Vector3(0, 0.23 + alto, 0.02) + d * 0.3, 0.045, 0.006, LATAO, Forma.METAL)
			f.anel(0.2, 0.275, Vector3(0, 0.23, 0.02), LATAO, Vector3.ZERO, Forma.METAL)
			f.bola(0.045, Vector3(0, 0.27, -0.25), VIOLETA.lightened(0.3), Vector3(0.8, 1.3, 0.6), Vector3.ZERO, Forma.BRILHO)
		"idosa":
			for i in 12:
				var a: float = PI * i / 11.0
				f.bola(0.075, Vector3(cos(a) * 0.23, 0.13 + sin(a) * 0.1, -0.09 - sin(a) * 0.06), cor.darkened(rng.randf() * 0.08))
			f.bola(0.13, Vector3(0, 0.3, 0.14), cor, Vector3(1, 0.85, 1))
			f.osso(Vector3(-0.19, 0.27, 0.12), Vector3(0.19, 0.35, 0.16), 0.012, 0.012, LATAO, Forma.METAL)
		"marias":
			for i in 9:
				var a: float = PI * i / 8.0
				f.bola(0.07, Vector3(cos(a) * 0.21, 0.13 + sin(a) * 0.09, -0.1 - sin(a) * 0.06), cor)
			for sx: float in [-1.0, 1.0]:
				f.anel(0.04, 0.075, Vector3(sx * 0.29, 0.08, 0.07), Color(0.95, 0.85, 0.3), Vector3(0, 0, sx * 70))
				for i in 4:
					f.bola(0.085 - 0.012 * i, Vector3(sx * (0.34 + 0.02 * i), 0.06 - 0.09 * i, 0.08), cor.lightened(0.04 * (i % 2)))


func _equipa() -> void:
	match classe:
		"arqueiro":
			_faz_arco()
		"mago":
			_faz_cajado()
			_chapeu()
		_:
			espada = faz_espada()
			espada.position = Vector3(0, -0.045, 0)
			espada.rotation_degrees.x = -90.0 # com o braço para baixo, a lâmina aponta para a frente
			(j["maoD"] as Node3D).add_child(espada)
	var det: Color = visual["detalhe"]
	for sx: float in [-1.0, 1.0]: # Asas do Vento: asas de anjo em duas partes, só aparecem voando
		_faz_asa(sx)
	if quem == "nara": # meia-capa: do ombro esquerdo até o meio das costas
		_pano(Vector3(-0.07, 0.44, 0.17), 0.4, 0.21, 3, det, Vector3(0, -10, 0))
		_pano(Vector3(-0.27, 0.45, 0.02), 0.24, 0.17, 2, det.darkened(0.1), Vector3(0, -78, 0))
	else:
		_pano(Vector3(-0.07, 0.46, 0.18), 0.12, 0.17, 4, det, Vector3(0, -8, 0))
		_pano(Vector3(0.08, 0.46, 0.18), 0.12, 0.15, 3, det.darkened(0.12), Vector3(0, 10, 0))
	if quem == "nara" or classe != "guerreiro":
		var f := Forma.new() # escudo de luz do bracelete
		f.cil(0.42, 0.42, 0.02, Vector3.ZERO, Color(0.25, 0.75, 1.0), Vector3(90, 0, 0), Forma.BRILHO, 6)
		f.anel(0.36, 0.44, Vector3.ZERO, Color(0.8, 0.97, 1.0), Vector3(90, 0, 0), Forma.BRILHO)
		escudo_luz = f.no(j["anteE"], false)
		escudo_luz.position = Vector3(-0.02, -0.2, -0.16)
		escudo_luz.transparency = 0.45
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.albedo_color = Color(0.25, 0.7, 1.0, 0.45)
		escudo_luz.material_override = m
		escudo_luz.scale = Vector3.ONE * 0.01
	else:
		var f := Forma.new() # escudo de madeira do Téo
		f.cil(0.3, 0.3, 0.05, Vector3.ZERO, Color(0.52, 0.33, 0.19), Vector3(90, 0, 0), Forma.FOSCO, 24)
		for i in 4:
			f.caixa(Vector3(0.012, 0.54, 0.01), Vector3(-0.18 + i * 0.12, 0, -0.026), Color(0.28, 0.16, 0.09), Vector3.ZERO, 0.0)
		f.anel(0.275, 0.335, Vector3.ZERO, ACO.darkened(0.25), Vector3(90, 0, 0), Forma.METAL)
		f.anel(0.075, 0.13, Vector3(0, 0, -0.045), LATAO, Vector3(90, 0, 0), Forma.METAL)
		for i in 8:
			var a: float = TAU * i / 8.0
			f.caixa(Vector3(0.045, 0.045, 0.04), Vector3(cos(a) * 0.14, sin(a) * 0.14, -0.045), LATAO, Vector3(0, 0, rad_to_deg(a)), 0.008, Forma.METAL)
		f.bola(0.055, Vector3(0, 0, -0.05), Color(0.2, 0.75, 0.9), Vector3(1, 1, 0.6), Vector3.ZERO, Forma.BRILHO)
		var e: MeshInstance3D = f.no(j["anteE"])
		e.position = Vector3(-0.09, -0.15, 0)
		e.rotation_degrees = Vector3(0, 90, 0)


## Arco na mão esquerda: com o braço esticado para a frente, ele fica em pé.
func _faz_arco() -> void:
	espada = Node3D.new()
	espada.position = Vector3(0, -0.05, 0)
	(j["maoE"] as Node3D).add_child(espada)
	var f := Forma.new()
	var madeira := Color(0.5, 0.29, 0.14)
	f.osso(Vector3(0, 0, -0.1), Vector3(0, 0, 0.1), 0.034, 0.034, Color(0.28, 0.15, 0.1))
	for s: float in [-1.0, 1.0]:
		var pts: Array[Vector3] = [Vector3(0, 0, s * 0.1), Vector3(0, -0.02, s * 0.24), Vector3(0, 0.03, s * 0.4), Vector3(0, 0.13, s * 0.53), Vector3(0, 0.13, s * 0.62)]
		for i in 4:
			f.osso(pts[i], pts[i + 1], [0.034, 0.032, 0.026, 0.018][i], [0.032, 0.026, 0.018, 0.012][i], madeira.lightened(0.06 * i))
		f.anel(0.02, 0.045, Vector3(0, -0.005, s * 0.17), LATAO, Vector3(90, 0, 0), Forma.METAL)
		f.osso(Vector3(0.028, 0, s * 0.2), Vector3(0.018, 0.02, s * 0.34), 0.012, 0.012, VIOLETA, Forma.BRILHO)
		f.osso(Vector3(0.018, 0.02, s * 0.34), Vector3(0.024, 0.09, s * 0.47), 0.012, 0.006, VIOLETA, Forma.BRILHO)
	f.no(espada)
	for s: float in [-1.0, 1.0]: # corda em duas metades, que dobram quando puxa
		var n := Node3D.new()
		n.position = Vector3(0, 0.13, s * 0.6)
		espada.add_child(n)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(0, 0, -1), 0.006, 0.006, Color(0.95, 0.92, 1.0), Forma.BRILHO)
		f.no(n, false)
		_corda.append(n)
	_flecha = Node3D.new()
	espada.add_child(_flecha)
	f = Forma.new()
	flecha(f, Vector3.ZERO, Vector3(0, -0.78, 0))
	f.no(_flecha)
	_flecha.visible = false
	f = Forma.new() # aljava nas costas
	var a := Vector3(-0.13, 0.02, 0.23)
	var b := Vector3(0.12, 0.47, 0.25)
	f.osso(a, b, 0.07, 0.088, Color(0.4, 0.22, 0.13))
	f.osso(b - (b - a) * 0.12, b, 0.094, 0.094, LATAO, Forma.METAL)
	for i in 4:
		var d := Vector3(0.035 * cos(i * 1.7), 0, 0.035 * sin(i * 1.7))
		flecha(f, b + d + (b - a).normalized() * (0.17 + 0.03 * (i % 2)), a + d)
	f.osso(Vector3(0.2, 0.42, -0.135), Vector3(-0.21, 0.08, -0.165), 0.021, 0.021, Color(0.4, 0.22, 0.13))
	f.no(j["tronco"])


## Flecha de `rabo` até `ponta`.
static func flecha(f: Forma, rabo: Vector3, ponta: Vector3) -> void:
	var d: Vector3 = (ponta - rabo).normalized()
	var lado: Vector3 = d.cross(Vector3(0.3, 0.2, 1.0) if absf(d.z) < 0.8 else Vector3.UP).normalized()
	f.osso(rabo, ponta, 0.012, 0.012, Color(0.85, 0.7, 0.45))
	f.osso(ponta - d * 0.05, ponta + d * 0.09, 0.034, 0.002, Color(0.75, 0.6, 1.0), Forma.BRILHO)
	for k in 3:
		var l: Vector3 = lado.rotated(d, TAU * k / 3.0)
		f.osso(rabo + d * 0.02 + l * 0.032, rabo + d * 0.15 + l * 0.012, 0.022, 0.004, Color(0.95, 0.95, 1.0) if k > 0 else Color(0.95, 0.3, 0.35))


func _faz_cajado() -> void:
	espada = Node3D.new()
	espada.position = Vector3(0, -0.045, -0.02)
	(j["maoD"] as Node3D).add_child(espada)
	var f := Forma.new()
	var pau := Color(0.42, 0.25, 0.16)
	var pts: Array[Vector3] = [Vector3(0, -0.52, 0), Vector3(0.012, -0.1, 0.01), Vector3(-0.008, 0.35, -0.01), Vector3(0.0, 0.72, 0.0)]
	for i in 3:
		f.osso(pts[i], pts[i + 1], [0.024, 0.028, 0.03][i], [0.028, 0.03, 0.036][i], pau.lightened(0.05 * i))
	f.cil(0.03, 0.034, 0.07, Vector3(0, -0.5, 0), LATAO, Vector3.ZERO, Forma.METAL)
	f.anel(0.025, 0.052, Vector3(0, 0.62, 0), LATAO, Vector3.ZERO, Forma.METAL)
	for i in 3: # garras que seguram o cristal
		var a: float = TAU * i / 3.0 + 0.5
		var fora := Vector3(cos(a), 0, sin(a))
		f.osso(Vector3(0, 0.7, 0), Vector3(0, 0.82, 0) + fora * 0.13, 0.032, 0.026, pau.lightened(0.12))
		f.osso(Vector3(0, 0.82, 0) + fora * 0.13, Vector3(0, 1.02, 0) + fora * 0.09, 0.026, 0.008, pau.lightened(0.16))
	for i in 3:
		f.osso(Vector3(0.03, 0.12 + i * 0.14, -0.012 + 0.024 * (i % 2)), Vector3(0.03, 0.26 + i * 0.14, 0.012 - 0.024 * (i % 2)), 0.01, 0.01, VIOLETA, Forma.BRILHO)
	f.no(espada)
	_pedra = Node3D.new()
	_pedra.position = Vector3(0, 0.93, 0)
	espada.add_child(_pedra)
	f = Forma.new()
	f.cil(0.082, 0.0, 0.15, Vector3(0, 0.075, 0), Color(0.8, 0.45, 1.0), Vector3.ZERO, Forma.BRILHO, 6)
	f.cil(0.0, 0.082, 0.12, Vector3(0, -0.06, 0), Color(0.62, 0.3, 1.0), Vector3.ZERO, Forma.BRILHO, 6)
	f.no(_pedra, false)


## Cetro da Rainha: o ponteiro grande que ela arrancou do relógio. Atrás dela flutua o mostrador, vazio.
var mostrador: Node3D


func _faz_cetro() -> void:
	espada = Node3D.new()
	espada.position = Vector3(0, -0.045, -0.02)
	(j["maoD"] as Node3D).add_child(espada)
	var f := Forma.new()
	f.osso(Vector3(0, -0.62, 0), Vector3(0, 0.8, 0), 0.022, 0.026, LATAO, Forma.METAL)
	f.anel(0.09, 0.13, Vector3(0, 0.93, 0), LATAO, Vector3(90, 0, 0), Forma.METAL)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.02, 1.06, 0), Vector3(sx * 0.13, 1.15, 0), 0.03, 0.02, LATAO, Forma.METAL)
		f.osso(Vector3(sx * 0.13, 1.15, 0), Vector3(0, 1.48, 0), 0.03, 0.006, LATAO, Forma.METAL)
	f.no(espada)
	_pedra = Node3D.new()
	_pedra.position = Vector3(0, 0.93, 0)
	espada.add_child(_pedra)
	f = Forma.new()
	f.bola(0.075, Vector3.ZERO, Color(0.85, 0.5, 1.0), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.no(_pedra, false)
	mostrador = Node3D.new()
	mostrador.position = Vector3(0, 0.62, 0.42)
	(j["tronco"] as Node3D).add_child(mostrador)
	f = Forma.new()
	f.anel(0.74, 0.8, Vector3.ZERO, LATAO, Vector3(90, 0, 0), Forma.METAL)
	f.anel(0.56, 0.585, Vector3.ZERO, VIOLETA.lightened(0.2), Vector3(90, 0, 0), Forma.BRILHO)
	for i in 12:
		var a: float = TAU * i / 12.0
		f.caixa(Vector3(0.05, 0.16 if i % 3 == 0 else 0.09, 0.03), Vector3(sin(a), cos(a), 0) * 0.67, Color(1.0, 0.85, 0.5), Vector3(0, 0, -rad_to_deg(a)), 0.0, Forma.BRILHO)
		f.cil(0.035, 0.0, 0.2 if i % 3 == 0 else 0.11, Vector3(sin(a), cos(a), 0) * 0.87, LATAO, Vector3(0, 0, -rad_to_deg(a)), Forma.METAL, 5)
	f.no(mostrador, false)
	_pano(Vector3(0, 0.44, 0.17), 0.52, 0.27, 4, visual["detalhe"], Vector3.ZERO)
	classe = "mago" # segura o cetro sempre em pé


## Chapéu de pano com aba larga e a ponta caída.
func _chapeu() -> void:
	var cor: Color = (visual["roupa"] as Color).darkened(0.12)
	var f := Forma.new()
	var alto: float = 0.05 if quem == "nara" else 0.0
	f.cil(0.47, 0.43, 0.035, Vector3(0, 0.17, 0.03), cor, Vector3(-7, 0, 0), Forma.FOSCO, 28)
	f.anel(0.41, 0.48, Vector3(0, 0.172, 0.03), cor.lightened(0.18), Vector3(-7, 0, 0))
	f.cil(0.325, 0.22, 0.26 + alto, Vector3(0, 0.3 + alto * 0.5, 0.05), cor, Vector3(5, 0, 0), Forma.FOSCO, 22)
	f.cil(0.334, 0.312, 0.07, Vector3(0, 0.205, 0.04), visual["detalhe"], Vector3(-4, 0, 0), Forma.FOSCO, 22)
	var pts: Array[Vector3] = [Vector3(0, 0.42 + alto, 0.06), Vector3(0.01, 0.62 + alto, 0.1), Vector3(0.05, 0.76 + alto, 0.2), Vector3(0.11, 0.78 + alto, 0.33)]
	for i in 3:
		f.osso(pts[i], pts[i + 1], [0.222, 0.14, 0.08][i], [0.14, 0.08, 0.035][i], cor.lightened(0.02 * i))
	f.bola(0.055, pts[3], LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.bola(0.055, Vector3(0, 0.215, -0.29), Color(0.75, 0.4, 1.0), Vector3(1, 1.2, 0.6), Vector3.ZERO, Forma.BRILHO)
	var n := Node3D.new()
	n.position = Vector3(0, 0.255, 0)
	(j["cabeca"] as Node3D).add_child(n)
	f.no(n)


## Asa de anjo: braço com penas curtas em camadas e a ponta com as penas compridas em leque.
func _faz_asa(sx: float) -> void:
	var asa := Node3D.new()
	asa.position = Vector3(sx * 0.09, 0.37, 0.19)
	(j["tronco"] as Node3D).add_child(asa)
	var ponta := Node3D.new()
	ponta.position = Vector3(sx * 0.62, 0.3, 0.05)
	asa.add_child(ponta)
	var branco := Color(1.0, 0.99, 0.96)
	var f := Forma.new()
	f.osso(Vector3.ZERO, Vector3(sx * 0.3, 0.2, 0.02), 0.06, 0.07, branco)
	f.osso(Vector3(sx * 0.3, 0.2, 0.02), Vector3(sx * 0.62, 0.3, 0.05), 0.07, 0.06, branco)
	for camada in 3: # de trás para a frente: compridas, médias e penugem
		var n: int = [7, 7, 8][camada]
		for i in n:
			var u: float = (i + 0.4) / n
			var p := Vector3(sx * 0.62 * u, 0.06 + 0.25 * sin(u * 1.7), 0.07 - camada * 0.022)
			_pena(f, p, sx * lerpf(4.0, 24.0, u), [lerpf(0.5, 0.74, u), lerpf(0.3, 0.46, u), 0.2][camada], [0.075, 0.07, 0.06][camada], branco.lerp(Color(0.74, 0.84, 1.0), [0.4, 0.16, 0.0][camada]))
	f.no(asa)
	f = Forma.new()
	f.osso(Vector3.ZERO, Vector3(sx * 0.3, 0.02, 0.02), 0.06, 0.035, branco)
	for camada in 3:
		var n: int = [8, 7, 6][camada]
		for i in n:
			var u: float = i / float(n - 1)
			var p := Vector3(sx * 0.32 * u, 0.02 - 0.02 * u, 0.02 - camada * 0.022)
			_pena(f, p, sx * lerpf(26.0, 82.0, u), [lerpf(0.78, 1.0, sin(u * 2.4)), lerpf(0.46, 0.55, u), 0.22][camada], [0.075, 0.068, 0.055][camada], branco.lerp(Color(0.72, 0.83, 1.0), [0.45, 0.18, 0.0][camada]))
	f.no(ponta)
	for m in asa.find_children("*", "MeshInstance3D", true, false):
		_malhas.erase(m as MeshInstance3D)
	asa.visible = false
	_asas.append(asa)
	_pontas.append(ponta)


## Pena achatada que nasce em `p` e aponta para baixo, aberta `giro` graus para fora.
static func _pena(f: Forma, p: Vector3, giro: float, comp: float, larg: float, cor: Color) -> void:
	var d := Vector3(sin(deg_to_rad(giro)), -cos(deg_to_rad(giro)), 0.0)
	f.bola(0.5, p + d * comp * 0.5, cor, Vector3(larg * 2.0, comp, 0.028), Vector3(0, 0, giro))


static func faz_espada() -> Node3D:
	var n := Node3D.new()
	var f := Forma.new()
	f.cil(0.026, 0.026, 0.2, Vector3.ZERO, Color(0.32, 0.17, 0.13))
	f.bola(0.042, Vector3(0, -0.12, 0), LATAO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.caixa(Vector3(0.055, 0.05, 0.27), Vector3(0, 0.12, 0), LATAO, Vector3.ZERO, 0.02, Forma.METAL)
	f.caixa(Vector3(0.026, 0.66, 0.115), Vector3(0, 0.46, 0), ACO, Vector3.ZERO, 0.011, Forma.METAL)
	f.prisma(Vector3(0.115, 0.16, 0.026), Vector3(0, 0.865, 0), ACO, Vector3(0, 90, 0), Forma.METAL)
	var pts: Array[Vector3] = [Vector3(0, 0.17, 0.015), Vector3(0, 0.3, -0.026), Vector3(0, 0.42, 0.026), Vector3(0, 0.56, -0.022), Vector3(0, 0.68, 0.022), Vector3(0, 0.88, 0)]
	for i in 5:
		f.osso(pts[i], pts[i + 1], 0.017, 0.017, VIOLETA, Forma.BRILHO)
	f.no(n)
	return n


## Pano em gomos que balançam com atraso.
func _pano(pos: Vector3, largura: float, gomo: float, n: int, cor: Color, rot: Vector3) -> void:
	var base := Node3D.new()
	base.position = pos
	base.rotation_degrees = rot
	(j["tronco"] as Node3D).add_child(base)
	var pai: Node3D = base
	var lista: Array = []
	for i in n:
		var g := Node3D.new()
		g.position = Vector3(0, -gomo if i > 0 else 0.0, 0)
		pai.add_child(g)
		var f := Forma.new()
		f.caixa(Vector3(largura * (1.0 + 0.1 * i), gomo + 0.035, 0.035), Vector3(0, -gomo * 0.5, 0), cor.darkened(0.05 * i), Vector3.ZERO, 0.016)
		f.no(g)
		lista.append(g)
		pai = g
	_panos.append(lista)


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
	var rigidez: float = 14.0
	var k: float = clampf(vel / 5.2, 0.0, 1.15)
	var andar: float = smoothstep(0.02, 0.25, k)
	var antes: float = _fase
	_fase += vel * dt * lerpf(4.2, 3.0, clampf(k, 0.0, 1.0))
	if no_chao and k > 0.1 and floorf(antes / PI + 0.5) != floorf(_fase / PI + 0.5):
		pisou.emit()
	var s: float = sin(_fase)
	var c: float = cos(_fase)
	var resp: float = sin(_tempo * 2.0)
	if no_chao and not _no_chao:
		_pouso = 1.0
	_no_chao = no_chao
	_pouso = move_toward(_pouso, 0.0, dt * 4.5)

	# parado: respira e troca o peso de perna
	var peso: float = sin(_tempo * 0.7) * (1.0 - andar)
	var amp: float = lerpf(24.0, 47.0, clampf(k, 0.0, 1.0)) * andar
	p["quadril"] = Vector3(-3.0 * k, -s * 9.0 * andar, peso * 2.0 + c * 2.0 * andar)
	p["tronco"] = Vector3(-13.0 * k + resp * 1.2 * (1.0 - andar), s * 15.0 * andar, -peso * 2.0)
	p["cabeca"] = Vector3(9.0 * k - resp * 0.8, -s * 6.0 * andar + sin(_tempo * 0.45) * 9.0 * (1.0 - andar), 0)
	for l: Array in [["E", 1.0, -1.0], ["D", -1.0, 1.0]]:
		var m: float = l[1]
		var lado: float = l[2]
		var ida: float = maxf(0.0, c * m) # perna indo para a frente: o joelho dobra
		p["coxa" + l[0]] = Vector3(s * m * amp + 7.0 * k, 0, lado * (4.0 - 3.0 * andar))
		p["canela" + l[0]] = Vector3(-(4.0 + ida * lerpf(38.0, 88.0, clampf(k, 0.0, 1.0)) * andar + 9.0 * k), 0, 0)
		p["pe" + l[0]] = Vector3((-s * m * 16.0 - ida * 18.0) * andar + 3.0, 0, 0)
		p["braco" + l[0]] = Vector3(-s * m * amp * 0.95 + 3.0 + resp * 1.5 * (1.0 - andar), 0, lado * (11.0 + 5.0 * k))
		p["ante" + l[0]] = Vector3(16.0 + 58.0 * k * andar + s * -m * 14.0 * andar, 0, 0)
		p["mao" + l[0]] = Vector3.ZERO
	p["maoD"] = Vector3(-34.0 + 30.0 * k, 0, 0)
	if classe == "arqueiro":
		p["maoD"] = Vector3.ZERO
		p["bracoE"] = (p["bracoE"] as Vector3) * Vector3(0.6, 1, 1) + Vector3(0, 0, -9)
	elif espada != null: # quem carrega espada balança menos o braço dela
		p["bracoD"] = (p["bracoD"] as Vector3) * Vector3(0.6, 1, 1) + Vector3(-6, 0, 7)
	var y: float = (0.035 * cos(_fase * 2.0) - 0.02) * andar * k + resp * 0.004
	y -= sin(_pouso * PI) * 0.13
	if _pouso > 0.0:
		var q: float = sin(_pouso * PI)
		for l: String in ["E", "D"]:
			p["coxa" + l] = (p["coxa" + l] as Vector3) + Vector3(32.0 * q, 0, 0)
			p["canela" + l] = (p["canela" + l] as Vector3) - Vector3(58.0 * q, 0, 0)
		p["tronco"] = (p["tronco"] as Vector3) - Vector3(14.0 * q, 0, 0)

	if not no_chao and acao == "":
		var sobe: float = clampf(vy / 7.0, -1.0, 1.0) * 0.5 + 0.5
		p["tronco"] = Vector3(lerpf(-14.0, -6.0, sobe), 0, 0)
		p["cabeca"] = Vector3(lerpf(-14.0, 10.0, sobe), 0, 0)
		p["coxaE"] = Vector3(lerpf(28.0, 62.0, sobe), 0, -4)
		p["canelaE"] = Vector3(lerpf(-22.0, -78.0, sobe), 0, 0)
		p["coxaD"] = Vector3(lerpf(6.0, -20.0, sobe), 0, 4)
		p["canelaD"] = Vector3(lerpf(-16.0, -34.0, sobe), 0, 0)
		p["peE"] = Vector3(-18, 0, 0)
		p["peD"] = Vector3(-28, 0, 0)
		p["bracoE"] = Vector3(lerpf(30.0, 75.0, sobe), 0, lerpf(-72.0, -28.0, sobe))
		p["bracoD"] = Vector3(lerpf(20.0, -30.0, sobe), 0, lerpf(68.0, 30.0, sobe))
		p["anteE"] = Vector3(35, 0, 0)
		p["anteD"] = Vector3(35, 0, 0)

	var rolando: float = 0.0
	match acao:
		"rolar":
			rigidez = 26.0
			var enc: float = smoothstep(0.0, 0.16, t) * (1.0 - smoothstep(0.78, 1.0, t))
			rolando = -TAU * smoothstep(0.04, 0.86, t)
			y = -0.3 * enc
			for n: Array in [["quadril", Vector3(-10, 0, 0)], ["tronco", Vector3(-62, 0, 0)], ["cabeca", Vector3(-42, 0, 0)],
					["coxaE", Vector3(118, 0, -5)], ["coxaD", Vector3(112, 0, 5)], ["canelaE", Vector3(-128, 0, 0)], ["canelaD", Vector3(-124, 0, 0)],
					["bracoE", Vector3(78, 0, -14)], ["bracoD", Vector3(74, 0, 18)], ["anteE", Vector3(85, 0, 0)], ["anteD", Vector3(75, 0, 0)]]:
				p[n[0]] = (p[n[0]] as Vector3).lerp(n[1], enc)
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
			y = -0.3 * a
			for n: Array in [["tronco", Vector3(-46, 0, 0)], ["cabeca", Vector3(24, 0, 0)], ["bracoD", Vector3(58, 6, -6)], ["bracoE", Vector3(58, -14, 6)],
					["anteD", Vector3(4, 0, 0)], ["anteE", Vector3(12, 0, 0)], ["maoD", Vector3(-72, 0, 0)],
					["coxaE", Vector3(86, 0, -8)], ["canelaE", Vector3(-92, 0, 0)], ["coxaD", Vector3(6, 0, 8)], ["canelaD", Vector3(-82, 0, 0)], ["peD", Vector3(-30, 0, 0)]]:
				p[n[0]] = (p[n[0]] as Vector3).lerp(n[1], a)
		"lancar":
			rigidez = 34.0
			_passo(p, t, -1.0)
			p["tronco"] = _q(t, [[0, Vector3(4, -20, 0)], [0.35, Vector3(12, -48, 0)], [0.6, Vector3(-22, 34, 0)], [1, Vector3.ZERO]])
			p["bracoD"] = _q(t, [[0, Vector3(60, -40, 30)], [0.35, Vector3(110, -95, 10)], [0.6, Vector3(88, 20, 0)], [1, Vector3(10, 0, 12)]])
			p["anteD"] = _q(t, [[0, Vector3(50, 0, 0)], [0.35, Vector3(80, 0, 0)], [0.6, Vector3(4, 0, 0)], [1, Vector3(20, 0, 0)]])
			p["bracoE"] = _q(t, [[0, Vector3(40, 0, -30)], [0.35, Vector3(80, 0, -20)], [0.6, Vector3(-20, 0, -40)], [1, Vector3(3, 0, -11)]])
		"flecha", "tripla": # de lado: braço do arco esticado, o outro puxa a corda até o rosto
			rigidez = 30.0
			var mira: float = smoothstep(0.0, 0.2, t) * (1.0 - smoothstep(0.78, 1.0, t))
			var solto: float = smoothstep(0.5, 0.58, t)
			for n: Array in [["tronco", Vector3(0, -52, 0)], ["cabeca", Vector3(0, 48, 0)], ["bracoE", Vector3(92, 52, 0)], ["anteE", Vector3(2, 0, 0)], ["maoE", Vector3.ZERO],
					["bracoD", Vector3(88, lerpf(-34.0, -62.0, solto), 0)], ["anteD", Vector3(lerpf(128.0, 84.0, solto), 92, 0)]]:
				p[n[0]] = (p[n[0]] as Vector3).lerp(n[1], mira)
		"magia": # cajado recua e empurra a bola para a frente
			rigidez = 30.0
			p["tronco"] = _q(t, [[0, Vector3(4, -14, 0)], [0.32, Vector3(10, -34, 0)], [0.54, Vector3(-16, 26, 0)], [0.75, Vector3(-10, 20, 0)], [1, Vector3.ZERO]])
			p["cabeca"] = _q(t, [[0, Vector3(0, 10, 0)], [0.32, Vector3(0, 28, 0)], [0.54, Vector3(8, -20, 0)], [1, Vector3.ZERO]])
			p["bracoD"] = _q(t, [[0, Vector3(40, 0, 20)], [0.32, Vector3(46, -20, 34)], [0.54, Vector3(88, -14, 0)], [0.75, Vector3(80, -10, 0)], [1, Vector3(10, 0, 12)]])
			p["anteD"] = _q(t, [[0, Vector3(50, 0, 0)], [0.32, Vector3(88, 0, 0)], [0.54, Vector3(8, 0, 0)], [1, Vector3(20, 0, 0)]])
			p["bracoE"] = _q(t, [[0, Vector3(20, 0, -20)], [0.32, Vector3(64, 0, -10)], [0.54, Vector3(-28, 0, -36)], [1, Vector3(3, 0, -11)]])
		"raio": # cajado para o alto chamando o raio
			rigidez = 26.0
			var sobe: float = smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(0.75, 1.0, t))
			y = 0.05 * sobe
			for n: Array in [["tronco", Vector3(12, 0, 0)], ["cabeca", Vector3(18, 0, 0)], ["bracoD", Vector3(168, 0, 8)], ["anteD", Vector3(6, 0, 0)],
					["bracoE", Vector3(62, 0, -58)], ["anteE", Vector3(30, 0, 0)]]:
				p[n[0]] = (p[n[0]] as Vector3).lerp(n[1], sobe)
		"espera": # mão estendida esperando a espada voltar
			p["bracoD"] = Vector3(96, -12, 6)
			p["anteD"] = Vector3(8, 0, 0)
		"impulso": # cometa: corpo esticado, punho na frente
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
		"dano":
			rigidez = 30.0
			var d: float = 1.0 - smoothstep(0.4, 1.0, t)
			p["tronco"] = (p["tronco"] as Vector3).lerp(Vector3(30, 14, 0), d)
			p["cabeca"] = (p["cabeca"] as Vector3).lerp(Vector3(24, -10, 0), d)
			p["bracoE"] = Vector3(52, 0, -60) * d
			p["bracoD"] = Vector3(46, 0, 60) * d
		"caiu":
			rigidez = 9.0
			y = -0.6 * smoothstep(0.0, 0.5, t)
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
			for l: String in ["E", "D"]:
				var lado: float = -1.0 if l == "E" else 1.0
				p["coxa" + l] = Vector3(64, 0, lado * 42.0)
				p["canela" + l] = Vector3(-62, 0, 0)
				p["braco" + l] = Vector3(44, 0, lado * 12.0)
				p["ante" + l] = Vector3(30, 0, 0)
			p["tronco"] = Vector3(-8, 0, 0)
		"acena":
			p["bracoD"] = Vector3(20, 0, 152 + sin(_tempo * 9.0) * 18.0)
			p["anteD"] = Vector3(0, 0, 0)
			p["cabeca"] = Vector3(0, 0, sin(_tempo * 3.0) * 6.0)
		"conversa":
			p["bracoD"] = Vector3(34 + sin(_tempo * 3.1) * 12.0, 0, 16)
			p["anteD"] = Vector3(62 + sin(_tempo * 4.3) * 20.0, 0, 0)
			p["bracoE"] = Vector3(24 + sin(_tempo * 2.3 + 1.0) * 10.0, 0, -14)
			p["anteE"] = Vector3(54 + cos(_tempo * 3.7) * 16.0, 0, 0)
			p["cabeca"] = Vector3(sin(_tempo * 3.4) * 5.0, sin(_tempo * 1.3) * 8.0, 0)
	if defende and acao == "":
		p["tronco"] = (p["tronco"] as Vector3) + Vector3(-8, 24, 0)
		p["cabeca"] = Vector3(4, -20, 0)
		p["bracoE"] = Vector3(66, -40, -14)
		p["anteE"] = Vector3(66, 0, 0)
		p["bracoD"] = Vector3(-18, 0, 34)
		p["anteD"] = Vector3(48, 0, 0)
		y -= 0.05
	if classe == "arqueiro" and acao == "vitoria": # levanta o arco
		p["bracoE"] = Vector3(-10, 0, -160)
		p["anteE"] = Vector3(8, 0, 0)
		p["bracoD"] = Vector3(-14, 0, 38)
		p["anteD"] = Vector3(88, 0, 0)
	if classe == "mago": # o cajado fica sempre em pé, menos quando empurra a magia
		var inc: float = -8.0
		if acao == "magia":
			inc = _q(t, [[0, Vector3(-8, 0, 0)], [0.32, Vector3(16, 0, 0)], [0.54, Vector3(-52, 0, 0)], [0.75, Vector3(-44, 0, 0)], [1, Vector3(-8, 0, 0)]]).x
		p["maoD"] = Vector3(inc - (p["quadril"] as Vector3).x - (p["tronco"] as Vector3).x - (p["bracoD"] as Vector3).x - (p["anteD"] as Vector3).x, 0, 0)
		if absf((p["bracoD"] as Vector3).x) < 60.0 and acao != "magia": # não cruza na frente do rosto
			p["maoD"].z = 5.0 - (p["bracoD"] as Vector3).z

	var a_k: float = 1.0 - exp(-rigidez * dt)
	for nome: String in p:
		_pose[nome] = (_pose[nome] as Vector3).lerp(p[nome], a_k)
		(j[nome] as Node3D).rotation_degrees = _pose[nome]
	_quadril_y = lerpf(_quadril_y, y, a_k)
	(j["quadril"] as Node3D).position.y = _quadril_y
	if classe == "arqueiro":
		var atira: bool = acao in ["flecha", "tripla"]
		_puxa = smoothstep(0.12, 0.46, t) if atira and t < 0.5 else move_toward(_puxa, 0.0, dt * 14.0)
		_flecha.visible = atira and t > 0.06 and t < 0.5
	giro.rotation.x = rolando
	giro.position.y = 0.8 - (0.22 * sin(clampf(t, 0.0, 1.0) * PI) if acao == "rolar" else 0.0)
	_detalhes(dt, vel, vy, defende)


## Passo à frente durante os golpes, para não atacar "colado" no chão.
func _passo(p: Dictionary, t: float, lado: float) -> void:
	var a: float = sin(clampf(t * 1.25, 0.0, 1.0) * PI)
	p["coxaE"] = Vector3(34.0 * a * -lado, 0, -7)
	p["coxaD"] = Vector3(34.0 * a * lado, 0, 7)
	p["canelaE"] = Vector3(-22.0 * a - (24.0 * a if lado > 0.0 else 0.0), 0, 0)
	p["canelaD"] = Vector3(-22.0 * a - (24.0 * a if lado < 0.0 else 0.0), 0, 0)


func _detalhes(dt: float, vel: float, vy: float, defende: bool) -> void:
	if classe == "arqueiro" and not _corda.is_empty():
		var meio := Vector3(0, 0.13 + 0.42 * _puxa, 0)
		for n in _corda:
			var d: Vector3 = meio - n.position
			n.basis = Basis.looking_at(d.normalized(), Vector3.RIGHT) * Basis.from_scale(Vector3(1, 1, d.length()))
		_flecha.position = meio
	if _pedra != null:
		_pedra.rotation.y += dt * 2.2
		_pedra.position.y = 0.93 + 0.012 * sin(_tempo * 2.6)
	var sopro: float = clampf(vel / 5.2, 0.0, 1.7)
	for n in _panos.size():
		var lista: Array = _panos[n]
		for i in lista.size():
			var g: Node3D = lista[i]
			var alvo: float = -4.0 - (30.0 if i == 0 else 9.0) * sopro + clampf(vy, -9.0, 4.0) * (4.0 if i == 0 else 1.5)
			alvo += sin(_tempo * (3.0 + 5.0 * sopro) - i * 0.9 + n) * (2.5 + 7.0 * sopro)
			g.rotation_degrees.x = lerpf(g.rotation_degrees.x, clampf(alvo, -95.0, 8.0), 1.0 - exp(-(9.0 - 1.5 * i) * dt))
	_pisca -= dt
	_olhos.scale.y = 0.12 if _pisca < 0.0 else 1.0
	if _pisca < -0.11:
		_pisca = randf_range(1.6, 4.5)
	if escudo_luz != null:
		var e: float = 1.0 if defende else 0.01
		escudo_luz.scale = Vector3.ONE * lerpf(escudo_luz.scale.x, e, 1.0 - exp(-18.0 * dt))
		escudo_luz.visible = escudo_luz.scale.x > 0.03


## Clarão quando apanha ou fica protegido.
func brilho(m: Material) -> void:
	for mi in _malhas:
		mi.material_overlay = m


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
