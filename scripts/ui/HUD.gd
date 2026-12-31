class_name HUD
extends Control
## Corações, objetivo, mapa, conversa e avisos. Desenhado por código para ficar nítido em qualquer tela.

const TINTA := Color(0.09, 0.06, 0.18)
const OURO := Color(1.0, 0.8, 0.36)
static var _f: FontVariation
var jogo: Jogo
var objetivo: String = ""
var _obj_t: float = 0.0
var _dano: float = 0.0
var _aviso: String = ""
var _aviso_t: float = 0.0
# conversa
var falas: Array = []
var _fala_n: int = 0
var _letras: float = 0.0
var _depois: Callable
var _trava: float = 0.0
# cinema
var preto: float = 1.0 # a tela nasce preta e clareia
var preto_alvo: float = 0.0
var titulo: String = ""
var subtitulo: String = ""


## Logo grande no meio da tela, para a cena final.
func mostra_logo(dur: float) -> void:
	titulo = ""
	var l := TextureRect.new()
	l.texture = Menu.LOGO
	l.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	l.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	l.size = Vector2(size.x, size.y * 0.74)
	l.position.y = size.y * 0.11
	l.pivot_offset = l.size * 0.5
	l.scale = Vector2.ONE * 0.3
	l.modulate.a = 0.0
	var w: Tween = l.create_tween()
	w.tween_property(l, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	w.parallel().tween_property(l, "modulate:a", 1.0, 0.25)
	w.tween_interval(dur - 1.0)
	w.tween_property(l, "modulate:a", 0.0, 0.4)
	w.tween_callback(l.queue_free)


var _titulo_t: float = 0.0
var _faixa: float = 0.0


static func fonte() -> Font:
	if _f == null:
		_f = FontVariation.new()
		_f.base_font = ThemeDB.fallback_font
		_f.variation_embolden = 0.75
	return _f


## alinha: 0 = começa em p, 0.5 = centrado em p, 1 = termina em p. `p.y` é o meio da linha.
static func escreve(c: Control, p: Vector2, texto: String, tam: int, cor: Color, alinha: float = 0.0, contorno: int = 7) -> void:
	var f: Font = fonte()
	var w: float = f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var q := Vector2(p.x - w * alinha, p.y + (f.get_ascent(tam) - f.get_descent(tam)) * 0.5)
	if contorno > 0:
		c.draw_string_outline(f, q, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, contorno, Color(TINTA, cor.a))
	c.draw_string(f, q, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


var _ganho: float = 0.0


## Botão da Forja, embaixo do mapa.
static func onde_forja(tela: Vector2) -> Vector2:
	return Vector2(tela.x - 138, 244)


## Lasca do Tempo desenhada.
static func lasca(c: Control, p: Vector2, r: float) -> void:
	for k: Array in [[r + 3.0, TINTA], [r, Color(1.0, 0.82, 0.35)]]:
		var q: float = k[0]
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -q * 1.15), p + Vector2(q * 0.72, 0), p + Vector2(0, q * 1.15), p + Vector2(-q * 0.72, 0)]), k[1])
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * 1.15), p + Vector2(0, r * 1.15), p + Vector2(-r * 0.72, 0)]), Color(1.0, 0.95, 0.7))


static func engrenagem(c: Control, p: Vector2, r: float) -> void:
	for k: Array in [[3.0, TINTA], [0.0, Color(0.93, 0.6, 0.18)]]:
		for i in 8:
			var d := Vector2.from_angle(TAU * i / 8.0)
			c.draw_line(p, p + d * (r + float(k[0]) * 0.8), k[1], r * 0.36 + float(k[0]) * 1.6)
		c.draw_circle(p, r * 0.76 + float(k[0]), k[1])
	c.draw_circle(p, r * 0.32, TINTA)


func ganhou() -> void:
	_ganho = 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func muda_objetivo(t: String) -> void:
	if t != objetivo:
		objetivo = t
		_obj_t = 1.0


func avisa(t: String, dur: float = 3.0) -> void:
	_aviso = t
	_aviso_t = dur


func dano() -> void:
	_dano = 1.0


func conversa(lista: Array, depois: Callable = Callable()) -> void:
	falas = lista
	_fala_n = 0
	_letras = 0.0
	_depois = depois
	_trava = 0.25


func falando() -> bool:
	return not falas.is_empty()


func avanca() -> void:
	if not falando() or _trava > 0.0:
		return
	_trava = 0.12
	if _letras < (falas[_fala_n][1] as String).length():
		_letras = 9999.0
		return
	Som.toca("clique", -8.0)
	_fala_n += 1
	_letras = 0.0
	if _fala_n >= falas.size():
		falas = []
		_fala_n = 0
		if _depois.is_valid():
			_depois.call()


func _process(dt: float) -> void:
	preto = move_toward(preto, preto_alvo, dt * 3.0)
	_faixa = move_toward(_faixa, 1.0 if jogo.estado == "cena" or jogo.cine else 0.0, dt * (5.0 if jogo.cine else 3.0))
	_grito_t += dt / maxf(0.05, Engine.time_scale)
	_titulo_t = _titulo_t + dt if titulo != "" else 0.0
	_obj_t = move_toward(_obj_t, 0.0, dt * 0.8)
	_dano = move_toward(_dano, 0.0, dt * 2.2)
	_aviso_t = maxf(0.0, _aviso_t - dt)
	_trava = maxf(0.0, _trava - dt)
	_ganho = move_toward(_ganho, 0.0, dt * 4.0)
	if falando():
		var antes: int = int(_letras / 3.0)
		_letras += dt * 48.0
		if int(_letras / 3.0) != antes and _letras < (falas[_fala_n][1] as String).length():
			Som.toca("fala", -12.0, 1.0 + 0.3 * float(hash(falas[_fala_n][0]) % 5) / 5.0)
	queue_redraw()


func _caixa(r: Rect2, cor: Color, borda: Color, raio: int = 16) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.border_color = borda
	s.set_border_width_all(3)
	draw_style_box(s, r)


func _coracao(c: Vector2, r: float, cheio: float) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var a: float = TAU * i / 32.0
		pts.append(c + Vector2(16.0 * pow(sin(a), 3.0), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))) * r / 16.0)
	var fora := PackedVector2Array()
	for p in pts:
		fora.append(c + (p - c) * 1.22)
	draw_colored_polygon(fora.slice(0, 32), TINTA)
	draw_colored_polygon(pts.slice(0, 32), Color(0.3, 0.2, 0.36))
	if cheio >= 1.0:
		draw_colored_polygon(pts.slice(0, 32), Color(0.95, 0.2, 0.32))
	elif cheio > 0.0:
		draw_colored_polygon(pts.slice(16, 33), Color(0.95, 0.2, 0.32))
	if cheio > 0.0:
		draw_circle(c + Vector2(-r * 0.45, -r * 0.35), r * 0.2, Color(1, 1, 1, 0.65))


func _draw() -> void:
	if size.y > size.x * 1.05:
		draw_rect(Rect2(Vector2.ZERO, size), TINTA)
		escreve(self, size * 0.5 - Vector2(0, 34), "Vire o aparelho", 64, OURO, 0.5)
		escreve(self, size * 0.5 + Vector2(0, 44), "O jogo é com a tela deitada", 40, Color.WHITE, 0.5)
		return
	if jogo.estado != "cena" and not jogo.cine:
		_jogando()
	if _faixa > 0.0:
		_cinema()
	if preto > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.02, 0.07, preto))


## Onde fica o botão de pular a cena.
func area_pular() -> Rect2:
	return Rect2(size.x - 262, size.y - 78, 222, 56)


const GRITO_DURA: float = 1.7
var _grito: String = ""
var _grito_t: float = 99.0
var _grito_cor := Color.WHITE


## Nome do especial atravessando a tela.
func grita(texto: String, cor: Color) -> void:
	_grito = texto
	_grito_cor = cor
	_grito_t = 0.0


func _desenha_grito() -> void:
	var vem: float = 1.0 - pow(1.0 - clampf(_grito_t / 0.22, 0.0, 1.0), 3.0)
	var vai: float = smoothstep(GRITO_DURA - 0.3, GRITO_DURA, _grito_t)
	var y: float = size.y * 0.81
	var tam: int = 76
	var w: float = fonte().get_string_size(_grito, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var x: float = lerpf(-w - 200.0, size.x * 0.07, vem) + 26.0 * _grito_t + vai * 120.0
	var a: float = 1.0 - vai
	# risco inclinado atrás do nome
	var h2: float = 50.0
	var fim: float = x + w + 90.0
	draw_colored_polygon(PackedVector2Array([Vector2(-20, y - h2), Vector2(fim + 34, y - h2), Vector2(fim - 34, y + h2), Vector2(-20, y + h2)]), Color(0.02, 0.02, 0.03, 0.78 * a))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, y + h2), Vector2(fim - 34, y + h2), Vector2(fim - 38, y + h2 + 7), Vector2(-20, y + h2 + 7)]), Color(_grito_cor, a))
	draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-0.24, 1), Vector2(x, y)))
	escreve(self, Vector2.ZERO, _grito, tam, Color(Color.WHITE.lerp(_grito_cor, 0.18), a), 0.0, 0)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _cinema() -> void:
	var a: float = size.y * 0.115 * smoothstep(0.0, 1.0, _faixa)
	draw_rect(Rect2(0, 0, size.x, a), Color.BLACK)
	draw_rect(Rect2(0, size.y - a, size.x, a + 1), Color.BLACK)
	if _grito_t < GRITO_DURA:
		_desenha_grito()
	if titulo != "":
		var k: float = smoothstep(0.0, 0.35, _titulo_t)
		var y: float = size.y * 0.74
		escreve(self, Vector2(size.x * 0.5, y), titulo, int(lerpf(96.0, 72.0, k)), Color(1.0, 0.86, 0.5, k), 0.5, 18)
		if subtitulo != "":
			escreve(self, Vector2(size.x * 0.5, y + 84), subtitulo, 32, Color(1, 1, 1, k), 0.5, 10)
		draw_line(Vector2(size.x * 0.5 - 300 * k, y + 52), Vector2(size.x * 0.5 + 300 * k, y + 52), Color(OURO, k), 4.0)
	if jogo.cena != null and jogo.cena.pode_pular():
		var r: Rect2 = area_pular()
		_caixa(r, Color(TINTA, 0.8), Color(1, 1, 1, 0.4), 26)
		escreve(self, r.get_center(), "PULAR CENA", 25, Color(1, 1, 1, 0.85), 0.5, 0)


func _jogando() -> void:
	if jogo.estado == "menu":
		return
	if _dano > 0.0:
		var g: float = 90.0
		for i in 6:
			draw_rect(Rect2(Vector2.ONE * i * g / 6.0, size - Vector2.ONE * i * g / 3.0), Color(0.9, 0.05, 0.15, _dano * 0.4 * (1.0 - i / 6.0)), false, g / 6.0)
	if falando():
		_conversa()
		return
	var cor_n: int = int(jogo.heroi.vida_max() / 2.0)
	var dy: float = 44.0 if cor_n > 5 else 0.0 # a segunda fileira de corações empurra o resto
	for i in cor_n:
		var v: float = clampf(jogo.heroi.vida - i * 2, 0, 2) * 0.5
		var pulsa: float = 1.0 + (0.12 * sin(Time.get_ticks_msec() * 0.012) if jogo.heroi.vida <= 2 and i == 0 else 0.0)
		_coracao(Vector2(78 + (i % 5) * 50, 50 + 46 * int(i / 5.0)), 19 * pulsa, v)
	if jogo.heroi.tem_voo: # fôlego das asas
		var fr := Rect2(332, 41, 150, 18)
		draw_rect(fr.grow(3), TINTA)
		draw_rect(Rect2(fr.position, Vector2(fr.size.x * maxf(0.0, jogo.heroi.folego / Heroi.VOO_TEMPO), fr.size.y)), Color(0.35, 0.88, 1.0))
	_chefao()
	if objetivo != "" and not (is_instance_valid(jogo.chefe) and jogo.chefe.alerta()):
		var w: float = fonte().get_string_size(objetivo, HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 74
		var brilho: Color = OURO.lerp(Color.WHITE, 0.6 * absf(sin(_obj_t * 12.0)) * _obj_t)
		_caixa(Rect2(52, 86 + dy, w, 52), Color(TINTA, 0.72), Color(brilho, 0.9), 26)
		var e := Vector2(82, 112 + dy)
		draw_colored_polygon(PackedVector2Array([e + Vector2(0, -13), e + Vector2(9, 0), e + Vector2(0, 13), e + Vector2(-9, 0)]), brilho)
		escreve(self, Vector2(104, 112 + dy), objetivo, 27, Color.WHITE)
	lasca(self, Vector2(72, 166 + dy), 12.0 + 4.0 * _ganho)
	escreve(self, Vector2(92, 166 + dy), str(Melhoria.lascas()), 26, Color.WHITE)
	engrenagem(self, Vector2(166, 166 + dy), 13)
	escreve(self, Vector2(188, 166 + dy), str(Melhoria.engrenagens()), 26, Color.WHITE)
	_mapa()
	if not jogo.toque.ativo and jogo.pode_forja():
		var o: Vector2 = onde_forja(size)
		draw_circle(o, 38, Color(0.95, 0.62, 0.15, 0.95) if Melhoria.pode_algo() else Color(0.35, 0.28, 0.5, 0.85))
		draw_arc(o, 36, 0, TAU, 40, Color(1, 1, 1, 0.8), 3.0, true)
		escreve(self, o, "FORJA", 16, Color.WHITE, 0.5)
	if not jogo.toque.ativo and jogo.heroi.montaria == null: # no toque, quem mostra são os botões
		_golpe("golpe", Vector2(size.x - 294, size.y - 86), 42.0, "Q", 18)
		_golpe("poder", Vector2(size.x - 196, size.y - 92), 46.0, "L", 20)
		_golpe("especial", Vector2(size.x - 86, size.y - 104), 56.0, "R", 24)
	_barras()
	if _aviso_t > 0.0:
		var a: float = minf(1.0, _aviso_t * 2.0)
		escreve(self, Vector2(size.x * 0.5, size.y * 0.27), _aviso, 40, Color(1, 0.95, 0.8, a), 0.5, 12)
	if jogo.perto_de != null and not jogo.toque.ativo:
		escreve(self, Vector2(size.x * 0.5, size.y - 90), ({"MONTAR": "E  ·  Montar em ", "GIRAR": "E  ·  Girar o ", "ABRIR": "E  ·  Abrir o "}.get(jogo.perto_de.get_meta("acao", ""), "E  ·  Falar com ") as String) + (jogo.perto_de.get_meta("nome") as String), 32, OURO, 0.5, 10)
	if not jogo.toque.ativo and jogo.tempo_jogo < 40.0:
		var dica: String = "WASD andar · Espaço pular · " + str(Classe.DADOS[jogo.heroi.quem]["tecla"]) + " · Shift rolar · E falar · F forja · Botão direito ou Z e C: câmera · X olhar o objetivo"
		var tam: int = mini(20, int(20.0 * (size.x - 40.0) / fonte().get_string_size(dica, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x))
		escreve(self, Vector2(size.x * 0.5, size.y - 22), dica, tam, Color(1, 1, 1, 0.8), 0.5, 6)


func _golpe(qual: String, p: Vector2, r: float, tecla: String, tam: int) -> void:
	var cor: Color = Color(0.52, 0.3, 0.86) if qual == "poder" else Color(0.62, 0.2, 0.24) if qual == "golpe" else Classe.cor(jogo.heroi.quem)
	draw_circle(p, r, Color(TINTA, 0.75))
	draw_circle(p, r, Color(cor, 0.8 if (jogo.heroi.tem_poder() if qual == "poder" else jogo.heroi.tem_golpe() if qual == "golpe" else jogo.heroi.tem_especial()) else 0.25))
	enche(self, p, r, jogo.heroi, qual)
	escreve(self, p, tecla, tam + 8, Color.WHITE, 0.5)


## Anel que vai fechando: tempo do poder ou carga do especial.
static func enche(c: Control, p: Vector2, r: float, h: Heroi, qual: String) -> void:
	var k: float = Heroi.carga if qual == "especial" else 1.0 - h.recarga2 / float(Classe.DADOS[h.quem]["recarga2"]) if qual == "golpe" else 1.0 - h.recarga / float(Classe.DADOS[h.quem]["recarga"])
	c.draw_arc(p, r - 3, 0, TAU, 48, Color(1, 1, 1, 0.3), 5.0, true)
	if k > 0.01:
		c.draw_arc(p, r - 3, -PI / 2, -PI / 2 + TAU * clampf(k, 0.0, 1.0), 48, OURO if qual == "especial" else Color.WHITE, 6.0 if qual == "especial" else 4.0, true)
	if qual == "especial" and k >= 1.0: # pronto: pulsa devagar
		var b: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
		c.draw_arc(p, r + 5.0 + 5.0 * b, 0, TAU, 48, Color(OURO, 0.75 - 0.55 * b), 4.0, true)
	if qual == "poder" and h.quem == "valete": # a carta que vem agora
		naipe(c, p + Vector2(0, -r * 0.92), r * 0.3, h.naipe())


## Naipe desenhado: 0 ouros, 1 copas, 2 espadas, 3 paus.
static func naipe(c: Control, p: Vector2, r: float, qual: int) -> void:
	c.draw_circle(p, r * 1.5, TINTA)
	var cor: Color = Color(0.95, 0.2, 0.28) if qual < 2 else Color(0.4, 0.85, 1.0)
	match qual:
		0:
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.75, 0), p + Vector2(0, r), p + Vector2(-r * 0.75, 0)]), cor)
		1, 2:
			var s: float = 1.0 if qual == 1 else -1.0
			for sx: float in [-1.0, 1.0]:
				c.draw_circle(p + Vector2(sx * r * 0.42, -s * r * 0.25), r * 0.48, cor)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 0.84, -s * r * 0.02), p + Vector2(r * 0.84, -s * r * 0.02), p + Vector2(0, s * r * 0.95)]), cor)
			if qual == 2:
				c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, r * 0.2), p + Vector2(r * 0.35, r), p + Vector2(-r * 0.35, r)]), cor)
		3:
			for q: Vector2 in [Vector2(0, -0.5), Vector2(-0.48, 0.15), Vector2(0.48, 0.15)]:
				c.draw_circle(p + q * r, r * 0.44, cor)
			c.draw_colored_polygon(PackedVector2Array([p, p + Vector2(r * 0.35, r), p + Vector2(-r * 0.35, r)]), cor)


func _barras() -> void: # vida das Sombras que estão brigando
	var h: Heroi = jogo.heroi
	if h._guarda > 0.1 or h._sem_escudo > 0.0: # quanto o escudo ainda aguenta
		var c3: Vector3 = h.global_position + Vector3(0, 2.2, 0)
		if not jogo.camera.is_position_behind(c3):
			var c: Vector2 = jogo.camera.unproject_position(c3)
			var k: float = 0.0 if h._sem_escudo > 0.0 else 1.0 - h._guarda / Nivel.guarda()
			draw_rect(Rect2(c - Vector2(39, 6), Vector2(78, 12)), TINTA)
			draw_rect(Rect2(c - Vector2(36, 3), Vector2(72 * k, 6)), Color(0.5, 0.85, 1.0) if k > 0.4 else Color(1.0, 0.5, 0.2))
	for s in jogo.sombras:
		if not is_instance_valid(s) or not s.alerta() or s.nome_chefe != "":
			continue
		var p3: Vector3 = s.global_position + Vector3(0, 2.55 * s.tamanho, 0)
		if jogo.camera.is_position_behind(p3):
			continue
		var p: Vector2 = jogo.camera.unproject_position(p3)
		var w: float = 92.0
		draw_rect(Rect2(p - Vector2(w * 0.5 + 3, 8), Vector2(w + 6, 16)), TINTA)
		draw_rect(Rect2(p - Vector2(w * 0.5, 5), Vector2(w * s.vida / float(s.vida_max), 10)), Color(0.72, 0.4, 1.0))


func _chefao() -> void:
	for s in jogo.sombras:
		if is_instance_valid(s) and s.nome_chefe != "" and s.alerta():
			var w: float = minf(620.0, size.x - 830.0) # entre o fôlego e o mapa
			var p := Vector2(530.0 + (size.x - 830.0 - w) * 0.5, 58)
			escreve(self, Vector2(p.x + w * 0.5, 30), s.nome_chefe, 26, Color.WHITE, 0.5, 9)
			draw_rect(Rect2(p - Vector2(4, 4), Vector2(w + 8, 24)), TINTA)
			draw_rect(Rect2(p, Vector2(w * s.vida / float(s.vida_max), 16)), Color(1.0, 0.75, 0.3) if s.aberto() else Color(0.4, 0.8, 1.0) if Mundo.regiao == 1 else Color(0.95, 0.35, 0.2))


func _mapa() -> void:
	var r: float = 82.0
	var c := Vector2(size.x - 138, 106)
	draw_circle(c, r + 6, Color(OURO, 0.9))
	draw_circle(c, r, [Color(0.2, 0.36, 0.24, 0.94), Color(0.5, 0.6, 0.75, 0.94), Color(0.16, 0.38, 0.16, 0.94), Color(0.66, 0.46, 0.24, 0.94), Color(0.34, 0.26, 0.62, 0.94), Color(0.2, 0.12, 0.36, 0.94), Color(0.03, 0.15, 0.19, 0.94), Color(0.08, 0.13, 0.16, 0.94)][Mundo.regiao])
	var esc: float = r / 46.0
	var h: Heroi = jogo.heroi
	var o := Vector2(h.global_position.x, h.global_position.z)
	var g: float = jogo.camera.giro
	var conv: Callable = func(p: Vector2) -> Vector2: return c + (p - o).rotated(g) * esc
	var dentro: Callable = func(p: Vector2) -> bool: return p.distance_to(c) < r - 4.0
	for x in range(-44, 52, 5): # riacho
		var a: Vector2 = conv.call(Vector2(x, Mundo.riacho(x)))
		var b: Vector2 = conv.call(Vector2(x + 5, Mundo.riacho(x + 5)))
		if dentro.call(a) and dentro.call(b):
			draw_line(a, b, [Color(0.3, 0.72, 0.9), Color(0.1, 0.12, 0.3), Color(1.0, 0.42, 0.1), Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE][Mundo.regiao], [7.0, 20.0, 14.0, 1.0, 1.0, 1.0, 1.0, 1.0][Mundo.regiao])
	if Mundo.regiao in [4, 5]: # ilhas recortadas pela borda do mapa
		var borda := PackedVector2Array()
		for k in 32:
			borda.append(c + Vector2.from_angle(TAU * k / 32.0) * (r - 1.0))
		for i in Mundo.ilhas():
			var ilha := PackedVector2Array()
			for k in 20:
				ilha.append(conv.call(Vector2(i.x, i.y) + Vector2.from_angle(TAU * k / 20.0) * i.z))
			for pedaco in Geometry2D.intersect_polygons(ilha, borda):
				if not Geometry2D.triangulate_polygon(pedaco).is_empty(): # lasquinha na borda não dá para pintar
					draw_colored_polygon(pedaco, Color(0.25, 0.68, 0.68) if Mundo.regiao == 4 else Color(0.52, 0.4, 0.8))
	for i in (Mundo.CAMINHO.size() - 1 if Mundo.regiao not in [4, 5] else 0):
		if minf(Mundo.CAMINHO[i].distance_to(o), Mundo.CAMINHO[i + 1].distance_to(o)) > 60.0:
			continue
		for k in 8:
			var a: Vector2 = conv.call(Mundo.CAMINHO[i].lerp(Mundo.CAMINHO[i + 1], k / 8.0))
			var b: Vector2 = conv.call(Mundo.CAMINHO[i].lerp(Mundo.CAMINHO[i + 1], (k + 1) / 8.0))
			if dentro.call(a) and dentro.call(b):
				draw_line(a, b, Color(0.82, 0.68, 0.46) if Mundo.regiao < 6 else Color(0.2, 0.46, 0.48) if Mundo.regiao == 6 else Color(0.34, 0.37, 0.38), 5.0 if Mundo.regiao < 6 else 13.0)
	for k: Array in Mundo.CASAS:
		var p: Vector2 = conv.call(Vector2(k[0], k[1]))
		if dentro.call(p):
			draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), (Mundo.TELHADOS[k[3]] as Color).lightened(0.15))
	for s in jogo.sombras:
		if is_instance_valid(s) and s.viva():
			var p: Vector2 = conv.call(Vector2(s.global_position.x, s.global_position.z))
			if dentro.call(p):
				draw_circle(p, 7, TINTA)
				draw_circle(p, 5, Color(0.78, 0.4, 1.0))
	var meta: Vector3 = jogo.meta()
	if meta != Vector3.INF:
		var p: Vector2 = conv.call(Vector2(meta.x, meta.z))
		p = c + (p - c).limit_length(r - 6)
		var q: float = 9.0 + 2.0 * sin(Time.get_ticks_msec() * 0.006)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -q - 3), p + Vector2(q, 0), p + Vector2(0, q + 3), p + Vector2(-q, 0)]), TINTA)
		q -= 3.0
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -q - 3), p + Vector2(q, 0), p + Vector2(0, q + 3), p + Vector2(-q, 0)]), OURO)
	var f: float = g - h.boneco.rotation.y
	var seta: Array[Vector2] = [Vector2(0, -12), Vector2(8, 9), Vector2(0, 5), Vector2(-8, 9)]
	var pts := PackedVector2Array()
	for s in seta:
		pts.append(c + s.rotated(f))
	draw_colored_polygon(pts, Color.WHITE)


func _conversa() -> void:
	var w: float = minf(size.x - 180.0, 1120.0)
	var r := Rect2((size.x - w) * 0.5, size.y - 232, w, 196)
	_caixa(r, Color(TINTA, 0.92), OURO, 24)
	var nome: String = falas[_fala_n][0]
	var nw: float = fonte().get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 48
	_caixa(Rect2(r.position + Vector2(34, -28), Vector2(nw, 54)), OURO, TINTA, 20)
	escreve(self, r.position + Vector2(58, -1), nome, 30, TINTA, 0.0, 0)
	var texto: String = falas[_fala_n][1]
	draw_multiline_string(fonte(), r.position + Vector2(44, 76), texto.left(int(_letras)), HORIZONTAL_ALIGNMENT_LEFT, w - 88, 32, 3, Color.WHITE)
	if _letras >= texto.length() and fmod(Time.get_ticks_msec() * 0.001, 0.9) < 0.6:
		escreve(self, r.end - Vector2(36, 26), "Toque para continuar" if jogo.toque.ativo else "Enter ou clique", 22, OURO, 1.0, 0)
