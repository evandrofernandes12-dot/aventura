"""Os quatro heróis multiversais. As placas e os tecidos de cada traje estão em visuais.py."""
from receitas import F, M, P
SERIO = [("eyebrows-left-down", .45), ("eyebrows-right-down", .45), ("mouth-compression", .25)]
FORTE = {"torso/torso-vshape-incr": .4, "torso/torso-muscle-pectoral-incr": .35, "neck/measure-neck-circ-incr": .65}
ELA = F(idade=.5, musculo=.7, proporcao=.85, busto=.3, metros=1.78, detalhes={"torso/torso-vshape-incr": .3, "neck/measure-neck-circ-incr": .2}, expr=SERIO, atlas=4096, reduz_tex=2048, pele_tam=2048, tex_cabelo=1024)
ELE = M(idade=.52, musculo=.8, peso=.5, proporcao=.8, metros=1.86, detalhes=FORTE | {"chin/chin-width-incr": .3, "chin/chin-jaw-drop-decr": .1}, expr=SERIO, atlas=4096, reduz_tex=2048, pele_tam=2048, tex_cabelo=1024)
def V(n, visual, tris, tam=2048, **k): return dict(n=n, visual=visual, tris=tris, tam=tam) | k
HEROIS = {
    "valete": ELE | dict(raca={"caucasian": .75, "asian": .25}, pele="young_caucasian_male", tom=(.72, .67, .63), olho="lightblue", sobrancelha="eyebrow006",
        roupas=[V("culturalibre_hero_suit_1", "valete", 2600, corta="gola_baixa", sob=True, placas=3600), V("culturalibre_hero_boots_3", "valete_bota", 1100, 1024, placas=900), V("toigo_gloves_short", "valete_luva", 1200, 512),
                V("donitz_monk_robe", "valete_casaco", 4200, corta="casaco_aberto", forro=(.045, .02, .035), placas=1800)], cabelo=dict(n="culturalibre_hair_05", desenho="cabelo_valete", tris=3200), cor_sob=(.07, .06, .07)),
    "mago": ELE | dict(idade=.58, raca={"caucasian": 1.0}, pele="middleage_caucasian_male", tom=(.72, .67, .63), olho="green",
        roupas=[V("culturalibre_hero_suit_1", "mago_baixo", 2200, corta="gola_baixa", sob=True, placas=1500), V("culturalibre_hero_boots_3", "mago_bota", 1100, 1024, placas=900), V("mindfront_kimono", "mago", 4600, corta="mago_corte", forro=(.03, .035, .03), placas=2200), V("toigo_gloves_short", "valete_luva", 1200, 512)],
        cabelo=dict(n="culturalibre_hair_02", desenho="cabelo_mago", tris=3000), cor_sob=(.4, .4, .41)),
    "trovao": ELA | dict(raca={"african": .55, "caucasian": .45}, pele="young_african_female", tom=(1.0, .99, .98), sobrancelha="eyebrow002", olho="ice",
        roupas=[V("culturalibre_heroine_suit_1", "trovao", 2800, corta="gola_baixa", sob=True, placas=5200), V("culturalibre_heroine_boots_3", "trovao_bota", 1200, 1024, placas=900), V("culturalibre_hero-heroine_gloves_2", "trovao_luva", 1500, 1024, placas=900)],
        cabelo=dict(n="cortu_strawberry_cloud_hair", desenho="cabelo_branco2", tris=3400, suave=True, incha=.012), cor_sob=(.1, .08, .1)),
    "flamejante": ELA | dict(raca={"caucasian": 1.0}, pele="young_caucasian_female2", tom=(.82, .75, .72), expr=[("eyebrows-left-down", .15), ("eyebrows-right-down", .15), ("mouth-corner-puller", .1)], olho="green",
        roupas=[V("culturalibre_heroine_suit_1", "flamejante", 2800, corta="gola_baixa", sob=True, placas=5200), V("culturalibre_heroine_boots_3", "flamejante_bota", 1200, 1024, placas=900), V("culturalibre_hero-heroine_gloves_2", "flamejante_luva", 1500, 1024, placas=900)],
        cabelo=dict(n="culturalibre_hair_01", desenho="cabelo_fogo", tris=3400), cor_sob=(.3, .1, .06)),
}
