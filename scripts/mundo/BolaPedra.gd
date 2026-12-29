class_name BolaPedra
extends Node3D
## Bola de pedra que cruza a avenida do templo de um lado ao outro, sem parar.

var jogo: Jogo
var sentido: float = 1.0
var rapidez: float = 7.0
var t: float = 0.0
const VAO: float = 18.6
var _malha: MeshInstance3D


func _ready() -> void:
	var f := Forma.new()
	f.padrao = Forma.CENA
	f.bola(1.3, Vector3.ZERO, Color(0.72, 0.5, 0.36))
	for r: Vector3 in [Vector3.ZERO, Vector3(90, 0, 0)]:
		f.anel(1.22, 1.38, Vector3.ZERO, Deserto.CORAL, r)
	f.bola(0.4, Vector3(0, 0, 1.1), Deserto.OURO)
	f.bola(0.4, Vector3(0, 0, -1.1), Deserto.OURO)
	_malha = f.no(self)
	position.y = 2.3


func _physics_process(dt: float) -> void:
	t += dt
	var volta: float = VAO * 2.0 / rapidez + 0.6
	var x: float = -VAO + fmod(t, volta) * rapidez
	visible = x < VAO
	position.x = x * sentido
	_malha.rotation.z = -position.x / 1.3
	if not visible:
		return
	var h: Heroi = jogo.heroi
	var d := Vector2(h.global_position.x - position.x, h.global_position.z - position.z)
	if d.length() < 1.6 and h.global_position.y < position.y + 1.1:
		if h.recebe(2, global_position - Vector3(sentido, 0, 0)) == "acertou":
			jogo.hud.avisa("Espere a bola passar!", 1.6)
