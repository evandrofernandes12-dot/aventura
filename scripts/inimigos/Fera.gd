class_name Fera
extends Node3D
## Corpo esculpido (feito em ferramentas/feras): uma malha com ossos por cima do bicho antigo. Os nós de sempre
## continuam mandando no movimento; os ossos só seguem. Também cuida do feitiço: olhos vermelhos, veias e cristal.

const PASTA := "res://assets/feras/"
static var _guardados: Dictionary = {}
var _osso: Array = [] # [índice, nó que manda, ajuste do repouso]
var _esq: Skeleton3D
var malha: MeshInstance3D
var pele: ShaderMaterial
var olho: ShaderMaterial
var _pecas: Array[ShaderMaterial] = []
var dono: Sombra
var _aceso: float = 1.0
var _livre: bool = false


## o: escama, tamanho, relevo, tinta, fonte (veias), olho (centro), rumo (para onde o olho mira), brilho, longe, direto
static func veste(s: Sombra, arq: String, nos: Dictionary, o: Dictionary) -> Fera:
	var velhos: Array[Node] = s.find_children("*", "MeshInstance3D", true, false)
	for m: MeshInstance3D in velhos:
		if m not in (o.get("fica", []) as Array):
			m.mesh = null
	var f := Fera.new()
	f.dono = s
	f.process_physics_priority = 5
	(o.get("pai", s) as Node3D).add_child(f)
	if not _guardados.has(arq):
		_guardados[arq] = load(PASTA + arq + ".glb")
	var c: Node3D = (_guardados[arq] as PackedScene).instantiate()
	f.add_child(c)
	f._esq = c.find_children("*", "Skeleton3D", true, false)[0]
	f.malha = c.find_children("*", "MeshInstance3D", true, false)[0]
	f.malha.extra_cull_margin = 3.0
	f.malha.visibility_range_end = float(o.get("longe", 0.0))
	for i in f.malha.mesh.get_surface_count():
		f.malha.set_surface_override_material(i, f._material(f.malha.mesh.surface_get_material(i).resource_name, o))
	var direto: bool = o.get("direto", false)
	for k: String in nos:
		var i: int = f._esq.find_bone(k)
		var n: Node3D = nos[k]
		var ajuste: Transform3D = Transform3D.IDENTITY if direto else n.global_transform.affine_inverse() * f.global_transform * f._esq.get_bone_global_rest(i)
		f._osso.append([i, n, ajuste])
	s._malhas.clear()
	s._malhas.append(f.malha)
	for m: MeshInstance3D in (o.get("fica", []) as Array):
		s._malhas.append(m)
	f._physics_process(0.0)
	return f


func _sh(nome: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/%s.gdshader" % nome) as Shader
	if nome in ["fera", "ferro"]:
		var c: Color = Mundo.clima()["baixo"]
		var v: float = maxf(c.r, maxf(c.g, c.b))
		var b: Color = Color(c.r / v, c.g / v, c.b / v).lerp(Color(0.75, 0.85, 1.0), 0.45) * [0.34, 0.2, 0.2, 0.3, 0.6, 0.5, 0.4, 0.45][Mundo.regiao]
		m.set_shader_parameter("borda", Vector3(b.r, b.g, b.b))
	return m


func _material(nome: String, o: Dictionary) -> Material:
	match nome:
		"pele":
			pele = _sh("fera")
			pele.set_shader_parameter("escama", load(PASTA + (o.get("escama", "escama") as String) + ".png"))
			for k: String in ["tamanho", "relevo", "tinta", "fonte", "molhado", "fino"]:
				if o.has(k):
					pele.set_shader_parameter(k, o[k])
			pele.set_shader_parameter("feitico", 1.0)
			return pele
		"olho":
			olho = _sh("olho")
			olho.set_shader_parameter("centro", o["olho"])
			olho.set_shader_parameter("rumo", o.get("rumo", Vector3(1, 0.06, -0.34)))
			olho.set_shader_parameter("brilho", o.get("brilho", 1.0))
			olho.set_shader_parameter("redondo", o.get("redondo", 0.0))
			return olho
		"dente":
			var d := StandardMaterial3D.new()
			d.vertex_color_use_as_albedo = true
			d.roughness = 0.35
			return d
		"gelo":
			var g: ShaderMaterial = _sh("cristal")
			g.set_shader_parameter("fundo", Color(0.16, 0.3, 0.4))
			g.set_shader_parameter("luz", Color(0.05, 0.16, 0.24))
			g.set_shader_parameter("veia", Color(0.3, 0.55, 0.65))
			return g
	var p: ShaderMaterial = _sh(nome)
	if nome == "ferro":
		p.set_shader_parameter("polido", o.get("polido", 0.0))
	if nome == "cristal" or o.get("solta", false):
		_pecas.append(p)
	return p


## 1 = enfeitiçado; 0 = livre.
func feitico(k: float) -> void:
	if pele != null:
		pele.set_shader_parameter("feitico", k)
	if olho != null:
		olho.set_shader_parameter("feitico", k)


## Coleira, armadura e cristal somem (a peça quebrou).
func quebra() -> void:
	for m in _pecas:
		m.set_shader_parameter("sumiu", 1.0)


func _physics_process(_dt: float) -> void:
	var inv: Transform3D = global_transform.affine_inverse()
	for o: Array in _osso:
		_esq.set_bone_global_pose(o[0], inv * (o[1] as Node3D).global_transform * (o[2] as Transform3D))
	if not _livre and dono.estado == "morre": # caiu: o feitiço quebra e o olho volta ao normal
		_livre = true
		quebra()
		create_tween().tween_method(feitico, 1.0, 0.0, 1.4 if dono.nome_chefe != "" else 0.3)
	if olho != null and dono._olhos != null and absf(dono._olhos.scale.y - _aceso) > 0.02: # o olho acende antes do golpe
		_aceso = dono._olhos.scale.y
		olho.set_shader_parameter("aceso", _aceso)
