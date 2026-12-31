class_name Menu
extends Control
## Tela inicial: escolher um dos quatro heróis e jogar.

const LOGO: Texture2D = preload("res://assets/icone/logo.webp")
signal escolheu(id: String)
signal jogar(continua: bool)
var jogo: Jogo
var escolhido: String = "valete"
var _botoes: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	escolhido = Save.le("heroi", "valete")
	if escolhido not in Classe.TODAS: # progresso de antes dos heróis multiversais
		escolhido = Classe.valida(Save.le("classe", "valete"))
	for id in Classe.TODAS:
		_botoes[id] = _botao(Classe.DADOS[id]["nome"], func() -> void: _pega(id))
	var tem: bool = int(Save.le("fase", 0)) > 0
	_botoes["jogar"] = _botao("Continuar" if tem else "Jogar", func() -> void: jogar.emit(tem))
	if tem:
		_botoes["novo"] = _botao("Começar de novo", func() -> void: jogar.emit(false))
	for i in 3:
		_botoes["nivel%d" % i] = _botao(Nivel.NOMES[i], func() -> void: _dificulta(i))
	resized.connect(_arruma)
	_arruma()
	_pega(escolhido, false)
	_dificulta(Nivel.n, false)


func _botao(t: String, ao: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", HUD.fonte())
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func() -> void:
		Som.toca("clique")
		ao.call())
	add_child(b)
	return b


func _estilo(b: Button, cor: Color, borda: Color, texto: Color, tam: int) -> void:
	b.add_theme_font_size_override("font_size", tam)
	for e: String in ["normal", "hover", "pressed"]:
		var s := StyleBoxFlat.new()
		s.bg_color = cor.lightened(0.08) if e == "hover" else (cor.darkened(0.15) if e == "pressed" else cor)
		s.set_corner_radius_all(30)
		s.border_color = borda
		s.set_border_width_all(4)
		b.add_theme_stylebox_override(e, s)
		b.add_theme_color_override("font_color" if e == "normal" else "font_%s_color" % e, texto)


func _pega(id: String, avisa: bool = true) -> void:
	escolhido = Classe.valida(id)
	for k in Classe.TODAS:
		var sim: bool = k == escolhido
		_estilo(_botoes[k], Classe.cor(k).lerp(Color.WHITE, 0.15) if sim else Color(HUD.TINTA, 0.8), Color.WHITE if sim else Classe.cor(k), HUD.TINTA if sim else Color.WHITE, 23)
	_estilo(_botoes["jogar"], Color(0.8, 0.2, 0.3), Color.WHITE, Color.WHITE, 40)
	if _botoes.has("novo"):
		_estilo(_botoes["novo"], Color(HUD.TINTA, 0.8), Color(1, 1, 1, 0.5), Color.WHITE, 26)
	queue_redraw()
	if avisa:
		escolheu.emit(escolhido)


func _dificulta(i: int, grava: bool = true) -> void:
	if grava:
		Nivel.escolhe(i)
	for k in 3:
		var sim: bool = k == Nivel.n
		_estilo(_botoes["nivel%d" % k], Nivel.CORES[k].darkened(0.15) if sim else Color(HUD.TINTA, 0.8), Color.WHITE if sim else Color(Nivel.CORES[k], 0.8), Color.WHITE if sim else Color(1, 1, 1, 0.75), 21)
	queue_redraw()


## Quanto o grupo de heróis fica para a direita do meio da tela.
func lado() -> float:
	return 0.0 if alta() else minf(size.x * 0.5 - 440.0, size.x * 0.19)


func _arruma() -> void:
	var w: float = size.x
	var h: float = size.y
	var passo: float = 1.25 * h / 4.33 # distância entre os heróis na tela
	for i in 4:
		var larg: float = minf(passo - 12.0, 224.0)
		_poe(Classe.TODAS[i], Vector2(w * 0.5 + lado() + (i - 1.5) * passo - larg * 0.5, h - 204), Vector2(larg, 56))
	_poe("jogar", Vector2(w - 338, h - 122), Vector2(290, 88))
	for i in 3:
		_poe("nivel%d" % i, Vector2(w - 762 + i * 134, h - 92), Vector2(126, 52))
	if _botoes.has("novo"):
		_poe("novo", Vector2(w - 320, 30), Vector2(268, 58))
	queue_redraw()


func _poe(n: String, p: Vector2, t: Vector2) -> void:
	(_botoes[n] as Button).position = p
	(_botoes[n] as Button).size = t


## Tela mais quadrada, como a do iPad: a logo fica em cima dos heróis em vez de ao lado.
func alta() -> bool:
	return size.x < size.y * 1.55


func _draw() -> void:
	var prop: float = LOGO.get_width() / float(LOGO.get_height())
	var alto: float = minf(size.y * 0.62, (size.x * 0.5 + lado() - size.y * 0.62 - 20.0) / prop)
	var onde := Vector2(18, (size.y - 150.0 - alto) * 0.5)
	if alta():
		alto = size.y * 0.29
		onde = Vector2((size.x - alto * prop) * 0.5, 8)
	draw_texture_rect(LOGO, Rect2(onde, Vector2(alto * prop, alto)), false)
	draw_rect(Rect2(0, size.y - 138, size.x, 138), Color(HUD.TINTA, 0.55))
	var d: Dictionary = Classe.DADOS[escolhido]
	var x: float = 52.0
	for i in 3:
		var y: float = size.y - 112 + i * 32
		HUD.escreve(self, Vector2(x, y), ["Ataque", "Poder", "Especial"][i], 24, Classe.cor(escolhido).lerp(Color.WHITE, 0.25), 0.0, 8)
		HUD.escreve(self, Vector2(x + 118, y), d["desc"][i], 24, Color.WHITE, 0.0, 8)
	HUD.escreve(self, Vector2(size.x - 565, size.y - 114), "Dificuldade", 22, Color(1, 1, 1, 0.9), 0.5, 8)
	HUD.escreve(self, Vector2(size.x - 565, size.y - 20), Nivel.FRASES[Nivel.n], 18, Nivel.CORES[Nivel.n].lerp(Color.WHITE, 0.45), 0.5, 6)
	HUD.escreve(self, Vector2(size.x - 48, size.y - 16), "versão " + (ProjectSettings.get_setting("application/config/version") as String), 18, Color(1, 1, 1, 0.7), 1.0, 6)
