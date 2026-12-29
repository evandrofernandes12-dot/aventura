class_name Menu
extends Control
## Tela inicial: escolher Nara ou Téo, a classe e jogar.

const LOGO: Texture2D = preload("res://assets/icone/logo.webp")
signal escolheu(id: String)
signal jogar(continua: bool)
var jogo: Jogo
var escolhido: String = "nara"
var classe: String = "guerreiro"
var _botoes: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	escolhido = Save.le("heroi", "nara")
	for id: String in ["nara", "teo"]:
		_botoes[id] = _botao({"nara": "Nara", "teo": "Téo"}[id], func() -> void: _pega(id))
	classe = Classe.valida(jogo.arg("classe") if jogo.arg("classe") != "" else str(Save.le("classe", "guerreiro")))
	for c in Classe.TODAS:
		_botoes[c] = _botao("", func() -> void: _pega_classe(c))
	var tem: bool = int(Save.le("fase", 0)) > 0
	_botoes["jogar"] = _botao("Continuar" if tem else "Jogar", func() -> void: jogar.emit(tem))
	if tem:
		_botoes["novo"] = _botao("Começar de novo", func() -> void: jogar.emit(false))
	resized.connect(_arruma)
	_arruma()
	_pega(escolhido, false)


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
	escolhido = id
	for k: String in ["nara", "teo"]:
		var sim: bool = k == id
		_estilo(_botoes[k], HUD.OURO if sim else Color(HUD.TINTA, 0.8), Color.WHITE if sim else HUD.OURO, HUD.TINTA if sim else Color.WHITE, 36)
	_estilo(_botoes["jogar"], Color(0.8, 0.2, 0.3), Color.WHITE, Color.WHITE, 40)
	if _botoes.has("novo"):
		_estilo(_botoes["novo"], Color(HUD.TINTA, 0.8), Color(1, 1, 1, 0.5), Color.WHITE, 26)
	for c in Classe.TODAS:
		var sim: bool = c == classe
		(_botoes[c] as Button).text = Classe.nome(c, id)
		_estilo(_botoes[c], Color(0.52, 0.3, 0.86) if sim else Color(HUD.TINTA, 0.8), Color.WHITE if sim else Color(0.75, 0.6, 1.0), Color.WHITE, 30)
	queue_redraw()
	if avisa:
		escolheu.emit(id)


func _pega_classe(c: String) -> void:
	classe = c
	_pega(escolhido)


func _arruma() -> void:
	var w: float = size.x
	var h: float = size.y
	_poe("nara", Vector2(w * 0.5 - 400, h - 104), Vector2(210, 76))
	_poe("teo", Vector2(w * 0.5 + 190, h - 104), Vector2(210, 76))
	_poe("jogar", Vector2(w * 0.5 - 155, h - 112), Vector2(310, 92))
	for i in 3:
		_poe(Classe.TODAS[i], Vector2(w - 300, h * 0.5 - 116 + i * 78), Vector2(236, 66))
	if _botoes.has("novo"):
		_poe("novo", Vector2(w - 320, 46), Vector2(268, 62))
	queue_redraw()


func _poe(n: String, p: Vector2, t: Vector2) -> void:
	(_botoes[n] as Button).position = p
	(_botoes[n] as Button).size = t


## Tela mais quadrada, como a do iPad: a logo fica em cima dos heróis em vez de ao lado.
func alta() -> bool:
	return size.x < size.y * 1.55


func _draw() -> void:
	var alto: float = minf(size.y * 0.74, (size.x * 0.5 - size.y * 0.16 - 24.0) * LOGO.get_height() / LOGO.get_width())
	var onde := Vector2(24, (size.y - 110.0 - alto) * 0.5)
	if alta():
		alto = size.y * 0.41
		onde = Vector2((size.x - alto * LOGO.get_width() / LOGO.get_height()) * 0.5, 10)
	draw_texture_rect(LOGO, Rect2(onde, Vector2(alto * LOGO.get_width() / LOGO.get_height(), alto)), false)
	HUD.escreve(self, Vector2(size.x * 0.5, size.y - 134), "Escolha seu herói", 27, Color.WHITE, 0.5, 9)
	HUD.escreve(self, Vector2(size.x - 182, size.y * 0.5 - 142), "Escolha a classe", 27, Color.WHITE, 0.5, 9)
	var linhas: PackedStringArray = (Classe.DADOS[classe]["desc"] as String).split("\n")
	for i in linhas.size():
		HUD.escreve(self, Vector2(size.x - 182, size.y * 0.5 + 146 + i * 30), linhas[i], 22, HUD.OURO if i == 0 else Color.WHITE, 0.5, 8)
	var pet: Dictionary = Pet.DADOS[classe]
	HUD.escreve(self, Vector2(size.x - 182, size.y * 0.5 + 214), "%s, %s" % [pet["nome"], pet["desc"]], 24, HUD.OURO, 0.5, 8)
	HUD.escreve(self, Vector2(size.x - 182, size.y * 0.5 + 242), pet["faz"], 20, Color.WHITE, 0.5, 8)
	HUD.escreve(self, Vector2(52, size.y - 30), "versão " + (ProjectSettings.get_setting("application/config/version") as String), 22, Color(1, 1, 1, 0.8), 0.0, 6)
