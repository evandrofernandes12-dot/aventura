class_name Trovoada
extends Node3D
## Tricerátops amiga (e os filhotes, em tamanho menor). Frente = -Z.

const PELE := Color(0.2, 0.55, 0.52)
const GOLA := Color(0.96, 0.56, 0.2)
var filhote: bool = false
var vel: float = 0.0
var corre: bool = false # investida: abaixa a cabeça
var _pernas: Array[Node3D] = []
var _cab := Node3D.new()
var _rabo := Node3D.new()
var _corpo := Node3D.new()
var _fase: float = 0.0
var _t: float = randf() * 6.0


func _ready() -> void:
	add_child(_corpo)
	var pele: Color = PELE if not filhote else PELE.lightened(0.18)
	var barriga := Color(0.85, 0.78, 0.55)
	var f := Forma.new()
	f.bola(0.95, Vector3(0, 1.35, 0.15), pele, Vector3(0.88, 0.85, 1.5))
	f.bola(0.88, Vector3(0, 1.16, 0.1), barriga, Vector3(0.82, 0.76, 1.42))
	for i in 7: # manchas nas costas
		f.bola(0.2, Vector3(0.36 * (1.0 if i % 2 == 0 else -1.0), 2.04 - 0.05 * absf(i - 3.0), -0.75 + i * 0.3), pele.darkened(0.28), Vector3(1.1, 0.35, 1.0))
	if not filhote: # sela
		f.caixa(Vector3(1.3, 0.12, 0.95), Vector3(0, 2.13, 0.05), Color(0.8, 0.2, 0.25), Vector3.ZERO, 0.05)
		f.caixa(Vector3(0.85, 0.14, 0.62), Vector3(0, 2.2, 0.05), Color(0.98, 0.76, 0.3), Vector3.ZERO, 0.05)
		for sx: float in [-1.0, 1.0]:
			f.caixa(Vector3(0.1, 0.75, 0.95), Vector3(sx * 0.74, 1.82, 0.05), Color(0.8, 0.2, 0.25), Vector3(0, 0, sx * 24), 0.04)
	f.no(_corpo)
	_rabo.position = Vector3(0, 1.4, 1.35)
	_corpo.add_child(_rabo)
	f = Forma.new()
	f.osso(Vector3(0, 0, -0.15), Vector3(0, -0.2, 0.75), 0.42, 0.22, pele)
	f.osso(Vector3(0, -0.2, 0.75), Vector3(0, -0.3, 1.45), 0.22, 0.05, pele.darkened(0.1))
	f.no(_rabo)
	_cab.position = Vector3(0, 1.55, -1.25)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.cil(0.98, 0.98, 0.16, Vector3(0, 0.38, 0.0), GOLA, Vector3(68, 0, 0), Forma.FOSCO, 13)
	f.cil(0.72, 0.72, 0.2, Vector3(0, 0.36, -0.04), pele.lightened(0.12), Vector3(68, 0, 0), Forma.FOSCO, 13)
	for i in 9:
		var a: float = deg_to_rad(-10.0 + i * 25.0)
		f.cil(0.13, 0.0, 0.3, Vector3(cos(a) * 1.0, 0.42 + sin(a) * 0.95, 0.12 + sin(a) * 0.38), Color(1, 0.92, 0.75), Vector3(18, 0, rad_to_deg(a) - 90.0), Forma.FOSCO, 6)
	f.bola(0.5, Vector3(0, 0.08, -0.38), pele, Vector3(0.95, 0.9, 1.25))
	f.bola(0.3, Vector3(0, -0.1, -0.98), Color(0.9, 0.8, 0.5), Vector3(0.8, 0.8, 1.05))
	f.cil(0.12, 0.0, 0.42, Vector3(0, 0.28, -1.02), Vale.OSSO, Vector3(-28, 0, 0), Forma.FOSCO, 7)
	for sx: float in [-1.0, 1.0]:
		var ch: float = 1.0 if not filhote else 0.4
		f.osso(Vector3(sx * 0.27, 0.42, -0.5), Vector3(sx * 0.4, 0.42 + 0.4 * ch, -0.5 - 0.62 * ch), 0.13, 0.09, Vale.OSSO)
		f.osso(Vector3(sx * 0.4, 0.42 + 0.4 * ch, -0.5 - 0.62 * ch), Vector3(sx * 0.4, 0.42 + 0.72 * ch, -0.5 - 0.95 * ch), 0.09, 0.015, Vale.OSSO)
		var olho: float = 1.0 if not filhote else 1.5
		f.bola(0.13 * olho, Vector3(sx * 0.42, 0.18, -0.62), Color.WHITE, Vector3(0.6, 1, 1))
		f.bola(0.085 * olho, Vector3(sx * 0.47, 0.18, -0.67), Color(0.3, 0.16, 0.06), Vector3(0.6, 1, 1))
		f.bola(0.03 * olho, Vector3(sx * 0.52, 0.23, -0.71), Color.WHITE)
		f.bola(0.035, Vector3(sx * 0.12, 0.03, -1.25), Color(0.2, 0.12, 0.1))
	f.no(_cab)
	for i in 4:
		var p := Node3D.new()
		p.position = Vector3(0.5 if i % 2 == 0 else -0.5, 1.05, -0.62 if i < 2 else 0.85)
		_corpo.add_child(p)
		_pernas.append(p)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(0, -0.8, 0), 0.34, 0.25, pele.darkened(0.06))
		f.cil(0.3, 0.26, 0.26, Vector3(0, -0.92, 0), pele.darkened(0.12), Vector3.ZERO, Forma.FOSCO, 10)
		for k in 3:
			f.bola(0.08, Vector3((k - 1) * 0.15, -0.98, -0.24), Color(1, 0.92, 0.75))
		f.no(p)


func balanco() -> float:
	return _corpo.position.y


func anima(dt: float) -> void:
	_t += dt
	_fase += vel * dt * (1.15 if not filhote else 2.4)
	var k: float = clampf(vel / 6.0, 0.0, 1.0)
	for i in 4:
		var l: float = 1.0 if i in [0, 3] else -1.0
		_pernas[i].rotation.x = sin(_fase) * l * 0.62 * k
	_corpo.position.y = absf(cos(_fase)) * 0.13 * k
	_corpo.rotation.x = sin(_fase * 2.0) * 0.025 * k
	_cab.rotation.x = lerpf(_cab.rotation.x, -0.42 if corre else 0.06 * sin(_t * 1.3), 1.0 - exp(-10.0 * dt))
	_cab.rotation.y = 0.16 * sin(_t * 0.7) * (1.0 - k)
	_rabo.rotation.y = sin(_t * 1.8 + _fase) * 0.28
