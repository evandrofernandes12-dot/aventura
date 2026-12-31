class_name Pet
extends Node3D
## O bicho pequeno que voa ao lado do herói e dá as dicas, um para cada: morcego, coruja, águia e fênix.
## Não luta. O corpo é esculpido em ferramentas/pets/pets.py.

const DADOS: Dictionary = {
	"valete": {"bicho": "morcego", "nome": "Morcego", "quem": "O morcego", "tam": 0.58, "bate": 17.0, "cor": Color(0.1, 0.85, 1.0)},
	"mago": {"bicho": "coruja", "nome": "Coruja", "quem": "A coruja", "tam": 0.64, "bate": 10.0, "cor": Color(0.25, 1.0, 0.5)},
	"trovao": {"bicho": "aguia", "nome": "Águia", "quem": "A águia", "tam": 0.50, "bate": 8.5, "cor": Color(0.4, 0.75, 1.0)},
	"flamejante": {"bicho": "fenix", "nome": "Fênix", "quem": "A fênix", "tam": 0.50, "bate": 8.0, "cor": Color(1.0, 0.5, 0.1)},
}

var alvo: Heroi
var bicho: String = ""
var _d: Dictionary = {}
var _corpo := Node3D.new()
var _esq: Skeleton3D
var _o: Dictionary = {}
var _t: float = 0.0
var _fase: float = 0.0
var _vel := Vector3.ZERO
var _fala: float = 0.0


func _ready() -> void:
	add_child(_corpo)


## Vira o pet deste herói.
func veste(quem: String) -> void:
	_d = DADOS[quem]
	if bicho == _d["bicho"]:
		return
	bicho = _d["bicho"]
	for c in _corpo.get_children():
		c.free()
	var cena: Node3D = (load("res://assets/pets/%s.glb" % bicho) as PackedScene).instantiate()
	_corpo.add_child(cena)
	_corpo.scale = Vector3.ONE * float(_d["tam"])
	_esq = cena.find_children("*", "Skeleton3D", true, false)[0]
	_o.clear()
	for i in _esq.get_bone_count():
		_o[_esq.get_bone_name(i)] = i
	var ceu: Color = Mundo.clima()["baixo"] if alvo != null else Color(0.5, 0.6, 0.8)
	var claro: float = maxf(0.01, maxf(ceu.r, maxf(ceu.g, ceu.b)))
	var borda := Vector3(ceu.r, ceu.g, ceu.b) / claro * 0.22
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count():
			var s := ShaderMaterial.new()
			var parte: String = m.mesh.surface_get_material(i).resource_name
			s.shader = load("res://assets/pets/%s.gdshader" % {"pele": "pelo", "pena": "pena", "duro": "duro"}[parte])
			s.set_shader_parameter("borda", borda)
			if parte == "pele":
				s.set_shader_parameter("fios", load("res://assets/pets/pelagem.png"))
			s.set_shader_parameter("brasa" if parte == "pena" else "aceso", 1.0 if bicho == "fenix" else 0.0)
			m.set_surface_override_material(i, s)
		m.custom_aabb = AABB(Vector3(-1.6, -1.2, -1.6), Vector3(3.2, 3.2, 3.2))
	if bicho == "fenix":
		Multi.halo(_corpo, Vector3(0, 0.3, 0.12), 1.3, Color(1.0, 0.35, 0.05), 0.22)
	_posa(0.0)


func nome() -> String:
	return _d["nome"]


## "O morcego", "A coruja"...
func quem() -> String:
	return _d["quem"]


## Abre o bico e faz o som dele: chamado quando vai falar.
func chama() -> void:
	_fala = 0.7
	Som.toca(bicho, -11.0, randf_range(0.96, 1.05))


func _process(dt: float) -> void:
	if _esq == null:
		return
	_t += dt
	_fala = maxf(0.0, _fala - dt)
	if alvo != null and dt > 0.0:
		var antes: Vector3 = global_position
		var lado: Vector3 = alvo.boneco.global_basis.x.normalized()
		var quer: Vector3 = alvo.global_position + lado * (1.0 if alvo.livre else -1.05) + Vector3(0, 1.62 + sin(_t * 2.2) * 0.1, 0) - alvo.frente() * 0.25
		global_position = global_position.lerp(quer, 1.0 - exp(-4.5 * dt))
		_vel = _vel.lerp((global_position - antes) / dt, 1.0 - exp(-8.0 * dt))
		rotation.y = lerp_angle(rotation.y, alvo.boneco.rotation.y + sin(_t * 0.8) * 0.35, 1.0 - exp(-5.0 * dt))
	_posa(dt)


func _gira(osso: String, x: float, y: float = 0.0, z: float = 0.0) -> void:
	_esq.set_bone_pose_rotation(_o[osso], Quaternion.from_euler(Vector3(x, y, z)))


## Parado, o corpo fica inclinado e as asas batem fundo; correndo, deita de vez e às vezes só plana.
## Na subida a asa fecha um pouco, como a de um bicho de verdade.
func _posa(dt: float) -> void:
	var rapido: float = smoothstep(1.5, 6.0, Vector2(_vel.x, _vel.z).length())
	var plana: float = rapido * smoothstep(0.2, 0.8, sin(_t * 0.9)) * (0.0 if bicho == "morcego" else 1.0)
	_fase += dt * float(_d["bate"]) * lerpf(1.0, 0.82, rapido)
	var forte: float = 1.0 - plana * 0.93
	var bate: float = (sin(_fase) + 0.18 * sin(_fase * 2.0)) * lerpf(0.72, 0.52, rapido) * forte
	var sobe: float = maxf(0.0, cos(_fase)) * forte # subindo: recolhe
	var tomba: float = -lerpf(0.85, 1.32, rapido)
	_corpo.position.y = -cos(_fase - 0.4) * 0.028 * forte
	_gira("corpo", tomba + sin(_fase - 0.6) * 0.05 * forte, 0.0, sin(_t * 1.1) * 0.05)
	for i in 2:
		var l: String = "ED"[i]
		var s: float = -1.0 if i == 0 else 1.0
		_gira("asa" + l, 0.0, -s * (bate + 0.10), s * sobe * 0.22)
		_gira("ponta" + l, 0.0, -s * (sin(_fase - 0.9) * lerpf(0.55, 0.40, rapido) * forte - 0.06), -s * sobe * 0.42)
	_gira("pes", 0.12 + sin(_t * 1.7) * 0.05)
	_gira("rabo", -0.18 + sin(_t * 1.3) * 0.07 + sin(_fase - 1.6) * 0.05, 0.0, sin(_t * 0.7) * 0.12)
	_gira("cabeca", -tomba * 0.84 - sin(_fase - 0.6) * 0.05 * forte, sin(_t * 0.6) * 0.4, sin(_t * 0.8 + 1.0) * 0.08)
	_gira("bico", -clampf(_fala * 3.0, 0.0, 1.0) * absf(sin(_t * 14.0)) * 0.4)
