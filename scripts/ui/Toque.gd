class_name Toque
extends Control
## Controles de toque: joystick nasce onde o dedo encosta (lado esquerdo), botões à direita, arrastar no resto gira a câmera.

const RAIO: float = 84.0
var jogo: Jogo
var ativo: bool = false      # aparelho de toque
var _joy: int = -1
var _joy_c := Vector2.ZERO
var _joy_p := Vector2.ZERO
var _cam: int = -1
var _cam_t: int = 0            # hora e lugar do último toque do lado da câmera (dois toques)
var _cam_p := Vector2.ZERO
var _dedos: Dictionary = {}  # dedo -> botão


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ativo = DisplayServer.is_touchscreen_available() or OS.has_feature("web_ios") or OS.has_feature("web_android") or jogo.arg("toque") != ""


## [centro, raio, texto, cor]
func botoes() -> Dictionary:
	var w: float = size.x
	var h: float = size.y
	if jogo.heroi != null and jogo.heroi.montaria != null:
		return {
			"atacar": [Vector2(w - 158, h - 150), 84.0, "INVESTIR", Color(0.86, 0.4, 0.16)],
			"pular": [Vector2(w - 336, h - 92), 58.0, "DESCER", Color(0.16, 0.62, 0.45)],
		}
	var b: Dictionary = {
		"atacar": [Vector2(w - 158, h - 150), 78.0, "ATACAR", Color(0.86, 0.24, 0.3)],
		"pular": [Vector2(w - 330, h - 92), 58.0, "NADAR" if Mundo.regiao == 6 else "VOAR" if jogo.heroi != null and jogo.heroi.tem_voo and not jogo.heroi.is_on_floor() else "PULAR", Color(0.16, 0.62, 0.45)],
		"rolar": [Vector2(w - 322, h - 222), 54.0, "IMPULSO" if jogo.heroi != null and jogo.heroi.tem_impulso and not jogo.heroi.is_on_floor() else "ROLAR", Color(0.18, 0.46, 0.8)],
		"escudo": [Vector2(w - 224, h - 322), 54.0, "ESCUDO", Color(1.0, 0.72, 0.1) if jogo.heroi != null and jogo.heroi.tem_sol and jogo.heroi.sol <= 0.0 else Color(0.62, 0.44, 0.2)],
		"poder": [Vector2(w - 88, h - 316), 54.0, str(Classe.DADOS[jogo.heroi.quem]["botao"]) if jogo.heroi != null else "PODER", Color(0.52, 0.3, 0.86)],
		"golpe": [Vector2(w - 92, h - 438), 54.0, str(Classe.DADOS[jogo.heroi.quem]["botao2"]) if jogo.heroi != null else "GOLPE", Color(0.62, 0.2, 0.24)],
		"especial": [Vector2(w - 364, h - 348), 56.0, "ESPECIAL", Color(1.0, 0.66, 0.08)],
	}
	if jogo.pode_forja():
		b["forja"] = [HUD.onde_forja(size), 38.0, "FORJA", Color(0.95, 0.62, 0.15) if Melhoria.pode_algo() else Color(0.35, 0.28, 0.5)]
	if jogo.perto_de != null:
		b["falar"] = [Vector2(w * 0.5, h - 96), 66.0, jogo.perto_de.get_meta("acao", "FALAR") as String, Color(0.95, 0.72, 0.2)]
	return b


func _input(ev: InputEvent) -> void:
	if not visible:
		return
	if ev is InputEventScreenTouch:
		var e := ev as InputEventScreenTouch
		if e.pressed:
			_encosta(e.index, e.position)
		else:
			_larga(e.index)
	elif ev is InputEventScreenDrag:
		var e := ev as InputEventScreenDrag
		if e.index == _joy:
			_joy_p = e.position
			var d: Vector2 = _joy_p - _joy_c
			if d.length() > RAIO * 1.35: # o centro acompanha o dedo
				_joy_c = _joy_p - d.normalized() * RAIO * 1.35
				d = _joy_p - _joy_c
			Controle.mover_toque = (d / RAIO).limit_length(1.0) if d.length() > 10.0 else Vector2.ZERO
		elif e.index == _cam:
			Controle.giro += e.relative
	queue_redraw()


func _encosta(i: int, p: Vector2) -> void:
	ativo = true
	var b: Dictionary = botoes()
	for nome: String in b:
		if p.distance_to(b[nome][0]) < float(b[nome][1]) + 14.0:
			_dedos[i] = nome
			Controle.aperta(nome)
			return
	if p.x < size.x * 0.42: # esse lado é só de andar: dedo a mais aqui nunca gira a câmera
		if p.y < size.y * 0.24:
			return
		_joy = i
		_joy_c = p
		_joy_p = p
	else:
		_cam = i
		var agora: int = Time.get_ticks_msec()
		if agora - _cam_t < 330 and p.distance_to(_cam_p) < 90.0 and jogo.camera != null:
			jogo.camera.olha_objetivo()
			agora = 0
		_cam_t = agora
		_cam_p = p


func _larga(i: int) -> void:
	if _dedos.has(i):
		Controle.solta(_dedos[i])
		_dedos.erase(i)
	if i == _joy:
		_joy = -1
		Controle.mover_toque = Vector2.ZERO
	if i == _cam:
		_cam = -1


func solta_tudo() -> void:
	_joy = -1
	_cam = -1
	_dedos.clear()
	Controle.limpa()


func _process(_dt: float) -> void:
	if visible and ativo:
		queue_redraw()


func _draw() -> void:
	if not ativo:
		return
	var c: Vector2 = _joy_c if _joy >= 0 else Vector2(178, size.y - 168)
	draw_circle(c, RAIO + 18, Color(0.05, 0.03, 0.12, 0.3))
	draw_arc(c, RAIO + 18, 0, TAU, 48, Color(1, 1, 1, 0.45), 3.0, true)
	var p: Vector2 = c + Controle.mover_toque * RAIO
	draw_circle(p, 40, Color(1, 1, 1, 0.55 if _joy >= 0 else 0.35))
	var b: Dictionary = botoes()
	for nome: String in b:
		var a: Array = b[nome]
		var aperta: bool = nome in _dedos.values()
		var r: float = float(a[1]) * (0.92 if aperta else 1.0)
		var cor: Color = a[3]
		var fraco: bool = jogo.heroi != null and (nome == "poder" and not jogo.heroi.tem_poder() or nome == "golpe" and not jogo.heroi.tem_golpe() or nome == "especial" and not jogo.heroi.tem_especial())
		draw_circle(a[0] + Vector2(0, 5), r, Color(0, 0, 0, 0.3))
		draw_circle(a[0], r, Color(cor, 0.3 if fraco else (0.95 if aperta else 0.72)))
		if nome in ["poder", "golpe", "especial"] and jogo.heroi != null:
			HUD.enche(self, a[0], r, jogo.heroi, nome)
		else:
			draw_arc(a[0], r - 2, 0, TAU, 48, Color(1, 1, 1, 0.8), 3.0, true)
		HUD.escreve(self, a[0], a[2], 25 if r > 70 else 16 if r < 45 else 16 if (a[2] as String).length() > 8 else 18 if (a[2] as String).length() > 6 else 20, Color.WHITE, 0.5)
