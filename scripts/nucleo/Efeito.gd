class_name Efeito
extends RefCounted
## Efeitos rápidos que somem sozinhos.

static var _guardado: Dictionary = {}


static func _particulas(pai: Node, pos: Vector3, n: int, tam: float, mat: Material, vida: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var m := SphereMesh.new()
	m.radius = tam
	m.height = tam * 2.0
	m.radial_segments = 7
	m.rings = 4
	m.material = mat
	p.mesh = m
	p.amount = n
	p.lifetime = vida
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var c := Curve.new()
	c.add_point(Vector2(0, 1))
	c.add_point(Vector2(1, 0))
	p.scale_amount_curve = c
	p.scale_amount_min = 0.5
	pai.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.get_tree().create_timer(vida + 0.3).timeout.connect(p.queue_free)
	return p


## Nuvem de terra: manchas macias que abrem e somem.
static func poeira(pai: Node, pos: Vector3, n: int, forca: float) -> void:
	if not _guardado.has("po"):
		var g := GradientTexture2D.new()
		g.width = 64
		g.height = 64
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(1.0, 0.5)
		g.gradient = Gradient.new()
		g.gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.gradient.colors = PackedColorArray([Color(1, 1, 1, 0.95), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0)])
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
		m.vertex_color_use_as_albedo = true
		m.albedo_texture = g
		_guardado["po"] = m
		var some := Gradient.new()
		some.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
		some.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 1.0), Color(1, 1, 1, 0)])
		_guardado["po_some"] = some
		var abre := Curve.new()
		abre.add_point(Vector2(0, 0.35))
		abre.add_point(Vector2(1, 1.0))
		_guardado["po_abre"] = abre
		_guardado["po_malha"] = QuadMesh.new()
		(_guardado["po_malha"] as QuadMesh).material = m
	(_guardado["po"] as StandardMaterial3D).albedo_color = [Color(0.55, 0.46, 0.36), Color(0.74, 0.8, 0.9), Color(0.5, 0.43, 0.34), Color(0.72, 0.58, 0.4), Color(0.55, 0.55, 0.62), Color(0.48, 0.41, 0.58), Color(0.2, 0.3, 0.3), Color(0.24, 0.28, 0.3)][Mundo.regiao]
	var p := _particulas(pai, pos + Vector3(0, 0.15, 0), n, 0.13, _guardado["po"], 0.85)
	p.mesh = _guardado["po_malha"]
	p.color_ramp = _guardado["po_some"]
	p.scale_amount_curve = _guardado["po_abre"]
	p.scale_amount_min = 0.35 + 0.16 * forca
	p.scale_amount_max = 0.6 + 0.3 * forca
	p.angle_min = 0.0
	p.angle_max = 360.0
	p.spread = 80.0
	p.initial_velocity_min = forca * 0.7
	p.initial_velocity_max = forca * 1.7
	p.damping_min = forca * 1.2
	p.damping_max = forca * 1.8
	p.gravity = Vector3(0, 0.3, 0)


static func faisca(pai: Node, pos: Vector3, cor: Color, n: int) -> void:
	var p := _particulas(pai, pos, n, 0.055, Mundo.luz(cor, 1.8), 0.4)
	p.spread = 180.0
	p.initial_velocity_min = 2.5
	p.initial_velocity_max = 6.0
	p.gravity = Vector3(0, -9, 0)


## Coisinhas que sobem quando o pé pisa: neve, areia ou folhas.
static func solta(pai: Node, pos: Vector3, tipo: String, n: int) -> void:
	if not _guardado.has(tipo):
		var m := StandardMaterial3D.new()
		m.albedo_color = {"neve": Color(0.95, 0.97, 1.0), "areia": Color(0.95, 0.78, 0.52), "agua": Color(0.8, 0.95, 1.0)}.get(tipo, Color.WHITE)
		m.roughness = 1.0
		_guardado[tipo] = m
	if tipo == "folha":
		(_guardado[tipo] as StandardMaterial3D).albedo_color = Color(0.25, 0.7, 0.75) if Mundo.regiao == 4 else Color(0.5, 0.72, 0.2)
	var p := _particulas(pai, pos + Vector3(0, 0.08, 0), n, 0.045 if tipo != "folha" else 0.04, _guardado[tipo], 0.5)
	p.spread = 55.0
	p.initial_velocity_min = 0.8
	p.initial_velocity_max = 1.9
	p.gravity = Vector3(0, -6.0 if tipo != "folha" else -3.5, 0)


## Respiração que vira fumacinha no frio.
static func bafo(pai: Node, pos: Vector3, frente: Vector3) -> void:
	if not _guardado.has("bafo"):
		_guardado["bafo"] = Mundo.luz(Color(0.85, 0.93, 1.0), 0.35, 0.22)
	var p := _particulas(pai, pos, 5, 0.07, _guardado["bafo"], 0.9)
	p.explosiveness = 0.6
	p.direction = frente + Vector3(0, 0.25, 0)
	p.spread = 14.0
	p.initial_velocity_min = 0.35
	p.initial_velocity_max = 0.7
	p.gravity = Vector3(0, 0.25, 0)


## Penas brancas que se soltam das asas e descem devagar.
static func pena(pai: Node, pos: Vector3) -> void:
	if not _guardado.has("pena"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(1, 1, 1)
		m.emission_enabled = true
		m.emission = Color(0.45, 0.5, 0.62)
		_guardado["pena"] = m
	var p := _particulas(pai, pos, 1, 0.06, _guardado["pena"], 1.5)
	(p.mesh as SphereMesh).height = 0.02
	p.spread = 70.0
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 1.0
	p.angular_velocity_max = 200.0
	p.gravity = Vector3(0, -0.9, 0)


static func _some(n: MeshInstance3D, m: StandardMaterial3D, espera: float, dur: float) -> void:
	var t: Tween = n.create_tween()
	t.tween_interval(espera)
	t.tween_property(m, "albedo_color:a", 0.0, dur)
	t.tween_callback(n.queue_free)


## Rastro do corte: meia-lua que aparece e some.
static func arco(pai: Node3D, pos: Vector3, giro: float, tipo: int, cor: Color = Color(0.8, 0.65, 1.0)) -> void:
	if not _guardado.has("arco"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 16:
			var q: Array[Vector3] = []
			for k in 2:
				var t: float = (i + k) / 16.0
				var a: float = lerpf(-1.25, 1.25, t)
				var g: float = 0.55 * sin(t * PI)
				q.append(Vector3(sin(a), 0, -cos(a)) * (1.75 - g))
				q.append(Vector3(sin(a), 0, -cos(a)) * 1.85)
			for v: int in [0, 1, 3, 0, 3, 2]:
				st.add_vertex(q[v])
		_guardado["arco"] = st.commit()
	var n := MeshInstance3D.new()
	n.mesh = _guardado["arco"] as ArrayMesh
	var m: StandardMaterial3D = Mundo.luz(cor, 1.1, 0.75)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(n)
	n.global_position = pos
	n.rotation = Vector3(0, giro, [0.0, 0.22, -0.22, 1.5][tipo])
	n.scale = Vector3.ONE * 0.85
	n.create_tween().tween_property(n, "scale", Vector3.ONE * 1.2, 0.2)
	_some(n, m, 0.04, 0.17)


## Rachadura luminosa que acompanha o relevo.
static func rachadura(pai: Node3D, pos: Vector3, cor: Color = Boneco.VIOLETA) -> void:
	for camada: Array in [[0.3, Color(0.02, 0.018, 0.022), 0.0, 0.8, 0.05], [0.15, cor, 0.9, 0.6, 0.07], [0.055, cor.lerp(Color.WHITE, 0.55), 1.2, 0.95, 0.09]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var r := RandomNumberGenerator.new()
		r.seed = 4
		for braco in 7:
			var a: float = TAU * braco / 7.0 + r.randf_range(-0.25, 0.25)
			var ant := Vector2(pos.x, pos.z)
			var alc: float = r.randf_range(3.0, 4.6)
			for i in 6:
				var t: float = (i + 1) / 6.0
				var na: float = a + r.randf_range(-0.42, 0.42)
				var p := ant + Vector2(cos(na), sin(na)) * alc / 6.0
				var lado: Vector2 = (p - ant).orthogonal().normalized() * float(camada[0])
				var l0: Vector2 = lado * (1.05 - i / 6.0)
				var l1: Vector2 = lado * (1.05 - t)
				var v: Array[Vector2] = [ant - l0, p - l1, p + l1, ant - l0, p + l1, ant + l0]
				for q in v:
					st.add_vertex(Mundo.no_chao(q.x, q.y) + Vector3(0, float(camada[4]), 0))
				ant = p
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		var m: StandardMaterial3D = Mundo.luz(camada[1], camada[2], camada[3])
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pai.add_child(n)
		_some(n, m, 0.7, 0.9)
	# onda no chão
	var o := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.95
	t.outer_radius = 1.0
	t.rings = 32
	t.ring_segments = 4
	o.mesh = t
	var mo: StandardMaterial3D = Mundo.luz(cor, 0.8, 0.5)
	o.material_override = mo
	pai.add_child(o)
	o.global_position = pos + Vector3(0, 0.25, 0)
	o.scale = Vector3(0.4, 0.4, 0.4)
	o.create_tween().tween_property(o, "scale", Vector3(4.6, 0.35, 4.6), 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_some(o, mo, 0.1, 0.3)


## Bolha de magia que cresce e some.
static func estouro(pai: Node3D, pos: Vector3, raio: float, cor: Color = Color(0.8, 0.4, 1.0)) -> void:
	var n := MeshInstance3D.new()
	if not _guardado.has("bolha"):
		var e := SphereMesh.new()
		e.radial_segments = 20
		e.rings = 10
		e.radius = 1.0
		e.height = 2.0
		_guardado["bolha"] = e
	n.mesh = _guardado["bolha"] as Mesh
	if not _guardado.has("choque"): # só a borda acende: onda de choque, não bolha
		var s := Shader.new()
		s.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
uniform vec4 cor : source_color;
uniform float forca = 1.0;
varying vec3 v;
void vertex() { v = VERTEX; }
void fragment() {
	float b = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2);
	float r = 0.72 + 0.28 * sin(v.x * 23.0 + sin(v.y * 17.0) * 2.0) * sin(v.z * 19.0 + v.y * 11.0);
	ALBEDO = cor.rgb * (0.9 + b);
	ALPHA = clamp((b * 0.75 + 0.04) * r, 0.0, 1.0) * forca;
}"""
		_guardado["choque"] = s
	var m := ShaderMaterial.new()
	m.shader = _guardado["choque"] as Shader
	m.set_shader_parameter("cor", cor)
	m.set_shader_parameter("forca", 1.0)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(n)
	n.global_position = pos
	n.scale = Vector3.ONE * 0.3
	n.create_tween().tween_property(n, "scale", Vector3.ONE * raio, 0.24).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	var t: Tween = n.create_tween()
	t.tween_interval(0.06)
	t.tween_property(m, "shader_parameter/forca", 0.0, 0.24)
	t.tween_callback(n.queue_free)


## Raio torto de um ponto a outro.
static func raio(pai: Node3D, de: Vector3, ate: Vector3, grosso: float = 1.0, cor: Color = Color(0.35, 0.62, 1.0)) -> void:
	for camada: Array in [[0.05 * grosso, cor, 0.85, 0.5], [0.017 * grosso, Color(0.88, 0.95, 1.0), 1.3, 1.0]]:
		var f := Forma.new()
		var r := RandomNumberGenerator.new()
		r.seed = int(de.x * 91.0 + ate.z * 37.0)
		var n: int = 13
		var ant: Vector3 = Vector3.ZERO
		for i in range(1, n + 1):
			var p: Vector3 = (ate - de) * i / float(n)
			if i < n:
				p += Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)) * minf(0.42, de.distance_to(ate) * 0.05)
			f.osso(ant, p, float(camada[0]), float(camada[0]), Color.WHITE, Forma.BRILHO)
			if i in [4, 7, 10]: # galhos finos
				var g: Vector3 = p
				for k in 3:
					var q: Vector3 = g + ((ate - de).normalized() * 0.28 + Vector3(r.randf_range(-1, 1), r.randf_range(-0.6, 0.6), r.randf_range(-1, 1)) * 0.34) * minf(1.0, de.distance_to(ate) * 0.3)
					f.osso(g, q, float(camada[0]) * (0.5 - 0.14 * k), float(camada[0]) * (0.36 - 0.14 * k), Color.WHITE, Forma.BRILHO)
					g = q
			ant = p
		var no := Node3D.new()
		pai.add_child(no)
		no.global_position = de
		var mi: MeshInstance3D = f.no(no, false)
		var m: StandardMaterial3D = Mundo.luz(camada[1], camada[2], camada[3])
		mi.material_override = m
		var t: Tween = no.create_tween()
		t.tween_interval(0.12)
		t.tween_property(m, "albedo_color:a", 0.0, 0.25)
		t.tween_callback(no.queue_free)
