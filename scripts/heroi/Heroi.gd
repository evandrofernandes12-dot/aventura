class_name Heroi
extends CharacterBody3D
## Herói jogável: correr, pular, rolar, atacar, escudo, poder, especial e o Golpe da Fenda. Os poderes ficam em Poder.gd.

const CORRE: float = 5.8
const ROLA: float = 8.8
const PULO: float = 8.7
const QUEDA: float = 24.0
const VOO: float = 8.0
const VOO_TEMPO: float = 3.2
const COMETA: float = 17.0
const DURACAO: Dictionary = {"golpe": 1.0, "rolar": 0.56, "corte1": 0.36, "corte2": 0.36, "corte3": 0.54, "impacto": 0.62, "magia": 0.46, "poder": 0.62, "dano": 0.42, "giro": 0.5, "impulso": 0.34}
const SOL_ESPERA: float = 5.0
const VIDA_MAX: int = 10 # cada coração vale 2

var jogo: Jogo
var quem: String = "valete"
var recarga: float = 0.0 # segundos até poder usar o poder de novo
var poder: Poder # o que está acontecendo agora, se tiver
var pedras: int = 0 # golpes que as pedras do mago ainda seguram
static var carga: float = 0.0 # do especial: 1 = pronto. Continua de um lugar para o outro
var _sobra: float = 0.0 # fração de dano da arma melhorada, guardada para o próximo golpe
var _giro0: float = 0.0
var _tiros: int = 0
var _ve: float = 0.0
var recarga2: float = 0.0 # do segundo golpe (ONDA, ABISMO, LANÇA, MENTE)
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
var _preso_t: float = 0.0
var _bateu: bool = false
var _emenda: bool = false
var _ultimo_corte: int = 0
var _janela: float = 0.0
var _coiote: float = 0.0
var _protegido: float = 0.0
var _empurrao := Vector3.ZERO
var _dir := Vector3.FORWARD
var _passo_vez: int = 0
var _naipe: int = 0 # próxima carta do Valete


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
	boneco.monta(quem)
	equipa()
	vida = vida_max()
	boneco.pisou.connect(func() -> void:
		if acao == "":
			_passo_vez = 1 - _passo_vez
			jogo.pegadas.pisa(global_position, boneco.rotation.y, _passo_vez * 2.0 - 1.0, 0.62))


var _cometa_t: float = 0.0
var contra: float = 0.0 # tempo para revidar depois da esquiva perfeita
var _perfeita: float = 0.0
var _guarda: float = 0.0 # quanto o escudo já aguentou
var _sem_escudo: float = 0.0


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
	if contra > 0.0:
		contra = 0.0
		return (d + mais) * 2
	return d + mais


## Tem onde se apoiar para lutar: chão, ou a própria água.
func firme() -> bool:
	return is_on_floor() or Mundo.regiao == 6


func nadando() -> bool:
	return Mundo.regiao == 6 and not is_on_floor()


func frente() -> Vector3:
	return Vector3(-sin(boneco.rotation.y), 0, -cos(boneco.rotation.y))


func olha(d: Vector3) -> void:
	if d.length_squared() > 0.0001:
		boneco.rotation.y = atan2(-d.x, -d.z)
		_dir = d.normalized()


func invulneravel() -> bool:
	return _protegido > 0.0 or (acao == "rolar" and tempo < 0.44) or acao in ["caiu", "impulso", "giro", "especial"] or (acao == "golpe" and quem == "trovao" and tempo < 0.75)


## O botão roxo pode ser usado agora?
func tem_poder() -> bool:
	return recarga <= 0.0


func tem_golpe() -> bool:
	return recarga2 <= 0.0


func tem_especial() -> bool:
	return carga >= 1.0


func de_longe() -> bool:
	return quem != "valete"


## Cada golpe que acerta enche o especial; sozinho ele também enche, bem devagar.
func carrega(k: float = 0.06) -> void:
	if acao == "especial" or carga >= 1.0:
		return
	carga = minf(1.0, carga + k)
	if carga >= 1.0:
		Som.toca("selo", -5.0, 1.5)
		jogo.hud.avisa("Especial pronto: %s" % str(Classe.DADOS[quem]["grito"]).trim_suffix("!"), 2.2)


func _dura(a: String) -> float:
	if a == "golpe":
		if quem == "mago" and is_instance_valid(_alvo) and _alvo.nome_chefe != "": # as correntes seguem sozinhas
			return 0.85
		return float({"valete": 1.0, "mago": 1.45, "trovao": 1.2, "flamejante": 1.5}[quem])
	return Poder.INTRO[quem] + float(Poder.DURA[quem]) - 0.1 if a == "especial" else float(DURACAO.get(a, 1.0))


func _comeca(a: String) -> void:
	acao = a
	tempo = 0.0
	_bateu = false
	_emenda = false


func _physics_process(dt: float) -> void:
	_protegido = maxf(0.0, _protegido - dt)
	_perfeita -= dt
	contra -= dt
	_sem_escudo -= dt
	_guarda = maxf(0.0, _guarda - dt * (0.6 if defende else 1.7))
	_janela = maxf(0.0, _janela - dt)
	sol = maxf(0.0, sol - dt)
	recarga = maxf(0.0, recarga - dt)
	recarga2 = maxf(0.0, recarga2 - dt)
	carrega(dt / 100.0)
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
			if nadando():
				alvo = d * (2.4 if defende else 6.0)
				acel = 20.0
			elif not is_on_floor():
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
		"magia": # anda devagar enquanto atira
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
		"golpe":
			acel = 40.0
			if is_instance_valid(_alvo) and _alvo.viva():
				_vira(_alvo.global_position - global_position, dt, 12.0)
		"dano", "impacto", "poder", "caiu", "especial":
			acel = 26.0
	velocity.x = move_toward(velocity.x, alvo.x + _empurrao.x, acel * dt)
	velocity.z = move_toward(velocity.z, alvo.z + _empurrao.z, acel * dt)
	_empurrao = _empurrao.move_toward(Vector3.ZERO, 30.0 * dt)
	if is_on_floor():
		velocity.y = maxf(velocity.y, -1.0)
	if Mundo.regiao == 6: # na água: segurar PULAR sobe, soltar afunda devagar
		if livre and acao != "caiu" and Controle.segurando("pular"):
			velocity.y = move_toward(velocity.y, 4.4, 22.0 * dt)
		else:
			velocity.y = move_toward(velocity.y, -2.6, (9.0 if velocity.y > -2.6 else 30.0) * dt)
		_cometa_t -= dt
		if _cometa_t <= 0.0:
			_impulsou = false
	else:
		velocity.y -= QUEDA * dt
	if acao == "impulso":
		velocity.y = 0.0
		if fmod(tempo, 0.06) < dt:
			Efeito.faisca(jogo, global_position + Vector3(0, 0.9, 0), Classe.cor(quem), 7)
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
	global_position = jogo.jornada.prende(Chegada.prende(global_position)) if Mundo.regiao < 6 else Abissal.prende(jogo, global_position) if Mundo.regiao == 6 else Porto.prende(jogo, global_position)
	var chao: float = Mundo.altura(global_position.x, global_position.z)
	if global_position.y < chao - 1.5 and Mundo.regiao not in [4, 5]: # nunca deixa cair para baixo do mundo
		global_position.y = chao + 0.3
		velocity.y = 0.0
	# entalado na beira de um buraco, sem chão e sem cair: conta como queda
	var preso: bool = Mundo.regiao in [1, 2, 3] and not is_on_floor() and global_position.y < -0.2 and Mundo.altura(global_position.x, global_position.z) < -1.0 and get_real_velocity().length() < 1.2
	_preso_t = _preso_t + dt if preso else 0.0
	if global_position.y < Mundo.perigo(global_position) or _preso_t > 0.5:
		_preso_t = 0.0
		if acao != "caiu":
			jogo.caiu_no_abismo(_seguro)
		else: # caiu na luta bem na beirada: não some no abismo
			global_position = _seguro
			velocity = Vector3.ZERO
			_empurrao = Vector3.ZERO
	_seguro_t += dt
	if _seguro_t > 0.25 and is_on_floor() and chao > -0.5:
		_seguro_t = 0.0
		var firme_aqui: bool = true # na beira do buraco não vale: ele nasceria escorregando de novo
		if Chegada.tem() and Mundo.regiao != 4 and global_position.z > 62.0:
			firme_aqui = not Chegada.no_fosso(global_position.z, 8.2)
		if firme_aqui and absf(global_position.z - Mundo.riacho(global_position.x)) >= Mundo.MARGEM:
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
	var vel: float = Vector2(velocity.x, velocity.z).length()
	var dur: float = _dura(acao)
	var pose: String = acao if acao != "" else gesto
	if acao == "giro":
		pose = "corte2"
		boneco.rotation.y = _giro0 + TAU * smoothstep(0.0, 1.0, tempo / dur) * 2.0
	if acao == "" and nadando():
		pose = "nada"
	boneco.asas(dt, acao == "voa" or (acao == "especial" and quem == "flamejante"), Controle.segurando("pular"))
	if acao == "voa" and fmod(folego, 0.34) < dt:
		if quem == "trovao":
			Efeito.pena(jogo, global_position + Vector3(randf_range(-0.8, 0.8), 1.2, 0) - frente() * 0.3)
		else:
			Efeito.faisca(jogo, global_position + Vector3(randf_range(-0.8, 0.8), 1.2, 0) - frente() * 0.3, boneco.visual["asa"], 4)
	_ve -= dt
	if _ve < 0.0: # quem está por perto chama a atenção dele
		_ve = 0.15
		var s2: Sombra = jogo.mais_perto(global_position, 11.0) if livre else null
		boneco.olhar = Tiro.peito(s2) if s2 != null and s2.alerta() else null
	if acao == "especial": # primeiro ele se concentra (cena), depois solta
		var ini: float = Poder.INTRO[quem]
		if tempo < ini:
			pose = "invoca"
			dur = ini
		else:
			boneco.anima(dt, 0.0, is_on_floor(), velocity.y, pose, (tempo - ini) / (dur - ini))
			return
	boneco.anima(dt, vel if acao in ["", "voa", "magia"] else 0.0, is_on_floor(), velocity.y, pose, tempo / dur, defende)


func _vira(d: Vector3, dt: float, rapidez: float) -> void:
	boneco.rotation.y = lerp_angle(boneco.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-rapidez * dt))
	_dir = frente()


func _comandos(d: Vector3) -> void:
	if acao == "golpe" and _bateu and tempo > float({"valete": 0.72, "mago": 0.75, "trovao": 0.95, "flamejante": 1.35}[quem]) and (d.length() > 0.3 or Controle.pediu("atacar")):
		acao = "" # parado termina o gesto; se o jogador anda ou ataca, já responde
	var golpe: bool = acao.begins_with("corte")
	var antes: bool = defende
	defende = Controle.segurando("escudo") and _sem_escudo <= 0.0 and acao == "" and firme()
	if defende and not antes and tem_sol and sol <= 0.0:
		_clarao()
	if acao in ["", "voa"] and tem_impulso and not _impulsou and not is_on_floor() and _coiote <= 0.0 and Controle.usou("rolar"):
		_impulsou = true
		_cometa_t = 1.5
		olha(d if d.length() > 0.2 else frente())
		_comeca("impulso")
		velocity = _dir * COMETA
		Som.toca("impulso", -1.0)
		return
	if acao == "rolar" and sabe(1) and tempo > 0.12 and Controle.usou("atacar"):
		_comeca("giro")
		_giro0 = boneco.rotation.y
		Som.toca("corte_forte", -1.0, 0.85)
		return
	if acao in ["", "magia"] or golpe:
		if carga >= 1.0 and firme() and Controle.usou("especial"):
			_especial()
			return
	var soltou: bool = acao == "golpe" and _bateu and tempo > float({"valete": 0.5, "mago": 0.3, "trovao": 0.76, "flamejante": 0.4}[quem]) # o poder segue sozinho: já dá para escapar
	if acao in ["", "magia", "poder"] or (golpe and _bateu) or soltou:
		if is_on_floor() and Controle.usou("rolar"):
			olha(d if d.length() > 0.2 else frente())
			_comeca("rolar")
			Som.toca("rola", -5.0)
			Efeito.poeira(jogo, global_position, 6, 1.2)
			return
		if _coiote > 0.0 and Controle.usou("pular"):
			acao = ""
			velocity.y = PULO if Mundo.regiao != 6 else 4.6
			_coiote = 0.0
			Som.toca("pulo", -6.0)
			return
	if acao == "" and tem_voo and Mundo.regiao != 6 and _coiote <= 0.0 and folego > 0.2 and not is_on_floor() and Controle.usou("pular"):
		_comeca("voa")
		velocity.y = maxf(velocity.y, 3.0) # decola mesmo apertando já perto do chão
		Som.toca("asas", -3.0)
		Efeito.faisca(jogo, global_position + Vector3(0, 0.8, 0), Color(0.5, 0.95, 1.0), 14)
		return
	if acao == "voa" and Controle.usou("atacar"):
		_comeca("queda")
		Som.toca("corte_forte", -4.0, 0.8)
		return
	if (acao in ["", "magia"] or (golpe and _bateu)) and recarga <= 0.0 and firme() and Controle.usou("poder"):
		_mira(d, float(Classe.DADOS[quem]["alcance"]))
		_comeca("poder")
		Som.fala(quem, "poder")
		recarga = float(Classe.DADOS[quem]["recarga"]) * (0.6 if sabe(3) else 1.0)
		defende = false
		return
	if (acao in ["", "magia"] or (golpe and _bateu)) and recarga2 <= 0.0 and firme() and Controle.usou("golpe"):
		_mira(d, 13.0)
		_comeca("golpe")
		Som.fala(quem, "golpe")
		recarga2 = float(Classe.DADOS[quem]["recarga2"]) * (0.75 if sabe(3) else 1.0)
		defende = false
		Som.toca("impulso" if quem == "trovao" else "magia", -5.0, 0.6)
		return
	if acao == "magia":
		if not _emenda and Controle.usou("atacar"):
			_emenda = true
		return
	if golpe and not _emenda and Controle.usou("atacar"):
		_emenda = true
		return
	if acao == "" and Controle.usou("atacar"):
		if not firme():
			_comeca("queda")
			Som.toca("corte_forte", -4.0, 0.8)
		elif de_longe():
			_atira(d)
		else:
			_corta(d, _ultimo_corte % 3 + 1 if _janela > 0.0 else 1)


## Ataque de longe: runa, raio ou bola de fogo. As mãos se revezam.
func _atira(d: Vector3) -> void:
	_mira(d, float(Classe.DADOS[quem]["alcance"]))
	_comeca("magia")
	Som.fala(quem, "ata", 0.3)
	boneco.lado = -boneco.lado
	defende = false


func _solta_tiro() -> void:
	var s: Sombra = _alvo if is_instance_valid(_alvo) and _alvo.viva() else null
	var de: Vector3 = global_position + Vector3(0, 1.35, 0) + frente() * 0.7 - frente().cross(Vector3.UP) * -0.22 * boneco.lado
	var dir: Vector3 = Tiro.peito(s) - de if s != null else frente()
	_tiros += 1
	var extra: bool = sabe(4) and _tiros % 3 == 0 # Eco do Tempo
	match quem:
		"mago", "flamejante":
			var tipo: String = "runa" if quem == "mago" else "fogo"
			for lado: float in [0.0, -0.2, 0.2] if extra else [0.0]:
				Tiro.solta(jogo, de, dir.rotated(Vector3.UP, lado), s, tipo)
			Som.toca("magia", -7.0, randf_range(1.15, 1.3) if quem == "mago" else randf_range(0.7, 0.8))
		"trovao":
			_solta_raio(de, s, 4 if extra else 2)


## Raio que pula de inimigo em inimigo.
func _solta_raio(de: Vector3, s: Sombra, quantos: int) -> void:
	Som.toca("relampago", -9.0, randf_range(1.25, 1.45))
	Efeito.faisca(jogo, de, Multi.RAIO, 6)
	if s == null: # sem inimigo, vai reto e quebra o que achar
		var fim: Vector3 = de
		for i in 9:
			fim += frente()
			if jogo.jornada.bate(fim - Vector3(0, 0.8, 0), Vector3.ZERO, 0.6, -1.0):
				break
		Efeito.raio(jogo, de, fim)
		return
	var ja: Array[Sombra] = [s]
	while ja.size() < quantos:
		var melhor: Sombra = null
		var perto: float = 5.0
		for o in jogo.sombras:
			if is_instance_valid(o) and o.viva() and not ja.has(o) and o.global_position.distance_to(ja[-1].global_position) < perto:
				perto = o.global_position.distance_to(ja[-1].global_position)
				melhor = o
		if melhor == null:
			break
		ja.append(melhor)
	for i in ja.size():
		var o: Sombra = ja[i]
		Efeito.raio(jogo, de, Tiro.peito(o), 1.0 if i == 0 else 0.6)
		de = Tiro.peito(o)
		jogo.jornada.bate(o.global_position, Vector3.ZERO, 0.8, -1.0)
		acerta_de_longe(o, 1, (o.global_position - global_position).normalized() * 3.5)


func _solta_poder() -> void:
	match quem:
		"valete":
			_joga_carta()
		"mago":
			if poder != null:
				poder._fim()
			poder = Poder.solta(self, "pedras", null)
		"trovao":
			poder = Poder.solta(self, "tornado", _alvo)
		"flamejante":
			poder = Poder.solta(self, "ergue", _alvo)


## Qual naipe sai agora: espadas, copas, ouros e paus, nessa ordem.
func naipe() -> int:
	return [2, 1, 0, 3][_naipe]


func _joga_carta() -> void:
	var s: Sombra = _alvo if is_instance_valid(_alvo) and _alvo.viva() else null
	var de: Vector3 = global_position + Vector3(0, 1.3, 0) + frente() * 0.7
	var c: Tiro = Tiro.solta(jogo, de, Tiro.peito(s) - de if s != null else frente(), s, "carta", naipe())
	var mais: int = 1 if sabe(3) else 0
	match naipe():
		2: # espadas: corta todo mundo no caminho
			c.dano = 2 + mais
			c.atravessa = true
			Som.toca("corte_forte", -3.0, 1.3)
		1: # copas: meio coração de volta
			c.dano = 1 + mais
			cura(1 + mais)
			Som.toca("coracao", -4.0)
			Efeito.faisca(jogo, global_position + Vector3(0, 1.2, 0), Multi.ROSA, 14)
		0: # ouros: explode
			c.dano = 2 + mais
			c.estoura = 2.8
			Som.toca("lanca", -4.0, 1.2)
		3: # paus: prende
			c.dano = 1 + mais
			Som.toca("lanca", -4.0, 0.9)
	_naipe = (_naipe + 1) % 4


func _especial() -> void:
	carga = 0.0
	_comeca("especial")
	defende = false
	velocity = Vector3.ZERO
	if poder != null:
		poder._fim()
	var s: Sombra = jogo.mais_perto(global_position, 13.0)
	if s != null:
		olha(Vector3(s.global_position.x - global_position.x, 0, s.global_position.z - global_position.z))
	poder = Poder.solta(self, {"valete": "baralho", "mago": "runona", "trovao": "tempestade", "flamejante": "fenix"}[quem], s)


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
	carrega()


func _corta(d: Vector3, n: int) -> void:
	_ultimo_corte = n
	_mira(d, 4.6)
	_comeca("corte%d" % n)
	Som.fala(quem, "ata", 0.8 if n == 3 else 0.25)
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
	var f: float = tempo / _dura(acao)
	if acao.begins_with("corte") and not _bateu and f > 0.36:
		_bateu = true
		var forte: bool = acao == "corte3"
		Efeito.arco(jogo, global_position + Vector3(0, 1.0, 0) + frente() * 0.25, boneco.rotation.y, _ultimo_corte, Multi.CIANO if _ultimo_corte % 2 == 1 else Multi.ROSA)
		jogo.golpe(global_position, frente(), 2.5 if not forte else 2.8, 0.15 if not forte else 0.45, forca(2 if forte else 1), 5.0 if not forte else 9.0)
		if forte and sabe(4): # Eco do Tempo
			var eco: Tiro = Tiro.solta(jogo, global_position + Vector3(0, 1.0, 0) + frente(), frente(), null, "carta", 2)
			eco.dano = 2
			eco.atravessa = true
	if acao == "giro" and not _bateu and f > 0.3:
		_bateu = true
		for k in 3:
			Efeito.arco(jogo, global_position + Vector3(0, 0.9, 0), _giro0 + TAU * k / 3.0, 3, Classe.cor(quem))
		jogo.camera.treme(0.18)
		jogo.golpe(global_position, Vector3.ZERO, 3.3, -1.0, forca(2), 9.0)
	if acao == "poder" and not _bateu and f > (0.5 if quem == "valete" else 0.25):
		_bateu = true
		_solta_poder()
	if acao == "golpe" and not _bateu and tempo > float({"valete": 0.44, "mago": 0.2, "trovao": 0.24, "flamejante": 0.12}[quem]):
		_bateu = true
		Poder.solta(self, {"valete": "onda", "mago": "abismo", "trovao": "lanca", "flamejante": "mente"}[quem], _alvo if is_instance_valid(_alvo) and _alvo.viva() else null)
	if acao == "magia" and not _bateu and f > 0.5:
		_bateu = true
		_solta_tiro()
	if f >= 1.0:
		if acao == "magia" and livre and (_emenda or Controle.segurando("atacar")): # segurar continua atirando
			var m: Vector2 = Controle.mover()
			_atira(Vector3(m.x, 0, m.y).rotated(Vector3.UP, jogo.camera.giro))
			return
		if acao.begins_with("corte"):
			_janela = 0.45
			if _emenda:
				_corta(Vector3.ZERO, _ultimo_corte % 3 + 1)
				return
		acao = ""


## Golpe da Fenda: bate no chão e abre uma rachadura.
func _impacto() -> void:
	_comeca("impacto")
	Som.fala(quem, "ata", 0.8)
	velocity = Vector3.ZERO
	Som.toca("fenda", 2.0)
	jogo.camera.treme(0.45)
	var p: Vector3 = global_position + frente() * 0.7
	Efeito.rachadura(jogo, p, Classe.cor(quem))
	Efeito.poeira(jogo, p, 16, 2.6)
	jogo.golpe(p, Vector3.ZERO, 6.4 if sabe(2) else 4.4, -1.0, forca(5 if sabe(2) else 3), 11.0)
	if sabe(2):
		Efeito.estouro(jogo, p + Vector3(0, 0.4, 0), 5.0, Classe.cor(quem))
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
	_forma.radius = 0.8 # a Triceratops é larga: não passa por dentro das coisas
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
	boneco.asas(dt, false)
	boneco.anima(dt, 0.0, true, 0.0, "monta", 0.0, false)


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
	if acao == "rolar" and tempo < 0.2 and livre and _protegido <= 0.0 and _perfeita <= 0.0:
		_esquivou()
	if invulneravel() or not livre:
		return ""
	var para: Vector3 = de - global_position
	para.y = 0
	para = para.normalized()
	if defende and frente().dot(para) > 0.1:
		_guarda += dano
		Som.toca("escudo", 0.0)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.0, 0) + para * 0.6, Color(0.5, 0.85, 1.0), 12)
		_empurrao = -para * 5.0
		jogo.camera.treme(0.12)
		if _guarda >= Nivel.guarda(): # o escudo não aguenta para sempre
			_guarda = 0.0
			_sem_escudo = 1.6
			_protegido = 0.35
			defende = false
			_comeca("dano")
			Som.toca("quebra", 0.0, 1.4)
			jogo.camera.treme(0.35)
			jogo.hud.avisa("Defesa quebrada! Desvie!", 1.4)
			return "escudo"
		if sabe(5): # Escudo Trovão
			Efeito.estouro(jogo, global_position + Vector3(0, 0.9, 0), 3.0)
			Som.toca("relampago", -8.0, 1.3)
			jogo.golpe(global_position, Vector3.ZERO, 3.6, -1.0, forca(1), 7.0)
			for s in jogo.sombras:
				if is_instance_valid(s) and s.viva() and s.global_position.distance_to(global_position) < 4.5:
					s.cega()
		return "escudo"
	if pedras > 0: # as pedras do mago seguram o golpe de qualquer lado
		pedras -= 1
		_protegido = 0.5
		Som.toca("escudo", 0.0, 0.8)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.1, 0) + para, Multi.JADE, 24)
		jogo.camera.treme(0.15)
		return "escudo"
	vida = maxi(0, vida - Nivel.fere(dano))
	Som.toca("dano", 0.0)
	jogo.camera.treme(0.3)
	jogo.hud.dano()
	_empurrao = -para * 9.0
	_protegido = Nivel.folga()
	Efeito.faisca(jogo, global_position + Vector3(0, 1.1, 0), Color(1.0, 0.35, 0.35), 10)
	if vida <= 0:
		desmonta()
		_comeca("caiu")
		Som.fala(quem, "caiu")
		jogo.heroi_caiu()
	elif montaria == null and acao not in ["rolar", "queda", "impacto"]:
		_comeca("dano")
		Som.fala(quem, "dano", 0.45)
	return "acertou"


## Rolou no último instante: o tempo segura um pouquinho e o próximo golpe vale o dobro.
func _esquivou() -> void:
	_perfeita = 1.2
	contra = 1.8
	Som.toca("para_tempo", -8.0, 1.6)
	Efeito.faisca(jogo, global_position + Vector3(0, 1.0, 0), Classe.cor(quem), 22)
	jogo.hud.avisa("Esquiva perfeita! Revide!", 1.1)
	jogo.devagar(0.35, 0.28)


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
	boneco.visible = not (_protegido > 0.0 and vida > 0 and pedras <= 0 and int(_protegido * 14.0) % 2 == 1)
