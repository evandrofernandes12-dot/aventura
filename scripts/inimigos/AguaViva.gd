class_name AguaViva
extends Node3D
## Perigo do mar: boia devagar, acende e solta um choque em volta. Não morre: é para contornar.

var jogo: Jogo
var _casa := Vector3.ZERO
var _t: float = 0.0
var _mat: ShaderMaterial
var _aro: MeshInstance3D
static var _malha: ArrayMesh
const RAIO: float = 2.7


static func faz_malha() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ponto: Callable = func(k: int, i: int) -> Vector3: # do alto do sino até a barra, que vira para dentro
		var u: float = k / 8.0
		var r: float = sin(minf(u, 0.86) / 0.86 * PI * 0.5) * 0.8 - maxf(0.0, u - 0.86) * 1.5
		var y: float = 0.62 * cos(minf(u, 0.86) / 0.86 * PI * 0.5) - 0.06 * u
		var a: float = TAU * i / 20.0
		r *= 1.0 + 0.03 * cos(a * 10.0) * u
		return Vector3(cos(a) * r, y, sin(a) * r)
	for k in 8:
		for i in 20:
			for q: Array in [[k, i], [k + 1, i], [k + 1, i + 1], [k, i], [k + 1, i + 1], [k, i + 1]]:
				var p: Vector3 = ponto.call(q[0], q[1])
				st.set_normal((p + Vector3(0, 0.15, 0)).normalized())
				st.set_color(Color(0, 0, 0))
				st.add_vertex(p)
	for i in 18: # fios
		var a: float = TAU * i / 18.0
		var dentro: bool = i % 3 == 0
		var r: float = 0.22 if dentro else 0.66
		var l: float = 0.07 if dentro else 0.02
		var c := Vector3(cos(a) * r, 0, sin(a) * r)
		var d := Vector3(-sin(a), 0, cos(a)) * l
		var comp: float = 1.5 if dentro else 2.3
		for k in 7:
			var y0: float = -comp * k / 7.0
			var y1: float = -comp * (k + 1) / 7.0
			var g0: float = 1.0 - k / 8.0
			var g1: float = 1.0 - (k + 1) / 8.0
			for v: Vector3 in [c - d * g0 + Vector3(0, y0, 0), c + d * g0 + Vector3(0, y0, 0), c + d * g1 + Vector3(0, y1, 0), c - d * g0 + Vector3(0, y0, 0), c + d * g1 + Vector3(0, y1, 0), c - d * g1 + Vector3(0, y1, 0)]:
				st.set_normal(Vector3(cos(a), 0, sin(a)))
				st.set_color(Color(1, i / 18.0, 0))
				st.add_vertex(v)
	return st.commit()


static func nasce(j: Jogo, p: Vector3, tam: float) -> void:
	var n := AguaViva.new()
	n.jogo = j
	n._casa = p
	n._t = randf() * 3.0
	n.scale = Vector3.ONE * tam
	j.add_child(n)
	n.global_position = p


func _ready() -> void:
	if _malha == null:
		_malha = faz_malha()
	var mi := MeshInstance3D.new()
	mi.mesh = _malha
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://assets/shaders/agua_viva.gdshader") as Shader
	_mat.set_shader_parameter("semente", _t)
	mi.material_override = _mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 2.0
	mi.visibility_range_end = 60.0
	add_child(mi)
	_aro = Multi.halo(self, Vector3(0, -0.2, 0), 1.0, Color(0.5, 0.85, 1.0), 0.8)
	_aro.visible = false


func _physics_process(dt: float) -> void:
	var h: Heroi = jogo.heroi
	var d: float = global_position.distance_to(h.global_position + Vector3(0, 0.9, 0))
	if d > 45.0:
		return
	_t += dt
	var tm: float = Time.get_ticks_msec() * 0.001
	global_position = _casa + Vector3(sin(tm * 0.21 + _casa.x) * 2.2, sin(tm * 0.5 + _casa.z) * 0.8, cos(tm * 0.17 + _casa.z) * 2.2)
	var volta: float = 3.6 - 0.5 * Nivel.n
	var f: float = fmod(_t, volta)
	var liga: float = smoothstep(volta - 1.0, volta - 0.1, f)
	_mat.set_shader_parameter("carga", liga if f > 0.3 else 1.0 - f / 0.3)
	_aro.visible = f < 0.3 or liga > 0.0
	_aro.scale = Vector3.ONE * (RAIO * 2.1 if f < 0.3 else 1.0 + 2.0 * liga)
	if fmod(_t + dt, volta) < f and d < 16.0: # descarrega
		Som.toca("choque", -6.0 - d, 1.0)
		if d < RAIO * scale.x and h.livre and h.vida > 0:
			h.recebe(1, global_position)
