extends Node
## Só para mostrar ao dono do jogo: filma o robô lutando a partir de um certo golpe.
var j: Jogo
var pasta: String
var espera: String
var dura: float
var n: int = 0
var ligado: bool = false
var q: int = 0

func _ready() -> void:
	j = get_parent() as Jogo
	var a: PackedStringArray = j.arg("filme").split(",")
	espera = a[0]
	dura = float(a[1])
	pasta = j.arg("pasta")
	RenderingServer.render_loop_enabled = false # precisa de --fixed-fps

func _process(_dt: float) -> void:
	if not ligado:
		if j.heroi == null or j.estado != "jogo":
			return
		if espera == "palco":
			_palco()
		elif espera == "morte": # mostra a cena da morte do chefe
			_morte()
		elif espera.is_valid_float(): # filme=segundo em que começa,duração
			ligado = Time.get_ticks_msec() >= 0 and j.tempo_jogo > float(espera)
		elif espera == "bando":
			var c: int = 0
			for s in j.sombras:
				if is_instance_valid(s) and s.alerta() and s.global_position.distance_to(j.heroi.global_position) < 7.0:
					c += 1
			ligado = c >= 3 and j.heroi.acao != "especial"
		else:
			ligado = is_instance_valid(j.chefe) and j.chefe.estado == espera
		return
	q += 1
	if espera == "morte" and q == 20:
		if j.chefe is Rainha:
			j.chefe.vida = 1
			j.chefe._muda("tonta")
			j.chefe.apanha(9, Vector3.ZERO)
		else:
			j.chefe.vida = 0
			j.chefe._muda("morre")
	if espera == "palco":
		if j.arg("faz") == "especial" and q > 24: # a câmera é a do próprio jogo
			j.hud.visible = true
			if j.heroi.acao != "especial":
				j.camera.solta = false
		else:
			_camera()
		if j.arg("faz") == "corre": # sai, corre, faz a curva e freia
			var u: float = q / 60.0
			var d := Vector3.ZERO
			if u > 0.5 and u < 3.4:
				d = _frente.rotated(Vector3.UP, 0.0 if u < 1.5 else 1.75 if u < 2.5 else 3.4) * (0.45 if u < 0.9 else 1.0)
			d = d.rotated(Vector3.UP, -j.camera.giro)
			Controle.robo = true
			Controle.mover_toque = Vector2(d.x, d.z)
		elif j.arg("faz") == "vida":
			if q == 12:
				j.heroi.boneco._mania = 0.0
				j.heroi.boneco._quieto = 9.0
		elif q == 24:
			Controle.aperta(j.arg("faz"))
	var ralo: int = maxi(1, int(j.arg("ralo"))) * 2 # ralo=6: só um quadro em cada seis, para conferir depressa
	RenderingServer.render_loop_enabled = q % ralo == 1
	if q % ralo == 1:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("%s/%05d.jpg" % [pasta, n], 0.93)
		n += 1
		if n >= int(dura * 60.0 / ralo):
			get_tree().quit()


## Demonstração: herói parado, inimigos na frente e câmera de lado.
var _elenco: Array[Sombra] = []
var _frente := Vector3.FORWARD
var _base := Vector3.ZERO
var _foco := Vector3.ZERO

func _morte() -> void:
	if not is_instance_valid(j.chefe) or j.chefe.estado in ["espera", "dorme", "chega", "nasce"] or j.heroi.global_position.distance_to(j.chefe.global_position) > 9.0:
		return
	for n in j.get_children(): # o robô para
		if n.has_method("_segue") and n.has_method("_clica"):
			n.set_physics_process(false)
	Controle.limpa()
	ligado = true


func _palco() -> void:
	Heroi.carga = 1.0
	var h: Heroi = j.heroi
	for n in j.get_children():
		if n.has_method("_segue") and n.has_method("_clica"): # o robô fica parado
			n.set_physics_process(false)
	Controle.limpa()
	if is_instance_valid(j.chefe) and j.arg("chefe") == "":
		j.chefe.global_position += Vector3(0, 0, -200)
	var v: PackedFloat64Array = j.arg("frente").split_floats(",")
	_frente = Vector3(v[0], 0, v[1]).normalized() if v.size() > 1 else Vector3.FORWARD
	_base = h.global_position
	h.olha(_frente)
	j.hud.visible = false
	j.tico.visible = false
	j.toque.visible = false
	var lado: Vector3 = _frente.cross(Vector3.UP)
	var lugares: Array[Vector2] = [Vector2(5.0, 0.0), Vector2(6.4, 1.7), Vector2(7.2, -1.5)]
	for s in j.sombras:
		if is_instance_valid(s) and s.viva() and s.nome_chefe == "" and _elenco.size() < int(j.arg("quantos") if j.arg("quantos") != "" else "3"):
			var l: Vector2 = lugares[_elenco.size()]
			var p: Vector3 = _base + _frente * l.x + lado * l.y
			s.global_position = Vector3(p.x, Mundo.altura(p.x, p.z) + 0.05, p.z)
			_elenco.append(s)
	if j.arg("chefe") != "" and is_instance_valid(j.chefe):
		var p: Vector3 = _base + _frente * 7.0
		j.chefe.global_position = Vector3(p.x, Mundo.altura(p.x, p.z) + 0.05, p.z)
	ligado = true

func _camera() -> void:
	j.camera.solta = true
	var lado: Vector3 = _frente.cross(Vector3.UP)
	var t: float = q / 60.0
	if j.arg("lado") != "":
		lado = -lado
	if j.arg("faz") in ["corre", "vida"]:
		var perto: bool = j.arg("faz") == "vida"
		var p: Vector3 = j.heroi.global_position
		_foco = p if _foco == Vector3.ZERO else _foco.lerp(p, 0.4)
		var de: Vector3 = _foco + (lado * 0.9 + _frente * 2.0) * (0.85 if perto else 1.0) + Vector3(0, 1.45, 0)
		de.y = maxf(de.y, Mundo.altura(de.x, de.z) + 0.6)
		j.camera.look_at_from_position(de, _foco + Vector3(0, 1.2 if perto else 0.95, 0))
		return
	var alta: bool = j.heroi.quem != "valete" # mostra o céu também
	var olho: Vector3 = _base - _frente * (1.9 - 0.25 * t) + lado * (3.6 if alta else 2.7) + Vector3(0, 1.1 if alta else 1.7, 0)
	olho.y = maxf(olho.y, Mundo.altura(olho.x, olho.z) + 0.7)
	j.camera.look_at_from_position(olho, _base + _frente * 2.7 + Vector3(0, 2.4 if alta else 1.0, 0))
