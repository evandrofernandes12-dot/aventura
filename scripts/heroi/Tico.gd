class_name Tico
extends Node3D
## Besouro de latão que voa ao lado do herói e dá as dicas.

var alvo: Heroi
var _asas: Array[Node3D] = []


func _ready() -> void:
	var ciano := Color(0.3, 0.9, 1.0)
	var f := Forma.new()
	f.bola(0.13, Vector3.ZERO, Boneco.LATAO, Vector3(1, 0.8, 1.25), Vector3.ZERO, Forma.METAL)
	f.bola(0.09, Vector3(0, 0.02, -0.17), Boneco.LATAO.darkened(0.2), Vector3.ONE, Vector3.ZERO, Forma.METAL)
	f.bola(0.055, Vector3(0, 0.03, -0.235), ciano, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.anel(0.05, 0.078, Vector3(0, 0.03, -0.225), Boneco.ACO, Vector3(90, 0, 0), Forma.METAL)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.03, 0.09, -0.2), Vector3(sx * 0.09, 0.2, -0.28), 0.01, 0.014, Boneco.LATAO)
		for i in 3:
			f.osso(Vector3(sx * 0.08, -0.07, -0.08 + i * 0.08), Vector3(sx * 0.17, -0.15, -0.1 + i * 0.1), 0.012, 0.01, Color(0.3, 0.2, 0.12))
		var a := Node3D.new()
		a.position = Vector3(sx * 0.05, 0.09, 0.02)
		add_child(a)
		_asas.append(a)
		var m := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.2
		s.height = 0.4
		s.radial_segments = 12
		s.rings = 6
		m.mesh = s
		m.material_override = Mundo.luz(ciano, 0.8, 0.5)
		m.scale = Vector3(1, 0.06, 0.5)
		m.position = Vector3(sx * 0.17, 0, 0.05)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.add_child(m)
	f.no(self)


func _process(dt: float) -> void:
	var t: float = Time.get_ticks_msec() * 0.001
	for i in 2:
		_asas[i].rotation.z = (1.0 if i == 1 else -1.0) * (0.35 + 0.55 * sin(t * 55.0))
	if alvo == null:
		return
	var lado: Vector3 = alvo.boneco.global_basis.x.normalized()
	var quer: Vector3 = alvo.global_position + lado * (0.85 if alvo.livre else -0.9) + Vector3(0, 1.85 + sin(t * 2.2) * 0.12, 0) - alvo.frente() * 0.25
	global_position = global_position.lerp(quer, 1.0 - exp(-4.5 * dt))
	rotation.y = lerp_angle(rotation.y, alvo.boneco.rotation.y + sin(t * 0.8) * 0.4, 1.0 - exp(-5.0 * dt))
