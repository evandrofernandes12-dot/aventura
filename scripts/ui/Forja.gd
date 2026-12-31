class_name Forja
extends Control
## Forja do Tempo: gasta Lascas do Tempo e Engrenagens para melhorar armadura, arma e golpes.

var jogo: Jogo
var _cartas: Array[Control] = []
var _botoes: Array[Button] = []
var _x: Button
var _t: float = 0.0
var _saindo: bool = false
static var _calmo: int = -1 # aparelho pediu menos movimento?


static func calmo() -> bool:
	if _calmo < 0:
		_calmo = int(OS.has_feature("web") and bool(JavaScriptBridge.eval("matchMedia('(prefers-reduced-motion: reduce)').matches", true)))
	return _calmo == 1


class Carta extends Control:
	var forja: Forja
	var tipo: String
	var brilho: float = 0.0

	func _process(dt: float) -> void:
		if brilho > 0.0:
			brilho = move_toward(brilho, 0.0, dt * 1.6)
			queue_redraw()

	func _draw() -> void:
		var n: int = Melhoria.nivel(tipo)
		var tom: Color = Melhoria.TOM[maxi(n - 1, 0)] if n > 0 else Color(0.6, 0.55, 0.7)
		var s := StyleBoxFlat.new()
		s.bg_color = Color(0.15, 0.1, 0.27).lerp(HUD.OURO, brilho * 0.5)
		s.set_corner_radius_all(24)
		s.border_color = tom.lerp(Color.WHITE, brilho)
		s.set_border_width_all(4)
		draw_style_box(s, Rect2(Vector2.ZERO, size))
		var m: float = size.x * 0.5
		HUD.escreve(self, Vector2(m, 34), {"armadura": "ARMADURA", "arma": "ARMA", "golpes": "GOLPES"}[tipo], 28, HUD.OURO, 0.5, 0)
		_icone(Vector2(m, 106), tom)
		for i in Melhoria.MAX:
			var c := Vector2(m + (i - 2) * 34, 178)
			draw_circle(c, 12, HUD.TINTA)
			draw_circle(c, 9, Melhoria.TOM[i] if i < n else Color(1, 1, 1, 0.14))
		if n >= Melhoria.MAX:
			HUD.escreve(self, Vector2(m, 232), "NÍVEL MÁXIMO!", 26, Color.WHITE, 0.5, 0)
			draw_multiline_string(HUD.fonte(), Vector2(20, 276), "Seu equipamento chegou ao máximo.", HORIZONTAL_ALIGNMENT_CENTER, size.x - 40, 21, 3, Color(1, 1, 1, 0.8))
			return
		var tx: Array = Melhoria.texto(tipo, n + 1, forja.jogo.heroi.quem)
		HUD.escreve(self, Vector2(m, 218), tx[0], 24, Color.WHITE, 0.5, 0)
		draw_multiline_string(HUD.fonte(), Vector2(20, 256), tx[1], HORIZONTAL_ALIGNMENT_CENTER, size.x - 40, 20, 3, Color(1, 1, 1, 0.8))
		var l: int = Melhoria.LASCAS[n]
		var e: int = Melhoria.ENGRENAGENS[n]
		var x: float = m - (74 if e > 0 else 34)
		HUD.lasca(self, Vector2(x, 340), 13)
		HUD.escreve(self, Vector2(x + 20, 340), str(l), 26, Color.WHITE if Melhoria.lascas() >= l else Color(1.0, 0.45, 0.45), 0.0, 0)
		if e > 0:
			HUD.engrenagem(self, Vector2(m + 32, 340), 14)
			HUD.escreve(self, Vector2(m + 54, 340), str(e), 26, Color.WHITE if Melhoria.engrenagens() >= e else Color(1.0, 0.45, 0.45), 0.0, 0)

	func _icone(c: Vector2, tom: Color) -> void:
		draw_circle(c, 48, Color(HUD.TINTA, 0.8))
		match tipo:
			"armadura":
				var p := PackedVector2Array([Vector2(-28, -26), Vector2(0, -34), Vector2(28, -26), Vector2(24, 10), Vector2(0, 34), Vector2(-24, 10)])
				for i in p.size():
					p[i] += c
				draw_colored_polygon(p, tom)
				draw_colored_polygon(PackedVector2Array([p[1], p[2], p[3], p[4]]), tom.darkened(0.22))
			"arma":
				if forja.jogo.heroi.quem == "valete": # bastão
					for k: Array in [[-36, 36, 11.0, tom], [-36, -22, 13.0, Color(0.35, 0.95, 1.0)], [22, 36, 13.0, Color(1.0, 0.35, 0.65)]]:
						draw_line(c + Vector2(0, k[0]).rotated(0.6), c + Vector2(0, k[1]).rotated(0.6), k[3], k[2], true)
				else: # energia que sai das mãos
					for i in 8:
						draw_line(c + Vector2(20, 0).rotated(TAU * i / 8.0), c + Vector2(34, 0).rotated(TAU * i / 8.0), Classe.cor(forja.jogo.heroi.quem), 5.0, true)
					draw_circle(c, 15, tom)
			_:
				var p := PackedVector2Array()
				for i in 10:
					p.append(c + Vector2.from_angle(-PI * 0.5 + TAU * i / 10.0) * (36.0 if i % 2 == 0 else 16.0))
				draw_colored_polygon(p, tom)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in 3:
		var c := Carta.new()
		c.forja = self
		c.tipo = Melhoria.TIPOS[i]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		_cartas.append(c)
		var b: Button = _botao("MELHORAR", func() -> void: melhora(i))
		c.add_child(b)
		_botoes.append(b)
	_x = _botao("VOLTAR", fecha)
	add_child(_x)
	resized.connect(_arruma)
	_arruma()
	_pinta()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	if not calmo():
		for i in 3: # as cartas chegam uma depois da outra
			var c: Control = _cartas[i]
			c.scale = Vector2.ONE * 0.95
			c.modulate.a = 0.0
			var w: Tween = c.create_tween()
			w.tween_interval(0.05 * i)
			w.tween_property(c, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
			w.parallel().tween_property(c, "modulate:a", 1.0, 0.18)


func _botao(t: String, ao: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", HUD.fonte())
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void:
		Som.toca("clique")
		ao.call())
	b.button_down.connect(func() -> void: # afunda no toque
		b.pivot_offset = b.size * 0.5
		b.create_tween().tween_property(b, "scale", Vector2.ONE * 0.95, 0.08))
	b.button_up.connect(func() -> void: b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT))
	return b


static func _estilo(b: Button, cor: Color, borda: Color, texto: Color, tam: int) -> void:
	b.add_theme_font_size_override("font_size", tam)
	for e: String in ["normal", "hover", "pressed", "disabled"]:
		var s := StyleBoxFlat.new()
		s.bg_color = cor if e != "pressed" else cor.darkened(0.15)
		s.set_corner_radius_all(26)
		s.border_color = borda
		s.set_border_width_all(3)
		b.add_theme_stylebox_override(e, s)
		b.add_theme_color_override("font_color" if e == "normal" else "font_%s_color" % e, texto)


func _arruma() -> void:
	var w: float = 320.0
	var h: float = 440.0
	var y: float = (size.y - h) * 0.5 + 26.0
	for i in 3:
		var c: Control = _cartas[i]
		c.size = Vector2(w, h)
		c.pivot_offset = c.size * 0.5
		c.position = Vector2(size.x * 0.5 + (i - 1) * (w + 26) - w * 0.5, y)
		_botoes[i].size = Vector2(w - 56, 58)
		_botoes[i].position = Vector2(28, h - 74)
	_x.size = Vector2(210, 58)
	_x.position = Vector2((size.x - 210) * 0.5, minf(y + h + 16, size.y - 66))
	queue_redraw()


func _pinta() -> void:
	for i in 3:
		var tipo: String = Melhoria.TIPOS[i]
		var da: bool = Melhoria.pode(tipo)
		_botoes[i].visible = Melhoria.nivel(tipo) < Melhoria.MAX
		_botoes[i].disabled = not da
		_estilo(_botoes[i], Color(0.8, 0.2, 0.3) if da else Color(0.28, 0.24, 0.36), Color.WHITE if da else Color(1, 1, 1, 0.25), Color.WHITE if da else Color(1, 1, 1, 0.45), 26)
		_cartas[i].queue_redraw()
	_estilo(_x, Color(HUD.TINTA, 0.9), HUD.OURO, Color.WHITE, 26)
	queue_redraw()


func melhora(i: int) -> void:
	var tipo: String = Melhoria.TIPOS[i]
	if _saindo or not Melhoria.compra(tipo):
		return
	Som.toca("selo", -2.0, 1.1)
	Som.toca("escudo", -6.0, 0.7)
	(_cartas[i] as Carta).brilho = 1.0
	jogo.heroi.equipa()
	if tipo == "armadura":
		jogo.heroi.cura(2)
	_pinta()


func fecha() -> void:
	if _saindo:
		return
	_saindo = true
	jogo.fechou_forja()
	var w: Tween = create_tween()
	w.tween_property(self, "modulate:a", 0.0, 0.16)
	w.tween_callback(queue_free)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.1, 0.72))
	var y: float = maxf(34.0, _cartas[0].position.y - 44.0) if not _cartas.is_empty() else 40.0
	HUD.escreve(self, Vector2(size.x * 0.5 - 506, y), "Forja do Tempo", 44, HUD.OURO, 0.0, 10)
	HUD.lasca(self, Vector2(size.x * 0.5 + 300, y), 16)
	HUD.escreve(self, Vector2(size.x * 0.5 + 324, y), str(Melhoria.lascas()), 32, Color.WHITE, 0.0, 8)
	HUD.engrenagem(self, Vector2(size.x * 0.5 + 424, y), 17)
	HUD.escreve(self, Vector2(size.x * 0.5 + 450, y), str(Melhoria.engrenagens()), 32, Color.WHITE, 0.0, 8)
