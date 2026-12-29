class_name Espelho
extends Node3D
## Espelho de bronze num pedestal. Cada toque gira 45 graus; no ângulo certo, a luz segue para o próximo.

var ordem: int = 0
var passos: int = 0 # quantos giros faltam (0 = certo)
var _alvo: float = 0.0
var _cab := Node3D.new()


func _ready() -> void:
	var p: Vector3 = Deserto.ponto(ordem + 1)
	var q: Vector3 = Deserto.ponto(ordem + 2) - p
	position = Mundo.no_chao(p.x, p.z)
	_alvo = atan2(-q.x, -q.z)
	var alto: float = Deserto.ALTO - position.y
	var f := Forma.new()
	f.padrao = Forma.CENA
	f.cil(1.5, 1.3, 0.5, Vector3(0, 0.2, 0), Deserto.AREIA.darkened(0.1), Vector3.ZERO, Forma.FOSCO, 8)
	f.cil(0.62, 0.42, alto - 1.7, Vector3(0, (alto - 1.7) * 0.5 + 0.4, 0), Deserto.AREIA, Vector3.ZERO, Forma.FOSCO, 8)
	f.cil(0.66, 0.62, 0.3, Vector3(0, 1.1, 0), Deserto.TURQUESA, Vector3.ZERO, Forma.FOSCO, 8)
	f.cil(0.42, 0.75, 0.4, Vector3(0, alto - 1.5, 0), Deserto.CORAL, Vector3.ZERO, Forma.FOSCO, 8)
	f.no(self)
	add_child(_cab)
	_cab.position.y = alto
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(0, -1.35, 0), Vector3(sx * 1.2, -0.7, 0), 0.13, 0.11, Boneco.LATAO, Forma.METAL)
		f.osso(Vector3(sx * 1.2, -0.7, 0), Vector3(sx * 1.2, 0.1, 0), 0.11, 0.09, Boneco.LATAO, Forma.METAL)
		f.osso(Vector3(sx * 0.9, 0.75, 0), Vector3(sx * 1.5, 1.35, 0), 0.12, 0.02, Deserto.TURQUESA)
	f.cil(1.12, 1.12, 0.2, Vector3.ZERO, Boneco.LATAO, Vector3(90, 0, 0), Forma.METAL, 24)
	f.cil(0.95, 0.95, 0.1, Vector3(0, 0, -0.09), Color(0.8, 0.95, 1.0), Vector3(90, 0, 0), Forma.BRILHO, 24)
	f.no(_cab)
	_cab.rotation.y = _angulo()


func _angulo() -> float:
	return _alvo + passos * PI * 0.25


func gira() -> void:
	passos = posmod(passos - 1, 8)
	Som.toca("gira", -2.0)


func parado() -> bool:
	return absf(angle_difference(_cab.rotation.y, _angulo())) < 0.03


func direcao() -> Vector3:
	return Vector3(-sin(_cab.rotation.y), 0, -cos(_cab.rotation.y))


func anima(dt: float) -> void:
	_cab.rotation.y = lerp_angle(_cab.rotation.y, _angulo(), 1.0 - exp(-9.0 * dt))
