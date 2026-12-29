class_name Pedregulho
extends Node3D
## Pedra em brasa que cai do vulcão. O círculo no chão avisa onde.

const TEMPO: float = 1.25
var jogo: Jogo
var _t: float = 0.0
var _pedra := Node3D.new()
var _marca: MeshInstance3D


static func cai(j: Jogo, x: float, z: float, atraso: float) -> void:
	var p := Pedregulho.new()
	p.jogo = j
	p._t = -atraso
	j.add_child(p)
	p.global_position = Mundo.no_chao(x, z) + Vector3(0, 0.12, 0)


func _ready() -> void:
	var c := CylinderMesh.new()
	c.top_radius = 1.45
	c.bottom_radius = 1.45
	c.height = 0.04
	c.radial_segments = 24
	_marca = MeshInstance3D.new()
	_marca.mesh = c
	_marca.material_override = Mundo.luz(Color(1.0, 0.25, 0.05), 1.0, 0.5)
	_marca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_marca)
	add_child(_pedra)
	var f := Forma.new()
	f.pedra(1, Vector3.ONE, Vector3.ZERO, Color(0.3, 0.2, 0.22))
	for i in 5:
		f.bola(0.26, Vector3(cos(i * 1.3), sin(i * 2.1) * 0.8, sin(i * 1.3)) * 0.78, Color(1, 0.5, 0.1), Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.no(_pedra)
	_pedra.position.y = 30.0
	visible = false


func _physics_process(dt: float) -> void:
	_t += dt
	visible = _t > 0.0
	if _t <= 0.0:
		return
	var k: float = _t / TEMPO
	_marca.scale = Vector3(0.35 + 0.65 * minf(k, 1.0), 1, 0.35 + 0.65 * minf(k, 1.0))
	_pedra.position.y = 26.0 * maxf(0.0, 1.0 - k * k) + 0.5
	_pedra.rotation += Vector3(4, 3, 0) * dt
	if k >= 1.0:
		var h: Heroi = jogo.heroi
		var d := Vector2(h.global_position.x - global_position.x, h.global_position.z - global_position.z)
		if d.length() < 1.6 and h.global_position.y - global_position.y < 1.6:
			h.recebe(2, global_position)
		Efeito.faisca(jogo, global_position + Vector3(0, 0.5, 0), Color(1, 0.5, 0.15), 16)
		Efeito.poeira(jogo, global_position, 8, 2.2)
		Som.toca("quebra", -7.0, 1.3)
		jogo.camera.treme(0.18)
		queue_free()
