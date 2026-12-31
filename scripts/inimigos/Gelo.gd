class_name Gelo
extends Node3D
## Pedra de gelo (ou de areia quente) atirada pelos inimigos. O escudo devolve para quem atirou.

var jogo: Jogo
var dono: Sombra
var vel := Vector3.ZERO
var raio: float = 0.3
var areia: bool = false
var _tom := Neve.GELO
var _t: float = 0.0
var _devolvida: bool = false


static func atira(j: Jogo, quem: Sombra, de: Vector3, rapidez: float, r: float, quente: bool = false, abre: float = 0.0) -> void:
	var g := Gelo.new()
	g.jogo = j
	g.dono = quem
	g.raio = r
	g.areia = quente
	var vel_t: float = rapidez * Nivel.tiro()
	var ate: Vector3 = j.heroi.global_position + Vector3(0, 0.95, 0)
	ate += j.heroi.velocity * Vector3(1, 0, 1) * de.distance_to(ate) / vel_t * Nivel.mira() # adivinha para onde ele corre
	g.vel = (ate - de).normalized().rotated(Vector3.UP, abre) * vel_t
	j.add_child(g)
	g.global_position = de
	Som.toca("lanca", -6.0, 0.7)


func _ready() -> void:
	if Mundo.regiao == 4 or dono is Drone:
		_tom = Futuro.CIANO
	elif Mundo.regiao >= 6:
		_tom = Color(0.1, 0.06, 0.16) if dono is Kraken else Color(0.4, 0.38, 0.33)
	elif Mundo.regiao == 5 and dono.nome_chefe != "":
		_tom = Boneco.LATAO
	var f := Forma.new()
	for i in 6:
		var a: float = i * 1.9
		f.cil(raio * 0.4, 0.0, raio * 1.9, Vector3(cos(a), sin(a * 1.7), sin(a)) * raio * 0.45, _cor(), Vector3(i * 61, i * 37, i * 83), Forma.METAL, 5)
	f.bola(raio * 0.62, Vector3.ZERO, Color(1.0, 0.6, 0.2) if areia else Color(0.35, 0.12, 0.6) if dono is Kraken else Color(0.4, 0.8, 0.7) if Mundo.regiao >= 6 else Color(0.45, 0.8, 1.0) if Mundo.regiao < 4 or dono.nome_chefe == "" and not dono is Drone else Boneco.VIOLETA if Mundo.regiao == 5 and not dono is Drone else Futuro.ROSA, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
	f.no(self)


func _physics_process(dt: float) -> void:
	_t += dt
	rotation += Vector3(7, 5, 0) * dt
	if _devolvida and is_instance_valid(dono) and dono.viva():
		vel = (dono.global_position + Vector3(0, 0.9 * dono.tamanho, 0) - global_position).normalized() * 17.0
	global_position += vel * dt
	var h: Heroi = jogo.heroi
	if not _devolvida and h.livre and global_position.distance_to(h.global_position + Vector3(0, 0.9, 0)) < raio + 0.5:
		match h.recebe(2, global_position - vel):
			"escudo":
				_devolvida = true
				_t = 0.0
			"acertou":
				_quebra()
				return
	if _devolvida and is_instance_valid(dono) and dono.viva() and global_position.distance_to(dono.global_position + Vector3(0, 0.9 * dono.tamanho, 0)) < raio + 0.55 * dono.tamanho:
		dono.devolvida()
		_quebra()
		return
	if _t > 2.6 or global_position.y < Mundo.altura(global_position.x, global_position.z) + 0.1:
		_quebra()


func _cor() -> Color:
	return Deserto.OURO if areia else _tom


func _quebra() -> void:
	Efeito.faisca(jogo, global_position, _cor(), 10)
	Som.toca("escudo", -14.0, 1.6)
	queue_free()
	set_physics_process(false)
