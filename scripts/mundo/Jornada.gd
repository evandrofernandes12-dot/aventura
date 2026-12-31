class_name Jornada
extends Node3D
## A missão comprida de cada época, por etapas:
## trilha de chegada → cerco e resgate → sinos na ordem → chefe pede ajuda → juntar 5 coisas → (missão da época) → capitão → chefão.
## Cuida também dos vasos e dos baús, que existem em todas as épocas.

enum { TRILHA, CERCO, SINOS, CHEFE, COLETA, VOLTA, MISSAO, CAPITAO, FEITA } # fica gravado: só acrescentar no fim
const TOTAL: int = 5
const ORDEM: Dictionary = {3: [1, 0, 2], 4: [2, 0, 3, 1], 5: [3, 0, 4, 1, 2]}
## [x, z, tem guarda]
const COISAS: Array = [[],
	[[-25, 11, true], [19, 10, false], [30, -9, true], [-28, -9, true], [5, -20, false]],
	[[-30, 13, true], [27, 10, false], [7, -14, true], [-28, -9, false], [31, -13, true]],
	[[-29, 11, true], [28, 7, false], [6, -11, true], [-29, -6, false], [30, -15, true]],
	[[-15, 32, false], [5.5, -1, true], [-13.4, 3, false], [13.4, 1, false], [-5.5, 7, true]]]
const BAUS: Array = [[[27, 19], [-25, -33], [33, -58]], [[-99, 98], [38, 8], [-37, -19]], [[-99, 98], [39, 12], [-38, 8]], [[-99, 98], [38, 14], [-37, -20]], [[8, 113], [-4, 57], [31, 2]], [[7, 50], [-31, 17], [22, -17]], [[-10, -44], [-20, -178], [19, -254]]]
const BAUS_LONGE: Array = [[99, 288], [-99, 222]] # na travessia
const BAUS_ILHAS: Array = [[-8, 272], [7, 206]]
const CAPITAES: Array = [[], [1, -14, 9.5, -23.0], [3, -5, 10.0, -16.0], [0, -14, 9.5, -23.5], [0, 4, 9.6, -34.0]] # x, z, raio, até onde deixa passar
const FEIXE: Array[Color] = [Color.WHITE, Color(0.95, 1.0, 1.0), Color(1.0, 0.5, 0.35), Color(1.0, 0.85, 0.3), Color(1.0, 0.4, 0.75)]
const COISA: Array[String] = ["", "Pena do Vento", "Fruta-Sol", "Raio Dourado", "Pilha Estelar"]
const DIAS: Array[String] = ["", "Penas do Vento", "Frutas-Sol", "Raios Dourados", "Pilhas Estelares"]

var jogo: Jogo
var etapa: int = FEITA
var pegas: int = 0 # cada bit é uma das 5 coisas
var _coisas: Array[Node3D] = []
var _vasos: Array[Node3D] = []
var _baus: Array[Node3D] = []
var _sinos: Array[Node3D] = []
var _certos: int = 0
var _demo: float = 0.0
var _espera_sino: float = 0.0
var _cortinas: Array[Node3D] = [null, null, null, null, null, null] # as três últimas são da travessia
var trav: Travessia
var _gaiola: Node3D
var _onda: int = 0
var _pausa: float = 0.0
var _dica: float = 0.0
var capitao: Capitao
var _n: int = 0


## Fase da época em que o capitão aparece.
static func fase_capitao(r: int) -> int:
	return [999, Jogo.GIGANTE, Jogo.MURO, Jogo.TEMPLO, Jogo.GUARDIAO][r] if r < 5 else 999


static func fase_chegada(r: int) -> int:
	return [-1, Jogo.CHEGAR, Jogo.CHEGAR_VALE, Jogo.CHEGAR_DESERTO, Jogo.CHEGAR_FUTURO][r] if r < 5 else -1


## Decide em que etapa está antes de o herói nascer.
func le(continua: bool) -> void:
	var r: int = Mundo.regiao
	if not Chegada.tem():
		return
	var e: int = int(Save.le("etapa_%d" % r, -1)) if continua else -1
	if jogo.fase > fase_chegada(r): # quem já tinha passado daqui numa versão antiga não volta atrás
		if jogo.fase > fase_capitao(r):
			e = FEITA
		elif e < MISSAO:
			e = FEITA if jogo.fase == fase_capitao(r) else MISSAO
	else:
		e = clampi(e, TRILHA, VOLTA)
	etapa = e
	pegas = int(Save.le("coleta_%d" % r, 0)) if continua and e == COLETA else 0
	trav = Travessia.new()
	trav.jogo = jogo
	trav.jornada = self
	if e == TRILHA:
		trav.etapa = clampi(int(Save.le("trav_%d" % r, 0)) if continua else 0, 0, Travessia.PASSOU)
	if jogo.arg("trav") != "": # atalho para testar
		trav.etapa = int(jogo.arg("trav"))
	add_child(trav)


func grava() -> void:
	if Chegada.tem():
		Save.grava("etapa_%d" % Mundo.regiao, etapa)
		Save.grava("coleta_%d" % Mundo.regiao, pegas)
		Save.grava("trav_%d" % Mundo.regiao, trav.etapa)


func na_trilha() -> bool:
	return etapa < CHEFE


## Onde o herói nasce na trilha.
func nasce() -> Vector3:
	var p: Vector2 = Chegada.inicio() if not trav.ligada() else trav.nasce()
	if etapa == CERCO:
		p = Vector2(Chegada.eixo(103.5), 103.5) if Mundo.regiao != 4 else Vector2(0, 119)
	elif etapa == SINOS:
		p = Vector2(Chegada.eixo(76.0), 76.5) if Mundo.regiao != 4 else Vector2(0, 84)
	return Mundo.no_chao(p.x, p.y) + Vector3(0, 0.3, 0)


func monta() -> void:
	_monta_vasos()
	_monta_baus()
	if not Chegada.tem():
		return
	trav.monta()
	if etapa == TRILHA and Mundo.regiao != 4:
		for sx: float in [-3.0, 3.0] if Nivel.n == 0 else [-3.6, 0.0, 3.6]:
			bicho(Vector2(Chegada.eixo(125.0) + sx, 125.0), Vector4(Chegada.eixo(126.0), 126.0, 8.0, 0))
	if etapa <= CERCO:
		_monta_gaiola()
		_cortinas[0] = _cortina(Chegada.cortina(0))
	if etapa <= SINOS:
		_monta_sinos()
		_cortinas[1] = _cortina(Chegada.cortina(1))
	if etapa == COLETA:
		_monta_coisas()
	if etapa == CAPITAO:
		_chama_capitao()


# ------------------------------------------------------------------ inimigos

## Cria um inimigo da época preso num círculo de chão (x, z, raio).
func bicho(p: Vector2, onde: Vector4, grande: bool = false) -> Sombra:
	var s: Sombra
	match Mundo.regiao:
		2:
			s = Raptor.new()
		3:
			s = Mumia.new()
			(s as Mumia).chacal = grande
		4:
			s = Drone.new()
			(s as Drone).centro = Vector3(onde.x, 0, onde.y)
			(s as Drone).meio_livre = true
		_:
			s = Sombra.new()
			s.gelo = true
	s.jogo = jogo
	s.extra = true
	s.indice = 40 + _n
	_n += 1
	s.ilha = onde
	s.position = Mundo.no_chao(p.x, p.y)
	s.vida = 5 if grande else 3
	if grande:
		s.tamanho = 1.3
	jogo.add_child(s)
	jogo.sombras.append(s)
	Efeito.faisca(jogo, s.position + Vector3(0, 1, 0), Boneco.VIOLETA, 16)
	return s


func _vivos() -> int:
	var n: int = 0
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and s.extra:
			n += 1
	return n


func _chama_onda() -> void:
	_onda += 1
	var c: Vector2 = Chegada.arena()
	Som.toca("rainha", -6.0, 1.2)
	jogo.hud.avisa(["", "É uma emboscada!", "Lá vem mais!", "A última leva!"][_onda], 2.2)
	var quantos: int = Nivel.onda(3) - (1 if _onda == 3 else 0)
	for i in quantos:
		var a: float = PI + TAU * 0.8 * (i + 0.5) / quantos - TAU * 0.15
		bicho(c + Vector2(cos(a), sin(a)) * 6.0, Vector4(c.x, c.y, 11.0, 0), _onda >= 2 and i < _onda - 1 + Nivel.n / 2)


func _chama_capitao() -> void:
	var d: Array = CAPITAES[Mundo.regiao]
	capitao = Capitao.new()
	capitao.jogo = jogo
	capitao.ilha = Vector4(d[0], d[1], d[2], 0)
	capitao.indice = 60
	capitao.voz = ["", "sombra_avisa", "raptor", "mumia", "drone"][Mundo.regiao]
	var p: Vector3 = Mundo.no_chao(d[0], d[1])
	capitao.position = p
	capitao.rotation.y = PI
	jogo.add_child(capitao)
	jogo.sombras.append(capitao)
	_cortinas[2] = _cortina(d[3]) if Mundo.regiao != 4 else null


func reforco(c: Capitao) -> void:
	jogo.hud.avisa("Ele chamou reforços!", 2.0)
	for sx: float in [-1.0, 1.0] if Nivel.n < 2 else [-1.0, 0.0, 1.0]:
		bicho(Vector2(c.ilha.x + sx * 5.0, c.ilha.y - 3.0), c.ilha)


## Um inimigo da jornada sumiu.
func sumiu(s: Sombra) -> void:
	if trav != null and trav.sumiu(s):
		return
	if s is Capitao:
		_venceu_capitao(s.global_position)
		return
	jogo._solta_coleta("lasca", s.global_position)
	jogo._solta_coleta("lasca", s.global_position + Vector3(0.7, 0, 0.2))
	if s.tamanho > 1.2 or Nivel.solta_coracao(jogo.heroi):
		jogo._solta_coleta("coracao", s.global_position + Vector3(-0.6, 0, 0.4))


func premio(l: int, e: int) -> void:
	Melhoria.ganha(l, e)
	if jogo.heroi != null:
		Efeito.faisca(jogo, jogo.heroi.global_position + Vector3(0, 1.4, 0), HUD.OURO, 30)


# ------------------------------------------------------------------ cenário das etapas

static var _ruido: NoiseTexture2D


static func _fumaca() -> NoiseTexture2D:
	if _ruido == null:
		_ruido = NoiseTexture2D.new()
		_ruido.width = 256
		_ruido.height = 256
		_ruido.seamless = true
		var fn := FastNoiseLite.new()
		fn.seed = 3
		fn.frequency = 0.018
		_ruido.noise = fn
	return _ruido


func _cortina(z: float) -> Node3D:
	var n := Node3D.new()
	var x: float = Chegada.eixo(z)
	n.position = Vector3(x, 1.0, z)
	add_child(n)
	var larg: float = 2.0 * Chegada.largura(z) + 7.0 if z > 58.0 and Mundo.regiao != 4 else 24.0 if Mundo.regiao != 4 else 15.0
	for k: Array in [[0.0, 7.5], [-0.7, 5.5]]:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(larg, k[1])
		mi.mesh = q
		mi.position = Vector3(0, float(k[1]) * 0.5 - 1.6, k[0])
		var mt := ShaderMaterial.new()
		mt.shader = load("res://assets/shaders/cortina.gdshader") as Shader
		mt.set_shader_parameter("ruido", _fumaca())
		mt.set_shader_parameter("tam", q.size)
		mi.material_override = mt
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	var f := Forma.new()
	f.anel(1.25, 1.5, Vector3(0, 2.2, 0.15), Boneco.LATAO, Vector3(90, 0, 0), Forma.METAL) # relógio parado
	f.osso(Vector3(0, 2.2, 0.2), Vector3(0, 3.2, 0.2), 0.08, 0.04, HUD.OURO, Forma.BRILHO)
	f.osso(Vector3(0, 2.2, 0.2), Vector3(0.7, 2.5, 0.2), 0.08, 0.04, HUD.OURO, Forma.BRILHO)
	f.no(n, false)
	return n


func _abre(i: int) -> void:
	var n: Node3D = _cortinas[i]
	_cortinas[i] = null
	if n == null:
		return
	Som.toca("portal", -2.0, 1.2)
	Efeito.faisca(jogo, n.position + Vector3(0, 2, 0), Color(0.75, 0.5, 1.0), 50)
	var t: Tween = n.create_tween()
	t.tween_property(n, "scale", Vector3(1, 0.02, 1), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_callback(n.queue_free)


## Mantém o herói do lado de cá das cortinas fechadas.
func prende(p: Vector3) -> Vector3:
	if jogo.estado == "menu" or etapa in [CHEFE, COLETA, VOLTA, MISSAO, FEITA]:
		return p
	var z: float = -999.0
	if trav.ligada():
		z = trav.cortina()
	elif etapa <= CERCO:
		z = Chegada.cortina(0)
	elif etapa == SINOS:
		z = Chegada.cortina(1)
	elif etapa == CAPITAO:
		z = CAPITAES[Mundo.regiao][3]
	if p.z < z + 0.8 and p.z > z - 6.0:
		p.z = z + 0.8
		if _dica <= 0.0:
			_dica = 4.0
			jogo.hud.avisa(trav.dica() if trav.ligada() else {TRILHA: "Vença os inimigos para passar", CERCO: "Vença os inimigos para passar", SINOS: "Toque os sinos na ordem das luzes", CAPITAO: "Vença o capitão para passar"}[etapa], 2.4)
	return p


func _monta_gaiola() -> void:
	var c: Vector2 = Chegada.arena()
	var p: Vector3 = Mundo.no_chao(c.x + 4.5, c.y - 6.5)
	_gaiola = Node3D.new()
	_gaiola.position = p
	add_child(_gaiola)
	var f := Forma.new()
	f.cil(1.35, 1.35, 0.2, Vector3(0, 0.05, 0), Color(0.24, 0.17, 0.4), Vector3.ZERO, Forma.FOSCO, 16)
	f.cil(1.35, 1.1, 0.3, Vector3(0, 2.75, 0), Color(0.24, 0.17, 0.4), Vector3.ZERO, Forma.FOSCO, 16)
	f.cil(0.5, 0.0, 0.8, Vector3(0, 3.3, 0), Boneco.LATAO, Vector3.ZERO, Forma.METAL, 8)
	for k in 12:
		var a: float = TAU * k / 12.0
		f.cil(0.05, 0.05, 2.6, Vector3(cos(a) * 1.2, 1.4, sin(a) * 1.2), Color(0.75, 0.45, 1.0), Vector3.ZERO, Forma.BRILHO, 6)
	f.no(_gaiola)
	var b: Boneco = jogo.aldeoes[1]
	b.set_meta("preso", true)
	b.set_meta("giro", PI)
	b.position = p + Vector3(0, 0.12, 0)


func _solta_preso() -> void:
	var b: Boneco = jogo.aldeoes[1]
	Som.toca("quebra")
	Efeito.faisca(jogo, _gaiola.position + Vector3(0, 1.4, 0), Color(0.75, 0.5, 1.0), 50)
	_gaiola.queue_free()
	_gaiola = null
	b.set_meta("preso", false)
	etapa = SINOS
	premio(5, 0)
	_abre(0)
	jogo._atualiza_objetivo()
	jogo._grava()
	var n: String = b.get_meta("nome")
	var chefe: String = jogo.aldeoes[0].get_meta("nome")
	jogo.camera.foco = b
	jogo._fala([[n, ["", "Ufa! Aquelas Sombras queriam a receita da minha sopa. NUNCA contei!", "Grum preso! Você soltar Grum! Grum gostar de você MUITO.", "Bendita seja a sua coragem! Tapete com desconto para o resto da vida!", "BIP. Zeca-9 ficou preso por 4 horas. Zeca-9 contou 14.400 parafusos."][Mundo.regiao]],
		[n, ["", "A aldeia da Astrid fica logo ali, mas a Rainha trancou a passagem com os sinos de gelo.", "Casa ali na frente. Kira lá. Mas mulher má fechar caminho com pedra que canta.", "O oásis de Zahra está perto. Só que a passagem foi trancada com os gongos do sol.", "A praça está perto. A Rainha trancou a passagem com antenas musicais. Lógica: duvidosa."][Mundo.regiao]],
		["Tico", "Eles acendem um de cada vez. É só bater neles na mesma ordem das luzes!"]],
		func() -> void:
			Efeito.faisca(jogo, b.position + Vector3(0, 1, 0), HUD.OURO, 24)
			b.position = b.get_meta("lugar")
			b.set_meta("giro", b.get_meta("giro_casa"))
			jogo.hud.avisa("Encontre %s" % chefe, 2.5))


# ---- sinos

func _monta_sinos() -> void:
	var c: Vector2 = Chegada.sinos()
	var n: int = [0, 3, 4, 4, 5][Mundo.regiao]
	for i in n:
		var a: float = PI + PI * (i + 0.5) / (n + n % 2) # nunca um sino no meio da passagem
		var p: Vector3 = Mundo.no_chao(c.x + cos(a) * 5.2, c.y + sin(a) * 4.6)
		var s := Node3D.new()
		s.position = p
		add_child(s)
		var f := Forma.new()
		var pe: Color = [Color.WHITE, Color(0.45, 0.5, 0.66), Vale.OSSO, Color(0.8, 0.6, 0.36), Futuro.BRANCO][Mundo.regiao]
		f.cil(0.55, 0.42, 0.5, Vector3(0, 0.2, 0), pe, Vector3.ZERO, Forma.FOSCO, 10)
		for sx: float in [-1.0, 1.0]:
			f.osso(Vector3(sx * 0.42, 0.3, 0), Vector3(sx * 0.5, 2.2, 0), 0.08, 0.07, pe.darkened(0.15))
		f.osso(Vector3(-0.55, 2.2, 0), Vector3(0.55, 2.2, 0), 0.09, 0.09, pe.darkened(0.15))
		f.cil(0.36, 0.16, 0.6, Vector3(0, 1.65, 0), Boneco.LATAO, Vector3.ZERO, Forma.METAL, 14)
		f.anel(0.3, 0.42, Vector3(0, 1.38, 0), Boneco.LATAO, Vector3.ZERO, Forma.METAL)
		f.no(s)
		var l := MeshInstance3D.new()
		var q := SphereMesh.new()
		q.radius = 0.62
		q.height = 1.24
		q.radial_segments = 16
		q.rings = 8
		l.mesh = q
		l.position.y = 1.6
		l.material_override = Mundo.luz(FEIXE[Mundo.regiao] if Mundo.regiao != 1 else Neve.GELO, 1.6, 0.6)
		l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.visible = false
		s.add_child(l)
		s.set_meta("luz", l)
		s.set_meta("aceso", false)
		_sinos.append(s)
		jogo.mundo._cilindro(p.x, p.z, 0.5, 3.0)


## O próximo sino certo (para o robô de teste).
func sino_certo() -> Node3D:
	return _sinos[ORDEM[_sinos.size()][_certos]] if _certos < _sinos.size() else null


func _anima_sinos(dt: float) -> void:
	_espera_sino -= dt
	if etapa != SINOS:
		return
	var ordem: Array = ORDEM[_sinos.size()]
	var resta: int = ordem.size() - _certos
	_demo += dt
	var ciclo: float = resta * 0.6 + 1.3
	if _demo > ciclo:
		_demo = 0.0
	var k: int = int(_demo / 0.6)
	var toca: bool = fmod(_demo, 0.6) < dt and k < resta
	for i in _sinos.size():
		var s: Node3D = _sinos[i]
		var mostra: bool = k < resta and ordem[_certos + k] == i and fmod(_demo, 0.6) < 0.45
		(s.get_meta("luz") as Node3D).visible = s.get_meta("aceso") or mostra
		if toca and mostra and jogo.heroi.global_position.distance_to(s.position) < 14.0 and jogo.estado == "jogo":
			Som.toca("nucleo", -16.0, 0.9 + 0.12 * i)


func _toca_sino(s: Node3D) -> void:
	if _espera_sino > 0.0 or s.get_meta("aceso") or etapa != SINOS:
		return
	_espera_sino = 0.3
	_demo = 0.0
	var i: int = _sinos.find(s)
	var ordem: Array = ORDEM[_sinos.size()]
	Efeito.faisca(jogo, s.position + Vector3(0, 1.6, 0), HUD.OURO, 14)
	if ordem[_certos] == i:
		_certos += 1
		s.set_meta("aceso", true)
		Som.toca("selo", -3.0, 0.9 + 0.12 * _certos)
		if _certos == ordem.size():
			etapa = CHEFE
			premio(5, 0)
			_abre(1)
			for x in _sinos:
				(x.get_meta("luz") as Node3D).visible = true
			jogo.hud.avisa("A passagem abriu!", 3.0)
			jogo._atualiza_objetivo()
			jogo._grava()
	else:
		_certos = 0
		for x in _sinos:
			x.set_meta("aceso", false)
		Som.toca("escudo", -2.0, 0.6)
		jogo.hud.avisa("Fora de ordem! Veja as luzes de novo", 2.4)


# ---- as cinco coisas

func _monta_coisas() -> void:
	var lista: Array = COISAS[Mundo.regiao]
	for i in lista.size():
		if pegas & (1 << i):
			continue
		var p: Vector3 = _livre(lista[i][0], lista[i][1])
		var n := Node3D.new()
		var f := Forma.new()
		match Mundo.regiao:
			1:
				for k in 3:
					Boneco._pena(f, Vector3(0, 0.3, 0), (k - 1) * 24.0, 0.75, 0.2, Color(0.95, 0.98, 1.0))
				f.bola(0.09, Vector3(0, -0.1, 0), Neve.GELO, Vector3.ONE, Vector3.ZERO, Forma.BRILHO)
			2:
				f.bola(0.3, Vector3.ZERO, Color(1.0, 0.45, 0.12))
				for k in 8:
					var a: float = TAU * k / 8.0
					f.cil(0.08, 0.0, 0.22, Vector3(cos(a) * 0.36, 0, sin(a) * 0.36), Color(1.0, 0.8, 0.2), Vector3(sin(a) * 90, 0, -cos(a) * 90), Forma.BRILHO, 5)
				f.bola(0.12, Vector3(0.1, 0.33, 0), Color(0.3, 0.75, 0.25), Vector3(1.6, 0.4, 0.8))
			3:
				f.cil(0.3, 0.3, 0.08, Vector3.ZERO, Deserto.OURO, Vector3(90, 0, 0), Forma.METAL, 18)
				for k in 8:
					var a: float = TAU * k / 8.0
					f.osso(Vector3(cos(a) * 0.34, sin(a) * 0.34, 0), Vector3(cos(a) * 0.56, sin(a) * 0.56, 0), 0.07, 0.01, Deserto.OURO, Forma.BRILHO)
			_:
				f.cil(0.2, 0.2, 0.55, Vector3.ZERO, Futuro.BRANCO, Vector3.ZERO, Forma.METAL, 14)
				f.cil(0.215, 0.215, 0.2, Vector3.ZERO, Futuro.ROSA, Vector3.ZERO, Forma.BRILHO, 14)
				f.cil(0.08, 0.08, 0.1, Vector3(0, 0.32, 0), Futuro.CIANO, Vector3.ZERO, Forma.BRILHO, 10)
		f.no(n)
		var feixe := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.3
		c.bottom_radius = 0.3
		c.height = 22.0
		c.radial_segments = 10
		feixe.mesh = c
		feixe.position.y = 11.0
		feixe.material_override = Mundo.luz(FEIXE[Mundo.regiao], 1.0, 0.22)
		feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(feixe)
		n.position = p + Vector3(0, 1.35, 0)
		(n.get_child(0) as Node3D).scale = Vector3.ONE * 1.5
		n.set_meta("i", i)
		add_child(n)
		_coisas.append(n)
		if lista[i][2]:
			var ilha := Vector4(p.x, p.z, 9.0, 0) if Mundo.regiao != 4 else Vector4(0, 4, 9.6, 0)
			for k in 1 + Nivel.n / 2 if Mundo.regiao == 4 else 2 + (1 if Nivel.n > 0 else 0):
				bicho(Vector2(p.x + 1.8 - 1.8 * k, p.z + 1.5 - (k % 2)), ilha)


## Lugar livre de árvore, casa e pedra mais perto deste ponto.
func _livre(x: float, z: float) -> Vector3:
	for k in 60:
		var p := Vector2(x, z) + Vector2.from_angle(k * 2.4) * 0.42 * sqrt(float(k)) * 1.6
		var bom: bool = Mundo.regiao not in [4, 5] or Mundo.altura(p.x, p.y) > -5.0
		for o in jogo.mundo.obstaculos:
			bom = bom and p.distance_to(Vector2(o.x, o.y)) > o.z + 1.3
		if bom:
			return Mundo.no_chao(p.x, p.y)
	return Mundo.no_chao(x, z)


func faltam() -> int:
	return _coisas.size()


func _anima_coisas(dt: float) -> void:
	for n: Node3D in _coisas.duplicate():
		n.rotation.y += dt * 1.6
		if etapa != COLETA or jogo.estado != "jogo" or jogo.heroi.global_position.distance_to(n.global_position) > 1.9:
			continue
		_coisas.erase(n)
		pegas |= 1 << int(n.get_meta("i"))
		n.queue_free()
		Som.toca("caco")
		Efeito.faisca(jogo, n.global_position, FEIXE[Mundo.regiao], 24)
		jogo.heroi.cura(2)
		premio(3, 0)
		jogo.hud.avisa("%s  %d de %d" % [COISA[Mundo.regiao], TOTAL - _coisas.size(), TOTAL])
		if _coisas.is_empty():
			etapa = VOLTA
			Som.toca("missao")
			jogo._fala([["Tico", "Pegamos todas! Vamos voltar e entregar para %s." % jogo.aldeoes[0].get_meta("nome")]])
		jogo._atualiza_objetivo()
		jogo._grava()


## Conversa com o chefe da aldeia. Devolve true se a jornada cuidou dela.
func fala_chefe(b: Boneco) -> bool:
	if b != jogo.aldeoes[0] or etapa not in [CHEFE, COLETA, VOLTA] or not Chegada.tem():
		return false
	var n: String = b.get_meta("nome")
	var r: int = Mundo.regiao
	if etapa == CHEFE:
		var l: Array = [[],
			[["Você soltou o Ulfo! Então não é inimigo. Sou Astrid, chefe desta aldeia.", "A Rainha acordou um Gigante de Gelo. Só dá para chegar nele voando.", "Minha avó tinha as Asas do Vento, mas a nevasca espalhou as penas pelo campo.", "Traga as cinco Penas do Vento. Eu conserto as asas, e elas serão suas."], "Penas são leves, Sombras não. Procure as luzes brancas no campo, e cuidado com quem está perto delas!"],
			[["Você salvou o Grum. Aqui, quem salva um, salva todos. Sou Kira.", "Tem coisa muito errada no vale. Mas a única que pode ajudar é a Trovoada, e ela não confia em ninguém.", "Tricerátops brava só escuta quem traz Fruta-Sol, a preferida dela.", "Junte cinco Frutas-Sol na selva. Depois eu conto o resto."], "Frutinhas brilhantes na selva cheia de raptor. O que pode dar errado? Bzzt."],
			[["Habib já me contou tudo. Três vezes. Obrigada por salvar aquele falador.", "Sou Zahra. Eu guardava o Escudo do Sol, a única luz que as criaturas da Rainha temem.", "Ela o quebrou, e os cinco Raios Dourados caíram nas dunas.", "Traga os raios. Eu monto o escudo de novo, e ele vai brilhar no seu braço."], "Siga as luzes douradas nas dunas. E leve água. Muita água."],
			[["Você trouxe o Zeca! Ele faz a única sopa azul que presta! Eu sou a Íris, inventora.", "Tenho uma coisa INCRÍVEL para você, mas os drones roubaram as pilhas dela.", "São cinco Pilhas Estelares: aqui na praça, na ilha do meio e nas pedrinhas que flutuam.", "Traga as cinco e eu ligo a minha maior invenção!"], "Pilhas! Eu também uso. Quer dizer... usava, no século passado."]][r]
		var falas: Array = []
		for x: String in l[0]:
			falas.append([n, x])
		falas.append(["Tico", l[1]])
		jogo._fala(falas, func() -> void:
			etapa = COLETA
			pegas = 0
			_monta_coisas()
			Som.toca("missao")
			jogo._atualiza_objetivo()
			jogo.hud.avisa("Encontre: %d %s" % [TOTAL, DIAS[r]], 4.0)
			jogo._grava())
		return true
	if etapa == COLETA:
		jogo._fala([[n, "Ainda faltam %d. Siga as luzes que sobem para o céu, elas mostram o lugar." % _coisas.size()], ["Tico", "Quebre os vasos no caminho: tem Lasca do Tempo dentro. Com elas eu melhoro o seu equipamento na FORJA!"]])
		return true
	etapa = MISSAO # segue para a conversa da época, que entrega o poder
	return false


func _venceu_capitao(p: Vector3) -> void:
	etapa = FEITA
	capitao = null
	_abre(2)
	premio(15, 1)
	for i in 4:
		jogo._solta_coleta("lasca", p + Vector3(cos(i * 1.57), 0, sin(i * 1.57)) * 1.3)
	jogo._solta_coleta("coracao", p)
	jogo._solta_coleta("coracao", p + Vector3(0.8, 0, 0))
	Som.toca("vitoria", -2.0)
	jogo.hud.avisa("Capitão derrotado!  +1 Engrenagem Dourada", 3.5)
	jogo._atualiza_objetivo()
	jogo._grava()


# ------------------------------------------------------------------ vasos e baús

func _monta_vasos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + Mundo.regiao
	var f := Forma.new()
	var cor: Color = [Color(0.42, 0.26, 0.18), Color(0.34, 0.38, 0.45), Color(0.45, 0.37, 0.28), Color(0.48, 0.32, 0.2), Color(0.32, 0.35, 0.4), Color(0.28, 0.22, 0.34), Color(0.42, 0.36, 0.3)][Mundo.regiao]
	# ânforas antigas; no mar, meio caídas
	var antes := Vector2(0.05, 0.0)
	for q: Array in [[0.1, 0.08], [0.23, 0.3], [0.27, 0.48], [0.2, 0.68], [0.085, 0.8], [0.08, 0.95], [0.13, 1.0]]:
		f.cil(antes.x, q[0], float(q[1]) - antes.y, Vector3(0, (float(q[1]) + antes.y) * 0.5, 0), cor, Vector3.ZERO, Forma.CENA, 14)
		antes = Vector2(q[0], q[1])
	for sx: float in [-1.0, 1.0]:
		f.osso(Vector3(sx * 0.08, 0.92, 0), Vector3(sx * 0.21, 0.86, 0), 0.028, 0.028, cor, Forma.CENA)
		f.osso(Vector3(sx * 0.21, 0.86, 0), Vector3(sx * 0.21, 0.66, 0), 0.028, 0.024, cor, Forma.CENA)
	var malha: ArrayMesh = f.malha()
	var tenta: int = 0
	while _vasos.size() < (18 if Mundo.regiao in [0, 5] else 34) and tenta < 700:
		tenta += 1
		var c: Vector2 = Mundo.CAMINHO[rng.randi() % Mundo.CAMINHO.size()]
		if Mundo.regiao in [4, 5]:
			var q: Vector4 = Mundo.ilhas()[rng.randi() % Mundo.ilhas().size()]
			if q.z < 5.0:
				continue
			c = Vector2(q.x, q.y) + Vector2.from_angle(rng.randf() * TAU) * (q.z - 1.6)
		else:
			c += Vector2(rng.randf_range(2.8, 7.0) * (1.0 if rng.randf() < 0.5 else -1.0), rng.randf_range(-3.0, 3.0))
		var y: float = Mundo.altura(c.x, c.y)
		if y < 0.0 or (y > 14.0 and Mundo.regiao != 6) or c.distance_to(Mundo.CIRCULO) < Mundo.RAIO_CIRCULO + 2.0 or not Mundo.limite().grow(-3.0).has_point(c):
			continue
		if absf(Mundo.altura(c.x + 0.6, c.y) - y) > 0.35 or absf(Mundo.altura(c.x, c.y + 0.6) - y) > 0.35:
			continue
		var bom: bool = true
		for o in jogo.mundo.obstaculos:
			bom = bom and c.distance_to(Vector2(o.x, o.y)) > o.z + 0.6
		for v in _vasos:
			bom = bom and c.distance_to(Vector2(v.position.x, v.position.z)) > 1.0
		if not bom:
			continue
		var n := MeshInstance3D.new()
		n.mesh = malha
		n.position = Vector3(c.x, y, c.y)
		if Mundo.regiao == 6:
			n.rotation = Vector3(rng.randf_range(0.1, 1.2), rng.randf() * TAU, 0)
			n.position.y += 0.06
		n.visibility_range_end = 45.0
		add_child(n)
		_vasos.append(n)


func _quebra(n: Node3D) -> void:
	_vasos.erase(n)
	Som.toca("quebra", -6.0, randf_range(1.2, 1.5))
	Efeito.faisca(jogo, n.position + Vector3(0, 0.4, 0), Color(1.0, 0.8, 0.5), 12)
	jogo._solta_coleta("lasca", n.position)
	if randf() < 0.5:
		jogo._solta_coleta("lasca", n.position + Vector3(0.5, 0, 0.3))
	elif jogo.heroi.vida < jogo.heroi.vida_max():
		jogo._solta_coleta("coracao", n.position + Vector3(0.5, 0, 0.3))
	n.queue_free()


func _monta_baus() -> void:
	var ja: int = int(Save.le("baus", 0))
	var lista: Array = BAUS[Mundo.regiao] + ((BAUS_LONGE if Mundo.regiao != 4 else BAUS_ILHAS) if Chegada.tem() else [])
	for i in lista.size():
		var bit: int = Mundo.regiao * 3 + i if i < 3 else 21 + (Mundo.regiao - 1) * 2 + i - 3
		var q: Array = lista[i]
		var x: float = q[0]
		if absf(x) > 90.0: # ao lado do cerco
			x = Chegada.eixo(q[1]) + 9.0 * signf(x)
		var n := Node3D.new()
		n.position = _livre(x, q[1])
		var f := Forma.new()
		var mad := Color(0.45, 0.26, 0.15) if Mundo.regiao != 6 else Color(0.2, 0.16, 0.12)
		f.caixa(Vector3(1.1, 0.55, 0.72), Vector3(0, 0.28, 0), mad, Vector3.ZERO, 0.05)
		for sx: float in [-0.42, 0.42]:
			f.caixa(Vector3(0.1, 0.6, 0.78), Vector3(sx, 0.29, 0), Boneco.LATAO, Vector3.ZERO, 0.02, Forma.METAL)
		f.no(n)
		var tampa := Node3D.new()
		tampa.position = Vector3(0, 0.55, 0.36)
		n.add_child(tampa)
		f = Forma.new()
		f.cil(0.36, 0.36, 1.1, Vector3(0, 0, -0.36), mad.lightened(0.08), Vector3(0, 0, 90), Forma.FOSCO, 14)
		for sx: float in [-0.42, 0.42]:
			f.cil(0.39, 0.39, 0.1, Vector3(sx, 0, -0.36), Boneco.LATAO, Vector3(0, 0, 90), Forma.METAL, 14)
		f.bola(0.1, Vector3(0, 0, -0.76), Color(0.4, 0.9, 1.0), Vector3(1, 1.2, 0.6), Vector3.ZERO, Forma.BRILHO)
		f.no(tampa)
		add_child(n)
		var eixo: float = Chegada.eixo(n.position.z)
		n.rotation_degrees.y = 180.0 if absf(n.position.x - eixo) < 3.0 else 90.0 if n.position.x > eixo else -90.0
		n.set_meta("bit", bit)
		n.set_meta("nome", "baú")
		n.set_meta("acao", "ABRIR")
		n.set_meta("tampa", tampa)
		if ja & (1 << bit):
			tampa.rotation.x = 1.9
		else:
			_baus.append(n)


func _abre_bau(n: Node3D) -> void:
	_baus.erase(n)
	Save.grava("baus", int(Save.le("baus", 0)) | (1 << int(n.get_meta("bit"))))
	premio(12, 1)
	Som.toca("missao")
	var t: Tween = n.create_tween()
	t.tween_property(n.get_meta("tampa") as Node3D, "rotation:x", 1.9, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Efeito.faisca(jogo, n.position + Vector3(0, 0.8, 0), HUD.OURO, 40)
	jogo.hud.avisa("+1 Engrenagem Dourada   +12 Lascas do Tempo", 3.2)


# ------------------------------------------------------------------ golpes do herói

## Golpe do herói acerta vasos e sinos. Devolve true se acertou alguma coisa.
func bate(de: Vector3, dir: Vector3, alcance: float, cos_min: float) -> bool:
	var acertou: bool = false
	for v: Node3D in _vasos.duplicate():
		if _pega(v.position + Vector3(0, 0.4, 0), de, dir, alcance + 0.3, cos_min):
			_quebra(v)
			acertou = true
	var perto: Node3D = null
	for s in _sinos:
		if _pega(s.position + Vector3(0, 0.8, 0), de, dir, alcance + 0.5, cos_min) and (perto == null or s.position.distance_to(de) < perto.position.distance_to(de)):
			perto = s
	if perto != null:
		_toca_sino(perto)
		return true
	if trav != null and trav.bate(de, dir, alcance, cos_min):
		return true
	return acertou


func _pega(p: Vector3, de: Vector3, dir: Vector3, alcance: float, cos_min: float) -> bool:
	var d: Vector3 = p - de
	if absf(d.y) > 2.4:
		return false
	d.y = 0.0
	return d.length() < alcance and (cos_min <= -1.0 or d.length() < 0.8 or dir.dot(d.normalized()) > cos_min)


# ------------------------------------------------------------------ cada quadro

func anima(dt: float) -> void:
	_dica -= dt
	var h: Heroi = jogo.heroi
	if jogo.estado == "jogo" and h.vida > 0 and h.montaria == null:
		for b in _baus:
			if h.global_position.distance_to(b.position) < 2.2:
				jogo.perto_de = b
				if Controle.usou("falar"):
					jogo.perto_de = null
					_abre_bau(b)
					break
	if not Chegada.tem():
		return
	_anima_coisas(dt)
	if not _sinos.is_empty():
		_anima_sinos(dt)
	if jogo.estado != "jogo" or h.vida <= 0:
		return
	if trav.ligada():
		return trav.anima(dt)
	var c: Vector2 = Chegada.arena()
	match etapa:
		TRILHA:
			if h.global_position.z < c.y + 10.0:
				etapa = CERCO
				jogo._atualiza_objetivo()
				jogo._grava()
		CERCO:
			if h.global_position.z < c.y + 9.0 and _vivos_no_cerco() == 0:
				_pausa -= dt
				if _pausa <= 0.0:
					_pausa = 1.2
					if _onda < (2 if Nivel.n == 0 else 3):
						_chama_onda()
					else:
						_solta_preso()
		MISSAO:
			if jogo.fase == fase_capitao(Mundo.regiao):
				etapa = CAPITAO
				_chama_capitao()
				jogo._grava()
				jogo._atualiza_objetivo()
				jogo._fala([["Rainha Sem Hora", ["", "Asas e runas? Que gracinha. Capitão Geada, não deixe ninguém passar.", "Fizeram amizade com o lagarto de chifres? Capitão Garra, acabe com a festa.", "Acharam que era só abrir a porta? Capitão das Areias, enterre quem passar.", "Três núcleos ligados? Capitão Cromo, desligue o herói."][Mundo.regiao]],
					["Tico", "Um CAPITÃO! Quando ele saltar, PULE a onda. Ele cansa depois do salto: é a hora de atacar!"]])


func _vivos_no_cerco() -> int:
	var c: Vector2 = Chegada.arena()
	var n: int = 0
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva() and s.extra and absf(s.ilha.y - c.y) < 0.5:
			n += 1
	return n


func objetivo() -> String:
	if trav != null and trav.ligada():
		return trav.objetivo()
	var r: int = Mundo.regiao
	match etapa:
		TRILHA:
			return ["", "Siga a trilha e pule o abismo", "Siga a trilha e pule a lava", "Siga a trilha e pule a areia funda", "Pule de ilha em ilha"][r]
		CERCO:
			return "Vença a emboscada e solte %s" % jogo.aldeoes[1].get_meta("nome")
		SINOS:
			return "Toque os %s na ordem das luzes" % ["", "sinos de gelo", "sinos de osso", "gongos do sol", "sinos eletrônicos"][r]
		CHEFE:
			return "Fale com %s" % jogo.aldeoes[0].get_meta("nome")
		COLETA:
			return "Junte %s  (%d de %d)" % [DIAS[r], TOTAL - _coisas.size(), TOTAL]
		VOLTA:
			return "Leve tudo para %s" % jogo.aldeoes[0].get_meta("nome")
		CAPITAO:
			return "Vença o %s" % Capitao.NOMES[r]
	return ""


func meta() -> Vector3:
	if trav != null and trav.ligada():
		return trav.meta()
	match etapa:
		TRILHA, CERCO:
			var c: Vector2 = Chegada.arena()
			return Vector3(c.x, 1, c.y)
		SINOS:
			var c: Vector2 = Chegada.sinos()
			return Vector3(c.x, 1, c.y)
		CHEFE, VOLTA:
			return jogo.aldeoes[0].position
		COLETA:
			var m := Vector3.INF
			for n in _coisas:
				if m == Vector3.INF or n.position.distance_to(jogo.heroi.global_position) < m.distance_to(jogo.heroi.global_position):
					m = n.position
			return m
		CAPITAO:
			return capitao.global_position if is_instance_valid(capitao) else Vector3.INF
	return Vector3.INF
