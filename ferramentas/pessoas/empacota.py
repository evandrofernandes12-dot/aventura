"""Deixa os personagens leves para o celular: junta vértices repetidos e troca os PNGs por WebP.
Uso: empacota.py <pasta com os .glb e .json> <assets/pessoas>"""
import sys, os, json, struct, io, glob
import numpy as np
from PIL import Image
ORIG, DEST = sys.argv[1:3]; os.makedirs(DEST, exist_ok=True)
T = {5126: np.float32, 5123: np.uint16, 5125: np.uint32, 5121: np.uint8}; N = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
ossos, total, iguais = {}, 0, {}
LUZ = {"valete": .75, "mago": .85, "trovao": .8, "flamejante": .82}
ALVOS = (0, 1)  # pisca e fala; as outras expressões já vêm prontas no rosto
for arq in sorted(glob.glob(ORIG + "/*.glb")):
    nome = os.path.basename(arq)[:-4]; b = open(arq, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; j = json.loads(b[20:20 + n]); bi = b[28 + n:]
    def vista(i): v = j["bufferViews"][i]; o = v.get("byteOffset", 0); return bi[o:o + v["byteLength"]]
    def le(i): a = j["accessors"][i]; return np.frombuffer(vista(a["bufferView"]), T[a["componentType"]]).reshape(a["count"], N[a["type"]])
    for i, (im, lado) in enumerate(zip(j["images"], (2048 if nome in LUZ else 1024, 512))):
        p = Image.open(io.BytesIO(vista(im["bufferView"]))); p = p if p.width <= lado else p.resize((lado, lado), Image.LANCZOS)
        d = f"{DEST}/{nome}_{('corpo', 'cabelo')[i]}.webp"; p.convert("RGB" if i == 0 else "RGBA").save(d, quality=84 if i == 0 else 80, method=6); total += os.path.getsize(d)
    if nome in LUZ:  # heróis: relevo, metal e luz vêm prontos
        for m, q in (("relevo", 90), ("metal", 82), ("luz", 80)):
            d = f"{DEST}/{nome}_{m}.webp"; Image.open(f"{ORIG}/{nome}_{m}.png").save(d, quality=q, method=6); total += os.path.getsize(d)
    novo, vis, acc = bytearray(), [], []
    def poe(x, tipo, alvo=None, minmax=False):
        while len(novo) % 4: novo.append(0)
        v = {"buffer": 0, "byteOffset": len(novo), "byteLength": x.nbytes}; v.update({"target": alvo} if alvo else {}); vis.append(v); novo.extend(x.tobytes())
        a = {"bufferView": len(vis) - 1, "componentType": {np.dtype(k): c for c, k in T.items()}[x.dtype], "count": len(x), "type": tipo}
        if minmax: a["min"], a["max"] = x.min(0).tolist(), x.max(0).tolist()
        acc.append(a); return len(acc) - 1
    ibm = poe(le(j["skins"][0]["inverseBindMatrices"]), "MAT4"); tris = 0; verts = 0
    for m in j["meshes"]:
        p = m["primitives"][0]; A = p["attributes"]; pos, nor, uv, jo, pe = (le(A[k]) for k in ("POSITION", "NORMAL", "TEXCOORD_0", "JOINTS_0", "WEIGHTS_0")); al = [le(t["POSITION"]) for t in p.get("targets", [])]
        chave = np.concatenate([np.round(pos * 5e4), np.round(nor * 60), np.round(uv * 8192), jo, np.round(pe * 200)] + [np.round(a * 5e4) for a in al], 1).astype(np.int32)
        _, pri, inv = np.unique(chave, axis=0, return_index=True, return_inverse=True); ordem = np.argsort(pri); troca = np.empty_like(ordem); troca[ordem] = np.arange(len(ordem)); pri = pri[ordem]
        idx = troca[inv.ravel()][le(p["indices"])[:, 0]].reshape(-1, 3); idx = idx[(idx[:, 0] != idx[:, 1]) & (idx[:, 1] != idx[:, 2]) & (idx[:, 0] != idx[:, 2])]; tris += len(idx); verts += len(pri)
        p["attributes"] = {"POSITION": poe(pos[pri], "VEC3", 34962, True), "NORMAL": poe(nor[pri], "VEC3", 34962), "TEXCOORD_0": poe(uv[pri], "VEC2", 34962), "JOINTS_0": poe(jo[pri], "VEC4", 34962), "WEIGHTS_0": poe(pe[pri], "VEC4", 34962)}
        if "COLOR_0" in A: p["attributes"]["COLOR_0"] = poe(np.round(le(A["COLOR_0"])[pri] * 255).astype(np.uint8), "VEC4", 34962); acc[-1]["normalized"] = True
        p["indices"] = poe(idx.reshape(-1, 1).astype(np.uint16), "SCALAR", 34963); assert len(pri) < 65535
        al = [al[k] for k in ALVOS] if al else al
        if al: p["targets"] = [{"POSITION": poe(a[pri], "VEC3", None, True)} for a in al]
        p.pop("material", None)
        if al: m["extras"]["targetNames"] = [m["extras"]["targetNames"][k] for k in ALVOS]
    j["skins"][0]["inverseBindMatrices"] = ibm
    for k in ("materials", "textures", "images", "samplers"): j.pop(k, None)
    while len(novo) % 4: novo.append(0)
    j["bufferViews"], j["accessors"], j["buffers"] = vis, acc, [{"byteLength": len(novo)}]
    t = json.dumps(j, separators=(",", ":")).encode(); t += b" " * (-len(t) % 4)
    ossos[nome] = json.load(open(arq[:-4] + ".json")); chave = hash(bytes(novo))
    if chave in iguais: ossos[nome] = iguais[chave]; print(nome, "usa o corpo de", iguais[chave]); continue
    iguais[chave] = nome; d = f"{DEST}/{nome}.glb"; open(d, "wb").write(struct.pack("<III", 0x46546C67, 2, 28 + len(t) + len(novo)) + struct.pack("<II", len(t), 0x4E4F534A) + t + struct.pack("<II", len(novo), 0x004E4942) + novo)
    total += os.path.getsize(d); print(nome, tris, "tri", verts, "vert", os.path.getsize(d) // 1024, "KB")
velho = json.load(open(DEST + "/ossos.json")) if os.path.exists(DEST + "/ossos.json") else {}  # dá para trocar um personagem só
json.dump(velho | {n: o if isinstance(o, str) else {k: [round(x, 4) for x in v] for k, v in o.items()} for n, o in ossos.items()}, open(DEST + "/ossos.json", "w"), separators=(",", ":"))
print("total MB", round(total / 1e6, 1))
