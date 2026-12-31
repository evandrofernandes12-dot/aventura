class_name Onda
extends Node3D
## Onda de choque que corre pelo chão: só pulando se escapa.

var jogo: Jogo
var raio: float = 0.8
var rapidez: float = 8.5
var ate: float = 12.5
var _espera: float = 0.0
var _bateu: bool = false
var _mat: StandardMaterial3D


static func solta(j: Jogo, c: Vector3, vel: float, cor: Color, atraso: float = 0.0, longe: float = 12.5) -> Onda:
	var o := Onda.new()
	o.jogo = j
	o.rapidez = vel
	o.ate = longe
	o._espera = atraso
	o._mat = Mundo.luz(cor, 0.85, 0.8)
	j.add_child(o)
	o.global_position = c + Vector3(0, 0.25, 0)
	return o


func _ready() -> void:
	var m := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.9
	t.outer_radius = 1.0
	t.rings = 40
	t.ring_segments = 5
	m.mesh = t
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	visible = false


func _physics_process(dt: float) -> void:
	_espera -= dt
	if _espera > 0.0:
		return
	if not visible:
		visible = true
		Som.toca("fenda", -3.0, 0.95)
		jogo.camera.treme(0.3)
	raio += dt * rapidez
	scale = Vector3(raio, 2.5, raio)
	var h: Heroi = jogo.heroi
	var d: float = Vector2(h.global_position.x - global_position.x, h.global_position.z - global_position.z).length()
	if not _bateu and absf(d - raio) < 0.5 and h.global_position.y - global_position.y < 0.35:
		_bateu = true
		h.recebe(2, global_position)
	if raio > ate:
		queue_free()
