"""Os quatro heróis multiversais. O desenho de cada traje e cabelo é pintado em trajes.py."""
from receitas import F, M, OLHAO, P
ELA = F(raca={"african": .55, "caucasian": .45}, pele="young_african_female", tom=(1.22, 1.16, 1.12), sobrancelha="eyebrow002", metros=1.74, detalhes=OLHAO)
ELE = M(idade=.41, raca={"caucasian": .75, "asian": .25}, pele="young_caucasian_male", olho="bluegreen", metros=1.78, detalhes=OLHAO, tom=(.93, .86, .82))
def TRAJE_F(desenho, cor): return [P("culturalibre_heroine_suit_1", None, 0, 3400, 1024, sob=True, desenho=desenho), P("culturalibre_heroine_boots_3", cor, .95, 1300, 256), P("culturalibre_hero-heroine_gloves_2", cor, .95, 1500, 256)]
def TRAJE_M(desenho, bota, tris): return [P("culturalibre_hero_suit_1", None, 0, tris, 1024, sob=True, desenho=desenho), P("culturalibre_hero_boots_3", bota, .95, 1200, 256)]
HEROIS = {
    "valete": ELE | dict(roupas=TRAJE_M("valete_traje", (.09, .09, .15), 3000) + [P("toigo_gloves_short", (.08, .08, .13), .95, 1200, 256),
        P("donitz_monk_robe", None, 0, 4200, 1024, desenho="valete_casaco", corta="casaco_aberto", forro=(.75, .06, .42))], cabelo=dict(n="culturalibre_hair_05", desenho="cabelo_valete"), cor_sob=(.07, .06, .08)),
    "mago": ELE | dict(olho="green", roupas=TRAJE_M("mago_traje", (.24, .13, .08), 2600) + [P("mindfront_kimono", None, 0, 4600, 1024, desenho="mago", corta="mago_corte", forro=(.03, .1, .09))],
        cabelo=dict(n="culturalibre_hair_06", desenho="cabelo_mago", tris=3000), cor_sob=(.5, .5, .5)),
    "trovao": ELA | dict(musculo=.62, metros=1.76, roupas=TRAJE_F("trovoada", (1.0, .82, .12)), cabelo=dict(n="cortu_strawberry_cloud_hair", desenho="cabelo_branco2", tris=3400, suave=True, incha=.012), cor_sob=(.1, .08, .16), olho="ice"),
    "flamejante": ELA | dict(raca={"caucasian": 1.0}, pele="young_caucasian_female2", tom=(1.0, .97, .96), musculo=.58, roupas=TRAJE_F("labareda", (.95, .55, .12)),
        cabelo=dict(n="culturalibre_hair_01", desenho="cabelo_fogo", tris=3400), cor_sob=(.45, .14, .07), olho="green"),
}
