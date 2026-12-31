class_name Abismo
extends Node3D
## O Mar Sombrio em ação: seis partes seguidas, cada uma com seus bichos, sua tarefa e um portão no fim.
## Também cuida do ar, dos respiros e da escuridão, que aumenta conforme desce.

enum { RECIFE, ALGAS, NAVIOS, CIDADE, FOSSA, KRAKEN, FEITO } # fica gravado: só acrescentar no fim
const NOMES: Array[String] = ["RECIFE MORTO", "FLORESTA DE ALGAS", "CEMITÉRIO DE NAVIOS", "CIDADE SUBMERSA", "A FOSSA", "COVIL DO KRAKEN"]
## Quem vive em cada parte: [tipo, afastado do meio, z, raio, grande]. l = Demônio do Mar, c = Patas de Tesoura, a = Mergulhador Zumbi, h = Mergulhador Zumbi com arpão
const BICHOS: Array = [
	[["l", -4, 16, 11, false], ["l", 5, 9, 11, false], ["c", 0, -8, 11, false], ["l", -6, -20, 12, false], ["l", 6, -24, 12, false], ["c", -3, -38, 10, true], ["l", 5, -40, 10, false]],
	[["l", -9, -72, 9, false], ["l", -5, -78, 9, false], ["l", 9, -90, 10, false], ["c", 5, -96, 10, false], ["l", -8, -112, 10, true], ["l", -3, -118, 10, false], ["l", 4, -108, 10, false]],
	[["a", -4, -146, 11, false], ["h", 6, -152, 12, false], ["a", 5, -164, 12, false], ["a", -8, -174, 12, false], ["h", 0, -182, 13, false], ["c", -6, -190, 12, true], ["a", 3, -200, 11, true]],
	[["a", 3, -229, 11, false], ["h", -4, -236, 12, false], ["l", 14, -246, 11, false], ["l", 18, -252, 11, false], ["c", -16, -250, 11, false], ["h", -14, -264, 12, false], ["a", 13, -270, 12, true], ["l", 0, -262, 12, false]],
	[["l", -2, -304, 8, false], ["l", 3, -311, 9, false], ["l", 0, -320, 9, true]],
	[]]
## Coisas para ligar: [afastado do meio, z]
const PONTOS: Array = [[], [[-8, -76], [9, -94], [-5, -114]], [[2, -202]], [[-12, -238], [14, -258], [-6, -274]], [], []]
const ACAO: Array[String] = ["", "ACENDER", "TOCAR", "GIRAR", "", ""]
const COISA: Array[String] = ["", "farol", "sino do naufrágio", "comporta", "", ""]
const MEDUSAS: Array = [[4, -58, 3.0], [-7, -66, 4.5], [2, -84, 2.6], [-3, -100, 5.0], [7, -116, 3.0], [-2, -126, 3.6], [-10, -156, 6.0], [9, -172, 5.0], [6, -242, 5.5], [-9, -256, 4.5], [4, -302, 3.5], [-3, -312, 5.0], [2, -326, 3.0], [-4, -334, 4.6]]
const ARMADILHAS: Array = [[-7, -244, 4], [8, -276, 5], [-6, -306, 4], [6, -322, 4], [-6, -336, 5]] # braços soltos do Kraken: afastado, z, distância que acorda
const AR_DURA: Array[float] = [85.0, 70.0, 58.0]

static var disse_casca: bool = false
static var _vistos: Array[String] = []
var jogo: Jogo
var etapa: int = RECIFE
var ar: float = 1.0
var _pontos: Array[Node3D] = []
var _ligados: int = 0
var _guardas: Array[Sombra] = []
var _portoes: Array[Node3D] = []
var _onda: int = 0 # ondas que ainda vêm depois do sino
var _esperando: bool = false # apareceu gente nova: precisa vencer antes de seguir
var _dica: float = 0.0
var _afoga: float = 0.0
var _n: int = 0
var _bracos: Array = []
var _capitao: Capitao
var _lanterna := OmniLight3D.new()
var _bolhas: CPUParticles3D
var _entrou: bool = false
var _avisou_ar: bool = false


func monta() -> void:
	if etapa >= FEITO: # voltou para jogar de novo
		etapa = RECIFE
	for i in 5:
		_portoes.append(_portao(i) if i >= etapa else null)
	for q: Array in MEDUSAS:
		var x: float = Abissal.eixo(q[1]) + float(q[0])
		AguaViva.nasce(jogo, Mundo.no_chao(x, q[1]) + Vector3(0, float(q[2]), 0), 1.0 + 0.25 * sin(float(q[1])))
	for q: Array in ARMADILHAS:
		var b := Tentaculo.new()
		b.jogo = jogo
		b.base = Mundo.no_chao(Abissal.eixo(q[1]) + float(q[0]), q[1])
		b.frente_dele = Vector3(-signf(q[0]), 0, 0.3).normalized()
		add_child(b)
		_bracos.append([b, float(q[2]) + 5.0, 0.0])
	_lanterna.light_color = Color(1.0, 0.86, 0.66)
	_lanterna.omni_range = 19.0
	_lanterna.omni_attenuation = 1.1
	_lanterna.light_energy = 2.8
	add_child(_lanterna)
	_bolhas = Abissal.bolhas(5, 1.8, 1.7, 0.045)
	_bolhas.emission_sphere_radius = 0.06
	add_child(_bolhas)
	_comeca_parte(false)
	var k := Kraken.new()
	k.jogo = jogo
	k.indice = 90
	k.position = Mundo.no_chao(Abissal.COVIL.x, Abissal.COVIL.y + 5.0)
	jogo.add_child(k)
	jogo.sombras.append(k)
	jogo.chefe = k
	_escurece(1.0)


func inicio() -> Vector3:
	var z: float = Abissal.COMECO[mini(etapa, KRAKEN)]
	return Mundo.no_chao(Abissal.eixo(z), z) + Vector3(0, 0.3, 0)


# ------------------------------------------------------------------ partes

func _comeca_parte(festa: bool) -> void:
	_ligados = 0
	_onda = 0
	_esperando = false
	_guardas.clear()
	if etapa > FOSSA:
		return
	for q: Array in BICHOS[etapa]:
		bicho(q[0], Vector2(Abissal.eixo(q[2]) + float(q[1]), q[2]), Vector4(Abissal.eixo(q[2]) + float(q[1]) * 0.5, q[2], float(q[3]) + 3.0, 0), q[4])
	for i in (PONTOS[etapa] as Array).size():
		_ponto(i)
	if etapa == FOSSA:
		_capitao = Capitao.new()
		_capitao.jogo = jogo
		_capitao.ilha = Vector4(Abissal.eixo(-334.0), -334.0, 9.5, 0)
		_capitao.indice = 60
		_capitao.voz = "afogado"
		_capitao.position = Mundo.no_chao(Abissal.eixo(-336.0), -336.0)
		_capitao.rotation.y = PI
		jogo.add_child(_capitao)
		jogo.sombras.append(_capitao)
		_guardas.append(_capitao)
	if festa:
		jogo.hud.avisa(NOMES[etapa], 3.0)


func bicho(tipo: String, p: Vector2, onde: Vector4, grande: bool) -> Sombra:
	var s: Sombra
	match tipo:
		"l":
			s = Lanterneiro.new()
			s.vida = 6 if grande else 3
			s.tamanho = 1.5 if grande else 1.0
		"c":
			s = Couracado.new()
			s.vida = 9 if grande else 6
			s.tamanho = 1.45 if grande else 1.0
		_:
			s = Sombra.new()
			s.traje = "afogado"
			s.voz = "afogado"
			s.gelo = tipo == "h"
			s.corrida = 2.9
			s.vida = 8 if grande else 5
			s.tamanho = 1.4 if grande else 1.1
	s.jogo = jogo
	s.extra = true
	s.indice = 100 + _n
	_n += 1
	s.ilha = onde
	s.position = Mundo.no_chao(p.x, p.y)
	s.rotation.y = PI
	jogo.add_child(s)
	jogo.sombras.append(s)
	_guardas.append(s)
	return s


func _onda_em(p: Vector2, tipos: Array) -> void:
	_esperando = true
	Som.toca("afogado", -2.0, 0.7)
	for i in tipos.size():
		var a: float = TAU * i / tipos.size() + 0.7
		var q: Vector2 = p + Vector2.from_angle(a) * 6.0
		var lado: float = Abissal.largura(q.y) - 1.5
		q.x = clampf(q.x, Abissal.eixo(q.y) - lado, Abissal.eixo(q.y) + lado)
		var s: Sombra = bicho(tipos[i], q, Vector4(p.x, p.y, 14.0, 0), i == 0 and _onda == 0)
		Efeito.poeira(jogo, s.position, 14, 2.6)
		s._muda("nota")


func reforco(p: Vector3) -> void:
	jogo.hud.avisa("O mar mandou reforços!", 2.0)
	for sx: float in [-1.0, 1.0] if Nivel.n < 2 else [-1.0, 0.0, 1.0]:
		var s: Sombra = bicho("l", Vector2(p.x + sx * 8.0, p.z), Vector4(p.x, p.z, 17.0, 0), false)
		s._muda("nota")


func vivos() -> int:
	var n: int = 0
	for s in _guardas:
		if is_instance_valid(s) and s.viva():
			n += 1
	return n


func mais_perto() -> Sombra:
	var m: Sombra = null
	for s in _guardas:
		if is_instance_valid(s) and s.viva() and (m == null or s.global_position.distance_to(jogo.heroi.global_position) < m.global_position.distance_to(jogo.heroi.global_position)):
			m = s
	return m


func faltam() -> int:
	return (PONTOS[etapa] as Array).size() - _ligados if etapa < KRAKEN else 0


## Um guarda caiu.
func sumiu(s: Sombra) -> void:
	jogo._solta_coleta("lasca", s.global_position)
	jogo._solta_coleta("lasca", s.global_position + Vector3(0.7, 0, 0.2))
	if s.tamanho > 1.2 or Nivel.solta_coracao(jogo.heroi):
		jogo._solta_coleta("coracao", s.global_position + Vector3(-0.6, 0, 0.4))
	if s is Capitao:
		_capitao = null
		jogo.jornada.premio(18, 1)
		Som.toca("vitoria", -2.0)
	_confere()


func _confere() -> void:
	jogo._atualiza_objetivo()
	if etapa >= KRAKEN or vivos() > 0:
		return
	if _onda > 0:
		_onda -= 1
		jogo.hud.avisa("Ainda vem mais!", 1.8)
		var p: Vector3 = _pontos[-1].position
		_onda_em(Vector2(p.x, p.z), ["a", "h", "a"] if Nivel.n == 0 else ["a", "h", "a", "h"])
		return
	_esperando = false
	if faltam() > 0:
		return
	_abre(etapa)
	etapa += 1
	jogo.jornada.premio(8, 0)
	jogo.heroi.cura(4)
	_comeca_parte(false)
	jogo._atualiza_objetivo()
	jogo._grava()


# ------------------------------------------------------------------ faróis, sino e comportas

func _ponto(i: int) -> void:
	var q: Array = PONTOS[etapa][i]
	var n := Node3D.new()
	add_child(n)
	n.position = Mundo.no_chao(Abissal.eixo(q[1]) + float(q[0]), q[1])
	n.set_meta("acao", ACAO[etapa])
	n.set_meta("nome", COISA[etapa])
	n.set_meta("parte", etapa)
	n.set_meta("feito", false)
	var ferro := Color(0.2, 0.19, 0.18)
	var f := Forma.new()
	var mexe := Node3D.new()
	mexe.name = "Mexe"
	n.add_child(mexe)
	match etapa:
		ALGAS: # farol de mergulho antigo
			f.cil(0.55, 0.42, 0.5, Vector3(0, 0.2, 0), Color(0.3, 0.32, 0.3), Vector3.ZERO, Forma.CENA, 10)
			f.cil(0.13, 0.1, 2.3, Vector3(0, 1.5, 0), ferro, Vector3.ZERO, Forma.METAL, 8)
			for k in 4:
				var a: float = k * PI * 0.5
				f.osso(Vector3(cos(a) * 0.3, 2.6, sin(a) * 0.3), Vector3(cos(a) * 0.3, 3.35, sin(a) * 0.3), 0.03, 0.03, ferro, Forma.METAL)
			f.cil(0.36, 0.36, 0.09, Vector3(0, 2.6, 0), ferro, Vector3.ZERO, Forma.METAL, 12)
			f.cil(0.42, 0.06, 0.32, Vector3(0, 3.5, 0), ferro, Vector3.ZERO, Forma.METAL, 12)
			f.no(n)
			f = Forma.new()
			f.bola(0.21, Vector3(0, 2.95, 0), Color(0.12, 0.13, 0.12), Vector3(1, 1.25, 1))
			f.no(mexe)
		NAVIOS: # sino num arco de madeira
			for sx: float in [-1.0, 1.0]:
				f.osso(Vector3(sx * 1.35, 0, 0), Vector3(sx * 1.1, 3.7, 0), 0.17, 0.13, Color(0.2, 0.15, 0.11), Forma.CENA)
			f.osso(Vector3(-1.5, 3.6, 0), Vector3(1.5, 3.75, 0), 0.15, 0.15, Color(0.2, 0.15, 0.11), Forma.CENA)
			f.no(n)
			mexe.position = Vector3(0, 3.6, 0)
			f = Forma.new()
			var br := Color(0.3, 0.25, 0.14)
			f.cil(0.72, 0.6, 0.2, Vector3(0, -1.55, 0), br, Vector3.ZERO, Forma.METAL, 20)
			f.cil(0.6, 0.42, 0.75, Vector3(0, -1.1, 0), br, Vector3.ZERO, Forma.METAL, 20)
			f.cil(0.42, 0.16, 0.3, Vector3(0, -0.6, 0), br, Vector3.ZERO, Forma.METAL, 20)
			f.anel(0.08, 0.17, Vector3(0, -0.36, 0), ferro, Vector3(90, 0, 0), Forma.METAL)
			f.osso(Vector3(0, -1.0, 0), Vector3(0, -1.85, 0), 0.05, 0.12, ferro, Forma.METAL)
			f.no(mexe)
		CIDADE: # roda da comporta numa coluna baixa
			f.caixa(Vector3(1.2, 1.5, 1.0), Vector3(0, 0.6, 0.25), Color(0.32, 0.36, 0.34), Vector3.ZERO, 0.12, Forma.CENA)
			f.cil(0.12, 0.12, 0.7, Vector3(0, 1.35, 0.7), ferro, Vector3(90, 0, 0), Forma.METAL, 8)
			f.no(n)
			mexe.position = Vector3(0, 1.35, 1.05)
			f = Forma.new()
			f.anel(0.56, 0.7, Vector3.ZERO, Color(0.33, 0.2, 0.13), Vector3(90, 0, 0), Forma.METAL)
			for k in 3:
				var a: float = k * PI / 3.0
				f.osso(Vector3(cos(a), sin(a), 0) * 0.64, Vector3(cos(a), sin(a), 0) * -0.64, 0.05, 0.05, Color(0.33, 0.2, 0.13), Forma.METAL)
			f.no(mexe)
	Multi.halo(n, Vector3(0, 2.95 if etapa == ALGAS else 1.9, 0), 1.5, Color(1.0, 0.7, 0.3), 0.35).name = "Halo"
	jogo.mundo._cilindro(n.position.x, n.position.z, 0.7 if etapa != NAVIOS else 0.4, 2.2)
	_pontos.append(n)


func proximo() -> Node3D:
	var m: Node3D = null
	for n in _pontos:
		if n.get_meta("parte") == etapa and not n.get_meta("feito") and (m == null or n.position.distance_to(jogo.heroi.global_position) < m.position.distance_to(jogo.heroi.global_position)):
			m = n
	return m


func _perto_dele(n: Node3D) -> bool: # guarda por perto não deixa mexer
	for s in _guardas:
		if is_instance_valid(s) and s.viva() and s.global_position.distance_to(n.position) < 15.0:
			return true
	return false


func _usa(n: Node3D) -> void:
	n.set_meta("feito", true)
	_ligados += 1
	var mexe := n.get_node("Mexe") as Node3D
	var halo := n.get_node("Halo") as Node3D
	var p := Vector2(n.position.x, n.position.z)
	jogo.heroi.olha(n.position - jogo.heroi.global_position)
	match etapa:
		ALGAS:
			Som.toca("sol", -2.0, 0.7)
			var f := Forma.new()
			f.bola(0.23, Vector3(0, 2.95, 0), Color(1.0, 0.75, 0.35), Vector3(1, 1.25, 1), Vector3.ZERO, Forma.BRILHO)
			f.no(n, false)
			halo.scale = Vector3.ONE * 6.5
			jogo.mundo._fogos.append(n.position + Vector3(0, 3.0, 0))
			if _ligados < 3:
				_onda_em(p, ["l", "l"] if Nivel.n == 0 else ["l", "l", "l"])
		NAVIOS:
			Som.toca("sino_fundo", 3.0)
			jogo.camera.treme(0.4)
			var t: Tween = create_tween()
			for k in 7:
				t.tween_property(mexe, "rotation:z", 0.5 * (1.0 if k % 2 == 0 else -1.0) * (1.0 - k / 7.0), 0.5).set_trans(Tween.TRANS_SINE)
			t.tween_property(mexe, "rotation:z", 0.0, 0.4)
			halo.queue_free()
			_onda = 1
			jogo.hud.avisa("O sino acordou os mergulhadores zumbis!", 2.4)
			_onda_em(p, ["a", "a", "h"] if Nivel.n == 0 else ["a", "a", "h", "a"])
		CIDADE:
			Som.toca("quebra", -4.0, 0.6)
			create_tween().tween_property(mexe, "rotation:z", TAU * 2.0, 2.2).set_trans(Tween.TRANS_CUBIC)
			jogo.camera.treme(0.25)
			halo.queue_free()
			if _ligados < 3:
				_onda_em(p, [["h", "c"], ["a", "l", "l"]][_ligados - 1])
	Efeito.faisca(jogo, n.position + Vector3(0, 2.0, 0), Color(1.0, 0.75, 0.4), 26)
	if _ligados < (PONTOS[etapa] as Array).size() or _esperando:
		jogo.hud.avisa("%s  %d de %d" % [COISA[etapa].capitalize(), _ligados, (PONTOS[etapa] as Array).size()], 2.0)
	jogo.perto_de = null
	_confere()


# ------------------------------------------------------------------ portões

func _portao(i: int) -> Node3D:
	var z: float = Abissal.PORTOES[i]
	var x: float = Abissal.eixo(z)
	var l: float = Abissal.largura(z) + 4.0
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(x, Abissal.base(z) - 1.5, z)
	var ferro := Color(0.17, 0.16, 0.15)
	var f := Forma.new()
	var k: float = -l
	while k <= l:
		f.osso(Vector3(k, 0, 0), Vector3(k, 13.5 + 1.2 * sin(k * 2.0), 0), 0.17, 0.13, ferro, Forma.METAL)
		f.cil(0.22, 0.0, 0.8, Vector3(k, 13.9 + 1.2 * sin(k * 2.0), 0), ferro, Vector3.ZERO, Forma.METAL, 6)
		k += 1.15
	for y: float in [2.4, 6.6, 11.0]:
		f.caixa(Vector3(l * 2.0, 0.5, 0.42), Vector3(0, y, 0), ferro, Vector3.ZERO, 0.06, Forma.METAL)
	for q in 5: # correntes atravessadas
		var a := Vector3(-l + q * l * 0.42, 1.0 + 2.0 * (q % 3), 0.3)
		var b := Vector3(-l * 0.4 + q * l * 0.36, 11.5 - 1.7 * (q % 3), 0.3)
		for e in 22:
			f.anel(0.11, 0.2, a.lerp(b, e / 21.0) - Vector3(0, sin(PI * e / 21.0) * 0.9, 0), Color(0.24, 0.16, 0.11), Vector3(90 if e % 2 == 0 else 0, 35, 40), Forma.METAL)
	f.no(n)
	f = Forma.new() # o selo da Rainha
	f.anel(0.9, 1.2, Vector3(0, 6.6, 0.4), Boneco.LATAO.darkened(0.4), Vector3(90, 0, 0), Forma.METAL)
	f.osso(Vector3(0, 6.6, 0.45), Vector3(0, 7.4, 0.45), 0.07, 0.03, Color(0.55, 0.3, 0.9), Forma.BRILHO)
	f.osso(Vector3(0, 6.6, 0.45), Vector3(0.5, 6.3, 0.45), 0.07, 0.03, Color(0.55, 0.3, 0.9), Forma.BRILHO)
	f.no(n, false)
	Multi.halo(n, Vector3(0, 6.6, 0.6), 4.0, Color(0.5, 0.25, 0.9), 0.35)
	var mur: ShaderMaterial = Abissal.pedra(Vector3(0.36, 0.4, 0.4), 0.22)
	for sx: float in [-1.0, 1.0]: # torres dos lados ficam mesmo com o portão aberto
		var h: float = 13.0
		var t := Node3D.new()
		add_child(t)
		t.position = n.position + Vector3(sx * (l + 0.6), 0, 0)
		var g := Forma.new()
		g.caixa(Vector3(3.2, h, 3.4), Vector3(0, h * 0.5, 0), Color.WHITE, Vector3(0, 0, sx * 1.5), 0.2)
		g.caixa(Vector3(3.9, 1.0, 4.1), Vector3(0, h + 0.3, 0), Color.WHITE, Vector3(0, 0, sx * 1.5), 0.15)
		g.caixa(Vector3(4.2, 1.4, 4.4), Vector3(0, 0.9, 0), Color.WHITE, Vector3.ZERO, 0.2)
		g.no(t).material_override = mur
	return n


func _abre(i: int) -> void:
	var n: Node3D = _portoes[i]
	_portoes[i] = null
	Som.toca("portao", 2.0)
	jogo.camera.treme(0.35)
	jogo.hud.avisa("O portão abriu", 2.4)
	var t: Tween = create_tween()
	t.tween_property(n, "position:y", n.position.y - 16.0, 3.2).set_trans(Tween.TRANS_SINE)
	t.tween_callback(n.queue_free)


## O portão fechado segura quem tenta passar.
func prende(p: Vector3) -> Vector3:
	if etapa < KRAKEN and _portoes[etapa] != null and p.z < Abissal.PORTOES[etapa] + 0.9:
		p.z = Abissal.PORTOES[etapa] + 0.9
		if _dica <= 0.0:
			_dica = 4.0
			jogo.hud.avisa("Vença todos para abrir o portão" if faltam() == 0 or etapa == NAVIOS and vivos() > 0 else "Falta %s" % COISA[etapa], 2.4)
	return p


# ------------------------------------------------------------------ objetivo

func objetivo() -> String:
	var n: int = vivos()
	if n > 0 and (_esperando or faltam() == 0) and etapa not in [FOSSA, KRAKEN]:
		return "Vença as criaturas  (faltam %d)" % n
	match etapa:
		ALGAS:
			return "Acenda os faróis na floresta  (%d de 3)" % _ligados
		NAVIOS:
			return "Abra caminho e toque o sino do naufrágio"
		CIDADE:
			return "Gire as rodas das comportas  (%d de 3)" % _ligados
		FOSSA:
			return "Desça a fossa e vença o Almirante Zumbi"
		KRAKEN:
			return "Entre no covil e enfrente o Kraken"
		FEITO:
			return "Entre no portal do covil"
	return ""


func meta() -> Vector3:
	if etapa == FEITO:
		for ir: String in ["torre", "volta"]:
			if jogo.mundo.portal(ir) != null:
				return jogo.mundo.portal(ir).position
		return Vector3.INF
	if etapa == KRAKEN:
		return Mundo.no_chao(Abissal.ARENA.x, Abissal.ARENA.y)
	if faltam() > 0 and not _esperando and proximo() != null:
		return proximo().position
	var s: Sombra = mais_perto()
	return s.global_position if s != null else Vector3.INF


# ------------------------------------------------------------------ cada quadro

func _avisa(texto: String) -> void:
	if _dica <= 0.0:
		_dica = 5.0
		jogo.hud.avisa(texto, 2.4)


## Quanto mais fundo, mais escuro.
func _escurece(k: float) -> void:
	var p: Vector3 = jogo.heroi.global_position if jogo.heroi != null else Vector3(0, 30, 40)
	var raso: float = smoothstep(4.0, 30.0, p.y)
	var mata: float = smoothstep(-50.0, -70.0, p.z) * smoothstep(-134.0, -118.0, p.z)
	raso *= 1.0 - 0.45 * mata
	var e: Environment = jogo.mundo.ambiente
	var cor: Color = Color(0.014, 0.08, 0.115).lerp(Color(0.03, 0.2, 0.26), raso)
	var tinta: float = clampf((jogo.chefe as Kraken)._tinta, 0.0, 1.0) if is_instance_valid(jogo.chefe) and jogo.chefe is Kraken else 0.0
	cor = cor.lerp(Color(0.008, 0.006, 0.014), tinta * 0.85)
	e.fog_light_color = e.fog_light_color.lerp(cor, k)
	e.fog_density = lerpf(e.fog_density, lerpf(0.032, 0.026, raso) + 0.012 * mata + 0.06 * tinta, k)
	e.ambient_light_energy = lerpf(e.ambient_light_energy, lerpf(1.15, 1.1, raso), k)
	jogo.mundo._ceu.set_shader_parameter("alto", e.fog_light_color.lerp(Color(0.08, 0.42, 0.5), 0.15 + 0.45 * raso))
	jogo.mundo._ceu.set_shader_parameter("baixo", e.fog_light_color)
	jogo.mundo._sol.light_energy = lerpf(jogo.mundo._sol.light_energy, lerpf(0.55, 1.15, raso), k)


## Na primeira vez que cada bicho ataca, o nome dele aparece.
func _apresenta() -> void:
	for s in _guardas:
		if not is_instance_valid(s) or s is Capitao or not s.alerta():
			continue
		var nome: String = "Demônio do Mar" if s is Lanterneiro else "Patas de Tesoura" if s is Couracado else "Mergulhador Zumbi"
		if nome not in _vistos and _dica <= 0.0:
			_vistos.append(nome)
			_avisa(nome)


func anima(dt: float) -> void:
	_dica -= dt
	var h: Heroi = jogo.heroi
	_escurece(1.0 - exp(-1.5 * dt))
	var alvo: Vector3 = h.global_position + Vector3(0, 2.7, 0) + (jogo.camera.global_position - h.global_position).normalized() * 1.8
	_lanterna.global_position = _lanterna.global_position.lerp(alvo, 1.0 - exp(-6.0 * dt))
	_bolhas.global_position = h.global_position + Vector3(0, 1.65, 0) + h.frente() * 0.25
	_bolhas.emitting = fmod(jogo.tempo_jogo, 3.4) < 1.0 and h.vida > 0
	h.folego = ar * Heroi.VOO_TEMPO # a barra azul mostra o ar
	if jogo.estado != "jogo" or h.vida <= 0 or not h.livre:
		return
	_respira(dt, h)
	_apresenta()
	_armadilhas(dt, h)
	var n: Node3D = proximo() if etapa < KRAKEN else null
	if n != null and not _esperando and h.global_position.distance_to(n.position) < 3.2:
		if _perto_dele(n):
			_avisa("Vença quem está por perto primeiro!")
		else:
			jogo.perto_de = n
			if Controle.usou("falar"):
				_usa(n)
	if etapa == KRAKEN and is_instance_valid(jogo.chefe) and jogo.chefe.estado == "dorme" and h.global_position.z < Abissal.ARENA.y + 9.0:
		_entrada()


func _respira(dt: float, h: Heroi) -> void:
	var perto: bool = false
	for r: Array in Abissal.RESPIROS:
		var x: float = Abissal.eixo(r[1]) + float(r[0])
		var d := Vector2(h.global_position.x - x, h.global_position.z - float(r[1]))
		perto = perto or d.length() < 2.3
	if perto:
		if ar < 0.9 and fmod(jogo.tempo_jogo, 0.5) < dt:
			Som.toca("bolhas", -8.0, 1.2)
		ar = minf(1.0, ar + dt * 0.55)
		_avisou_ar = false
	elif jogo.arg("semar") == "":
		ar = maxf(0.0, ar - dt / AR_DURA[Nivel.n])
	if ar < 0.28 and not _avisou_ar:
		_avisou_ar = true
		Som.toca("bolhas", 0.0, 0.7)
		jogo.hud.avisa("Pouco ar! Procure as bolhas", 2.6)
	if ar <= 0.0:
		_afoga -= dt
		if _afoga <= 0.0:
			_afoga = 2.6
			if h.vida > 1:
				h.vida -= 1
				jogo.hud.dano()
				Som.toca("dano", -4.0, 0.8)
				_avisa("Sem ar! Corra para as bolhas")
			else:
				ar = 0.5
				h.recebe(9, h.global_position + Vector3.FORWARD)
	else:
		_afoga = 0.0


func respiro_perto(p: Vector3) -> Vector3:
	var m := Vector3.INF
	for r: Array in Abissal.RESPIROS:
		if float(r[1]) < (Abissal.PORTOES[etapa] if etapa < KRAKEN else -999.0):
			continue
		var q: Vector3 = Mundo.no_chao(Abissal.eixo(r[1]) + float(r[0]), r[1])
		if m == Vector3.INF or q.distance_to(p) < m.distance_to(p):
			m = q
	return m


## Braços do Kraken que atacam antes de o jogador conhecer o dono.
func _armadilhas(dt: float, h: Heroi) -> void:
	for q: Array in _bracos:
		var b: Tentaculo = q[0]
		q[2] = float(q[2]) - dt
		var d: float = Vector2(h.global_position.x - b.base.x, h.global_position.z - b.base.z).length()
		if etapa == FEITO:
			b.some()
		elif b.modo == "some" and d < float(q[1]) + 6.0 and float(q[2]) <= 0.0:
			b.ergue()
		elif b.modo == "solto" and d > 30.0:
			b.some()
			q[2] = 2.0
		elif b.modo == "solto" and d < 13.0 and float(q[2]) <= 0.0:
			q[2] = 5.5 * Nivel.descanso()
			b.bate(h.global_position - b.base, 0.0, 1.2 * Nivel.aviso() + 0.1, 1.3)


# ------------------------------------------------------------------ Kraken

func _entrada() -> void:
	var k := jogo.chefe as Kraken
	var c: Vector3 = Mundo.no_chao(Abissal.COVIL.x, Abissal.COVIL.y)
	k.desperta()
	Som.toca("quebra", -2.0, 0.5)
	if _entrou or jogo.arg("robo") != "" and jogo.arg("filme") == "":
		jogo.hud.avisa(Kraken.NOME, 2.6)
		Som.toca("kraken", 2.0)
		return
	_entrou = true
	Controle.limpa()
	var h: Vector3 = jogo.heroi.global_position
	Cena.roda(jogo, [
		{"dur": 1.9, "de": h + Vector3(1.6, 1.5, 3.4), "ate": h + Vector3(1.2, 1.3, 2.6), "olha": c + Vector3(0, 3, 0), "olha2": c + Vector3(0, 5, 0), "fov": 55.0},
		{"dur": 2.7, "de": c + Vector3(-7.0, 1.4, 17.0), "ate": c + Vector3(-3.5, 1.8, 13.0), "olha": c + Vector3(0, 3.0, 0), "olha2": c + Vector3(0, 4.6, 0), "fov": 62.0},
		{"dur": 1.8, "de": c + Vector3(1.0, 2.6, 9.5), "ate": c + Vector3(0.6, 3.0, 8.0), "olha": c + Vector3(0, 3.2, 0), "olha2": c + Vector3(0, 3.6, 0), "fov": 58.0},
	], [
		[1.0, func() -> void: jogo.camera.treme(0.3)],
		[2.2, func() -> void: Som.toca("kraken", 3.0)],
		[2.6, func() -> void: jogo.camera.treme(0.7)],
		[4.7, func() -> void:
			jogo.hud._titulo_t = 0.0
			jogo.hud.titulo = Kraken.NOME
			jogo.hud.subtitulo = "A fome mais velha do mundo"
			Som.toca("kraken", 3.0, 0.8)],
	], func() -> void:
		jogo.hud.subtitulo = ""
		k._muda("calma"), k)


func venceu() -> void:
	etapa = FEITO
	Save.grava("mar_feito", true)
	for s in jogo.sombras: # quem sobrou foge
		if is_instance_valid(s) and s.viva():
			s._muda("morre")
	jogo._atualiza_objetivo()
	jogo._grava()
	var h: Heroi = jogo.heroi
	h.livre = false
	jogo.toque.visible = false
	Controle.limpa()
	Som.toca("vitoria")
	h.gesto = "vitoria"
	jogo.hud.avisa("O Kraken afundou", 3.4)
	await get_tree().create_timer(3.2).timeout
	jogo._fala([["Rainha do Tempo", "Eu afoguei uma cidade inteira para esconder esse caminho."],
		["Rainha do Tempo", "Mil anos de silêncio. E você fez barulho."],
		["Pet", "O fundo do mar termina na porta dela. A torre é o próximo passo."]],
		func() -> void:
			_abre_saida()
			jogo._atualiza_objetivo()
			Som.toca("portal")
			jogo.hud.avisa("Um portal se abriu no covil", 4.0))


func _abre_saida() -> void:
	var p: Vector3 = Mundo.no_chao(0, Abissal.ARENA.y + 4.0)
	if jogo.fase < Jogo.FIM_JOGO:
		jogo.mundo.abre_portal(p, "torre", "TORRE DA RAINHA")
	else:
		jogo.mundo.abre_portal(p, "volta", "VILA DOS TEMPOS ATUAIS")
