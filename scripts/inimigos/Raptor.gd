class_name Raptor
extends Sombra
## Raptor enfeitiçado: rápido, anda em bando. A coleira violeta da Rainha o deixa bravo.

const PELES: Array[Color] = [Color(1.0, 0.95, 0.85), Color(0.75, 0.9, 0.85), Color(1.0, 0.72, 0.62)]
var _rabo := Node3D.new()
var _boca := Node3D.new()


func _ready() -> void:
	vida = Nivel.inimigo(vida)
	vida_max = vida
	corrida = 5.0
	voz = "raptor"
	casa = global_position
	scale = Vector3.ONE * tamanho
	add_child(_corpo)
	var pele: Color = PELES[indice % 3]
	var claro := Color(0.5, 0.45, 0.36)
	_corpo.position.y = 0.0
	var f := Forma.new()
	f.bola(0.4, Vector3(0, 1.05, 0.1), pele, Vector3(0.82, 0.85, 1.4))
	f.bola(0.35, Vector3(0, 0.96, 0.02), claro, Vector3(0.78, 0.8, 1.35))
	f.osso(Vector3(0, 1.15, -0.35), Vector3(0, 1.52, -0.62), 0.24, 0.17, pele)
	f.anel(0.15, 0.25, Vector3(0, 1.4, -0.54), Boneco.VIOLETA, Vector3(38, 0, 0), Forma.BRILHO)
	for i in 5: # listras
		f.bola(0.13, Vector3(0, 1.38 - 0.03 * i, -0.18 + i * 0.17), pele.darkened(0.45), Vector3(1.8, 0.35, 0.45))
	f.no(_corpo)
	_rabo.position = Vector3(0, 1.1, 0.55)
	_corpo.add_child(_rabo)
	f = Forma.new()
	f.osso(Vector3(0, 0, -0.1), Vector3(0, 0.03, 0.6), 0.22, 0.12, pele)
	f.osso(Vector3(0, 0.03, 0.6), Vector3(0, 0.14, 1.25), 0.12, 0.03, pele.darkened(0.3))
	f.no(_rabo)
	_cab.position = Vector3(0, 1.62, -0.68)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.bola(0.23, Vector3(0, 0.03, 0), pele, Vector3(0.9, 0.95, 1.15))
	f.bola(0.17, Vector3(0, 0.0, -0.3), pele.lightened(0.05), Vector3(0.8, 0.62, 1.5))
	for i in 4: # crista
		f.osso(Vector3(0, 0.2 - i * 0.03, -0.05 + i * 0.1), Vector3(0, 0.44 - i * 0.05, 0.12 + i * 0.13), 0.05, 0.01, Color(0.98, 0.85, 0.25))
	for sx: float in [-1.0, 1.0]:
		f.bola(0.02, Vector3(sx * 0.05, 0.06, -0.54), Color(0.15, 0.08, 0.08))
		for k in 4:
			f.cil(0.0, 0.022, 0.07, Vector3(sx * 0.085, -0.09, -0.24 - k * 0.08), Color.WHITE, Vector3.ZERO, Forma.FOSCO, 5)
	f.no(_cab)
	_cab.add_child(_boca)
	_boca.position = Vector3(0, -0.08, -0.02)
	f = Forma.new()
	f.bola(0.14, Vector3(0, -0.03, -0.26), claro, Vector3(0.8, 0.42, 1.65))
	f.no(_boca)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.07, Vector3(sx * 0.17, 0.09, -0.12), Color(0.85, 0.5, 1.0), Vector3(0.7, 1.0, 1.1), Vector3.ZERO, Forma.BRILHO)
	_olhos = f.no(_cab, false)
	for sx: float in [-1.0, 1.0]:
		var b := Node3D.new()
		b.position = Vector3(sx * 0.27, 1.08, -0.32)
		_corpo.add_child(b)
		_br.append(b)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.05, -0.22, -0.06), 0.075, 0.055, pele)
		f.osso(Vector3(sx * 0.05, -0.22, -0.06), Vector3(0, -0.3, -0.28), 0.055, 0.045, pele)
		for k in 2:
			f.cil(0.03, 0.0, 0.12, Vector3((k - 0.5) * 0.07, -0.34, -0.33), Color(1, 0.95, 0.8), Vector3(-130, 0, 0), Forma.FOSCO, 5)
		f.no(b)
		var p := Node3D.new()
		p.position = Vector3(sx * 0.24, 0.98, 0.18)
		_corpo.add_child(p)
		_pe.append(p)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.04, -0.4, -0.16), 0.2, 0.12, pele)
		f.osso(Vector3(sx * 0.04, -0.4, -0.16), Vector3(sx * 0.04, -0.68, 0.12), 0.11, 0.07, pele.darkened(0.1))
		f.osso(Vector3(sx * 0.04, -0.68, 0.12), Vector3(sx * 0.04, -0.92, -0.05), 0.07, 0.07, pele.darkened(0.2))
		for k in 3:
			f.osso(Vector3(sx * 0.04, -0.92, -0.05), Vector3(sx * 0.04 + (k - 1) * 0.11, -0.94, -0.26), 0.055, 0.03, pele.darkened(0.2))
		f.no(p)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
		(m as MeshInstance3D).visibility_range_end = 42.0
	Fera.veste(self, "raptor", {"corpo": _corpo, "cab": _cab, "boca": _boca, "rabo": _rabo, "braco_e": _br[0], "braco_d": _br[1], "perna_e": _pe[0], "perna_d": _pe[1]}, {"solta": true, "olho": Vector3(0.088, 1.71, -0.855), "rumo": Vector3(1, 0.1, -0.45), "tamanho": 3.2, "fino": -0.6, "tinta": PELES[indice % 3], "fonte": Vector4(0, 1.3, -0.6, 0.35), "longe": 46.0})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)


func _anima(dt: float) -> void:
	var v: float = _vel.length()
	_anda += v * dt * 2.7
	var s: float = sin(_anda)
	var tempo: float = Time.get_ticks_msec() * 0.001 + indice
	var forca: float = clampf(v / 3.5, 0.0, 1.0)
	var inc: float = 0.03 * sin(tempo * 2.0)
	var y: float = absf(cos(_anda)) * 0.1 * forca
	var br: float = 0.2 * sin(tempo * 3.0)
	var boca: float = 0.08
	var cab: float = 0.12 * sin(tempo * 1.4)
	var olho: float = 1.0
	match estado:
		"nota": # empina e grita
			inc = 0.4
			boca = 0.75
			br = 0.9
			olho = 1.6
		"arma":
			var k: float = smoothstep(0.0, 0.45, t)
			inc = 0.24 * k
			y = -0.26 * k + 0.015 * sin(t * 60.0)
			boca = 0.5 * k
			olho = 1.0 + 1.2 * k
		"bote":
			inc = -0.3
			y = 0.5 * sin(clampf(t / 0.4, 0.0, 1.0) * PI)
			boca = 0.8
			br = 1.3
		"descansa":
			inc = -0.12
			boca = 0.25 + 0.1 * sin(t * 14.0)
		"defende":
			inc = 0.16
			y = -0.3
			boca = 0.55
			br = 0.9
			olho = 1.5
		"esquiva":
			inc = 0.1
			y = 0.45 * sin(clampf(t / 0.3, 0.0, 1.0) * PI)
			br = 1.0
		"tonta":
			inc = -0.15
			cab = 0.6 * sin(t * 9.0)
			olho = 0.4
		"apanha", "morre":
			inc = 0.45
			boca = 0.6
			olho = 0.5
	var a: float = 1.0 - exp(-18.0 * dt)
	_corpo.rotation.x = lerp_angle(_corpo.rotation.x, inc, a)
	_corpo.position.y = lerpf(_corpo.position.y, y, a)
	_cab.rotation.y = lerpf(_cab.rotation.y, cab, a)
	_boca.rotation.x = lerpf(_boca.rotation.x, -boca, a)
	_olhos.scale = _olhos.scale.lerp(Vector3(1.0, olho, 1.0), a)
	_rabo.rotation.y = sin(tempo * 3.0 - _anda) * 0.25
	for i in 2:
		_pe[i].rotation.x = s * (1.0 if i == 0 else -1.0) * 0.85 * forca
		_br[i].rotation.x = lerpf(_br[i].rotation.x, br, a)
