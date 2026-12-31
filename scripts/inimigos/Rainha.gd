class_name Rainha
extends Guardiao
## Rainha Sem Hora: a última luta. Cada golpe pede uma coisa aprendida no caminho: escudo devolve os cacos, PULO
## passa pelos ponteiros, ROLAR foge da chuva e o Impulso atravessa a cúpula onde ela para o tempo.

var boneco := Boneco.new()
var cupula: Node3D
var _chuva: Array[Dictionary] = []
var _caem: int = 0
var _pulso: float = 0.0
var _gira: float = 1.0
var _lado: float = 1.0
var _some: float = 1.0 # tamanho do corpo: ela encolhe para sumir


func _ready() -> void:
	var l := OmniLight3D.new() # luz fria de lado: o vestido preto não some no céu escuro
	l.light_color = Color(0.72, 0.8, 1.0)
	l.light_energy = 1.6
	l.omni_range = 5.5
	l.position = Vector3(1.6, 2.8, -2.2)
	add_child(l)
	tamanho = 1.9
	vida = Nivel.chefe(54)
	vida_max = vida
	nome_chefe = "RAINHA SEM HORA"
	voz = "rainha"
	casa = Vector3(Mundo.CIRCULO.x, global_position.y, Mundo.CIRCULO.y)
	estado = "dorme"
	add_child(_corpo)
	_corpo.add_child(boneco)
	boneco.monta("rainha")
	for m in find_children("*", "MeshInstance3D", true, false):
		_malhas.append(m as MeshInstance3D)
	if _branco == null:
		_branco = Mundo.luz(Color(1, 0.9, 1), 1.0, 0.8)
	_faz_raios(Boneco.LATAO.lightened(0.25), Boneco.VIOLETA.lightened(0.25))


## 1, 2 ou 3: quanto mais perto do fim, mais golpes.
func parte() -> int:
	return terco() + 1


func viva() -> bool:
	return estado != "vencida"


func alerta() -> bool:
	return viva() and estado not in ["dorme", "cena"]


func aberto() -> bool:
	return estado in ["tonta", "preso"]


func _furia() -> bool:
	return parte() == 3


func _physics_process(dt: float) -> void:
	t += dt
	var h: Heroi = jogo.heroi
	var hp: Vector3 = h.global_position
	var para := Vector3(hp.x - global_position.x, 0, hp.z - global_position.z)
	var d: float = para.length()
	var pode: bool = h.livre and h.vida > 0 and Vector2(hp.x, hp.z).distance_to(Mundo.CIRCULO) < 19.0 and hp.y > casa.y - 1.5
	var rv: float = _pressa()
	var alvo := Vector3.ZERO
	var ao_meio: Vector3 = (casa - global_position) * Vector3(1, 0, 1)
	match estado:
		"flutua":
			_vira(para, dt, 5.0)
			if not pode:
				alvo = ao_meio.limit_length(1.0) * 4.0
			else:
				alvo = para.normalized().cross(Vector3.UP) * _lado * 2.6 + para.normalized() * clampf(d - 7.0, -1.0, 1.0) * 3.4
				if t > 1.5 / rv:
					_escolhe()
		"vai":
			alvo = (ao_meio * 4.0).limit_length(8.0)
			_vira(para, dt, 4.0)
			if t > 0.8 and ao_meio.length() < 0.4:
				_muda("ponteiros")
				_n = 3 if parte() >= 2 else 2
				_ang = rotation.y + PI / _n
				_sentido = 1.0 if randf() < 0.5 else -1.0
				Som.toca("raio", -2.0, 0.8)
		"ponteiros":
			if t > 0.9:
				_ang += _sentido * _giro_raio(parte() >= 2) * rv * dt
				_corta_com_raios(h)
			if t > 6.0:
				_cansa("Ela perdeu o fôlego! Ataque!")
		"plasma":
			_vira(para, dt, 7.0)
			if t > 0.6 + _tiros * 0.45 and _tiros < (3 if parte() == 1 else 5):
				_tiros += 1
				if parte() == 3 and _tiros % 2 == 0:
					for k in [-0.3, 0.3]:
						Gelo.atira(jogo, self, global_position + Vector3(0, 2.7, 0) + frente() * 0.9, 12.5, 0.34, false, k)
				Gelo.atira(jogo, self, global_position + Vector3(0, 2.7, 0) + frente() * 0.9, 12.5, 0.34)
			if t > (2.3 if parte() == 1 else 3.2):
				_muda("flutua")
		"sobe": # some e aparece em cima do herói
			alvo = (para * 5.0).limit_length(9.5) if t < 1.1 / rv else Vector3.ZERO
			if t > 1.45 / rv:
				_muda("preso")
				Som.toca("fenda", 1.0, 0.8)
				jogo.camera.treme(0.5)
				Efeito.poeira(jogo, global_position, 18, 3.4)
				_onda = 1.2
				_onda_c = global_position
				_onda_bateu = false
				if d < 2.4 and hp.y - global_position.y < 2.5:
					h.recebe(2, global_position)
					_onda_bateu = true
		"chuva":
			_vira(para, dt, 4.0)
			alvo = (ao_meio * 2.0).limit_length(4.0)
			if t > 0.5 + _caem * 0.34 / rv and _caem < 8 + 3 * parte():
				_caem += 1
				var p: Vector3 = hp + h.velocity * Vector3(1, 0, 1) * 0.35 if _caem % 2 == 1 else hp + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))
				_faz_caco(p)
			if t > 5.6:
				_muda("flutua")
		"fecha": # empurra quem está perto e ergue a cúpula
			alvo = (ao_meio * 4.0).limit_length(9.0)
			_vira(para, dt, 5.0)
			if t > 0.7 and ao_meio.length() < 0.4:
				if d < 5.2:
					h._empurrao = (para.normalized() if d > 0.1 else Vector3.BACK) * 9.0
				else:
					_muda("cupula")
					_pulso = 1.6
					cupula = Amanha.parede(jogo, global_position, Amanha.RAIO, 7.0, Amanha.BARREIRA, Boneco.VIOLETA)
					Som.toca("para_tempo")
					jogo.hud.avisa("Ela parou o tempo! Use o IMPULSO: pule e ROLAR", 3.2)
		"cupula":
			_vira(para, dt, 3.0)
			_pulso -= dt
			if _pulso <= 0.0 and _onda <= 0.0:
				_pulso = 1.5
				_onda = Amanha.RAIO
				_onda_c = global_position
				_onda_bateu = false
				Som.toca("fenda", -8.0, 1.5)
			if d < Amanha.RAIO - 0.2:
				_abre_cupula()
				_onda = -1.0
				_cansa("Você quebrou o tempo parado! Ataque!")
			elif t > 13.0:
				_abre_cupula()
				_muda("flutua")
		"rasga": # cacos do tempo saem do chão em volta do herói e fecham o cerco
			_vira(para, dt, 5.0)
			if t > 0.4 and _caem == 0:
				_caem = 1
				var m: int = 6 + 2 * parte() + Nivel.n
				var sai: int = randi() % m # sempre fica uma saída
				for i in m:
					if i != sai:
						var a: float = TAU * i / m
						Perigo.nasce(jogo, hp + Vector3(cos(a), 0, sin(a)) * 3.4, "fenda", 0.0, 0.95, 1.2)
				Perigo.nasce(jogo, hp, "fenda", 0.55, 0.9)
			if t > 2.6:
				_muda("flutua")
		"preso":
			if _combo > 0 and t > 0.5: # some outra vez
				_combo -= 1
				_muda("sobe")
			elif t > 2.0 * Nivel.aberto():
				_muda("flutua")
		"tonta":
			if t > 3.4 * Nivel.aberto():
				_muda("flutua")
		"brava":
			alvo = (ao_meio * 2.0).limit_length(5.0)
			_vira(para, dt, 5.0)
			if t > 1.9:
				if parte() == 2 or Nivel.n > 0:
					_chama_guarda()
				_ultimo = "chuva" if parte() == 2 else "fecha"
				_tiros = 0
				_caem = 0
				_muda(_ultimo)
	_move_onda(dt, h)
	_cai_chuva(dt, h)
	_vel = _vel.move_toward(alvo, 26.0 * dt)
	if estado not in ["dorme", "cena", "vencida"]:
		var c := (Vector2(global_position.x + _vel.x * dt, global_position.z + _vel.z * dt) - Mundo.CIRCULO).limit_length(13.0) + Mundo.CIRCULO
		global_position = Vector3(c.x, casa.y, c.y)
	if alerta() and _alto < 2.2 and d < 1.4 and d > 0.01 and h.acao not in ["rolar", "impulso"] and hp.y - global_position.y < 3.2:
		h.global_position.x = global_position.x + para.x / d * 1.4
		h.global_position.z = global_position.z + para.z / d * 1.4
	_anima(dt)


var _guarda: Array[Sombra] = []


## Sombras que ela chama para lutar no lugar dela.
func _chama_guarda() -> void:
	jogo.hud.avisa("Ela chamou a guarda!", 2.0)
	for i in 2 + Nivel.n / 2:
		var s := Sombra.new()
		s.jogo = jogo
		s.extra = true
		s.indice = 80 + i
		s.vida = 3
		s.ilha = Vector4(Mundo.CIRCULO.x, Mundo.CIRCULO.y, 13.5, 0)
		s.position = Mundo.no_chao(Mundo.CIRCULO.x + (-6.0 if i % 2 == 0 else 6.0), Mundo.CIRCULO.y + (0.0 if i < 2 else -5.0))
		jogo.add_child(s)
		jogo.sombras.append(s)
		_guarda.append(s)
		Efeito.faisca(jogo, s.position + Vector3(0, 1, 0), Boneco.VIOLETA, 20)


func _cansa(aviso: String) -> void:
	Som.toca("rainha", -3.0, 0.75)
	jogo.hud.avisa(aviso, 1.8)
	_muda("tonta")


func _abre_cupula() -> void:
	if cupula == null:
		return
	Efeito.faisca(jogo, cupula.global_position + Vector3(0, 1.6, 0), Boneco.VIOLETA.lightened(0.3), 46)
	Som.toca("quebra", -2.0, 1.5)
	jogo.camera.treme(0.4)
	cupula.queue_free()
	cupula = null


func _escolhe() -> void:
	var l: Array[String] = ["vai", "plasma", "sobe"]
	if parte() >= 2 or Nivel.n > 0:
		l.append("rasga")
	if parte() >= 2:
		l.append("chuva")
	if parte() == 3:
		l.append("fecha")
	l.erase(_ultimo)
	_ultimo = l[randi() % l.size()] if _ultimo != "" else "plasma"
	_tiros = 0
	_caem = 0
	_virou = false
	_combo = parte() - 1 if _ultimo == "sobe" else 0
	_lado = -_lado
	_muda(_ultimo)
	Som.toca("rainha", -6.0, randf_range(0.95, 1.15))


# ------------------------------------------------------------------ chuva de cacos

func _faz_caco(p: Vector3) -> void:
	var c := (Vector2(p.x, p.z) - Mundo.CIRCULO).limit_length(16.5) + Mundo.CIRCULO
	var aro: MeshInstance3D = _aro(0.82, 1.0, Color(1.0, 0.3, 0.45), 0.7)
	aro.global_position = Vector3(c.x, casa.y + 0.1, c.y)
	aro.scale = Vector3(1.6, 0.1, 1.6)
	aro.visible = true
	var n := Node3D.new()
	var f := Forma.new()
	f.cil(0.0, 0.42, 1.5, Vector3(0, 0.75, 0), Boneco.VIOLETA.lightened(0.2), Vector3.ZERO, Forma.BRILHO, 6)
	f.cil(0.42, 0.0, 0.7, Vector3(0, 1.85, 0), Boneco.LATAO, Vector3.ZERO, Forma.METAL, 6)
	f.no(n, false)
	jogo.add_child(n)
	n.global_position = Vector3(c.x, casa.y + 16.0, c.y)
	_chuva.append({"aro": aro, "caco": n, "t": 0.0})


func _cai_chuva(dt: float, h: Heroi) -> void:
	for x: Dictionary in _chuva.duplicate():
		x["t"] = float(x["t"]) + dt
		var tc: float = x["t"]
		var n: Node3D = x["caco"]
		n.global_position.y = casa.y + 16.0 * (1.0 - pow(clampf(tc / 1.05, 0.0, 1.0), 2.0))
		n.rotation.y += dt * 9.0
		if tc < 1.05:
			continue
		var c: Vector3 = n.global_position
		if Vector2(h.global_position.x - c.x, h.global_position.z - c.z).length() < 1.6 and h.global_position.y - casa.y < 1.6:
			h.recebe(1, c)
		Efeito.faisca(jogo, c + Vector3(0, 0.3, 0), Boneco.VIOLETA.lightened(0.3), 12)
		Som.toca("acerto", -9.0, 1.5)
		(x["aro"] as Node3D).queue_free()
		n.queue_free()
		_chuva.erase(x)


func _limpa() -> void:
	for s in _guarda:
		if is_instance_valid(s) and s.viva():
			s._muda("morre")
	_guarda.clear()
	_onda = -1.0
	_onda_no.visible = false
	for x in _chuva:
		(x["aro"] as Node3D).queue_free()
		(x["caco"] as Node3D).queue_free()
	_chuva.clear()
	if cupula != null:
		cupula.queue_free()
		cupula = null


# ------------------------------------------------------------------ corpo

func _anima(dt: float) -> void:
	var tm: float = Time.get_ticks_msec() * 0.001
	var y: float = 0.4 + 0.1 * sin(tm * 1.9)
	var rapido: float = 6.0
	var pose: String = ""
	var tp: float = 0.0
	var gira: float = 0.5
	var quer: float = 1.0
	var inc: float = 0.0
	match estado:
		"dorme":
			y = 0.9
			gira = 0.15
		"cena":
			pose = "raio" if t > 1.0 else ""
			tp = 0.5
			gira = 2.0
		"vai", "ponteiros", "cupula", "fecha":
			pose = "raio"
			tp = clampf(t * 0.6, 0.0, 0.5)
			y = 0.75
			gira = 4.0
		"plasma":
			pose = "magia"
			tp = fmod(maxf(0.0, t - 0.35) / 0.45, 1.0) if t < 0.6 + 0.45 * (3 if parte() == 1 else 5) else 0.0
			gira = 2.5
		"sobe":
			y = 7.0
			rapido = 5.0
			pose = "raio"
			tp = 0.5
			gira = 6.0
			quer = 0.05 if t < 0.55 else 1.0
			if t < dt * 1.5:
				Efeito.faisca(jogo, global_position + Vector3(0, 1.6, 0), Boneco.VIOLETA.lightened(0.3), 34)
		"preso":
			y = 0.0
			rapido = 30.0
			pose = "impacto"
			tp = 0.45
			gira = 0.1
		"chuva", "rasga":
			pose = "vitoria"
			y = 1.2
			gira = 3.0
		"tonta", "vencida":
			y = -0.32 if estado == "tonta" else -0.45
			rapido = 9.0
			pose = "dano"
			tp = 0.1
			inc = -0.22 + 0.05 * sin(t * 5.0)
			gira = 0.05
			if estado == "tonta" and fmod(t, 0.35) < dt:
				Efeito.faisca(jogo, global_position + Vector3(0, 3.0, 0), Boneco.LATAO, 4)
		"brava":
			pose = "raio"
			tp = 0.5
			y = 1.6
			gira = 8.0
			inc = 0.03 * sin(t * 50.0)
	var a: float = 1.0 - exp(-rapido * dt)
	_alto = lerpf(_alto, y, a)
	_corpo.position.y = _alto
	_corpo.rotation.x = lerpf(_corpo.rotation.x, inc - 0.03 * _vel.length() * (1.0 if estado == "flutua" else 0.0), a)
	_some = lerpf(_some, quer, 1.0 - exp(-14.0 * dt))
	_corpo.scale = Vector3(_some, lerpf(1.0, _some, 0.5), _some)
	boneco.anima(dt, 0.0, true, 0.0, pose, tp)
	_gira = lerpf(_gira, gira, 1.0 - exp(-3.0 * dt))
	if boneco.mostrador != null:
		boneco.mostrador.rotation.z -= dt * _gira
	_eixo.global_position = global_position + Vector3(0, 0.5, 0)
	_eixo.rotation.y = _ang
	var pronto: bool = estado == "ponteiros" and t > 0.9
	for i in 3:
		(_raios[i].get_parent() as Node3D).rotation.y = TAU * i / _n
		_raios[i].visible = estado == "ponteiros" and i < _n
		var g: float = (1.0 + 0.2 * sin(tm * 30.0)) if pronto else 0.18
		_raios[i].scale = Vector3(g, 1, g)
	_sombra_chao.visible = estado == "sobe"
	_sombra_chao.global_position = global_position + Vector3(0, 0.12, 0)
	var s: float = maxf(2.4 * smoothstep(0.0, 0.9, t), 0.01)
	_sombra_chao.scale = Vector3(s, 0.02, s)


func apanha(dano: int, _empurra: Vector3) -> void:
	if not alerta() or estado == "brava" or (estado == "sobe" and _alto > 3.0):
		return
	if cupula != null:
		Som.toca("escudo", -6.0, 1.3)
		Efeito.faisca(jogo, global_position + Vector3(0, 1.6, 0), Boneco.VIOLETA, 8)
		return
	var antes: int = parte()
	vida = maxi(0, vida - (dano * 2 if aberto() else 1))
	Som.toca("acerto", 0.0, 0.95)
	Efeito.faisca(jogo, global_position + Vector3(0, 1.7 + _alto, 0) + frente() * 0.6, Boneco.LATAO if aberto() else Color(0.8, 0.8, 1.0), 16)
	_pisca()
	jogo.camera.treme(0.15)
	if vida <= 0:
		_limpa()
		_muda("vencida")
		if jogo.estado == "jogo" and jogo.heroi.vida > 0:
			Final.comeca(jogo, self, true, func() -> void: jogo.sombra_sumiu(self))
		else:
			jogo.sombra_sumiu(self)
	elif parte() != antes:
		_limpa()
		_muda("brava")
		Som.toca("rainha", 2.0, 0.85)
		jogo.camera.treme(0.6)
		Efeito.faisca(jogo, global_position + Vector3(0, 2.0, 0), Boneco.VIOLETA.lightened(0.2), 60)
		jogo.hud.avisa("“Por que você não PARA?”" if parte() == 2 else "“Eu só preciso de MAIS TEMPO!”", 2.6)
		for k in Nivel.coracoes_chefe():
			jogo._solta_coleta("coracao", global_position + frente() * 3.4 + Vector3(k * 1.2 - 0.6, 0, 0))


func devolvida() -> void:
	apanha(3, Vector3.ZERO)
	if alerta() and estado == "plasma" and _tiros >= 3:
		_cansa("Caco devolvido! Ela caiu!")


func foco_final() -> Vector3:
	return global_position + Vector3(0, 2.0, 0)
