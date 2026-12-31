class_name CameraAventura
extends Camera3D
## Câmera do herói. Quem gira é o jogador: ela nunca vira sozinha enquanto ele anda ou voa (o "para frente" depende dela, e um
## persegue o outro até rodar sem parar). Só ajuda em dois casos: chefão saindo da tela e o pedido de olhar para o objetivo.

var alvo: Heroi
var giro: float = 0.0     # 0 = olhando para o norte (-Z)
var inclina: float = -0.3
var foco: Node3D          # pessoa com quem o herói conversa
var solta: bool = false   # cenas (menu) controlam a câmera por fora
var _dist: float = 5.6
var _ponto := Vector3.ZERO
var _parado: float = 9.0
var _treme: float = 0.0
var _ergue: float = 0.0    # sobe e olha por cima quando uma parede tira o espaço de trás
var _aperto: float = 0.0   # há quanto tempo falta espaço atrás
var _fino: float = 0.0     # há quanto tempo um tronco ou poste está na frente
var _antes := Vector2.INF  # giro e inclinação antes da conversa ou do especial, para devolver igual
var _mira: float = INF     # giro pedido pelo jogador (dois toques)


func _ready() -> void:
	fov = 62.0
	near = 0.1
	far = 420.0


func treme(f: float) -> void:
	_treme = maxf(_treme, f)


## Tremida por cima da posição do quadro.
func sacode(dt: float) -> void:
	_treme = move_toward(_treme, 0.0, dt * 1.1)
	global_position += global_basis * (Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * _treme * 0.22)


func encaixa() -> void:
	_ponto = alvo.global_position + Vector3(0, 1.35, 0)
	_dist = 5.6


## Dois toques na tela: vira para o objetivo (ou para onde o herói olha, se não houver).
func olha_objetivo() -> void:
	if solta or alvo == null or foco != null:
		return
	var m: Vector3 = alvo.jogo.meta()
	var d: Vector3 = m - alvo.global_position if m != Vector3.INF else alvo.boneco.global_basis.z
	d.y = 0.0
	if d.length() > 0.5:
		_mira = atan2(-d.x, -d.z)


## Para onde fica a luta: o chefão, ou o meio do bando que cerca o herói. Vector3.INF = ninguém.
func _luta() -> Vector3:
	var soma := Vector3.ZERO
	var n: int = 0
	_chefao = false
	for s in alvo.jogo.sombras:
		if not is_instance_valid(s) or not s.alerta() or s.estado in ["morre", "vencida"]:
			continue
		if s.nome_chefe != "" and s.global_position.distance_to(alvo.global_position) < 26.0:
			_chefao = true
			return s.global_position
		if s.global_position.distance_to(alvo.global_position) < 9.0:
			soma += s.global_position
			n += 1
	return soma / n if n > 0 else Vector3.INF


var _chefao: bool = false


func _physics_process(dt: float) -> void:
	if solta or alvo == null:
		Controle.giro = Vector2.ZERO
		return
	var g: Vector2 = Controle.giro
	Controle.giro = Vector2.ZERO
	_parado += dt
	if g.length() > 0.0:
		_parado = 0.0
		_mira = INF
		giro -= clampf(g.x, -90.0, 90.0) * 0.0058
		inclina = clampf(inclina - clampf(g.y, -90.0, 90.0) * 0.0042, -1.1, 0.25)
	if _mira != INF:
		giro = lerp_angle(giro, _mira, 1.0 - exp(-9.0 * dt))
		inclina = lerpf(inclina, -0.3, 1.0 - exp(-6.0 * dt))
		if absf(angle_difference(giro, _mira)) < 0.02:
			_mira = INF
	var quer: float = 5.6
	var briga: Vector3 = _luta() if foco == null else Vector3.INF
	var centro: Vector3 = alvo.global_position + Vector3(0, 1.35, 0)
	if alvo.montaria != null:
		centro.y += 1.2
		quer = 7.6
	elif is_instance_valid(alvo.jogo.chefe) and alvo.jogo.chefe is Naja and alvo.jogo.chefe.alerta(): # cabe a cobra inteira
		centro.y += 0.9
		quer = 7.4
	elif is_instance_valid(alvo.jogo.chefe) and alvo.jogo.chefe is Guardiao and alvo.jogo.chefe.alerta():
		centro.y += 0.7
		quer = 7.6
	elif is_instance_valid(alvo.jogo.chefe) and alvo.jogo.chefe is Kraken and alvo.jogo.chefe.alerta():
		centro.y += 1.5
		quer = 8.8
	elif _chefao:
		centro.y += 0.6
		quer = 7.2
	elif briga != Vector3.INF:
		centro.y += 0.25
		quer = 6.6
	var cena: bool = alvo.acao == "especial" or foco != null
	if cena and _antes == Vector2.INF:
		_antes = Vector2(giro, inclina)
	elif not cena and _antes != Vector2.INF: # acabou: volta para onde o jogador tinha deixado
		if g.length() > 0.0 or absf(angle_difference(giro, _antes.x)) + absf(inclina - _antes.y) < 0.02:
			_antes = Vector2.INF
		else:
			giro = lerp_angle(giro, _antes.x, 1.0 - exp(-9.0 * dt))
			inclina = lerpf(inclina, _antes.y, 1.0 - exp(-9.0 * dt))
	if alvo.acao == "especial": # abre o quadro e olha mais para o alto
		centro.y += 1.3
		quer = 8.2
		inclina = lerpf(inclina, -0.12, 1.0 - exp(-3.0 * dt))
	if foco != null: # conversa: enquadra os dois de lado
		var para: Vector3 = foco.global_position - alvo.global_position
		centro = alvo.global_position + para * 0.5 + Vector3(0, 1.0, 0)
		giro = lerp_angle(giro, atan2(-para.x, -para.z) + 0.75, 1.0 - exp(-4.0 * dt))
		inclina = lerpf(inclina, -0.13, 1.0 - exp(-4.0 * dt))
		quer = 3.5
	elif _chefao and briga != Vector3.INF and _parado > 1.2 and _mira == INF and alvo.montaria == null: # chefão saindo da tela: traz de volta, devagar
		var ate: Vector3 = briga - alvo.global_position
		ate.y = 0.0
		var fora: float = angle_difference(giro, atan2(-ate.x, -ate.z))
		if ate.length() > 2.5 and absf(fora) > 0.6:
			giro += clampf((fora - signf(fora) * 0.6) * 2.0, -1.0, 1.0) * dt
	# na vertical segue mais devagar, para o pulo não sacudir a tela
	_ponto.x = lerpf(_ponto.x, centro.x, 1.0 - exp(-16.0 * dt))
	_ponto.z = lerpf(_ponto.z, centro.z, 1.0 - exp(-16.0 * dt))
	_ponto.y = lerpf(_ponto.y, centro.y, 1.0 - exp(-7.0 * dt))
	var alvo_ergue: float = 0.0
	if foco == null:
		var melhor: float = _livre(inclina, quer)
		_aperto = _aperto + dt if melhor < 2.6 else 0.0
		if _aperto > 0.5: # só parede de verdade, que continua ali
			for k: float in [-0.3, -0.55]:
				if inclina + k < -1.25:
					break
				var cabe: float = _livre(inclina + k, quer)
				if cabe > melhor + 0.5:
					melhor = cabe
					alvo_ergue = k
	_ergue = lerpf(_ergue, alvo_ergue, 1.0 - exp((-2.2 if alvo_ergue < _ergue else -1.2) * dt))
	var b := Basis.from_euler(Vector3(inclina + _ergue, giro, 0))
	var cheio: float = quer
	quer = _livre(inclina + _ergue, quer)
	var tronco: bool = quer < cheio and _passa_dos_lados(inclina + _ergue, cheio)
	_fino = _fino + dt if tronco else 0.0
	if tronco and _fino < 0.7: # tronco ou poste passando: não dá tranco
		quer = _dist
	_dist = lerpf(_dist, quer, 1.0 - exp((-9.0 if tronco else -30.0 if quer < _dist else -3.0) * dt))
	var p: Vector3 = _ponto + b.z * _dist
	p.y = maxf(p.y, Mundo.altura(p.x, p.z) + 0.35)
	global_transform = Transform3D(b, p)
	sacode(dt)
	alvo.boneco.transparency_perto(_dist)
	if is_instance_valid(alvo.jogo.pet) and alvo.jogo.arg("sopet") == "": # colado na tela, o pet taparia tudo
		alvo.jogo.pet.visible = alvo.jogo.pet.global_position.distance_to(global_position) > 2.7


## Quanto a câmera pode recuar com essa inclinação sem atravessar parede.
func _livre(inc: float, quer: float) -> float:
	var z: Vector3 = Basis.from_euler(Vector3(inc, giro, 0)).z
	var bate: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(_ponto, _ponto + z * (quer + 0.35), 1))
	return quer if bate.is_empty() else maxf(1.1, _ponto.distance_to(bate["position"]) - 0.35)


## O que está atrás é fino (tronco, poste)? Então dá para ver o herói pelos dois lados.
func _passa_dos_lados(inc: float, quer: float) -> bool:
	var b := Basis.from_euler(Vector3(inc, giro, 0))
	for l: float in [-0.75, 0.75]:
		var de: Vector3 = _ponto + b.x * l
		if not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(de, de + b.z * (quer + 0.35), 1)).is_empty():
			return false
	return true
