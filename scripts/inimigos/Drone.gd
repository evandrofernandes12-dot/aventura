class_name Drone
extends Sombra
## Drone da Rainha: flutua, atira plasma de longe (o escudo devolve) e investe de perto. Não sai da ilha que guarda.

var centro := Vector3.ZERO # meio da ilha
var meio_livre: bool = false # sem núcleo no meio
var _aro := Node3D.new()


func _ready() -> void:
	vida = Nivel.inimigo(vida)
	vida_max = vida
	gelo = true # usa o tiro de longe
	corrida = 4.2
	voz = "drone"
	casa = global_position
	scale = Vector3.ONE * tamanho
	add_child(_corpo)
	var casco := Color(0.26, 0.22, 0.42)
	var f := Forma.new()
	f.bola(0.5, Vector3.ZERO, casco, Vector3(1.05, 0.85, 1.05), Vector3.ZERO, Forma.METAL)
	f.bola(0.46, Vector3(0, 0.12, 0.02), Futuro.BRANCO, Vector3(1.05, 0.85, 1.05))
	f.anel(0.2, 0.34, Vector3(0, 0.02, -0.42), Boneco.LATAO, Vector3(90, 0, 0), Forma.METAL)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.42, 0.05, 0), Vector3(sx * 0.78, 0.18, 0.05), 0.1, 0.07, casco)
		f.cil(0.0, 0.1, 0.45, Vector3(sx * 0.3, -0.5, -0.1), Color(0.75, 0.7, 0.95), Vector3(0, 0, sx * -12), Forma.METAL, 6)
		f.osso(Vector3(sx * 0.16, 0.45, 0), Vector3(sx * 0.3, 0.82, 0.12), 0.035, 0.012, Boneco.LATAO)
	f.cil(0.05, 0.22, 0.3, Vector3(0, -0.52, 0.1), Futuro.CIANO, Vector3.ZERO, Forma.BRILHO, 8)
	f.no(_corpo)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.bola(0.21, Vector3(0, 0.02, -0.42), Futuro.ROSA, Vector3(1, 1, 0.6), Vector3.ZERO, Forma.BRILHO)
	f.bola(0.09, Vector3(0, 0.02, -0.54), Color(0.15, 0.02, 0.12), Vector3(0.6, 1.2, 0.4))
	_olhos = f.no(_cab, false)
	_corpo.add_child(_aro)
	f = Forma.new()
	f.anel(0.86, 0.96, Vector3.ZERO, Futuro.ROSA, Vector3.ZERO, Forma.BRILHO)
	for k in 3:
		var a: float = TAU * k / 3.0
		f.bola(0.13, Vector3(cos(a) * 0.91, 0, sin(a) * 0.91), Futuro.BRANCO, Vector3(1, 0.7, 1))
	f.no(_aro)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
		(m as MeshInstance3D).visibility_range_end = 60.0
	Fera.veste(self, "drone", {"corpo": _corpo, "aro": _aro}, {"olho": Vector3(0, 0.02, -0.4), "rumo": Vector3(0, 0, -1), "brilho": 1.6, "redondo": 1.0, "polido": 1.0, "longe": 60.0})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)


func limita(p: Vector3) -> Vector3:
	var c := Vector2(p.x - centro.x, p.z - centro.z)
	c = c.limit_length(8.8 if ilha.z <= 0.0 else ilha.z - 1.0)
	if not meio_livre and c.length() < Amanha.RAIO + 0.7: # fica fora da barreira
		c = (c if c.length() > 0.01 else Vector2.RIGHT).normalized() * (Amanha.RAIO + 0.7)
	return Vector3(centro.x + c.x, p.y, centro.z + c.y)


func _anima(dt: float) -> void:
	var tm: float = Time.get_ticks_msec() * 0.001 + indice
	var y: float = 1.25 + 0.12 * sin(tm * 2.4)
	var inc: float = -0.06 * _vel.length()
	var olho: float = 1.0
	var gira: float = 2.0
	var lado: float = 0.08 * sin(tm * 1.7)
	match estado:
		"nota":
			y += 0.35
			olho = 1.5
		"arma":
			inc = 0.45
			olho = 1.5 + 0.3 * sin(t * 40.0)
			gira = 14.0
		"mira":
			olho = 1.2 + 0.9 * t
			gira = 9.0
		"bote":
			inc = -0.6
			y = 0.95
			gira = 18.0
		"defende":
			gira = 26.0
			olho = 0.6
			y -= 0.2
		"esquiva":
			lado = 0.7
			gira = 12.0
		"tonta":
			y = 0.75 + 0.05 * sin(t * 20.0)
			lado = 0.5 * sin(t * 9.0)
			olho = 0.3
			gira = 0.5
		"apanha":
			inc = 0.6
			olho = 0.5
		"morre":
			y = lerpf(1.2, 0.2, smoothstep(0.0, 0.5, t))
			olho = 0.2
	var a: float = 1.0 - exp(-12.0 * dt)
	_corpo.position.y = lerpf(_corpo.position.y, y, a)
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inc, a)
	_corpo.rotation.z = lerpf(_corpo.rotation.z, lado, a)
	_olhos.scale = _olhos.scale.lerp(Vector3(olho, olho, 1), a)
	_aro.rotation = Vector3(0.25 * sin(tm), _aro.rotation.y + gira * dt, 0.25 * cos(tm))
