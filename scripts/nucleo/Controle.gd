extends Node
## Comandos do jogador num lugar só. Teclado, toque (Toque.gd) e robô de teste escrevem aqui; o herói só lê.
## Teclado: WASD andar · Espaço pular · J/clique atacar · K escudo · L poder · Q segundo golpe · R especial · Shift rolar · E falar.

const TECLAS: Dictionary = {
	"atacar": [KEY_J], "pular": [KEY_SPACE], "rolar": [KEY_SHIFT], "escudo": [KEY_K], "poder": [KEY_L], "golpe": [KEY_Q], "especial": [KEY_R], "falar": [KEY_E, KEY_ENTER], "forja": [KEY_F], "olhar": [KEY_X],
}
const GUARDA: float = 0.18 # segundos em que um toque adiantado ainda vale

var mover_toque := Vector2.ZERO
var giro := Vector2.ZERO # quanto a câmera deve girar neste quadro
var robo: bool = false
var _segura: Dictionary = {}
var _pediu: Dictionary = {}


func mover() -> Vector2:
	if robo:
		return mover_toque
	var v := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	return (v + mover_toque).limit_length(1.0)


func aperta(acao: String) -> void:
	_pediu[acao] = GUARDA
	_segura[acao] = true


func solta(acao: String) -> void:
	_segura.erase(acao)


func segurando(acao: String) -> bool:
	return _segura.has(acao)


## Verdadeiro uma vez por aperto.
func usou(acao: String) -> bool:
	if _pediu.has(acao):
		_pediu.erase(acao)
		return true
	return false


func pediu(acao: String) -> bool:
	return _pediu.has(acao)


func limpa() -> void:
	_pediu.clear()
	_segura.clear()
	mover_toque = Vector2.ZERO
	giro = Vector2.ZERO


func _physics_process(delta: float) -> void:
	giro.x += (float(Input.is_physical_key_pressed(KEY_C)) - float(Input.is_physical_key_pressed(KEY_Z))) * 420.0 * delta
	for acao: String in _pediu.keys():
		_pediu[acao] = float(_pediu[acao]) - delta
		if float(_pediu[acao]) <= 0.0:
			_pediu.erase(acao)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and not ev.is_echo():
		var k := ev as InputEventKey
		for acao: String in TECLAS:
			if k.physical_keycode in (TECLAS[acao] as Array):
				if k.pressed:
					aperta(acao)
				else:
					solta(acao)
	elif ev.device != InputEvent.DEVICE_ID_EMULATION:
		if ev is InputEventMouseMotion and (ev as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT:
			giro += (ev as InputEventMouseMotion).relative
		elif ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if ev.is_pressed():
				aperta("atacar")
			else:
				solta("atacar")
