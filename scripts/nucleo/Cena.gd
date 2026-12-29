class_name Cena
extends Node
## Cena de cinema: vários planos de câmera, coisas que acontecem na hora certa e volta para o herói.
## plano = {dur, de, ate, olha, olha2, fov}; momento = [segundo, função].

var jogo: Jogo
var planos: Array = []
var momentos: Array = []
var fim: Callable # deixa tudo como tem que ficar; roda também quando a pessoa pula a cena
var t: float = -0.35
var _n: int = 0
var _saindo: float = -1.0
var _parados: Array[Sombra] = []


static func roda(j: Jogo, lista: Array, quando: Array, no_fim: Callable, ator: Sombra) -> Cena:
	var c := Cena.new()
	c.jogo = j
	c.planos = lista
	c.momentos = quando
	c.fim = no_fim
	j.estado = "cena"
	j.cena = c
	j.heroi.livre = false
	j.toque.solta_tudo()
	j.toque.visible = false
	j.hud.avisa("", 0.0)
	j.hud.preto_alvo = 1.0
	for s in j.sombras: # os outros bichos esperam
		if is_instance_valid(s) and s != ator and s.is_physics_processing():
			s.set_physics_process(false)
			c._parados.append(s)
	j.add_child(c)
	return c


func total() -> float:
	var s: float = 0.0
	for p: Dictionary in planos:
		s += float(p["dur"])
	return s


func pode_pular() -> bool:
	return t > 0.8 and _saindo < 0.0


func pula() -> void:
	if pode_pular():
		_saindo = 0.0


func _physics_process(dt: float) -> void:
	t += dt
	if t >= 0.0:
		if not jogo.camera.solta:
			jogo.camera.solta = true
			jogo.hud.preto_alvo = 0.0
		if _saindo < 0.0:
			while _n < momentos.size() and t >= float(momentos[_n][0]):
				(momentos[_n][1] as Callable).call()
				_n += 1
		_enquadra()
	if _saindo < 0.0 and t > total() - 0.35:
		_saindo = 0.0
	if _saindo >= 0.0:
		_saindo += dt
		jogo.hud.preto_alvo = 1.0
		if _saindo > 0.4:
			_termina()


func _enquadra() -> void:
	var a: float = t
	var p: Dictionary = planos[0]
	for q: Dictionary in planos:
		p = q
		if a < float(q["dur"]):
			break
		a -= float(q["dur"])
	var k: float = smoothstep(0.0, 1.0, clampf(a / float(p["dur"]), 0.0, 1.0))
	var de: Vector3 = (p["de"] as Vector3).lerp(p.get("ate", p["de"]), k)
	var olha: Vector3 = (p["olha"] as Vector3).lerp(p.get("olha2", p["olha"]), k)
	jogo.camera.fov = float(p.get("fov", 50.0))
	jogo.camera.look_at_from_position(de, olha)
	jogo.camera.sacode(1.0 / 60.0)


func _termina() -> void:
	set_physics_process(false)
	for s in _parados:
		if is_instance_valid(s):
			s.set_physics_process(true)
	jogo.camera.fov = 62.0
	jogo.camera.solta = false
	jogo.camera.encaixa()
	jogo.hud.preto_alvo = 0.0
	jogo.hud.titulo = ""
	jogo.cena = null
	jogo.estado = "jogo"
	jogo.heroi.livre = true
	jogo.toque.visible = true
	Controle.limpa()
	fim.call()
	queue_free()
