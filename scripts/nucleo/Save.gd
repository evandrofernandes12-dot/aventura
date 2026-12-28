extends Node
## Progresso salvo. NUNCA mudar a pasta (project.godot) nem este arquivo depois do lançamento.

const ARQUIVO: String = "user://progresso.cfg"
var _cfg := ConfigFile.new()


func _ready() -> void:
	_cfg.load(ARQUIVO)


func le(chave: String, padrao: Variant) -> Variant:
	return _cfg.get_value("jogo", chave, padrao)


func grava(chave: String, valor: Variant) -> void:
	_cfg.set_value("jogo", chave, valor)
	_cfg.save(ARQUIVO)
