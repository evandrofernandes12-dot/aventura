class_name Lanterneiro
extends Sombra
## Peixe das profundezas: a luz na testa atrai, a boca faz o resto. Nada até a altura do herói e investe de longe.

var _boca := Node3D.new()
var _rabo := Node3D.new()
var _isca := Node3D.new()
var _nad: Array[Node3D] = []
var _halo: MeshInstance3D
var _alto: float = 1.4 # quanto está acima do chão
var _bate: float = 0.0


func _ready() -> void:
	vida = Nivel.inimigo(vida)
	vida_max = vida
	corrida = 4.6
	voz = "lanterneiro"
	salto = 15.5
	alcance = 4.3
	bocada = 1.45
	casa = global_position
	scale = Vector3.ONE * tamanho
	_alto = randf_range(1.0, 2.6)
	add_child(_corpo)
	_corpo.position = Vector3.ZERO
	var miolo := Vector3(0, 1.2, 0) # os ossos giram em volta do meio do peixe
	_corpo.position = miolo
	for q: Array in [[_boca, Vector3(0, 1.02, 0.05)], [_rabo, Vector3(0, 1.2, 0.7)], [_isca, Vector3(0, 1.68, -0.2)]]:
		_corpo.add_child(q[0])
		(q[0] as Node3D).position = (q[1] as Vector3) - miolo
	for sx: float in [-1.0, 1.0]:
		var n := Node3D.new()
		_corpo.add_child(n)
		n.position = Vector3(sx * 0.42, 1.05, 0.25) - miolo
		_nad.append(n)
	_olhos = MeshInstance3D.new()
	_corpo.add_child(_olhos)
	Fera.veste(self, "lanterneiro", {"corpo": _corpo, "boca": _boca, "rabo": _rabo, "isca": _isca, "nad_e": _nad[0], "nad_d": _nad[1]}, {"escama": "escama", "tamanho": 1.1, "fino": -9.0, "relevo": 0.9, "molhado": 1.0, "tinta": Color(1.3, 1.35, 1.4), "fonte": Vector4(0, 1.5, -0.2, 0.8), "olho": Vector3(0.367, 1.56, -0.3), "rumo": Vector3(1, 0.05, -0.5), "redondo": 1.0, "longe": 60.0})
	_halo = Multi.halo(_isca, Vector3(0, 0.24, -0.87), 1.5, Color(1.0, 0.85, 0.4), 0.9)
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)


func _physics_process(dt: float) -> void:
	super(dt)
	if not is_inside_tree() or is_queued_for_deletion():
		return
	var quer: float = 1.3 + 0.5 * sin(Time.get_ticks_msec() * 0.0009 + indice)
	if estado not in ["ronda", "tonta", "morre"]:
		quer = clampf(jogo.heroi.global_position.y - Mundo.altura(global_position.x, global_position.z) - 0.2, 0.1, 12.0)
	elif estado != "ronda":
		quer = 0.4
	_alto = move_toward(_alto, quer, dt * (4.2 if estado != "bote" else 1.5))
	global_position.y += _alto


func _anima(dt: float) -> void:
	var v: float = _vel.length()
	_bate += dt * (4.0 + v * 1.7)
	var boca: float = 0.12 + 0.06 * sin(_bate * 0.4)
	var inc: float = 0.0
	var olho: float = 1.0
	var luz: float = 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.003 + indice)
	var rola: float = 0.06 * sin(_bate * 0.5)
	match estado:
		"nota":
			boca = 0.5
			olho = 1.6
			luz = 1.6
		"arma": # recua, abre tudo e apaga a luz: é o aviso
			boca = 1.0 * smoothstep(0.0, 0.4, t)
			inc = 0.3
			olho = 2.0
			luz = 0.1 if fmod(t, 0.16) < 0.08 else 1.8
			rola = 0.1 * sin(t * 50.0)
		"bote":
			boca = 1.0 if t < 0.16 else 0.0
			inc = -0.12
			olho = 1.8
		"tonta":
			rola = 0.9 * sin(t * 6.0)
			olho = 0.3
			luz = 0.2
		"apanha":
			inc = 0.5
			boca = 0.8
		"morre":
			rola = PI * smoothstep(0.0, 0.5, t)
			luz = 0.0
	var a: float = 1.0 - exp(-15.0 * dt)
	var onda: float = sin(_bate)
	_corpo.rotation = Vector3(lerpf(_corpo.rotation.x, inc, a), 0.1 * onda, lerpf(_corpo.rotation.z, rola, a))
	_boca.rotation.x = lerpf(_boca.rotation.x, -boca * 0.75, 1.0 - exp(-26.0 * dt))
	_rabo.rotation.y = -0.45 * sin(_bate - 0.9)
	_isca.rotation = Vector3(0.1 * sin(_bate * 0.35), 0, 0.12 * sin(_bate * 0.3 + 1.0))
	for i in 2:
		_nad[i].rotation.z = (1.0 if i == 0 else -1.0) * (0.25 + 0.4 * sin(_bate * 0.8 + i))
	_halo.scale = Vector3.ONE * 1.6 * lerpf(_halo.scale.x / 1.6, luz, a)
	_olhos.scale = Vector3(1, lerpf(_olhos.scale.y, olho, a), 1)
