class_name Couracado
extends Sombra
## Caranguejo encouraçado: de frente e fechado, nada passa. Depois que ataca, a casca abre por um instante.

var _garras: Array[Node3D] = []
var _patas: Array[Node3D] = []


func _ready() -> void:
	vida = Nivel.inimigo(vida)
	vida_max = vida
	corrida = 3.0
	voz = "couracado"
	salto = 11.0
	alcance = 3.1
	bocada = 1.9
	casa = global_position
	scale = Vector3.ONE * tamanho
	add_child(_corpo)
	_corpo.add_child(_cab)
	_cab.position = Vector3(0, 0.85, -0.5)
	var nos: Dictionary = {"corpo": _corpo, "cab": _cab}
	_corpo.position = Vector3(0, 0.7, 0)
	_cab.position -= _corpo.position
	for sx: float in [-1.0, 1.0]:
		var g := Node3D.new()
		_corpo.add_child(g)
		g.position = Vector3(sx * 0.68, 0.6, -0.4) - _corpo.position
		_garras.append(g)
		nos["garra_e" if sx < 0.0 else "garra_d"] = g
	for q: Array in [["pata_ea", -1.0], ["pata_eb", -1.0], ["pata_da", 1.0], ["pata_db", 1.0]]:
		var p := Node3D.new()
		_corpo.add_child(p)
		p.position = Vector3(float(q[1]) * 0.6, 0.6, 0.1) - _corpo.position
		_patas.append(p)
		nos[q[0]] = p
	_olhos = MeshInstance3D.new()
	_cab.add_child(_olhos)
	Fera.veste(self, "caranguejo", nos, {"escama": "casca", "tamanho": 1.3, "fino": -9.0, "relevo": 1.5, "molhado": 0.9, "tinta": Color(1.5, 1.25, 1.15), "fonte": Vector4(0, 1.1, 0, 1.1), "olho": Vector3(0.17, 1.06, -0.61), "rumo": Vector3(0.25, 0.1, -1), "redondo": 1.0, "longe": 65.0})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)


func fechado() -> bool:
	return estado in ["ronda", "nota", "persegue", "defende", "esquiva"]


func apanha(dano: int, empurra: Vector3) -> void:
	if viva() and fechado() and dano < 4 and empurra.dot(frente()) < 0.0 and not jogo.heroi.acao in ["impacto", "giro", "especial"]:
		Som.toca("escudo", -3.0, 0.7)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.0, 0) + frente() * 0.9, Color(1.0, 0.8, 0.5), 10)
		_vel = empurra * 0.25
		if estado in ["ronda", "nota"]:
			_muda("persegue")
		if not Abismo.disse_casca:
			Abismo.disse_casca = true
			jogo.hud.avisa("Casca dura! Bata depois que ele atacar, ou por trás", 3.4)
		return
	super(dano, empurra * 0.5)


func _anima(dt: float) -> void:
	var v: float = _vel.length()
	_anda += v * dt * 4.2
	var garra: float = -0.15 + 0.08 * sin(Time.get_ticks_msec() * 0.002 + indice)
	var abre: float = 0.0
	var y: float = 0.7 + 0.04 * absf(sin(_anda))
	var inc: float = 0.0
	var olho: float = 1.0
	match estado:
		"nota":
			y = 0.95
			garra = 0.6
			olho = 1.6
		"arma":
			var k: float = smoothstep(0.0, 0.4, t)
			garra = 1.35 * k
			abre = 0.35 * k
			y = 0.95
			inc = 0.3 * k
			olho = 2.0
		"bote":
			garra = lerpf(1.35, -0.45, smoothstep(0.0, 0.12, t))
			inc = -0.2
			olho = 1.8
		"descansa":
			garra = -0.5
			y = 0.55
			inc = -0.14
			olho = 0.6
		"defende", "esquiva": # fecha a frente com as garras
			garra = 0.25
			abre = -0.55
			y = 0.5
		"tonta":
			y = 0.5
			inc = 0.1 * sin(t * 9.0)
			garra = -0.5
			olho = 0.3
		"apanha":
			inc = 0.25
			garra = 0.2
		"morre":
			inc = 0.4
			y = 0.4
			olho = 0.2
	var a: float = 1.0 - exp(-16.0 * dt)
	_corpo.position.y = lerpf(_corpo.position.y, y, a)
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inc, a)
	if estado == "ronda" or estado == "persegue": # anda de lado
		_corpo.rotation.y = lerp_angle(_corpo.rotation.y, 0.45 * sin(Time.get_ticks_msec() * 0.0007 + indice) if v > 0.3 else 0.0, 1.0 - exp(-3.0 * dt))
	else:
		_corpo.rotation.y = lerp_angle(_corpo.rotation.y, 0.0, a)
	for i in 2:
		var s: float = 1.0 if i == 0 else -1.0
		_garras[i].rotation = Vector3(lerpf(_garras[i].rotation.x, garra, a), lerpf(_garras[i].rotation.y, s * abre, a), 0)
	for i in 4:
		var f: float = _anda + (PI if i in [1, 2] else 0.0)
		_patas[i].rotation = Vector3(0, 0.28 * sin(f) * clampf(v, 0.0, 1.0), (-0.16 if i < 2 else 0.16) * maxf(0.0, cos(f)) * clampf(v, 0.0, 1.0))
	_olhos.scale = Vector3(1, lerpf(_olhos.scale.y, olho, a), 1)
