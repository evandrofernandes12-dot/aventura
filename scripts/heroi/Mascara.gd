class_name Mascara
extends RefCounted
## Máscara das Profundezas: visor escuro, dois filtros de latão e um cilindro de ar nas costas.

const LATAO := Color(0.5, 0.38, 0.2)
const PRETO := Color(0.05, 0.055, 0.06)


## Uma peça solta, para achar no porto. 0 = visor, 1 = cilindro, 2 = filtro
static func peca(i: int, pai: Node3D) -> void:
	var f := Forma.new()
	match i:
		0:
			_visor(f, 1.0)
		1:
			_cilindro(f, 1.5)
		2:
			for sx: float in [-1.0, 1.0]:
				_filtro(f, Vector3(sx * 0.2, 0, 0), Vector3(90, 0, 0), 2.2)
	f.no(pai)


static func _visor(f: Forma, k: float) -> void:
	f.bola(0.3 * k, Vector3(0, 0.02, -0.1) * k, Color(0.02, 0.1, 0.11), Vector3(0.86, 0.62, 0.72), Vector3.ZERO, Forma.METAL)
	for i in 20: # aro que acompanha o rosto
		var a: float = TAU * i / 20.0
		var b: float = TAU * (i + 1) / 20.0
		f.osso(Vector3(cos(a) * 0.25, 0.02 + sin(a) * 0.17, -0.17 - 0.07 * absf(sin(a))) * k, Vector3(cos(b) * 0.25, 0.02 + sin(b) * 0.17, -0.17 - 0.07 * absf(sin(b))) * k, 0.03 * k, 0.03 * k, LATAO, Forma.METAL)
	f.osso(Vector3(-0.1, 0.12, -0.31) * k, Vector3(0.02, 0.13, -0.32) * k, 0.012 * k, 0.004 * k, Color(0.35, 0.9, 0.85), Forma.BRILHO)


static func _filtro(f: Forma, p: Vector3, giro: Vector3, k: float) -> void:
	f.cil(0.075 * k, 0.075 * k, 0.09 * k, p, PRETO, giro, Forma.METAL, 14)
	f.cil(0.06 * k, 0.06 * k, 0.1 * k, p, LATAO, giro, Forma.METAL, 14)
	f.cil(0.025 * k, 0.025 * k, 0.105 * k, p, Color(0.3, 0.85, 0.8), giro, Forma.BRILHO, 8)


static func _cilindro(f: Forma, k: float) -> void:
	for sx: float in [-1.0, 1.0]:
		var c := Vector3(sx * 0.062, 0, 0) * k
		f.cil(0.055 * k, 0.055 * k, 0.3 * k, c, Color(0.3, 0.36, 0.38), Vector3.ZERO, Forma.METAL, 14)
		f.bola(0.055 * k, c + Vector3(0, 0.15, 0) * k, Color(0.3, 0.36, 0.38), Vector3.ONE, Vector3.ZERO, Forma.METAL)
		f.bola(0.055 * k, c - Vector3(0, 0.15, 0) * k, PRETO, Vector3(1, 0.6, 1), Vector3.ZERO, Forma.METAL)
		f.cil(0.014 * k, 0.014 * k, 0.06 * k, c + Vector3(0, 0.22, 0) * k, LATAO, Vector3.ZERO, Forma.METAL, 8)
	for y: float in [-0.08, 0.08]:
		f.caixa(Vector3(0.24, 0.025, 0.12) * k, Vector3(0, y, 0) * k, LATAO, Vector3.ZERO, 0.0, Forma.METAL)
	f.osso(Vector3(-0.065, 0.24, 0) * k, Vector3(0.065, 0.24, 0) * k, 0.016 * k, 0.016 * k, LATAO, Forma.METAL)


## Põe a máscara no herói.
static func veste(b: Boneco) -> void:
	if b._topo.has_node("Mascara"):
		return
	var m := Node3D.new()
	m.name = "Mascara"
	m.position = Vector3(0, -0.1, -0.015)
	m.scale = Vector3(0.95, 0.9, 1.0)
	b._topo.add_child(m)
	var f := Forma.new()
	_visor(f, 1.0)
	f.bola(0.16, Vector3(0, -0.2, -0.2), PRETO, Vector3(1.0, 0.8, 0.8), Vector3.ZERO, Forma.METAL) # boca
	for sx: float in [-1.0, 1.0]:
		_filtro(f, Vector3(sx * 0.17, -0.22, -0.24), Vector3(75, sx * -38, 0), 1.0)
	for i in 14: # tira de couro em volta da cabeça
		var a: float = PI * i / 14.0
		var c: float = PI * (i + 1) / 14.0
		f.osso(Vector3(cos(a) * 0.265, 0.03, -0.1 + sin(a) * 0.4), Vector3(cos(c) * 0.265, 0.03, -0.1 + sin(c) * 0.4), 0.022, 0.022, PRETO)
	b._malhas.append(f.no(m))
	var t := Node3D.new()
	t.position = Vector3(0, 0.24, 0.17)
	b._costas.add_child(t)
	f = Forma.new()
	_cilindro(f, 1.0)
	b._malhas.append(f.no(t))
