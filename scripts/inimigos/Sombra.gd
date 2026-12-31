class_name Sombra
extends Node3D
## Sombra partida: bicho de pedra negra com rachaduras violeta. Avisa antes de atacar (olhos acesos, corpo encolhe).

var gelo: bool = false # Sombra do Norte: azul e atira pedra de gelo de longe
var PRETO := Color(0.13, 0.11, 0.19)
var _racha := Boneco.VIOLETA
var jogo: Jogo
var corrida: float = 3.5
var voz: String = "sombra_avisa"
var nome_chefe: String = "" # chefões aparecem na barra grande
var tamanho: float = 1.0
var vida: int = 4
var vida_max: int = 4
var indice: int = 0
var extra: bool = false # inimigo da Jornada: não entra na conta do progresso
var traje: String = "" # outro corpo com os mesmos ossos
var salto: float = 9.5 # força do bote
var alcance: float = 2.5 # de onde arma o bote
var bocada: float = 1.3
var ilha := Vector4.ZERO # na torre: não sai deste pedaço de chão
var estado: String = "ronda"
var t: float = 0.0
var casa := Vector3.ZERO
var _rumo := Vector3.ZERO
var _vel := Vector3.ZERO
var _anda: float = 0.0
var _acertou: bool = false
var _espera: float = 0.0
var _turno: float = 0.0 # é a vez dele de atacar
var _aviso: float = 0.62 # quanto dura o aviso deste golpe
var _combo: int = 0 # golpes que ainda vai emendar
var _reage: float = 0.0
var _levou: int = 0 # golpes seguidos
var _levou_t: float = 0.0
var _foge := Vector3.ZERO
var _corpo := Node3D.new()
var _cab := Node3D.new()
var _br: Array[Node3D] = []
var _pe: Array[Node3D] = []
var _olhos: MeshInstance3D
var _malhas: Array[MeshInstance3D] = []
static var _branco: StandardMaterial3D


func _ready() -> void:
	vida = Nivel.inimigo(vida) if nome_chefe == "" else Nivel.chefe(vida)
	vida_max = vida
	if gelo and traje == "":
		PRETO = Color(0.3, 0.45, 0.68)
		_racha = Color(0.5, 0.92, 1.0)
	casa = global_position
	scale = Vector3.ONE * tamanho
	add_child(_corpo)
	var f := Forma.new()
	f.pedra(0, Vector3(0.6, 0.62, 0.5), Vector3(0, 0.95, 0), PRETO, Vector3(0, 20, 0))
	f.pedra(1, Vector3(0.3, 0.26, 0.3), Vector3(-0.42, 1.28, 0.05), PRETO.lightened(0.06))
	f.pedra(2, Vector3(0.32, 0.3, 0.3), Vector3(0.42, 1.26, 0.05), PRETO.lightened(0.04))
	for i in 4: # espinhos nas costas
		f.cil(0.1, 0.0, 0.42, Vector3(0.05 * (i % 2), 1.5 - i * 0.24, 0.42 + 0.05 * sin(i)), PRETO.lightened(0.12), Vector3(62, 0, 0), Forma.FOSCO, 6)
	var c: Array[Vector3] = [Vector3(-0.28, 1.28, -0.42), Vector3(-0.05, 1.1, -0.53), Vector3(-0.15, 0.92, -0.53), Vector3(0.12, 0.76, -0.5), Vector3(0.04, 0.55, -0.42)]
	for i in 4:
		f.osso(c[i], c[i + 1], 0.035, 0.03, _racha, Forma.BRILHO)
	f.osso(c[1], Vector3(0.3, 1.22, -0.42), 0.03, 0.012, _racha, Forma.BRILHO)
	f.no(_corpo)
	_cab.position = Vector3(0, 1.45, -0.22)
	_corpo.add_child(_cab)
	f = Forma.new()
	f.pedra(1, Vector3(0.36, 0.32, 0.36), Vector3(0, 0.05, 0), PRETO.lightened(0.05))
	f.caixa(Vector3(0.36, 0.12, 0.2), Vector3(0, -0.16, -0.18), PRETO.lightened(0.1), Vector3(8, 0, 0), 0.03)
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.2, 0.2, 0.03), Vector3(sx * 0.46, 0.46, 0.0), 0.075, 0.06, PRETO.lightened(0.1))
		f.osso(Vector3(sx * 0.46, 0.46, 0.0), Vector3(sx * 0.4, 0.78, -0.08), 0.06, 0.008, Color(0.55, 0.42, 0.85))
		for k in 2:
			f.cil(0.0, 0.028, 0.1, Vector3(sx * (0.05 + k * 0.08), -0.08, -0.28), Color(0.85, 0.8, 0.95), Vector3.ZERO, Forma.FOSCO, 5)
	f.no(_cab)
	f = Forma.new()
	for sx: float in [-1.0, 1.0]:
		f.bola(0.07, Vector3(sx * 0.14, 0.06, -0.31), Color(0.8, 0.5, 1.0) if not gelo else Color(0.6, 0.95, 1.0), Vector3(1.3, 0.75, 0.6), Vector3(0, 0, sx * 18), Forma.BRILHO)
	_olhos = f.no(_cab, false)
	for sx: float in [-1.0, 1.0]:
		var b := Node3D.new()
		b.position = Vector3(sx * 0.52, 1.2, 0)
		_corpo.add_child(b)
		_br.append(b)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.16, -0.38, -0.05), 0.14, 0.11, PRETO)
		f.osso(Vector3(sx * 0.16, -0.38, -0.05), Vector3(sx * 0.1, -0.74, -0.24), 0.12, 0.15, PRETO.lightened(0.06))
		for k in 3:
			f.cil(0.0, 0.05, 0.28, Vector3(sx * 0.1 + (k - 1) * 0.1, -0.88, -0.34), Color(0.66, 0.55, 0.95), Vector3(-24, 0, 0), Forma.FOSCO, 6)
		f.no(b)
		var p := Node3D.new()
		p.position = Vector3(sx * 0.24, 0.6, 0)
		_corpo.add_child(p)
		_pe.append(p)
		f = Forma.new()
		f.osso(Vector3.ZERO, Vector3(sx * 0.05, -0.45, 0), 0.17, 0.12, PRETO)
		f.caixa(Vector3(0.28, 0.17, 0.42), Vector3(sx * 0.05, -0.52, -0.08), PRETO.lightened(0.08), Vector3.ZERO, 0.05)
		f.no(p)
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
	var cap: bool = nome_chefe != ""
	if traje != "": # as juntas deste corpo ficam em outro lugar
		_cab.position = Vector3(0, 1.55, 0)
		for i in 2:
			_br[i].position = Vector3(0.36 * (i * 2 - 1), 1.4, 0)
			_pe[i].position = Vector3(0.16 * (i * 2 - 1), 0.86, 0)
	Fera.veste(self, traje if traje != "" else "capitao" if cap else "sombra", {"corpo": _corpo, "cab": _cab, "braco_e": _br[0], "braco_d": _br[1], "perna_e": _pe[0], "perna_d": _pe[1]}, {"escama": "casca", "tamanho": 1.6, "fino": -9.0, "relevo": 1.2, "molhado": 0.4, "tinta": Color(1.5, 1.9, 2.5) if gelo else Color(1.25, 1.2, 1.25), "fonte": Vector4(0, 1.15, -0.15, 0.62), "olho": Vector3(0.066, 1.613, -0.338), "rumo": Vector3(0.25, 0.0, -1.0), "brilho": 1.8, "longe": 0.0 if cap else 60.0})
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)


func viva() -> bool:
	return estado != "morre"


func aberto() -> bool: # chefe tonto: golpes valem em dobro
	return false


func alerta() -> bool:
	return viva() and estado != "ronda"


## Para onde a câmera olha na cena da morte.
func foco_final() -> Vector3:
	return global_position + Vector3(0, 0.75 * tamanho, 0)


func epitafio() -> String:
	return "VENCIDO"


func _muda(e: String) -> void:
	if e == "morre" and nome_chefe != "" and vida <= 0 and jogo.estado == "jogo" and jogo.heroi.vida > 0:
		_filma_fim.call_deferred()
	if e in ["ronda", "tonta", "apanha", "morre", "esquiva"]:
		_turno = 0.0
	estado = e
	t = 0.0
	_acertou = false


## Em que parte da luta o chefão está: 0, 1 ou 2 (a última é a pior).
func terco() -> int:
	return 0 if vida * 3 > vida_max * 2 else 1 if vida * 3 > vida_max else 2


func _pressa() -> float:
	return [1.0, 1.18, 1.34][terco()] * Nivel.ritmo()


## O chefão solta corações quando passa de uma parte da luta para outra.
func _coracoes(antes: int) -> void:
	for k in [1, 2]:
		var limite: float = vida_max * k / 3.0
		if antes > limite and vida <= limite:
			for i in Nivel.coracoes_chefe():
				jogo._solta_coleta("coracao", global_position + frente() * 3.0 + Vector3(i, 0, 0))


## O herói caiu: o chefão aproveita para respirar.
func recupera() -> void:
	var teto: int = vida_max * (3 - terco()) / 3 # a parte da luta já vencida não volta
	vida = maxi(vida, mini(teto, vida + int(vida_max * Nivel.recupera())))


## Só alguns atacam de cada vez; os outros cercam.
func _vez() -> bool:
	if _turno > 0.0:
		return true
	var n: int = 0
	for s in jogo.sombras:
		if is_instance_valid(s) and s != self and s.viva() and s._turno > 0.0:
			n += 1
	if n >= Nivel.atacantes():
		return false
	_turno = 3.5
	return true


## Fica em volta do herói, longe dos companheiros: o bando fecha o círculo.
func _cerca(para: Vector3, d: float) -> Vector3:
	var eu: Vector3 = -para.normalized()
	var ang: float = atan2(eu.x, eu.z)
	var giro: float = 0.0
	for s in jogo.sombras:
		if not is_instance_valid(s) or s == self or not s.alerta():
			continue
		var q: Vector3 = s.global_position - jogo.heroi.global_position
		if q.length() < 10.0:
			var falta: float = angle_difference(atan2(q.x, q.z), ang)
			giro += (signf(falta) if falta != 0.0 else 1.0) * (1.0 - absf(falta) / PI)
	if absf(giro) < 0.08:
		giro = 0.5 if indice % 2 == 0 else -0.5
	var raio: float = (7.0 if gelo else 3.2) + 0.5 * tamanho
	return Vector3(eu.z, 0, -eu.x) * clampf(giro, -1.0, 1.0) * corrida * 0.7 + eu * clampf(raio - d, -1.0, 1.0) * corrida * 0.85


## Vê o golpe chegando e decide: desvia ou levanta a guarda.
func _percebe(h: Heroi, para: Vector3, d: float) -> bool:
	if _reage > 0.0 or nome_chefe != "" or h.tempo > 0.14:
		return false
	var perto: bool = h.acao.begins_with("corte") and d < 3.4
	if not perto and not (h.acao == "magia" and d < 11.0):
		return false
	if h.frente().dot(-para.normalized()) < 0.6:
		return false
	_reage = 1.5
	if randf() > Nivel.esperto() * (1.0 if perto else 0.6):
		return false
	if perto and randf() < 0.5:
		_muda("defende")
	else:
		_foge = (para.normalized().cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0) - para.normalized() * (0.7 if perto else 0.0)).normalized()
		_muda("esquiva")
		Som.toca("rola", -10.0, 1.4)
	return true


## Prepara o golpe; `curto` é o golpe emendado, que quase não avisa.
func _arma(curto: bool = false) -> void:
	_aviso = (0.4 if curto else 0.62) * Nivel.aviso()
	if not curto:
		_combo = 1 if nome_chefe == "" and randf() < Nivel.emenda() else 0
	_muda("arma")
	Som.toca(voz, -7.0, (1.7 if curto else 1.5) / tamanho)


## Quem viu o herói chama os outros.
func _chama_bando() -> void:
	for s in jogo.sombras:
		if is_instance_valid(s) and s != self and s.nome_chefe == "" and s.estado == "ronda" and s.global_position.distance_to(global_position) < 11.0:
			s._muda("nota")
			s.t = randf_range(-0.35, 0.0)


func frente() -> Vector3:
	return Vector3(-sin(rotation.y), 0, -cos(rotation.y))


func _physics_process(dt: float) -> void:
	t += dt
	_espera -= dt
	_turno = maxf(0.0, _turno - dt)
	_reage -= dt
	_levou_t -= dt
	if _levou_t <= 0.0:
		_levou = 0
	var h: Heroi = jogo.heroi
	var para: Vector3 = h.global_position - global_position
	para.y = 0
	var d: float = para.length()
	var alvo := Vector3.ZERO
	var pode: bool = h.livre and h.vida > 0 and h.global_position.distance_to(casa) < 24.0 and (Mundo.regiao in [0, 7] or h.global_position.z < 16.5) # a aldeia é segura
	if ilha.z > 0.0:
		pode = h.livre and h.vida > 0 and Vector2(h.global_position.x - ilha.x, h.global_position.z - ilha.y).length() < ilha.z + 1.0
	match estado:
		"ronda":
			if t > 2.6:
				t = 0.0
				var volta: Vector3 = casa - global_position
				_rumo = Vector3.ZERO if randf() < 0.35 else (volta.normalized() if volta.length() > 5.0 else Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU))
			alvo = _rumo * 1.2
			if pode and d < 10.0:
				_muda("nota")
				Som.toca(voz, -4.0, 1.0 / tamanho)
				if nome_chefe == "":
					_chama_bando()
		"nota":
			_vira(para, dt, 9.0)
			if t > 0.55:
				_muda("persegue")
		"persegue":
			_vira(para, dt, 7.0)
			if not pode or d > 17.0:
				_muda("ronda")
			elif _percebe(h, para, d):
				pass
			elif _espera <= 0.0 and _vez():
				if d < alcance + 0.4 * tamanho:
					_arma()
				elif gelo and d > 5.0 and d < 13.0:
					_muda("mira")
					Som.toca("sombra_avisa", -7.0, 1.7)
				else:
					alvo = para.normalized() * corrida * (1.2 if d < 9.0 else 1.0)
			elif d > 9.0:
				alvo = para.normalized() * corrida
			else:
				alvo = _cerca(para, d)
		"arma":
			_vira(para, dt, 5.0)
			if t > _aviso:
				_muda("bote")
		"mira":
			_vira(para, dt, 8.0)
			if t > 0.75 * Nivel.aviso():
				Gelo.atira(jogo, self, global_position + Vector3(0, 1.9, 0) + frente() * 0.4, 11.0, 0.3)
				_espera = 1.8 * Nivel.descanso()
				_muda("descansa")
		"bote":
			alvo = frente() * (salto if t < 0.26 else 0.0)
			if not _acertou and t > 0.06 and t < 0.34 and d < bocada + 0.35 * tamanho and (Mundo.regiao != 6 or absf(h.global_position.y - global_position.y) < 1.7 * tamanho) and frente().dot(para.normalized()) > 0.2:
				_acertou = true
				var r: String = h.recebe(2, global_position)
				if r == "escudo":
					_muda("tonta")
					_vel = -frente() * 6.0
				elif r == "acertou":
					_combo = 0
			if t > 0.5:
				if _combo > 0 and d < 4.5:
					_combo -= 1
					_arma(true)
				else:
					_muda("descansa")
		"esquiva":
			_vira(para, dt, 9.0)
			alvo = _foge * (8.5 if t < 0.24 else 0.0)
			if t > 0.4:
				_espera = minf(_espera, 0.15) # e já volta para revidar
				_muda("persegue")
		"defende":
			_vira(para, dt, 10.0)
			if t > 0.7:
				if d < 3.6:
					_arma(true)
				else:
					_muda("persegue")
		"descansa":
			if t > 0.75 * Nivel.descanso():
				_turno = 0.0
				_espera = randf_range(0.4, 1.1) * Nivel.descanso()
				_muda("persegue")
		"tonta":
			if t > 1.5 * (1.0 if nome_chefe == "" else Nivel.aberto()):
				_muda("persegue")
		"apanha":
			if t > 0.36:
				_espera = maxf(_espera, 0.25)
				if _levou >= Nivel.paciencia() and nome_chefe == "": # cansou de apanhar
					_levou = 0
					_muda("defende")
				else:
					_muda("persegue")
		"morre":
			# tomba para trás e se desfaz em pó
			if t > 0.4:
				var some: float = smoothstep(0.4, 1.0, t)
				_corpo.scale = Vector3(1.0 - 0.35 * some, 1.0 - 0.5 * some, maxf(0.05, 1.0 - 0.75 * some))
				_corpo.position.y = -0.75 * some
				if fmod(t, 0.1) < dt:
					Efeito.poeira(jogo, global_position + Vector3(randf_range(-0.6, 0.6), 0.1, randf_range(-0.6, 0.6)) * tamanho, 5, 1.6)
					Efeito.faisca(jogo, global_position + Vector3(0, 0.4 * tamanho, 0), _racha, 5)
			if t > 1.0:
				jogo.sombra_sumiu(self)
				queue_free()
				return
	_vel = _vel.move_toward(alvo, (70.0 if estado in ["bote", "esquiva"] else 24.0) * dt)
	var p: Vector3 = global_position + _vel * dt
	for o in jogo.mundo.obstaculos: # não atravessa árvore, casa nem pedra
		var q := Vector2(p.x - o.x, p.z - o.y)
		var r: float = o.z + 0.45 * tamanho
		if q.length_squared() < r * r and q.length_squared() > 0.0001:
			q = q.normalized() * r
			p.x = o.x + q.x
			p.z = o.y + q.y
	var longe: float = 0.75 * tamanho + (0.7 if h.montaria != null else 0.0)
	var ate := Vector2(p.x - h.global_position.x, p.z - h.global_position.z)
	if ate.length() < longe and viva() and h.acao != "rolar" and ate.length() > 0.001:
		ate = ate.normalized() * longe
		p.x = h.global_position.x + ate.x
		p.z = h.global_position.z + ate.y
	p = limita(p)
	p.y = Mundo.altura(p.x, p.z)
	global_position = p
	if estado == "ronda" and _rumo.length() > 0.1:
		_vira(_rumo, dt, 3.0)
	_anima(dt)


## Até onde este bicho pode ir.
func limita(p: Vector3) -> Vector3:
	if Mundo.regiao == 7: # em cima do cais
		var c7: float = Porto.eixo(p.z)
		p.x = clampf(p.x, c7 - Porto.largura(p.z), c7 + Porto.largura(p.z))
	if Mundo.regiao == 6: # dentro do vale, nunca no paredão
		var l: float = Abissal.largura(p.z) - 0.5
		var e: float = Abissal.eixo(p.z)
		p.x = clampf(p.x, e - l, e + l)
	if ilha.z > 0.0:
		var c := Vector2(p.x - ilha.x, p.z - ilha.y).limit_length(ilha.z - 1.0)
		return Vector3(ilha.x + c.x, p.y, ilha.y + c.y)
	if Mundo.regiao == 0:
		p.z = minf(p.z, -2.0) # não passa do riacho: a vila é segura
	else:
		p.z = clampf(p.z, -23.0, 13.0)
	return p


func _vira(d: Vector3, dt: float, r: float) -> void:
	if d.length_squared() > 0.001:
		rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-r * dt))


func _anima(dt: float) -> void:
	var v: float = _vel.length()
	_anda += v * dt * 3.2
	var s: float = sin(_anda)
	var forca: float = clampf(v / 3.0, 0.0, 1.0)
	var inc: float = -0.12 * forca + sin(Time.get_ticks_msec() * 0.003 + indice) * 0.03
	var br: float = 0.1
	var y: float = absf(cos(_anda)) * 0.08 * forca
	var olho: float = 1.0
	var cab: float = 0.0
	match estado:
		"nota":
			inc = 0.2
			br = -0.7
			olho = 1.7
			y = 0.18 * sin(clampf(t / 0.35, 0.0, 1.0) * PI)
		"arma":
			var k: float = smoothstep(0.0, 0.45, t)
			inc = 0.34 * k
			br = 2.5 * k
			y = -0.16 * k + 0.02 * sin(t * 60.0)
			olho = 1.0 + 1.3 * k
		"mira":
			inc = 0.22
			br = 2.7
			olho = 1.9
		"bote":
			var k: float = smoothstep(0.0, 0.14, t)
			inc = lerpf(0.34, -0.6, k)
			br = lerpf(2.5, 0.3, k)
			olho = 1.8
		"descansa":
			inc = -0.3
			br = 0.25
			olho = 0.7
		"defende": # encolhe atrás dos braços
			inc = 0.12
			br = 1.75
			y = -0.12
			olho = 1.5
		"esquiva":
			inc = 0.3
			y = 0.35 * sin(clampf(t / 0.3, 0.0, 1.0) * PI)
			olho = 1.4
		"tonta":
			inc = 0.22 + 0.1 * sin(t * 9.0)
			cab = sin(t * 9.0) * 0.5
			br = -0.3
			olho = 0.4
		"morre":
			inc = 1.5
			br = -1.5
			olho = 0.1
		"apanha":
			inc = 0.45
			br = -0.9
			olho = 0.5
	var a: float = 1.0 - exp(-18.0 * dt)
	_corpo.rotation.x = lerp_angle(_corpo.rotation.x, inc, a)
	_corpo.position.y = lerpf(_corpo.position.y, y, a)
	_cab.rotation.z = lerpf(_cab.rotation.z, cab, a)
	_olhos.scale = _olhos.scale.lerp(Vector3(1.0 + (olho - 1.0) * 0.4, olho, 1.0), a)
	for i in 2:
		var l: float = 1.0 if i == 0 else -1.0
		_pe[i].rotation.x = s * l * 0.75 * forca
		_br[i].rotation.x = lerpf(_br[i].rotation.x, br - s * l * 0.4 * forca, a)


func apanha(dano: int, empurra: Vector3) -> void:
	if not viva():
		return
	var forte: bool = dano >= 3 or jogo.heroi.acao in ["corte3", "impacto", "giro", "especial"] or is_instance_valid(jogo.heroi.poder)
	if estado == "defende" and not forte and empurra.dot(frente()) < 0.0:
		Som.toca("escudo", -3.0, 0.8)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.1 * tamanho, 0) + frente() * 0.6, Color(0.85, 0.8, 1.0), 10)
		_vel = empurra * 0.4
		return
	_levou += 1
	_levou_t = 1.3
	vida -= dano
	Som.toca("acerto", 0.0, 1.1 / tamanho)
	Efeito.faisca(jogo, global_position + Vector3(0, 1.0 * tamanho, 0), Boneco.VIOLETA.lightened(0.3), 12)
	_vel = empurra / tamanho
	_pisca()
	jogo.camera.treme(0.12)
	if vida <= 0:
		_muda("morre")
		Som.toca("sombra_morre")
		Efeito.faisca(jogo, global_position + Vector3(0, 1.0 * tamanho, 0), Color(0.8, 0.6, 1.0), 26)
	elif (tamanho < 1.2 and (Nivel.n < 2 or estado != "bote")) or estado not in ["arma", "bote"] or dano >= 2: # a grande não se assusta com golpe fraco
		_muda("apanha")


func _filma_fim() -> void:
	if jogo.estado == "jogo" and estado == "morre":
		Final.comeca(jogo, self, extra)


## Balança para trás com uma pancada forte (só o corpo; quem anima traz de volta).
func tranco(d: Vector3) -> void:
	_corpo.rotation.x += 0.5 if frente().dot(d) < 0.0 else -0.45
	_cab.rotation.x += 0.4


## De quanto espaço a câmera precisa para mostrar o bicho inteiro.
func tamanho_na_tela() -> float:
	return tamanho


func _pisca() -> void:
	for m in _malhas:
		m.material_overlay = _branco
	await get_tree().create_timer(0.09).timeout
	for m in _malhas:
		if is_instance_valid(m):
			m.material_overlay = null


## A própria pedra de gelo voltou no escudo do herói.
func devolvida() -> void:
	apanha(3, frente() * -5.0)


## Clarão do Escudo do Sol.
func cega() -> void:
	if viva() and nome_chefe == "" and estado != "tonta":
		_muda("tonta")
		_vel = -frente() * 4.0
