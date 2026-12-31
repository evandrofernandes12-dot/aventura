class_name Final
extends Node
## Morte de chefão filmada: o golpe final quase para o tempo, a câmera roda em volta enquanto ele cai e termina no herói.
## Capitães e vigias ganham só a primeira parte. A história continua igual: quem chama as falas é Jogo._venceu_*.

var jogo: Jogo
var quem: Sombra
var curto: bool = false
var t: float = 0.0
var fala: bool = false # no fim o herói diz a frase de vitória
var _nome: String
var _foco := Vector3.ZERO
var _tam: float = 2.0
var _a0: float = 0.0
var _parados: Array[Sombra] = []
var _heroi_t: float = -1.0
var _depois: Callable
var _troca: int = -1
var _luz := OmniLight3D.new()


static func comeca(j: Jogo, s: Sombra, so_o_golpe: bool = false, depois: Callable = Callable()) -> Final:
	var f := Final.new()
	f.jogo = j
	f.quem = s
	f.curto = so_o_golpe
	f._depois = depois
	f._nome = s.nome_chefe
	f._tam = s.tamanho_na_tela()
	j.add_child(f)
	return f


func _ready() -> void:
	process_physics_priority = 10 # depois do bicho se mexer
	_foco = _meio()
	_luz.light_color = Classe.cor(jogo.heroi.quem).lerp(Color.WHITE, 0.5)
	_luz.light_energy = 5.0 if quem is Rainha else 2.2
	_luz.omni_range = 5.0 + 4.0 * _tam
	add_child(_luz)
	jogo.tico.visible = false
	jogo.estado = "cena"
	jogo.camera.solta = true
	jogo.heroi.livre = false
	jogo.heroi.velocity = Vector3.ZERO
	jogo.toque.solta_tudo()
	jogo.toque.visible = false
	jogo.hud.avisa("", 0.0)
	jogo.hud._grito_t = 99.0
	for s in jogo.sombras:
		if is_instance_valid(s) and s != quem and s.is_physics_processing():
			s.set_physics_process(false)
			_parados.append(s)
	for n in jogo.get_children(): # pedra ou tiro no ar não atrapalha a cena
		if n is Gelo:
			n.queue_free()
	Som.toca("golpe_final", 3.0)
	Som.toca("quebra", 0.0, 0.5)
	jogo.camera.treme(0.9)
	jogo.devagar(0.16 if not curto else 0.25, 1.15 if not curto else 0.7)
	jogo.mundo.penumbra(0.45, 0.1)
	var cor: Color = Classe.cor(jogo.heroi.quem)
	Efeito.estouro(jogo, _foco, 1.7 * _tam, cor)
	Efeito.faisca(jogo, _foco, cor, 60)
	var d: Vector3 = _foco - jogo.heroi.global_position
	d.y = 0.0
	quem.tranco(d)
	jogo.heroi.olha(d)
	_a0 = _angulo(atan2(-d.x, -d.z) + 0.75, _longe(0.72), 0.25 * _tam)


func _meio() -> Vector3:
	return quem.foco_final() if is_instance_valid(quem) else _foco


func _longe(k: float) -> float:
	return (2.6 + 2.5 * _tam) * k


## Ângulo sem parede no meio, o mais perto possível do pedido.
func _angulo(rumo: float, longe: float, alto: float) -> float:
	var melhor: float = rumo
	var nota: float = -9.0
	for x: float in [0.0, 0.4, -0.4, 0.9, -0.9, 1.5, -1.5, 2.2, -2.2, PI]:
		var p: Vector3 = _foco + Vector3(sin(rumo + x) * longe, alto, cos(rumo + x) * longe)
		var b: Dictionary = jogo.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_foco, p, 1))
		var f: float = 1.0 if b.is_empty() else _foco.distance_to(b["position"]) / _foco.distance_to(p)
		var chao: float = Mundo.altura(p.x, p.z)
		if chao > p.y:
			f -= 0.25
		f -= 0.03 * absf(x)
		if f > nota + 0.05:
			nota = f
			melhor = rumo + x
	return melhor


func _physics_process(dt: float) -> void:
	t += dt
	if jogo.estado != "cena" or jogo.heroi.vida <= 0: # as falas começaram
		_acaba()
		return
	if _heroi_t < 0.0 and is_instance_valid(quem) and quem.estado in ["morre", "vencida"]:
		_foco = _foco.lerp(_meio(), 1.0 - exp(-4.0 * dt))
	if curto:
		_quadro(_a0 + 0.35 * t, _longe(0.8), 0.2 * _tam, 48.0, dt)
		if t > 0.75:
			_acaba()
			if _depois.is_valid():
				_depois.call()
		return
	if _heroi_t < 0.0 and not _caiu():
		if t < 0.62: # o golpe, de perto
			_quadro(_a0 + 0.5 * t, _longe(0.72 - 0.12 * t), 0.18 * _tam, 44.0, dt)
		else: # a queda, rodando em volta
			if _troca < 0:
				_troca = 0
				jogo.mundo.penumbra(0.75, 0.8)
				jogo.hud._titulo_t = 0.0
				jogo.hud.titulo = _nome.to_upper()
				jogo.hud.subtitulo = quem.epitafio() if is_instance_valid(quem) else ""
				_a0 = _angulo(_a0 + 0.9, _longe(1.05), 0.8 + 0.5 * _tam)
			var u: float = t - 0.62
			_quadro(_a0 + 0.26 * u, _longe(1.0 + 0.06 * u), 0.7 + 0.45 * _tam, 54.0, dt)
		return
	# o vencedor
	if _heroi_t < 0.0:
		_heroi_t = 0.0
		jogo.hud.titulo = ""
		jogo.hud.subtitulo = ""
		jogo.mundo.penumbra(1.0, 0.5)
		Som.fala(jogo.heroi.quem, "vence")
		_foco = jogo.heroi.global_position + Vector3(0, 1.25, 0)
		_a0 = _angulo(jogo.heroi.boneco.rotation.y + PI + 0.35, 3.4, -0.4)
	_heroi_t += dt
	jogo.heroi.boneco.rotation.y = lerp_angle(jogo.heroi.boneco.rotation.y, _a0 + PI, 1.0 - exp(-6.0 * dt))
	_foco = _foco.lerp(jogo.heroi.global_position + Vector3(0, 1.3, 0), 1.0 - exp(-8.0 * dt))
	_quadro(_a0 + 0.12 * _heroi_t, 3.0 - 0.25 * _heroi_t, -0.45, 46.0, dt)


func _caiu() -> bool:
	return not is_instance_valid(quem) or quem.is_queued_for_deletion() or (quem is Rex and (quem as Rex).manso)


func _quadro(a: float, longe: float, alto: float, campo: float, dt: float) -> void:
	var de: Vector3 = _foco + Vector3(sin(a) * longe, alto, cos(a) * longe)
	var b: Dictionary = jogo.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_foco, de, 1))
	if not b.is_empty():
		de = _foco.lerp(b["position"], 0.88)
	de.y = maxf(de.y, Mundo.altura(de.x, de.z) + 0.35)
	jogo.camera.fov = campo
	_luz.global_position = _foco.lerp(de, 0.6) + Vector3(0, 0.35 * longe, 0)
	jogo.camera.look_at_from_position(de, _foco)
	jogo.camera.sacode(dt)


func _acaba() -> void:
	set_physics_process(false)
	jogo.tico.visible = true
	for s in _parados:
		if is_instance_valid(s):
			s.set_physics_process(true)
	jogo.mundo.penumbra(1.0, 0.4)
	jogo.hud.titulo = ""
	jogo.hud.subtitulo = ""
	if jogo.cena == null:
		jogo.camera.fov = 62.0
		jogo.camera.solta = false
		jogo.camera.encaixa()
	if jogo.estado == "cena" and jogo.cena == null: # vigia ou capitão: a luta continua
		jogo.estado = "jogo"
		jogo.heroi.livre = jogo.heroi.vida > 0
		jogo.toque.visible = true
	queue_free()
