"""O figurino dos heróis: que placas cada um usa, de que material e onde acende luz."""
import numpy as np
from armadura import *
import trajes as T
def risco(cor, alt, d, larg, fundo, esc=.35):
    g = np.exp(-(d / larg) ** 2); return mistura(cor, cor * esc, g), alt - g * fundo
def malha_couro(c, cor, rug, met, alt, luz, r):
    """roupa de baixo: tronco e braços acolchoados em losango, costuras e couro liso nas pernas"""
    t = c.braco < .5; q = np.where(t, c.X, c.br[1] * .05); h = np.where(t, c.y, c.br[0]); p1, p2 = (q + h * .8) / .03, (q - h * .8) / .03
    d = np.minimum(np.abs(p1 - np.round(p1)), np.abs(p2 - np.round(p2))) * .023; pern = (c.perna > .5) | (c.v < -.02); d = np.where(pern, 1, d)
    cor, alt = risco(cor, alt, d, .0022, .0016, .45); alt = alt + np.where(pern, 0, .0012 * np.clip(d / .011, 0, 1))
    g = np.minimum(np.abs(np.abs(c.co[1]) - 1.55) * .07, np.abs(np.abs(c.ca[1]) - 1.55) * .05); g = np.where(pern, g, 1); cor, alt = risco(cor, alt, g, .0022, .0018)
    dobra = np.sin(c.co[0] * 130 + 3 * r[0] * 4) * np.exp(-((c.co[0] - c.co[2]) / .07) ** 2) + np.sin(c.br[0] * 140 + 9 * r[0]) * np.exp(-((c.br[0] - c.br[2]) / .06) ** 2); alt = alt + dobra * .0011
    rug = np.where(pern, .55 + .25 * r[1], rug); return cor * np.where(pern, .8, 1)[:, None], rug, met, alt, luz
def escamas(c, u, v, pu, pv):
    f, borda, _ = T.penas(u, v, pu, pv); return f, borda
def debrum(c): return np.where((c.ax < .19), .009 - np.abs(T.gola_baixa(c.p, c.w, c.jt) - .011), -1)
def cinta(c, t, a, larg=.013): return larg - np.abs(t[0] - a)

# ---------------------------------------------------------------- VALETE: sobretudo de couro preto, colete de aço e um fio de neon
ACO, NEGRO = (.33, .35, .39), (.13, .135, .155)
CIANO = (.05, .75, .95)
def naipe(c):  # losango de ouros gravado no peito
    return np.where(c.fr, np.abs(np.abs(c.p[:, 0]) / .038 + np.abs(c.u - .74) * c.L / .058 - 1) * .03, 1)
def colete(c): return c.torso([(0, .9), (.3, .94), (.75, .99), (1.2, .86), (1.24, .66), (1.0, .53), (0, .5)])
VALETE = dict(base=(.05, .052, .062), tipo="pano", tinta=malha_couro, relevo=1.0, placas=[
    P("debrum", f=debrum, cor=(.1, .1, .115), h=.007, chanfro=.003), P("abd1", f=abd(0), cor=NEGRO, h=.008), P("abd2", f=abd(1), cor=NEGRO, h=.007), P("abd3", f=abd(2), cor=NEGRO, h=.006), P("rins", f=rins, cor=NEGRO, h=.008),
    P("peito", f=colete, cor=ACO, h=.013, filete=(.1, .1, .115), luz=naipe, cor_luz=CIANO, risca=lambda c: np.where(c.fr, np.abs(c.lx - .72 - .5 * (c.u - .7)) * .15, 1)),
    P("costas", f=lombo, cor=NEGRO, h=.01), P("cinto", f=cinto, cor=(.1, .07, .05), mat="couro", h=.008, chanfro=.004), P("fivela", f=fivela, cor=(.42, .43, .46), h=.016, chanfro=.005),
    P("coxa", f=coxa, cor=NEGRO, h=.01, risca=lambda c: np.abs(c.co[0] - .2)), P("joelho", f=joelho, cor=ACO, h=.016, bojo=.008)])
def couro_casaco(c, cor, rug, met, alt, luz, r):
    s = T.casaco_aberto(c.p, c.w, c.jt); cor, alt = risco(cor, alt, s - .02, .0018, .0014); borda = np.clip(1 - np.abs(s - .008) / .006, 0, 1); luz = luz + np.array(CIANO) * (np.exp(-((s - .012) / .0022) ** 2) * (s > 0) * .8)[:, None]
    g = np.where(c.braco < .5, np.abs(np.abs(c.lx) - 2.3) * .15, np.abs(np.abs(c.br[1]) - 1.5) * .06); cor, alt = risco(cor, alt, g, .002, .0016)
    x, y = c.ax, c.y - (c.m["omb"] - .3); ou = np.abs(x / .1 + np.abs(y) / .15 - 1) * .08; ou = np.minimum(ou, np.abs(x / .1 + np.abs(y) / .15 - .55) * .08 + .001); g = np.where((c.braco < .5) & ~c.fr, np.exp(-(ou / .0042) ** 2), 0); cor = mistura(cor, (.5, .05, .1), g); luz = luz + np.array((.9, .07, .16)) * (g * .75)[:, None]; alt = alt - g * .001
    v = ruido(c.p * [1, .35, 1], 16); alt = alt + (v - .5) * .006; gasto = np.clip((r[1] - .62) * 3, 0, 1) * np.clip((r[0] - .35) * 3, 0, 1); cor = mistura(cor, cor * 2.3, gasto * .6); rug = rug - .18 * gasto
    cor = mistura(cor, (.13, .115, .1), np.clip((.35 - c.y) / .3, 0, 1) * r[1]); return cor, rug, met, alt, luz
VALETE_CASACO = dict(base=(.105, .098, .112), tipo="couro", tinta=couro_casaco, placas=[
    P("ombro2", f=ombro(.07, .17), cor=NEGRO, h=.012), P("ombro1", f=ombro(.0, .115, .5), cor=ACO, h=.022, bojo=.008, filete=(.1, .1, .115)),
    P("tira", f=lambda c: np.minimum(cinta(c, c.br, .215, .011), .125 - c.br[3]), cor=(.11, .075, .05), mat="couro", h=.006, chanfro=.003), P("braco", f=antebraco(.28, .72), cor=NEGRO, h=.012, luz=lambda c: np.where(np.abs(c.an[0] / c.an[2] - .5) < .16, np.abs(c.an[1]) * .05, 1), cor_luz=CIANO)])
def bota(cor, tira=(.1, .07, .05), luz=None): return dict(base=(.05, .046, .046), tipo="couro", placas=[P("canela", f=canela(), cor=cor, h=.013, bojo=.007, risca=lambda c: np.abs(np.abs(c.ca[1]) - .5) * .05) | (dict(luz=luz[0], cor_luz=luz[1]) if luz else {}),
    P("cinta", f=lambda c: np.minimum(cinta(c, c.ca, .3, .011), .12 - c.ca[3]), cor=tira, mat="couro", h=.006, chanfro=.003)])

# ---------------------------------------------------------------- MAGO: manto verde-escuro pesado, couro, bronze velho, runas gravadas
BRONZE, JADE = (.34, .25, .14), (.1, .8, .45)
def manto(c, cor, rug, met, alt, luz, r):
    x, y, z, ax = c.p[:, 0], c.y, c.p[:, 2], c.ax; m = c.m; q = m["q"]; y0 = m["omb"]; t = c.braco < .5; fr = z > c.jt["tronco"][2]; OU = np.array((.36, .27, .13))
    v = ruido(c.p * [1, .25, 1], 14); alt = alt + (v - .5) * .008; cor = cor * (.75 + .5 * v)[:, None]; tr = (np.sin(c.p[:, 0] * 900) * np.sin(y * 900)); alt = alt + tr * .0002
    cx = np.interp(y, [q - .3, q + .1, y0 - .05, y0 + .05], [.115, .062, .075, .07]); u = ax - cx; f = t & fr; L = .03
    cor = mistura(cor, (.06, .052, .042), np.where(f, T.dentro(np.abs(u) - L), 0)); fil = np.where(f, T.faixa(np.abs(u) - L, .003), 0); cor = mistura(cor, OU, fil); met = mistura(met, .85, fil); rug = mistura(rug, .4, fil); alt = alt + fil * .0015
    rn = np.where(f, T.dentro(T.runa(u, y, .036, .075, 1) - .0024), 0); cor = mistura(cor, OU * 1.1, rn); met = mistura(met, .8, rn); luz = luz + np.array(JADE) * (rn * .55 * degrau(q - .5, q + .1, y))[:, None]
    d = np.where(t & ~fr, s_estrela(x, y0 - .19 - y), 1); g = np.exp(-(d / .0042) ** 2); cor = mistura(cor, OU, g); met = mistura(met, .8, g); alt = alt + g * .0012; luz = luz + np.array(JADE) * (np.exp(-(d / .003) ** 2) * .85)[:, None]
    b = y[t].min(); g = np.where(t, T.faixa(y - b - .1, .003) + T.faixa(y - b - .012, .012), 0); cor = mistura(cor, OU, g); met = mistura(met, .8, np.clip(g, 0, 1)); suj = np.clip((b + .3 - y) / .3, 0, 1) * r[1]; cor = mistura(cor, (.09, .08, .06), np.where(t, suj, 0)); return cor, rug, met, alt, luz
def runas_braco(c): return T.runa(c.an[0] - c.an[2] * .5, c.an[1] * .045 + .2, .05, .055)
MAGO = dict(base=(.034, .08, .06), tipo="pano", tinta=manto, placas=[
    P("ombro3", f=ombro(.12, .19), cor=(.1, .068, .045), mat="couro", h=.012), P("ombro2", f=ombro(.05, .14), cor=(.115, .078, .05), mat="couro", h=.017), P("ombro1", f=ombro(-.02, .085, .5), cor=BRONZE, h=.024, bojo=.008, risca=lambda c: T.runa(c.br[0] - .035, c.br[1] * .07 + .2, .05, .06)),
    P("cinto", f=lambda c: np.where(c.braco < .5, .036 - np.abs(c.v - .09), -1), cor=(.1, .066, .042), mat="couro", h=.011, risca=lambda c: np.abs(np.abs(c.v - .09) - .024)), P("fivela", f=lambda c: np.where(c.fr, .046 - np.hypot(c.p[:, 0], c.v - .09), -1), cor=BRONZE, h=.022, chanfro=.005, luz=lambda c: np.abs(np.hypot(c.p[:, 0], c.v - .09) - .02), cor_luz=JADE, larg=.004)])
MAGO_BAIXO = dict(base=(.05, .052, .05), tipo="pano", tinta=malha_couro, placas=[P("debrum", f=debrum, cor=(.2, .15, .08), h=.006, chanfro=.003), P("braco", f=antebraco(.35, .98, 3.3), cor=BRONZE, h=.012, luz=runas_braco, cor_luz=JADE)])

# ---------------------------------------------------------------- TROVÃO: aço azulado, malha escura, relâmpago só na fresta das placas
AZUL, FERRO, RAIO = (.17, .22, .31), (.4, .43, .48), (.35, .7, 1.0)
def brilha(c, cor, luz, g, tom, larg):  # o símbolo também passa por cima do tecido, fora da placa
    k = np.exp(-(nas_costas(c, g) / larg) ** 2); return mistura(cor, np.array(tom) * .8, k), luz + np.array(tom) * k[:, None]
def nas_costas(c, g):  # símbolo grande no meio das costas (x, y para baixo, em metros)
    return np.where((c.braco < .5) & ~c.fr, g(c.p[:, 0], c.m["omb"] - (.21 if g is s_raio else .25) - c.y), 1)
def s_raio(x, y): return T.linha(x, y, [(.045, -.13), (-.04, .012), (.028, .0), (-.045, .14)])
def s_estrela(x, y): r = np.hypot(x, y); return np.min([np.abs(r - .125), np.abs(r - .104), T.linha(x, y, [(.102 * np.sin(k * 4 * np.pi / 7), -.102 * np.cos(k * 4 * np.pi / 7)) for k in range(8)])], 0)
def s_fenix(x, y): x = np.abs(x); return np.min([T.linha(x, y, l) for l in ([(0, -.08), (0, .055)], [(0, -.01), (.05, -.062), (.125, -.088)], [(0, .012), (.05, -.03), (.108, -.048)], [(0, .035), (.042, .0), (.084, -.008)], [(0, .055), (.017, .13)], [(0, .055), (.042, .095)], [(0, -.08), (.015, -.1), (0, -.122)])], 0)
def zig(c):
    x, u = c.p[:, 0], c.u; return np.where(c.fr, T.linha(x, u * c.L, [(.052, .97 * c.L), (.008, .8 * c.L), (.03, .785 * c.L), (-.02, .56 * c.L)]), 1)
def malha_aco(c, cor, rug, met, alt, luz, r):
    cor, rug, met, alt, luz = malha_couro(c, cor, rug, met, alt, luz, r); t = (c.perna < .5) & (c.v > -.02); f, b = escamas(c, np.where(c.braco < .5, c.X, c.br[1] * .045), np.where(c.braco < .5, c.y, -c.br[0]), .02, .015); m = t & (c.braco > .5)
    alt = np.where(m, f * .0022 - b * .001, alt); cor = np.where(m[:, None], np.array((.13, .145, .17)) * (.5 + .7 * f)[:, None], cor); met = np.where(m, .75, met); rug = np.where(m, .42, rug); cor, luz = brilha(c, cor, luz, s_raio, RAIO, .0055); return cor, rug, met, alt, luz
def lat(c): return c.torso([(.72, .52), (1.25, .6), (1.65, .58), (1.6, .36), (1.4, .2), (.8, .24), (.64, .4)], .19)
def saiote(c):  # placas do quadril
    return np.where(c.braco < .5, np.minimum(np.minimum(.028 - c.v, c.v + .1 + .035 * np.cos((c.lx - 1.3) * 2)), np.minimum(c.lx - .62, 2.5 - c.lx) * .15), -1)
TROVAO = dict(base=(.045, .055, .08), tipo="pano", tinta=malha_aco, placas=[
    P("debrum", f=debrum, cor=(.3, .33, .38), h=.008, chanfro=.003), P("lat", f=lat, cor=AZUL, h=.007), P("abd1", f=abd(0), cor=AZUL, h=.009), P("abd2", f=abd(1), cor=AZUL, h=.008), P("abd3", f=abd(2), cor=AZUL, h=.007), P("rins", f=rins, cor=AZUL, h=.008), P("costas", f=lombo, cor=AZUL, h=.011, luz=lambda c: nas_costas(c, s_raio), cor_luz=RAIO, larg=.0055),
    P("saiote", f=saiote, cor=AZUL, h=.013, risca=lambda c: np.abs(((c.lx - .62) / .47) % 1 - .5) * .07), P("busto", f=busto, cor=AZUL, h=.013, filete=FERRO, luz=zig, cor_luz=RAIO, larg=.0036), 
    P("ombro3", f=ombro(.1, .165), cor=AZUL, h=.01), P("ombro2", f=ombro(.05, .12), cor=AZUL, h=.017), P("ombro1", f=ombro(-.02, .075, .5), cor=FERRO, h=.025, bojo=.008), P("cinto", f=cinto, cor=(.085, .07, .06), mat="couro", h=.016, chanfro=.004), P("fivela", f=fivela, cor=FERRO, h=.023, chanfro=.005),
    P("coxa", f=coxa, cor=AZUL, h=.01, risca=lambda c: np.abs(c.co[0] - .21)), P("joelho", f=joelho, cor=FERRO, h=.016, bojo=.008), P("cotovelo", f=lambda c: np.minimum(.045 - np.hypot(c.br[0] - c.br[2], (np.abs(c.br[1]) - .3) * .04), .1 - c.br[3]), cor=AZUL, h=.01)])
def luva(cor, base, luz=None): return dict(base=base, tipo="couro", placas=[P("braco", f=antebraco(.42, .97, 2.5), cor=cor, h=.011, risca=lambda c: np.abs(c.an[0] / c.an[2] - .72) * .22) | (dict(luz=luz[0], cor_luz=luz[1]) if luz else {})])

# ---------------------------------------------------------------- FLAMEJANTE: couro vinho quase preto, penas de bronze queimado, brasa nas rachaduras
QUEIMADO, VINHO, BRASA = (.33, .15, .065), (.085, .022, .02), (1.0, .3, .04)
def penas_corpo(c, cor, rug, met, alt, luz, r):
    cor, rug, met, alt, luz = malha_couro(c, cor, rug, met, alt, luz, r); b = c.braco > .5; f, bd = escamas(c, c.br[1] * .045, -c.br[0], .04, .034); alt = np.where(b, f * .0035 - bd * .0015, alt); cor = np.where(b[:, None], np.array(VINHO) * (.55 + 1.0 * f)[:, None], cor); rug = np.where(b, .5, rug)
    q = ruido(c.p, 22, 2); g = np.exp(-((q - .5) / .012) ** 2) * np.clip((ruido(c.p + 3, 6) - .56) * 9, 0, 1) * (c.v < -.05); luz = luz + np.array(BRASA) * (g * .8)[:, None]; cor = mistura(cor, BRASA, g * .5); cor, luz = brilha(c, cor, luz, s_fenix, BRASA, .005); return cor, rug, met, alt - g * .001, luz
def pena_risca(c):  # penas gravadas no peitoral
    f, b = escamas(c, c.X, c.y, .05, .042); return np.where(b > 0, 0, 1)
def brasa(c): q = ruido(c.p, 17, 2); return np.where(ruido(c.p + 5, 7) > .55, np.abs(q - .5) * .11, 1)
def ave(c):  # fênix gravada: asas abertas
    x, h = c.ax, (c.u - .75) * c.L; return np.where(c.fr, np.min([T.linha(x, h, [(0, -.05), (0, .03)]), T.linha(x, h, [(0, .0), (.035, .03), (.085, .036)]), T.linha(x, h, [(.0, -.015), (.035, .01), (.07, .012)]), T.linha(x, h, [(0, -.03), (.03, -.012), (.05, -.012)])], 0), 1)
FLAMEJANTE = dict(base=(.055, .03, .03), tipo="couro", tinta=penas_corpo, placas=[
    P("debrum", f=debrum, cor=(.2, .1, .05), h=.008, chanfro=.003), P("lat", f=lat, cor=VINHO, mat="couro", h=.007), P("abd1", f=abd(0), cor=(.11, .05, .035), h=.009), P("abd2", f=abd(1), cor=(.11, .05, .035), h=.008), P("abd3", f=abd(2), cor=(.11, .05, .035), h=.007), P("rins", f=rins, cor=VINHO, mat="couro", h=.008), P("costas", f=lombo, cor=(.12, .055, .035), h=.011, luz=lambda c: nas_costas(c, s_fenix), cor_luz=BRASA, larg=.005),
    P("saiote", f=saiote, cor=(.12, .055, .035), h=.013, risca=lambda c: np.abs(((c.lx - .62) / .47) % 1 - .5) * .07), P("busto", f=busto, cor=QUEIMADO, h=.013, filete=(.4, .24, .1), risca=pena_risca, luz=ave, cor_luz=BRASA, larg=.0036), 
    P("ombro4", f=ombro(.15, .21, .9), cor=(.12, .05, .03), h=.009), P("ombro3", f=ombro(.1, .165, .9), cor=(.18, .08, .04), h=.014), P("ombro2", f=ombro(.05, .12, .9), cor=(.25, .115, .05), h=.02), P("ombro1", f=ombro(-.02, .075, .9), cor=QUEIMADO, h=.027, bojo=.008), P("cinto", f=cinto, cor=(.075, .045, .035), mat="couro", h=.016, chanfro=.004), P("fivela", f=fivela, cor=QUEIMADO, h=.023, chanfro=.005),
    P("coxa", f=coxa, cor=(.12, .055, .035), h=.01, luz=brasa, cor_luz=BRASA), P("joelho", f=joelho, cor=QUEIMADO, h=.016, bojo=.008)])
VISUAL = {"valete": VALETE, "valete_casaco": VALETE_CASACO, "valete_bota": bota(ACO), "valete_luva": dict(base=(.05, .046, .046), tipo="couro", placas=[]),
          "mago": MAGO, "mago_baixo": MAGO_BAIXO, "mago_bota": bota(BRONZE), "trovao": TROVAO, "trovao_bota": bota(AZUL), "trovao_luva": luva(AZUL, (.05, .05, .058)),
          "flamejante": FLAMEJANTE, "flamejante_bota": bota(QUEIMADO, luz=(brasa, BRASA)), "flamejante_luva": luva(QUEIMADO, (.055, .03, .028), (brasa, BRASA))}
