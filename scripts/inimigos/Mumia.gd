class_name Mumia
extends Sombra
## Múmia enfeitiçada: lenta e dura. O clarão do Escudo do Sol a deixa tonta, e aí os golpes valem em dobro.

var chacal: bool = false # o guarda grande


func _ready() -> void:
	vida = Nivel.inimigo(vida)
	vida_max = vida
	corrida = 2.7 if not chacal else 3.4
	voz = "mumia"
	casa = global_position
	scale = Vector3.ONE * tamanho
	add_child(_corpo)
	var pano := Color(0.9, 0.82, 0.64)
	var cor: Color = [Deserto.TURQUESA, Deserto.CORAL][indice % 2]
	var pele := Color(0.16, 0.15, 0.2) if chacal else pano
	var f := Forma.new()
	f.bola(0.36, Vector3(0, 1.2, 0), pele, Vector3(1.05, 1.15, 0.75))
	f.bola(0.3, Vector3(0, 0.82, 0), pele, Vector3(1.0, 0.9, 0.8))
	for i in 5:
		f.anel(0.26, 0.385 - 0.02 * absf(i - 3.0), Vector3(0, 0.76 + i * 0.16, 0), pano.darkened(0.16 * (i % 2)) if not chacal else Deserto.OURO, Vector3(8 * sin(i * 2.0), 0, 10 * cos(i * 3.0)))
	f.anel(0.18, 0.42, Vector3(0, 1.48, 0), cor, Vector3(-6, 0, 0))
	f.cil(0.3, 0.42, 0.5, Vector3(0, 0.62, 0), cor, Vector3(180, 0, 0), Forma.FOSCO, 10)
	f.bola(0.09, Vector3(0, 1.42, -0.36), Boneco.VIOLETA, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.no(_corpo)
	_cab.position = Vector3(0, 1.72, -0.02)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.bola(0.27, Vector3(0, 0.05, 0), pele, Vector3(0.95, 1.05, 1.0))
	if chacal:
		f.osso(Vector3(0, 0.0, -0.15), Vector3(0, -0.06, -0.58), 0.16, 0.07, pele)
		f.bola(0.05, Vector3(0, -0.03, -0.64), Color(0.05, 0.04, 0.06))
		for sx: float in [-1.0, 1.0]:
			f.osso(Vector3(sx * 0.14, 0.24, 0.02), Vector3(sx * 0.2, 0.72, 0.04), 0.11, 0.02, pele)
			f.caixa(Vector3(0.13, 0.5, 0.1), Vector3(sx * 0.27, -0.16, 0.05), cor, Vector3(0, 0, sx * 8), 0.04)
		f.anel(0.2, 0.3, Vector3(0, 0.2, 0.0), Deserto.OURO, Vector3(-8, 0, 0), Forma.METAL)
	else:
		for i in 4:
			f.anel(0.2, 0.285, Vector3(0, -0.1 + i * 0.1, 0), pano.darkened(0.14 * (i % 2)), Vector3(12 * sin(i * 2.4), 0, 14 * cos(i * 1.7)))
		f.bola(0.29, Vector3(0, 0.12, 0.05), cor, Vector3(1.05, 0.95, 0.95))
		for sx: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.16, 0.46, 0.12), Vector3(sx * 0.27, -0.12, 0.04), cor, Vector3(0, 0, sx * 10), 0.04)
		f.bola(0.07, Vector3(0, 0.22, -0.25), Deserto.OURO, Vector3.ONE, Vector3.ZERO, Forma.METAL)
		f.osso(Vector3(0.15, -0.12, 0.2), Vector3(0.24, -0.6, 0.42), 0.05, 0.02, pano) # faixa solta
	f.no(_cab)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.055, Vector3(sx * 0.11, 0.05, -0.245), Color(0.8, 0.5, 1.0), Vector3(1.3, 0.85, 0.6), Vector3.ZERO, Forma.BRILHO)
	_olhos = f.no(_cab, false)
	for sx: float in [-1.0, 1.0]:
		var b := Node3D.new()
		b.position = Vector3(sx * 0.4, 1.4, 0)
		_corpo.add_child(b)
		_br.append(b)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.05, -0.22, -0.26), 0.13, 0.1, pele)
		f.osso(Vector3(sx * 0.05, -0.22, -0.26), Vector3(0, -0.24, -0.62), 0.1, 0.09, pele)
		f.anel(0.06, 0.13, Vector3(0, -0.24, -0.5), Deserto.OURO, Vector3(90, 0, 0), Forma.METAL)
		f.bola(0.11, Vector3(0, -0.25, -0.7), pele)
		if chacal and sx > 0.0: # lança dourada
			f.osso(Vector3(0, -0.9, -0.7), Vector3(0, 0.75, -0.7), 0.04, 0.04, Mundo.MADEIRA)
			f.cil(0.13, 0.0, 0.42, Vector3(0, 0.95, -0.7), Deserto.OURO, Vector3.ZERO, Forma.METAL, 6)
		f.no(b)
		var p := Node3D.new()
		p.position = Vector3(sx * 0.17, 0.66, 0)
		_corpo.add_child(p)
		_pe.append(p)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.03, -0.54, 0), 0.15, 0.11, pele)
		f.caixa(Vector3(0.2, 0.13, 0.36), Vector3(sx * 0.03, -0.58, -0.07), pano.darkened(0.12), Vector3.ZERO, 0.05)
		f.no(p)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
		(m as MeshInstance3D).visibility_range_end = 46.0
	Fera.veste(self, "chacal" if chacal else "mumia", {"corpo": _corpo, "cab": _cab, "braco_e": _br[0], "braco_d": _br[1], "perna_e": _pe[0], "perna_d": _pe[1]}, {"escama": "casca" if chacal else "pano", "tamanho": 2.2, "fino": -9.0, "relevo": 0.9, "molhado": 0.15, "fonte": Vector4(0, 1.42, -0.15, 0.4), "olho": Vector3(0.062, 1.895, -0.165) if chacal else Vector3(0.05, 1.836, -0.118), "rumo": Vector3(0.35, 0.0, -1.0) if chacal else Vector3(0.12, 0.0, -1.0), "brilho": 2.0, "redondo": 1.0, "tinta": Color(0.95, 0.93, 0.9) if chacal else Color(0.62, 0.56, 0.5), "longe": 50.0})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)


func aberto() -> bool:
	return estado == "tonta"


func apanha(dano: int, empurra: Vector3) -> void:
	super.apanha(dano * 2 if aberto() else dano, empurra)
