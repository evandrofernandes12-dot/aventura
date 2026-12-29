class_name Heroi
extends CharacterBody3D
## Herói jogável: correr, pular, rolar, sequência de 3 golpes, escudo, lançar a espada e o Golpe da Fenda.

const CORRE: float = 5.8
const ROLA: float = 8.8
const PULO: float = 8.7
const QUEDA: float = 24.0
const VOO: float = 8.0
const VOO_TEMPO: float = 3.2
const COMETA: float = 17.0
const DURACAO: Dictionary = {"rolar": 0.56, "corte1": 0.36, "corte2": 0.36, "corte3": 0.54, "impacto": 0.62, "lancar": 0.36, "flecha": 0.42, "tripla": 0.62, "magia": 0.5, "raio": 0.8, "dano": 0.42, "giro": 0.5, "impulso": 0.34}
const SOL_ESPERA: float = 5.0
const VIDA_MAX: int = 10 # cada coração vale 2

var jogo: Jogo
var quem: String = "nara"
var classe: String = "guerreiro"
var recarga: float = 0.0 # segundos até poder usar de novo a flecha tripla ou o raio
var _sobra: float = 0.0 # fração de dano da arma melhorada, guardada para o próximo golpe
var _giro0: float = 0.0
var _tiros: int = 0
var _alvo: Sombra # em quem o tiro vai
var _rebate: int = 0
var boneco := Boneco.new()
var vida: int = VIDA_MAX
var acao: String = ""
var tempo: float = 0.0
var defende: bool = false
var livre: bool = true # falso em conversa e cenas
var gesto: String = ""  # pose de cena (vitoria, conversa)
var montaria: Trovoada # quando está cavalgando
var investida: float = 0.0 # segundos que faltam da corrida com chifres
var _forma := CapsuleShape3D.new()
var _folga: float = 0.0
var tem_voo: bool = false # magia das Asas do Vento
var folego: float = VOO_TEMPO
var tem_sol: bool = false # Escudo do Sol: levantar o escudo solta um clarão
var sol: float = 0.0 # segundos até o próximo clarão
var tem_impulso: bool = false # Impulso Cometa: ROLAR no ar
var _impulsou: bool = false # um por salto
var _seguro := Vector3.ZERO # último chão firme, para voltar de um abismo
var _seguro_t: float = 0.0
var _bateu: bool = false
var _emenda: bool = false
var _ultimo_corte: int = 0
var _janela: float = 0.0
var _coiote: float = 0.0
var _protegido: float = 0.0
var _empurrao := Vector3.ZERO
var _dir := Vector3.FORWARD
var _passo_vez: int = 0
# espada em voo
var _voo: Node3D
var _voo_t: float = 0.0
var _voo_dir := Vector3.ZERO
var _voo_volta: bool = false
var _voo_acertos: Array = []


func _ready() -> void:
	collision_layer = 2
	collision_mask = 13
	floor_max_angle = deg_to_rad(52)
	floor_snap_length = 0.45
	var c: CapsuleShape3D = _forma
	c.radius = 0.34
	c.height = 1.6
	var cs := CollisionShape3D.new()
	cs.shape = c
	cs.position.y = 0.8
	add_child(cs)
	add_child(boneco)
	boneco.monta(quem, classe)
	equipa()
	vida = vida_max()
	boneco.pisou.connect(func() -> void:
		if acao == "":
			_passo_vez = 1 - _passo_vez
			jogo.pegadas.pisa(global_position, boneco.rotation.y, _passo_vez * 2.0 - 1.0, 0.62))


func vida_max() -> int:
	return VIDA_MAX + 2 * Melhoria.nivel("armadura")


## Mostra no corpo as melhorias compradas.
func equipa() -> void:
	boneco.melhora(Melhoria.nivel("arma"), Melhoria.nivel("armadura"))


func sabe(golpe: int) -> bool:
	return Melhoria.nivel("golpes") >= golpe


## Dano com a arma melhorada: 15% a mais por nível, sem perder as frações.
func forca(d: int) -> int:
	_sobra += d * 0.15 * Melhoria.nivel("arma")
	var mais: int = int(_sobra)
	_sobra -= mais
	return d + mais


func frente() -> Vector3:
	return Vector3(-sin(boneco.rotation.y), 0, -cos(boneco.rotation.y))


func olha(d: Vector3) -> void:
	if d.length_squared() > 0.0001:
		boneco.rotation.y = atan2(-d.x, -d.z)
		_dir = d.normalized()


func invulneravel() -> bool:
	return _protegido > 0.0 or (acao == "rolar" and tempo < 0.44) or acao in ["caiu", "impulso", "giro"]


func tem_espada() -> bool:
	return _voo == null


## O botão roxo pode ser usado agora?
func tem_especial() -> bool:
	return tem_espada() and recarga <= 0.0


func de_longe() -> bool:
	return classe != "guerreiro"


func _atirando() -> bool:
	return acao in ["flecha", "tripla", "magia", "raio"]


func _comeca(a: String) -> void:
	acao = a
	tempo = 0.0
	_bateu = false
	_emenda = false


func _physics_process(dt: float) -> void:
	_protegido = maxf(0.0, _protegido - dt)
	_janela = maxf(0.0, _janela - dt)
	sol = maxf(0.0, sol - dt)
	recarga = maxf(0.0, recarga - dt)
	if montaria != null:
		_cavalga(dt)
		return
	_coiote = 0.12 if is_on_floor() else maxf(0.0, _coiote - dt)
	var m: Vector2 = Controle.mover() if livre and acao != "caiu" else Vector2.ZERO
	var d := Vector3(m.x, 0, m.y).rotated(Vector3.UP, jogo.camera.giro)
	if livre and acao != "caiu":
		_comandos(d)
	else:
		defende = false
	var alvo := Vector3.ZERO
	var acel: float = 38.0
	match acao:
		"":
			alvo = d * (2.4 if defende else CORRE)
			if not is_on_floor():
				acel = 16.0
			if defende:
				var s: Sombra = jogo.mais_perto(global_position, 9.0)
				if s != null:
					_vira(s.global_position - global_position, dt, 14.0)
				elif d.length() > 0.1:
					_vira(d, dt, 10.0)
			elif d.length() > 0.08:
				_vira(d, dt, 13.0)
		"rolar":
			alvo = _dir * ROLA * (1.0 - smoothstep(0.6, 1.0, tempo / 0.56) * 0.75)
			acel = 90.0
		"corte1", "corte2", "corte3":
			var f: float = tempo / float(DURACAO[acao])
			alvo = _dir * (4.2 if f > 0.15 and f < 0.5 else 0.0)
			acel = 60.0
		"flecha", "magia", "tripla": # anda devagar enquanto atira
			alvo = d * 2.8
			if is_instance_valid(_alvo) and _alvo.viva():
				_vira(_alvo.global_position - global_position, dt, 16.0)
			elif d.length() > 0.2:
				_vira(d, dt, 10.0)
		"impulso":
			alvo = _dir * COMETA
			acel = 400.0
		"giro":
			alvo = d * 4.0
			acel = 60.0
		"queda":
			alvo = Vector3.ZERO
		"voa":
			alvo = d * VOO
			acel = 26.0
			if d.length() > 0.08:
				_vira(d, dt, 7.0)
		"dano", "impacto", "lancar", "caiu", "raio":
			acel = 26.0
	velocity.x = move_toward(velocity.x, alvo.x + _empurrao.x, acel * dt)
	velocity.z = move_toward(velocity.z, alvo.z + _empurrao.z, acel * dt)
	_empurrao = _empurrao.move_toward(Vector3.ZERO, 30.0 * dt)
	if is_on_floor():
		velocity.y = maxf(velocity.y, -1.0)
	velocity.y -= QUEDA * dt
	if acao == "impulso":
		velocity.y = 0.0
		if fmod(tempo, 0.06) < dt:
			Efeito.faisca(jogo, global_position + Vector3(0, 0.9, 0), Futuro.CIANO, 7)
	collision_mask = 9 if acao == "impulso" else 13 # atravessa barreira de energia
	if acao == "queda":
		velocity.y = minf(velocity.y, -15.0) if tempo > 0.16 else 1.5
	if acao == "voa": # segurar PULAR sobe; soltar plana
		folego -= dt
		velocity.y = move_toward(velocity.y, 3.4 if Controle.segurando("pular") else -0.7, 60.0 * dt)
		if folego <= 0.0 or not livre:
			acao = ""
	elif is_on_floor():
		folego = minf(VOO_TEMPO, folego + dt * 4.0)
		_impulsou = false
	var vy: float = velocity.y
	var no_ar: bool = not is_on_floor()
	move_and_slide()
	var lim: Rect2 = Mundo.limite()
	global_position.x = clampf(global_position.x, lim.position.x, lim.end.x)
	global_position.z = clampf(global_position.z, lim.position.y, lim.end.y)
	global_position = jogo.jornada.prende(Chegada.prende(global_position))
	var chao: float = Mundo.altura(global_position.x, global_position.z)
	if global_position.y < chao - 1.5 and Mundo.regiao < 4: # nunca deixa cair para baixo do mundo
		global_position.y = chao + 0.3
		velocity.y = 0.0
	if global_position.y < Mundo.perigo(global_position) and acao != "caiu":
		jogo.caiu_no_abismo(_seguro)
	_seguro_t += dt
	if _seguro_t > 0.25 and is_on_floor() and chao > -0.5:
		_seguro_t = 0.0
		if absf(global_position.z - Mundo.riacho(global_position.x)) >= Mundo.MARGEM:
			_seguro = global_position
	if no_ar and is_on_floor():
		if acao == "voa":
			acao = ""
		if acao == "queda":
			_impacto()
		elif vy < -4.0:
			Som.toca("pouso", -8.0)
			Efeito.poeira(jogo, global_position, 5, 1.0)
	_acoes(dt)
	_espada_voando(dt)
	var vel: float = Vector2(velocity.x, velocity.z).length()
	var dur: float = float(DURACAO.get(acao, 1.0))
	var pose: String = acao if acao != "" else gesto
	if acao == "giro":
		pose = "corte2"
		boneco.rotation.y = _giro0 + TAU * smoothstep(0.0, 1.0, tempo / dur) * 2.0
	if pose == "" and _voo != null and _voo_volta:
		pose = "espera"
	boneco.asas(dt, acao == "voa", Controle.segurando("pular"))
	if acao == "voa" and fmod(folego, 0.34) < dt:
		Efeito.pena(jogo, global_position + Vector3(randf_range(-0.8, 0.8), 1.2, 0) - frente() * 0.3)
	boneco.anima(dt, vel if acao in ["", "voa", "flecha", "magia", "tripla"] else 0.0, is_on_floor(), velocity.y, pose, tempo / dur, defende)


func _vira(d: Vector3, dt: float, rapidez: float) -> void:
	boneco.rotation.y = lerp_angle(boneco.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-rapidez * dt))
	_dir = frente()


func _comandos(d: Vector3) -> void:
	var golpe: bool = acao.begins_with("corte")
	var antes: bool = defende
	defende = Controle.segurando("escudo") and acao == "" and is_on_floor()
	if defende and not antes and tem_sol and sol <= 0.0:
		_clarao()
	if acao in ["", "voa"] and tem_impulso and not _impulsou and not is_on_floor() and _coiote <= 0.0 and Controle.usou("rolar"):
		_impulsou = true
		olha(d if d.length() > 0.2 else frente())
		_comeca("impulso")
		velocity = _dir * COMETA
		Som.toca("impulso", -1.0)
		return
	if acao == "rolar" and sabe(1) and tempo > 0.12 and tem_espada() and Controle.usou("atacar"):
		_comeca("giro")
		_giro0 = boneco.rotation.y
		Som.toca("corte_forte", -1.0, 0.85)
		return
	if acao in ["", "lancar"] or _atirando() or (golpe and _bateu):
		if is_on_floor() and Controle.usou("rolar"):
			olha(d if d.length() > 0.2 else frente())
			_comeca("rolar")
			Som.toca("rola", -5.0)
			Efeito.poeira(jogo, global_position, 6, 1.2)
			return
		if _coiote > 0.0 and Controle.usou("pular"):
			acao = ""
			velocity.y = PULO
			_coiote = 0.0
			Som.toca("pulo", -6.0)
			return
	if acao == "" and tem_voo and _coiote <= 0.0 and folego > 0.2 and not is_on_floor() and Controle.usou("pular"):
		_comeca("voa")
		velocity.y = maxf(velocity.y, 3.0) # decola mesmo apertando já perto do chão
		Som.toca("asas", -3.0)
		Efeito.faisca(jogo, global_position + Vector3(0, 0.8, 0), Color(0.5, 0.95, 1.0), 14)
		return
	if acao == "voa" and Controle.usou("atacar") and tem_espada():
		_comeca("queda")
		Som.toca("corte_forte", -4.0, 0.8)
		return
	if acao == "" and Controle.usou("lancar") and tem_espada():
		if not de_longe():
			_mira(d, 12.0)
			_comeca("lancar")
		elif recarga <= 0.0 and is_on_floor():
			_especial(d)
		return
	if acao in ["flecha", "magia"]:
		if not _emenda and Controle.usou("atacar"):
			_emenda = true
		return
	if golpe and not _emenda and Controle.usou("atacar"):
		_emenda = true
		return
	if acao == "" and tem_espada() and Controle.usou("atacar"):
		if not is_on_floor():
			_comeca("queda")
			Som.toca("corte_forte", -4.0, 0.8)
		elif de_longe():
			_atira(d)
		else:
			_corta(d, _ultimo_corte % 3 + 1 if _janela > 0.0 else 1)


## Ataque de longe: flecha ou bola de magia.
func _atira(d: Vector3) -> void:
	_mira(d, float(Classe.DADOS[classe]["alcance"]))
	_comeca("flecha" if classe == "arqueiro" else "magia")
	defende = false


func _especial(d: Vector3) -> void:
	_mira(d, float(Classe.DADOS[classe]["alcance"]))
	_comeca("tripla" if classe == "arqueiro" else "raio")
	recarga = float(Classe.DADOS[classe]["recarga"]) * (0.6 if sabe(3) else 1.0)
	defende = false
	if classe == "mago":
		Som.toca("magia", -3.0, 0.7)


func _solta_tiro() -> void:
	var s: Sombra = _alvo if is_instance_valid(_alvo) and _alvo.viva() else null
	var de: Vector3 = global_position + Vector3(0, 1.2, 0) + frente() * 0.6
	var dir: Vector3 = Tiro.peito(s) - de if s != null else frente()
	match acao:
		"flecha":
			Tiro.solta(jogo, de, dir, s, false)
			_tiro_extra(de, dir, s)
			Som.toca("flecha", -4.0, randf_range(0.95, 1.08))
		"magia":
			Tiro.solta(jogo, de + Vector3(0, 0.25, 0), dir, s, true)
			_tiro_extra(de + Vector3(0, 0.25, 0), dir, s)
			Som.toca("magia", -7.0, randf_range(0.95, 1.08))
		"tripla":
			for i in 3:
				var tiro: Tiro = Tiro.solta(jogo, de, dir.rotated(Vector3.UP, deg_to_rad((i - 1) * 13.0)), s if i == 1 else null, false, true)
				tiro.dano = 3 if sabe(3) else 2
			Som.toca("flecha", -1.0, 0.8)
			jogo.camera.treme(0.12)
		"raio":
			_solta_raio()


## Onda do Tempo de quem luta de longe: a cada três tiros saem mais dois.
func _tiro_extra(de: Vector3, dir: Vector3, s: Sombra) -> void:
	_tiros += 1
	if sabe(4) and _tiros % 3 == 0:
		for lado: float in [-0.2, 0.2]:
			Tiro.solta(jogo, de, dir.rotated(Vector3.UP, lado), s, classe == "mago", classe != "mago")


## Relâmpago que pula de inimigo em inimigo (até 5).
func _solta_raio() -> void:
	var de: Vector3 = global_position + Vector3(0, 2.3, 0) + frente() * 0.2
	Som.toca("relampago", -1.0)
	jogo.camera.treme(0.25)
	Efeito.faisca(jogo, de, Color(0.85, 0.6, 1.0), 20)
	var ja: Array[Sombra] = []
	var pulo: float = 11.5
	var onde: Vector3 = global_position
	for i in 5:
		var melhor: Sombra = null
		var perto: float = pulo
		for s in jogo.sombras:
			if is_instance_valid(s) and s.viva() and not ja.has(s) and s.global_position.distance_to(onde) < perto:
				perto = s.global_position.distance_to(onde)
				melhor = s
		if melhor == null:
			break
		ja.append(melhor)
		Efeito.raio(jogo, de, Tiro.peito(melhor))
		de = Tiro.peito(melhor)
		onde = melhor.global_position
		pulo = 6.5
	for s in ja:
		acerta_de_longe(s, 3 if sabe(3) else 2, (s.global_position - global_position).normalized() * 5.0)
	if ja.is_empty():
		Efeito.raio(jogo, de + Vector3(0, 7, 0), de)


## Couraça de chefe fechada rebate tiro: só um em cada três machuca. Tonto, vale em dobro como na espada.
func acerta_de_longe(s: Sombra, dano: int, empurra: Vector3) -> void:
	if s.nome_chefe != "" and not s.aberto():
		_rebate += 1
		if _rebate % 3 != 0:
			Som.toca("escudo", -9.0, 1.5)
			Efeito.faisca(jogo, Tiro.peito(s) + (global_position - s.global_position).normalized() * 0.6 * s.tamanho, Color(0.8, 0.85, 1.0), 8)
			if _rebate == 2:
				jogo.hud.avisa("Espere o chefe ficar tonto para atirar!", 2.6)
			return
	s.apanha(forca(dano), empurra)


func _corta(d: Vector3, n: int) -> void:
	_ultimo_corte = n
	_mira(d, 4.6)
	_comeca("corte%d" % n)
	defende = false
	Som.toca("corte_forte" if n == 3 else "corte", -3.0)


## Vira para o inimigo mais próximo; sem inimigo, para onde o jogador aponta.
func _mira(d: Vector3, alcance: float) -> void:
	var s: Sombra = jogo.mais_perto(global_position, alcance)
	_alvo = s
	if s != null:
		var p: Vector3 = s.global_position - global_position
		p.y = 0
		olha(p)
	elif d.length() > 0.2:
		olha(d)


func _acoes(dt: float) -> void:
	if acao == "":
		return
	tempo += dt
	if acao in ["queda", "caiu", "voa"]:
		if acao == "queda" and tempo > 2.5:
			acao = ""
		return
	var f: float = tempo / float(DURACAO[acao])
	if acao.begins_with("corte") and not _bateu and f > 0.36:
		_bateu = true
		var forte: bool = acao == "corte3"
		Efeito.arco(jogo, global_position + Vector3(0, 1.0, 0) + frente() * 0.25, boneco.rotation.y, _ultimo_corte)
		jogo.golpe(global_position, frente(), 2.5 if not forte else 2.8, 0.15 if not forte else 0.45, forca(2 if forte else 1), 5.0 if not forte else 9.0)
		if forte and sabe(4): # Onda do Tempo
			var onda: Tiro = Tiro.solta(jogo, global_position + Vector3(0, 1.0, 0) + frente(), frente(), null, true)
			onda.dano = 2
	if acao == "giro" and not _bateu and f > 0.3:
		_bateu = true
		for k in 3:
			Efeito.arco(jogo, global_position + Vector3(0, 0.9, 0), _giro0 + TAU * k / 3.0, 3)
		jogo.camera.treme(0.18)
		jogo.golpe(global_position, Vector3.ZERO, 3.3, -1.0, forca(2), 9.0)
	if acao == "lancar" and not _bateu and f > 0.5:
		_bateu = true
		_solta_espada()
	if _atirando() and not _bateu and f > 0.5:
		_bateu = true
		_solta_tiro()
	if f >= 1.0:
		if acao in ["flecha", "magia"] and livre and (_emenda or Controle.segurando("atacar")): # segurar continua atirando
			var m: Vector2 = Controle.mover()
			_atira(Vector3(m.x, 0, m.y).rotated(Vector3.UP, jogo.camera.giro))
			return
		if acao.begins_with("corte"):
			_janela = 0.45
			if _emenda:
				_corta(Vector3.ZERO, _ultimo_corte % 3 + 1)
				return
		acao = ""


## Golpe da Fenda: a espada bate no chão e abre uma rachadura.
func _impacto() -> void:
	_comeca("impacto")
	velocity = Vector3.ZERO
	Som.toca("fenda", 2.0)
	jogo.camera.treme(0.45)
	var p: Vector3 = global_position + frente() * 0.7
	Efeito.rachadura(jogo, p)
	Efeito.poeira(jogo, p, 16, 2.6)
	jogo.golpe(p, Vector3.ZERO, 6.4 if sabe(2) else 4.4, -1.0, forca(5 if sabe(2) else 3), 11.0)
	if sabe(2):
		Efeito.estouro(jogo, p + Vector3(0, 0.4, 0), 5.0)
	jogo.bateu_no_chao(p)


# ------------------------------------------------------------------ cavalgar

func monta(m: Trovoada) -> void:
	montaria = m
	acao = ""
	defende = false
	investida = 0.0
	velocity = Vector3.ZERO
	global_position = m.global_position + Vector3(0, 0.1, 0)
	boneco.rotation.y = m.rotation.y
	boneco.position.y = 1.42
	_forma.radius = 0.8 # a Trovoada é larga: não passa por dentro das coisas
	Controle.limpa()
	Som.toca("triceratops", -2.0)
	Efeito.poeira(jogo, global_position, 10, 1.6)


func desmonta() -> void:
	if montaria == null:
		return
	montaria.vel = 0.0
	montaria.corre = false
	montaria.global_position = Mundo.no_chao(montaria.global_position.x, montaria.global_position.z)
	montaria = null
	_forma.radius = 0.34
	investida = 0.0
	boneco.position.y = 0.0
	global_position += frente().cross(Vector3.UP) * 1.5 + Vector3(0, 0.8, 0)
	velocity = Vector3(0, 4.0, 0)


func _cavalga(dt: float) -> void:
	var m: Vector2 = Controle.mover() if livre else Vector2.ZERO
	var d := Vector3(m.x, 0, m.y).rotated(Vector3.UP, jogo.camera.giro)
	_folga -= dt
	investida = maxf(0.0, investida - dt)
	if livre:
		if Controle.usou("pular"):
			Som.toca("pulo", -6.0)
			desmonta()
			return
		if Controle.usou("atacar") and _folga <= 0.0:
			if d.length() > 0.2:
				olha(d)
			investida = 0.8
			_folga = 1.4
			Som.toca("triceratops", 0.0, 1.15)
	if d.length() > 0.08:
		_vira(d, dt, 3.0 if investida > 0.0 else 7.0)
	var alvo: Vector3 = frente() * (15.0 if investida > 0.0 else 8.4 * d.length())
	velocity.x = move_toward(velocity.x, alvo.x + _empurrao.x, 45.0 * dt)
	velocity.z = move_toward(velocity.z, alvo.z + _empurrao.z, 45.0 * dt)
	_empurrao = _empurrao.move_toward(Vector3.ZERO, 30.0 * dt)
	velocity.y = maxf(velocity.y, -1.0) - QUEDA * dt if is_on_floor() else velocity.y - QUEDA * dt
	move_and_slide()
	var l: Rect2 = Mundo.limite()
	global_position.x = clampf(global_position.x, l.position.x, l.end.x)
	global_position.z = clampf(global_position.z, Mundo.riacho(global_position.x) + 7.5, l.end.y) # tem medo da lava
	global_position.y = maxf(global_position.y, Mundo.altura(global_position.x, global_position.z) - 0.3)
	global_position = jogo.jornada.prende(Chegada.prende(global_position))
	if investida > 0.0:
		jogo.investida(global_position + frente() * 1.8, frente())
		if fmod(investida, 0.12) < dt:
			Efeito.poeira(jogo, global_position - frente(), 4, 1.4)
	montaria.global_position = global_position
	montaria.rotation.y = boneco.rotation.y
	montaria.vel = Vector2(velocity.x, velocity.z).length()
	montaria.corre = investida > 0.0
	boneco.position.y = 1.42 + montaria.balanco()
	_espada_voando(dt)
	boneco.asas(dt, false)
	boneco.anima(dt, 0.0, true, 0.0, "monta", 0.0, false)


# ------------------------------------------------------------------ espada que vai e volta

func _solta_espada() -> void:
	_voo = Node3D.new()
	jogo.add_child(_voo)
	var e: Node3D = Boneco.faz_espada()
	e.rotation_degrees = Vector3(90, 0, 0)
	e.scale = Vector3.ONE * 1.25
	_voo.add_child(e)
	var luz := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.72
	t.outer_radius = 1.12
	t.rings = 24
	t.ring_segments = 4
	luz.mesh = t
	luz.scale.y = 0.1
	luz.material_override = Mundo.luz(Boneco.VIOLETA, 0.8, 0.4)
	_voo.add_child(luz)
	_voo.global_position = global_position + Vector3(0, 1.05, 0) + frente() * 0.6
	_voo_dir = frente()
	_voo_t = 0.0
	_voo_volta = false
	_voo_acertos.clear()
	boneco.espada.visible = false
	Som.toca("lanca", -2.0)


func _espada_voando(dt: float) -> void:
	if _voo == null:
		return
	_voo_t += dt
	_voo.rotation.y += dt * 26.0
	var mao: Vector3 = global_position + Vector3(0, 1.1, 0)
	if not _voo_volta:
		_voo.global_position += _voo_dir * lerpf(20.0, 5.0, clampf(_voo_t / 0.55, 0.0, 1.0)) * dt
		if _voo_t > 0.55:
			_voo_volta = true
			_voo_acertos.clear()
			Som.toca("lanca", -7.0, 1.2)
	else:
		_voo.global_position = _voo.global_position.move_toward(mao, (9.0 + (_voo_t - 0.55) * 34.0) * dt)
	if not _voo_volta and Mundo.altura(_voo.global_position.x, _voo.global_position.z) > -20.0: # acompanha o relevo
		var c: float = Mundo.altura(_voo.global_position.x, _voo.global_position.z) + 1.0
		_voo.global_position.y = lerpf(_voo.global_position.y, maxf(c, _voo.global_position.y - 2.0), 1.0 - exp(-10.0 * dt))
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and not _voo_acertos.has(s) and (s.global_position + Vector3(0, 0.9 * s.tamanho, 0)).distance_to(_voo.global_position) < 1.0 + 0.5 * s.tamanho:
			_voo_acertos.append(s)
			s.apanha(forca(2 if sabe(3) else 1), _voo_dir * (4.0 if not _voo_volta else -3.0))
	jogo.jornada.bate(_voo.global_position - Vector3(0, 0.8, 0), Vector3.ZERO, 0.6, -1.0)
	if _voo_volta and _voo.global_position.distance_to(mao) < 0.7:
		_voo.queue_free()
		_voo = null
		boneco.espada.visible = true
		Som.toca("pega_espada", -5.0)


# ------------------------------------------------------------------ dano

func _clarao() -> void:
	var s: Sombra = jogo.mais_perto(global_position, 7.0)
	var selo: Vector3 = jogo.selo_do_sol(global_position)
	if s == null and selo == Vector3.INF: # só gasta quando tem alguém para ofuscar
		return
	sol = SOL_ESPERA
	olha((s.global_position if s != null else selo) - global_position)
	Som.toca("sol", -3.0)
	Efeito.faisca(jogo, global_position + Vector3(0, 1.1, 0) + frente() * 0.7, Color(1.0, 0.88, 0.45), 46)
	jogo.clarao(global_position, frente())


## Devolve "escudo" se defendeu, "acertou" se levou o golpe e "" se escapou.
func recebe(dano: int, de: Vector3) -> String:
	if invulneravel() or not livre:
		return ""
	var para: Vector3 = de - global_position
	para.y = 0
	para = para.normalized()
	if defende and frente().dot(para) > 0.1:
		Som.toca("escudo", 0.0)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.0, 0) + para * 0.6, Color(0.5, 0.85, 1.0), 12)
		_empurrao = -para * 5.0
		jogo.camera.treme(0.12)
		if sabe(5): # Escudo Trovão
			Efeito.estouro(jogo, global_position + Vector3(0, 0.9, 0), 3.0)
			Som.toca("relampago", -8.0, 1.3)
			jogo.golpe(global_position, Vector3.ZERO, 3.6, -1.0, forca(1), 7.0)
			for s in jogo.sombras:
				if is_instance_valid(s) and s.viva() and s.global_position.distance_to(global_position) < 4.5:
					s.cega()
		return "escudo"
	vida = maxi(0, vida - dano)
	Som.toca("dano", 0.0)
	jogo.camera.treme(0.3)
	jogo.hud.dano()
	_empurrao = -para * 9.0
	_protegido = 1.1
	Efeito.faisca(jogo, global_position + Vector3(0, 1.1, 0), Color(1.0, 0.35, 0.35), 10)
	if vida <= 0:
		desmonta()
		_comeca("caiu")
		jogo.heroi_caiu()
	elif montaria == null and acao not in ["rolar", "queda", "impacto"]:
		_comeca("dano")
	return "acertou"


func cura(n: int) -> void:
	vida = mini(vida_max(), vida + n)


func renasce(pos: Vector3) -> void:
	vida = vida_max()
	acao = ""
	velocity = Vector3.ZERO
	_empurrao = Vector3.ZERO
	_protegido = 2.0
	global_position = pos


func _process(_dt: float) -> void: # pisca enquanto está protegido depois de apanhar
	boneco.visible = not (_protegido > 0.0 and vida > 0 and int(_protegido * 14.0) % 2 == 1)
