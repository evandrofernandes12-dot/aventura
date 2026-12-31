class_name Classe
extends RefCounted
## Os quatro heróis multiversais. Cada um tem ataque, poder (botão roxo) e especial (botão dourado).

const TODAS: Array[String] = ["valete", "mago", "trovao", "flamejante"]
const ANTIGAS: Dictionary = {"guerreiro": "valete", "arqueiro": "trovao"} # progresso salvo até a versão 0.11
const DADOS: Dictionary = {
	"valete": {
		"nome": "Valete Neon", "curto": "Valete", "ela": false, "cor": Color(0.1, 0.85, 1.0),
		"desc": ["Bastão de neon", "Cartas dos quatro naipes", "Chuva de Baralhos"],
		"botao": "CARTAS", "tecla": "J atacar · K escudo · L cartas · Q onda · R especial", "alcance": 14.0, "recarga": 1.5, "botao2": "ONDA", "recarga2": 5.0,
		"arma": "Esse bastão de neon não é deste mundo. Só ele pode vencer as Sombras.",
		"dica": "Cada carta faz uma coisa: espadas corta, copas cura, ouros explode e paus prende! ONDA bate o bastão no chão e o som corre até os inimigos.",
		"golpe": "O golpe do bastão no chão", "bater": "bater o bastão no chão", "minha": "um bastão de neon", "melhora": "Bastão",
		"grito": "CHUVA DE BARALHOS!",
	},
	"mago": {
		"nome": "Mago das Runas", "curto": "Mago", "ela": false, "cor": Color(0.16, 0.85, 0.5),
		"desc": ["Runas de luz com as mãos", "Pedras que protegem", "Runa Gigante"],
		"botao": "PEDRAS", "tecla": "J runas (segure) · K escudo · L pedras · Q abismo · R especial", "alcance": 14.0, "recarga": 9.0, "botao2": "ABISMO", "recarga2": 5.0,
		"arma": "Essas runas nas suas mãos não são deste mundo. Só elas podem vencer as Sombras.",
		"dica": "Segure ATACAR para não parar. As PEDRAS giram em volta de você e seguram dois golpes! ABISMO abre o chão: eles caem num portal e despencam do céu.",
		"golpe": "O golpe das runas no chão", "bater": "bater as runas no chão", "minha": "runas nas mãos", "melhora": "Runas",
		"grito": "RUNA GIGANTE!",
	},
	"trovao": {
		"nome": "Trovão", "curto": "Trovão", "ela": true, "cor": Color(0.4, 0.66, 1.0),
		"desc": ["Raios que saem das mãos", "Tornado que puxa todos", "Tempestade"],
		"botao": "TORNADO", "tecla": "J raio (segure) · K escudo · L tornado · Q lança · R especial", "alcance": 11.0, "recarga": 7.0, "botao2": "LANÇA", "recarga2": 5.0,
		"arma": "Esses raios nas suas mãos não são deste mundo. Só eles podem vencer as Sombras.",
		"dica": "Segure ATACAR para não parar. O TORNADO puxa todo mundo para o mesmo lugar! LANÇA puxa um raio do céu e salta de inimigo em inimigo.",
		"golpe": "O golpe do trovão no chão", "bater": "bater o trovão no chão", "minha": "raios nas mãos", "melhora": "Raios",
		"grito": "TEMPESTADE!",
	},
	"flamejante": {
		"nome": "Flamejante", "curto": "Flamejante", "ela": true, "cor": Color(1.0, 0.42, 0.1),
		"desc": ["Bolas de fogo que explodem", "Ergue e arremessa com a mente", "Fênix de Fogo"],
		"botao": "ERGUER", "tecla": "J fogo (segure) · K escudo · L erguer · Q mente · R especial", "alcance": 11.5, "recarga": 6.0, "botao2": "MENTE", "recarga2": 6.0,
		"arma": "Esse fogo nas suas mãos não é deste mundo. Só ele pode vencer as Sombras.",
		"dica": "Segure ATACAR para não parar. ERGUER levanta até três inimigos. MENTE ergue o bando, choca um no outro e esmaga no chão!",
		"golpe": "O golpe de fogo no chão", "bater": "bater o fogo no chão", "minha": "fogo nas mãos", "melhora": "Chamas",
		"grito": "FÊNIX DE FOGO!",
	},
}


static func valida(c: String) -> String:
	c = ANTIGAS.get(c, c)
	return c if c in TODAS else "valete"


static func cor(c: String) -> Color:
	return DADOS[c]["cor"]
