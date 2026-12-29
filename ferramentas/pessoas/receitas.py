"""Quem é quem: corpo, pele, cabelo e roupa de cada personagem (peças CC0 do MakeHuman)."""
OURO = (.86, .62, .24)
def F(**k): return dict(genero=0.0, idade=.45, musculo=.5, peso=.45, altura=.5, proporcao=.85, raca={"caucasian": 1.0}, busto=.35, olho="brown", cilios="eyelashes03", sobrancelha="eyebrow002") | k
def M(**k): return dict(genero=1.0, idade=.46, musculo=.64, peso=.5, altura=.5, proporcao=.8, raca={"caucasian": 1.0}, olho="brown", sobrancelha="eyebrow006") | k
def crianca(b, **k): return b | dict(idade=.2, musculo=.5, peso=.55, busto=.5, proporcao=.5, qualidade=.7, reduz_tex=1024) | k
OLHAO = {"eyes/l-eye-scale-incr": .45, "eyes/r-eye-scale-incr": .45}
def P(n, c=None, f=.8, tris=2000, tam=512, **k): return dict(n=n, cor=c, forca=f, tris=tris, tam=tam) | k
def CALCA(c, f=.85, **k): return P("rehmanpolanski_viking_pants", c, f, 800, acima=.72) | k
def TUNICA(a, b, c=OURO, f=.92, **k): return dict(n="rehmanpolanski_viking_tunic", cores=(a, b, c), forca=f, tris=3000, tam=1024) | k
def BOTA_M(c, f=.5): return P("culturalibre_male_boots", c, f, 1800)
def BOTA_V(c, f=.4): return P("rehmanpolanski_viking_boots", c, f, 1700)
def LUVA(c, f=.9): return P("toigo_gloves_short", c, f, 1300, 256)
def MANTO(a, b, c=OURO, f=.9, **k): return dict(n="donitz_monk_robe", cores=(a, b, tuple(min(1, x * 1.3 + .04) for x in b)), forca=f, tris=3800, tam=1024) | k
def SAIA(c, f=.94): return P("toigo_long_full_skirt", c, f, 1500, contraste=.35)
def SUETER(c, f=.85, **k): return P("toigo_fisherman_sweater", c, f, 1700, sob=True) | k
def CAB(n, c, f=.97, **k): return dict(n=n, cor=c, forca=f, contraste=.65) | k
def BAIXA(c): return P("toigo_ankle_boots_male", c, .8, 900)
COURO, ESCURO = (.36, .2, .11), (.2, .12, .08)

NARA = F(raca={"african": .55, "caucasian": .45}, pele="young_african_female", tom=(1.22, 1.16, 1.12), sobrancelha="eyebrow002", metros=1.74, detalhes=OLHAO,
         cabelo=CAB("rehmanpolanski_hair_bun_brown", (.15, .085, .055), incha=.012), cor_sob=(.08, .05, .04))
TEO = M(idade=.41, raca={"caucasian": .75, "asian": .25}, pele="young_caucasian_male", olho="bluegreen", metros=1.78, detalhes=OLHAO,
        cabelo=CAB("culturalibre_hair_05", (.12, .085, .075)), cor_sob=(.09, .07, .07))
R = {
    "nara_guerreiro": NARA | dict(roupas=[CALCA((.6, .5, .38)), TUNICA((.05, .07, .2), (.16, .27, .56)), BOTA_M(COURO), LUVA((.3, .17, .1))]),
    "nara_arqueiro": NARA | dict(roupas=[CALCA((.42, .32, .22)), TUNICA((.06, .13, .07), (.17, .42, .22), (.88, .76, .48)), BOTA_M(COURO), LUVA((.36, .22, .12))]),
    "nara_mago": NARA | dict(roupas=[MANTO((.14, .05, .24), (.4, .18, .6), (.95, .6, .8)), BAIXA((.3, .16, .2)), LUVA((.25, .12, .3))]),
    "teo_guerreiro": TEO | dict(roupas=[CALCA((.2, .25, .36)), TUNICA((.16, .07, .03), (.74, .31, .1)), BOTA_M((.3, .17, .1)), LUVA((.22, .14, .1))]),
    "teo_arqueiro": TEO | dict(roupas=[CALCA((.3, .25, .2)), TUNICA((.1, .13, .04), (.38, .47, .15), (.92, .7, .35)), BOTA_M((.3, .17, .1)), LUVA((.3, .18, .1))]),
    "teo_mago": TEO | dict(roupas=[MANTO((.03, .06, .2), (.12, .24, .58)), BAIXA((.2, .15, .14)), LUVA((.12, .14, .3))]),
    # Vila do Presente
    "odila": F(idade=.93, pele="old_caucasian_female", olho="grey", sobrancelha="eyebrow003", roupas=[SAIA((.36, .2, .46)), SUETER((.55, .42, .66)), P("shoes03", None)],
               cabelo=CAB("rehmanpolanski_hair_bun_brown", (.82, .82, .86)), cor_sob=(.6, .6, .62)),
    "bento": M(idade=.66, peso=.68, raca={"african": 1.0}, pele="middleage_african_male", barba=[(.2, .18, .18), .02], roupas=[P("male_worksuit01", (.2, .42, .5), .75, 2600, 1024), P("shoes01", None)],
               cabelo=CAB("short04", (.16, .14, .14)), cor_sob=(.12, .1, .1)),
    "cora": crianca(F(pele="toigo_light_skin_female_freckles", olho="green"), roupas=[SAIA((.32, .62, .42)), SUETER((.93, .86, .7)), P("toigo_ankle_boots_female", COURO, .8, 900)],
                    cabelo=CAB("elvs_double_mh_braid", (.7, .29, .1), contraste=.3), cor_sob=(.5, .24, .1)),
    # Norte
    "astrid": F(musculo=.68, pele="young_caucasian_female", olho="lightblue", roupas=[CALCA((.36, .3, .32)), TUNICA((.09, .16, .26), (.3, .5, .68), (.9, .86, .74)), BOTA_V((.45, .3, .2)), P("javherre_casco_caballero_templario_templar_knight_helmet", None, 0, 1200)],
                cabelo=CAB("elvs_double_mh_braid", (.86, .63, .3), contraste=.3), cor_sob=(.6, .42, .2)),
    "ulfo": M(idade=.6, musculo=.85, peso=.75, pele="middleage_caucasian_male", olho="green", barba=[(.68, .27, .1), .09], roupas=[CALCA((.3, .32, .4)), TUNICA((.18, .07, .06), (.56, .24, .2)), BOTA_V((.36, .24, .17)), P("javherre_casco_caballero_templario_templar_knight_helmet", None, 0, 1200)],
              cabelo=CAB("sonntag78_junglebook_hair", (.66, .27, .1)), cor_sob=(.5, .22, .1)),
    "liv": crianca(F(pele="young_caucasian_female", olho="blue"), roupas=[SAIA((.62, .3, .55)), SUETER((.88, .84, .78)), BOTA_V((.5, .34, .24))], cabelo=CAB("braid01", (.9, .76, .48), contraste=.3), cor_sob=(.65, .5, .3)),
    # Vale dos Dentes
    "kira": F(musculo=.75, raca={"african": .4, "caucasian": .6}, pele="young_african_female", tom=(1.5, 1.35, 1.25), olho="green", roupas=[P("wdg_mycenaean_tunic", (.8, .47, .17), .9, 2200, contraste=1.6), CALCA((.42, .26, .16)), BOTA_V((.62, .48, .32))],
              cabelo=CAB("cortu_shaggy_green_hair", (.55, .17, .08)), cor_sob=(.4, .14, .08)),
    "grum": M(idade=.58, musculo=.95, peso=.72, pele="middleage_caucasian_male", tom=(.86, .78, .72), barba=[(.16, .1, .08), .08], roupas=[CALCA((.42, .28, .2)), TUNICA((.12, .15, .08), (.36, .48, .28), (.82, .66, .42)), BOTA_V((.5, .36, .24))],
              cabelo=CAB("cortu_shaggy_green_hair", (.17, .11, .09)), cor_sob=(.15, .1, .08)),
    "pipo": crianca(M(raca={"african": .7, "caucasian": .3}, pele="young_african_male", tom=(1.3, 1.22, 1.18)), roupas=[P("elvs_crude_t-shirt_male", (.2, .5, .54), .9, 900, sob=True), P("toigo_harem_pants", (.75, .56, .28), .9, 1300, contraste=.4), P("toigo_flats", COURO, .9, 700)],
                    cabelo=CAB("cortu_short_messy_hair", (.12, .08, .08)), cor_sob=(.1, .07, .06)),
    # Império do Sol Parado
    "zahra": F(raca={"african": .5, "caucasian": .5}, pele="young_african_female", tom=(1.45, 1.36, 1.25), olho="bluegreen", roupas=[P("wdg_mycenaean_tunic", (.93, .89, .8), .8, 2200, sob=True), SAIA((.08, .5, .54), .92), P("toigo_flats", OURO, .8, 700)],
               cabelo=CAB("toigo_blunt_bob_with_bangs", (.07, .055, .075)), cor_sob=(.06, .05, .05)),
    "habib": M(idade=.6, peso=.78, pele="middleage_caucasian_male", tom=(.84, .74, .66), barba=[(.15, .1, .09), .035], roupas=[MANTO((.2, .06, .15), (.56, .22, .45)), P("shoes01", None)],
               cabelo=CAB("short04", (.13, .09, .08)), cor_sob=(.12, .08, .07)),
    "ziza": crianca(F(raca={"african": .5, "caucasian": .5}, pele="young_african_female", tom=(1.4, 1.3, 1.2)), roupas=[SAIA((.93, .47, .2), .92), P("joepal_crude_t-shirt_female", (.95, .84, .6), .9, 900, sob=True), P("toigo_flats", COURO, .8, 700)],
                    cabelo=CAB("toigo_blunt_bob_with_bangs", (.09, .065, .08)), cor_sob=(.08, .06, .06)),
    # Ilhas do Amanhã
    "iris": F(raca={"asian": .5, "african": .5}, pele="young_asian_female", olho="deepblue", roupas=[dict(n="thegreatengineer_galactic_warrior_uniform", tris=4200, tam=1024), P("culturalibre_heroine_boots_3", (.9, .9, .96), .9, 1200)], cabelo=CAB("culturalibre_hair_06", (.1, .5, .95)), cor_sob=(.1, .35, .6)),
    "zeca": M(musculo=.7, pele="young_caucasian_male", tom=(.62, .8, .92), olho="ice", roupas=[P("joachip_cyborg_suit", (.42, .6, .7), .6, 5200, 1024)], cabelo=CAB("short04", (.4, .42, .55)), cor_sob=(.3, .3, .4)),
    "lumi": crianca(F(pele="young_asian_female", olho="bluegreen"), roupas=[SUETER((1.0, .8, .25), sob=False), P("toigo_wool_pants", (.2, .5, .64), .9, 900, sob=True), P("culturalibre_heroine_boots_3", (.9, .9, .96), .9, 1200)],
                    cabelo=CAB("culturalibre_hair_06", (1.0, .42, .72)), cor_sob=(.7, .3, .5)),
    # Torre
    "rainha": F(idade=.52, altura=.7, peso=.4, pele="young_caucasian_female", tom=(.93, .87, 1.0), olho="deepblue", expr=[("eyebrows-left-down", .7), ("eyebrows-right-down", .7), ("mouth-depression", .25)],
                roupas=[P("culturalibre_heroine_suit_1", (.17, .06, .32), .95, 2600, sob=True), P("toigo_halter_dress_with_fluted_skirt", (.3, .1, .52), .96, 2600, 1024, contraste=.14), P("toigo_ankle_boots_female", (.16, .07, .28), .9, 700)],
                cabelo=CAB("long01", (.24, .07, .4)), cor_sob=(.2, .08, .3)),
    "aurora": F(idade=.9, pele="old_caucasian_female", olho="ice", sobrancelha="eyebrow003", roupas=[MANTO((.32, .2, .44), (.66, .48, .82), (.97, .88, .62)), P("toigo_flats", COURO, .8, 700)], cabelo=CAB("long01", (.9, .9, .97)), cor_sob=(.7, .7, .76)),
}
for n, r in R.items():
    if n.split("_")[0] not in ("nara", "teo"): r.setdefault("qualidade", .85)
RECEITAS = R
