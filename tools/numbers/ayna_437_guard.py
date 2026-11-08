#!/usr/bin/env python3
"""AYNA DALGASI 437 NÖBETİ — iOS Blok 437-I (Server sk 5453afec: 410c · 436-S · 426 · 425a)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Server dört dilimi indirdi; istemci bu baytları taşımıyordu. Kural: istemci
 Server baytını KOPYALAR, yeniden yazmaz (KARAR 81 c). Bu nöbet her dilimin
 aynasını ve defterini tek yerde ölçer.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  S1 SEFER KURALI — `SeferGonderimKapisi.nesneRetAnahtari` Server
     `sefer.hesap.ts#seferNesneRedi`in aynası: para birimi listesi Server
     `PARA_BIRIMI_ITEM_KODLARI` ile BİREBİR; para birimi ya da `consumable` →
     `sefer.reject.spent`, oyunsuz → `sefer.reject.notGear`; aday listesi
     (`adayGosterilir`) ikisini GÖSTERMEZ (KARAR 125 d).
  S2 SEFER RET KODLARI — Server `sefer.service.ts`in `SEFER_TUKETILIR` ·
     `SEFER_TECHIZAT_DEGIL` kodları `SeferViewModel.gonderHatasi`nda adıyla eşlenir.
  S3 SEFER BAYTI — iki anahtar EN + TR canlı tabloda, `.pending` ikizlerinde
     (EN ayrıca `SeferMetin.enYedek`te) Server `SEFER_METINLERI` baytıyla eşit.
  P1 PAZAR SÖZÜ — `market.leveled.reject` EN/TR = Server `seviye.rules.ts`
     `SEVIYELI_ILAN_METNI(_TR)` (onay 101); Server iki atanı kodu iki dilli sözle atar.
  P2 YÜZEY — `UserItem.seviyeliIlanRedi`; eşya sahnesi +N'de «Sat» yerine sözü
     yazar; Caravan boş durumu +N varsa sebep olarak bu sözü seçer.
  P3 TERMINAL SELL — iki SELL yolu hatayı `AppError.localizedMessage`dan çizer
     (sunucunun iki dilli sözü önce; 429 P4); iOS ErrorMapper anahtarı üretmez.
  H1 KARAR 131 — L-1 `item.band.consumed` EN «SPENT…» (TR değişmez) · L-5
     `forge.tut.fail.burned.desc` iki fiil (tüketilir / harcanır · used up / spent).
  H2 ONAY 105 — bu üç bayt (Server ikizi yok) onay 105'te 3/3 ONAY
     (`DENETIM-TR-ONAY-105-IOS-437-2026-10-24.md`): `ayna437_onayli.txt`de «onay 105»
     satırı canlı bayt sha'sıyla; onaysız defter 0. Ters kural: satır onaysıza dönerse 🔴.
  D1 DEFTER — (Sefer 2 · pazar 1 · KARAR 123 S2 ⓘ 22 + `sk.ors.durum.kapali`) Server ikizi olan satırlar `ayna437_onayli.txt`de (onay · sha TR ·
     sha EN); canlı bayt sha'yla eşit. Ters kural: satır onaysız deftere dönerse
     ya da onaylıdan düşerse 🔴.
Server kökü `tools/ortak/sunucu_kok` (tek kapı); çözülemezse ÖLÇÜLEMEDİ (2).
"""
from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
CEKIRDEK = UYG / "Components" / "LFAGame" / "Sefer" / "SeferCekirdegi.swift"
VM = UYG / "ViewModel" / "SeferViewModel.swift"
METIN = UYG / "Components" / "Sefer" / "SeferMetin.swift"
PAKET = KOK / "ContentPacks" / "sefer"
ONAYLI = KOK / "tools" / "i18n" / "ayna437_onayli.txt"
ONAYSIZ = KOK / "tools" / "i18n" / "ayna437_onaysiz_tr.txt"

SRV_HESAP = "src/features/sefer/sefer.hesap.ts"
SRV_SERVIS = "src/features/sefer/sefer.service.ts"
SRV_ICERIK = "src/features/sefer/sefer.icerik.ts"
SRV_PARA = "src/features/sk-cekirdek/para.rules.ts"
SRV_SEVIYE = "src/features/store/item/seviye.rules.ts"
SRV_SEVIYE_ATANLAR = ("src/features/store/item/store.item.service.ts",
                      "src/features/marketplace/deployment/market.deployment.service.ts")
USER_ITEM = UYG / "Model" / "UserItem.swift"
SAHNE = UYG / "View" / "Main" / "Profile" / "ProfileSubViews" / "ItemStageView.swift"
SECICI = UYG / "Components" / "Silkroad" / "CreateStoreItem.swift"
PAZAR_VM = UYG / "ViewModel" / "MarketPlaceViewModel.swift"
HATA_ESLEME = UYG / "Utils" / "ErrorMapper.swift"
LOC_TABLO = {"en": LOC / "en.lproj" / "Localizable.strings", "tr": LOC / "tr.lproj" / "Localizable.strings"}
PAZAR_ANAHTAR = "market.leveled.reject"
# KARAR 131 §L — (anahtar, dil) → yeni bayt (Server ikizi yok; onaysız defter).
HARCANAN = {
    ("item.band.consumed", "en"): "SPENT IN THE REFORGE — CARRIES NO SLOT",
    ("forge.tut.fail.burned.desc", "tr"): "Feda edilen eşya tüketilir, yüklediğin her Boost Scroll harcanır.",
    ("forge.tut.fail.burned.desc", "en"): "The sacrificed item is used up, and every Boost Scroll you loaded is spent.",
}
HARCANAN_TR_SABIT = ("item.band.consumed", "REFORGE'DA HARCANIR — YUVA TAŞIMAZ")

SEFER_TABLO = {
    "en": (LOC / "en.lproj" / "Sefer.strings", PAKET / "Sefer.en.strings.pending"),
    "tr": (LOC / "tr.lproj" / "Sefer.strings", PAKET / "Sefer.tr.strings.pending"),
}
# Server kodu → (iOS anahtarı, Server SEFER_METINLERI alan kökü).
SEFER_RET = {
    "SEFER_TUKETILIR": ("sefer.reject.spent", "tuketilirRet"),
    "SEFER_TECHIZAT_DEGIL": ("sefer.reject.notGear", "techizatDegilRet"),
}

# Onay → en az kaç ⓘ satırı (vakum kemeri).
BILGI_ONAY = {"onay 94-S": 22}

SATIR = re.compile(r'^\s*(?:/\*[^*]*\*/\s*)?"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)


def coz(s: str) -> str:
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)


def tablo(p: Path) -> dict[str, str]:
    return {coz(m.group(1)): coz(m.group(2)) for m in SATIR.finditer(p.read_text(encoding="utf-8"))} if p.is_file() else {}


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def ts_dize(ts: str, alan: str) -> str | None:
    m = re.search(r"^\s*" + re.escape(alan) + r":\s*'((?:[^'\\]|\\.)*)'", ts, re.M)
    return coz(m.group(1)) if m else None


def defter(p: Path) -> list[list[str]]:
    if not p.is_file():
        return []
    return [s.split("\t") for s in p.read_text(encoding="utf-8").splitlines() if s.strip() and not s.startswith("#")]


def json_yol(o, yol: str):
    for parca in re.findall(r"[^/\[\]]+|\[\d+\]", yol):
        try:
            o = o[int(parca[1:-1])] if parca.startswith("[") else o[parca]
        except (KeyError, IndexError, TypeError):
            return None
    return o if isinstance(o, str) else None


def deger(tr_yol: str, anahtar: str) -> tuple[str | None, str | None]:
    """Defter satırının canlı TR ve EN baytı: `.strings` anahtar, ⓘ JSON yolu."""
    en_yol = (tr_yol.replace("tr.lproj", "en.lproj").replace("icerik-tr/", "icerik/")
              .replace(".icerik.tr.json", ".icerik.json"))
    if tr_yol.endswith(".json"):
        def oku(y: str):
            return json.loads((KOK / y).read_text(encoding="utf-8")) if (KOK / y).is_file() else {}
        return json_yol(oku(tr_yol), anahtar), json_yol(oku(en_yol), anahtar)
    return tablo(KOK / tr_yol).get(anahtar), tablo(KOK / en_yol).get(anahtar)


def yorumsuz(sw: str) -> str:
    sw = re.sub(r"/\*.*?\*/", "", sw, flags=re.S)
    return re.sub(r"//[^\n]*", "", sw)


def main() -> int:
    ihlal: list[str] = []
    sunucu = ortak_kok("ev")
    try:
        hesap = (sunucu / SRV_HESAP).read_text(encoding="utf-8")
        servis = (sunucu / SRV_SERVIS).read_text(encoding="utf-8")
        icerik = (sunucu / SRV_ICERIK).read_text(encoding="utf-8")
        para = (sunucu / SRV_PARA).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server dosyası okunamadı ({sunucu.name}): {e}")
        return 2

    # ── S1 · çekirdek kural ────────────────────────────────────────────────
    m = re.search(r"PARA_BIRIMI_ITEM_KODLARI\s*=\s*\[([^\]]*)\]", para)
    srv_para = re.findall(r"'(\w+)'", m.group(1)) if m else []
    if not srv_para:
        ihlal.append("S1 · Server PARA_BIRIMI_ITEM_KODLARI okunamadı (vakum)")
    for kod in SEFER_RET:
        if f"'{kod}'" not in hesap:
            ihlal.append(f"S1 · Server seferNesneRedi kodu yok: {kod} (Server değişti — ayna yeniden ölçülmeli)")
    cek = yorumsuz(CEKIRDEK.read_text(encoding="utf-8")) if CEKIRDEK.is_file() else ""
    m = re.search(r"static let paraBirimiKodlari\s*(?::\s*[^=]+)?=\s*\[([^\]]*)\]", cek)
    ios_para = re.findall(r'"(\w+)"', m.group(1)) if m else []
    if ios_para != srv_para:
        ihlal.append(f"S1 · iOS paraBirimiKodlari {ios_para} ≠ Server {srv_para}")
    f = re.search(r"static func nesneRetAnahtari\(itemCode: String\?, consumable: Bool, gameId: String\?\)"
                  r"\s*->\s*String\?\s*\{(.*?)\n    \}", cek, re.S)
    if not f:
        ihlal.append("S1 · SeferGonderimKapisi.nesneRetAnahtari(itemCode:consumable:gameId:) yok")
    else:
        g = f.group(1)
        i_spent, i_gear = g.find('"sefer.reject.spent"'), g.find('"sefer.reject.notGear"')
        if i_spent < 0 or i_gear < 0 or i_spent > i_gear:
            ihlal.append("S1 · nesneRetAnahtari sırası Server'la aynı değil (önce tüketilir, sonra teçhizat değil)")
        if not re.search(r'paraBirimiKodlari\.contains\(\w+\)[^\n{]*\{\s*return "sefer\.reject\.spent"', g):
            ihlal.append("S1 · para birimi kolu sefer.reject.spent döndürmüyor")
        if not re.search(r'(?:if|\|\|)\s*consumable\b[^\n{]*\{\s*return "sefer\.reject\.spent"', g):
            ihlal.append("S1 · consumable kolu sefer.reject.spent döndürmüyor")
        if not re.search(r"gameId\s*==\s*nil|gameId\?\.isEmpty|guard let \w+ = gameId", g):
            ihlal.append("S1 · teçhizat kolu oyunsuz eşyayı (gameId nil) sormuyor")
    if not re.search(r"static func adayGosterilir\(itemCode: String\?, consumable: Bool, gameId: String\?\)"
                     r"\s*->\s*Bool\s*\{\s*nesneRetAnahtari\(itemCode: itemCode, consumable: consumable, gameId: gameId\)"
                     r"\s*==\s*nil\s*\}", cek):
        ihlal.append("S1 · adayGosterilir aday listesini nesneRetAnahtari == nil ile süzmüyor (KARAR 125 d)")

    # ── S2 · VM ret kodları ────────────────────────────────────────────────
    vm = yorumsuz(VM.read_text(encoding="utf-8")) if VM.is_file() else ""
    gh = re.search(r"static func gonderHatasi\(_ error: Error\) -> String \{(.*?)\n    \}", vm, re.S)
    if not gh:
        ihlal.append("S2 · SeferViewModel.gonderHatasi yok")
    if not re.search(r"func gonder\(userItemId:.*?self\.hataMesaji = Self\.gonderHatasi\(error\)", vm, re.S):
        ihlal.append("S2 · gonder() hatayı gonderHatasi'ndan geçirmiyor")
    for kod, (anahtar, _) in SEFER_RET.items():
        if f"'{kod}')" not in servis:
            ihlal.append(f"S2 · Server sefer.service.ts {kod} fırlatmıyor (vakum)")
        if gh and not re.search(r'"' + kod + r'"\)\s*:\s*return SeferMetin\.t\("' + re.escape(anahtar) + r'"\)', gh.group(1)):
            ihlal.append(f"S2 · gonderHatasi {kod} → {anahtar} eşlemesi yok")

    # ── S3 · baytlar ───────────────────────────────────────────────────────
    yedek = METIN.read_text(encoding="utf-8") if METIN.is_file() else ""
    for kod, (anahtar, kok) in SEFER_RET.items():
        for dil, (canli, bek) in SEFER_TABLO.items():
            srv = ts_dize(icerik, kok + dil.capitalize())
            if srv is None:
                ihlal.append(f"S3 · Server SEFER_METINLERI.{kok}{dil.capitalize()} yok (vakum)")
                continue
            for p in (canli, bek):
                v = tablo(p).get(anahtar)
                if v != srv:
                    ihlal.append(f"S3 · {p.relative_to(KOK)} {anahtar} = {v!r} ≠ Server {srv!r}")
            if dil == "en" and f'"{anahtar}": "{srv}",' not in yedek:
                ihlal.append(f"S3 · SeferMetin.enYedek {anahtar} Server EN baytını taşımıyor")

    # ── P1–P3 · pazar seviye sözü ─────────────────────────────────────────
    try:
        seviye = (sunucu / SRV_SEVIYE).read_text(encoding="utf-8")
        atanlar = [(sunucu / y).read_text(encoding="utf-8") for y in SRV_SEVIYE_ATANLAR]
    except OSError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server pazar dosyası okunamadı ({sunucu.name}): {e}")
        return 2
    def sabit(ad: str) -> str | None:
        m = re.search(r"export const " + ad + r"\s*=\s*'((?:[^'\\]|\\.)*)'", seviye)
        return coz(m.group(1)) if m else None
    srv_soz = {"en": sabit("SEVIYELI_ILAN_METNI"), "tr": sabit("SEVIYELI_ILAN_METNI_TR")}
    for dil, p in LOC_TABLO.items():
        if not srv_soz[dil]:
            ihlal.append(f"P1 · Server SEVIYELI_ILAN_METNI ({dil}) okunamadı (vakum)")
        elif tablo(p).get(PAZAR_ANAHTAR) != srv_soz[dil]:
            ihlal.append(f"P1 · {dil} {PAZAR_ANAHTAR} = {tablo(p).get(PAZAR_ANAHTAR)!r} ≠ Server {srv_soz[dil]!r}")
    for y, ts in zip(SRV_SEVIYE_ATANLAR, atanlar):
        if not re.search(r"oyuncuHatasi\(\d+, SEVIYELI_ILAN_KODU,.*?en: SEVIYELI_ILAN_METNI,\s*tr: SEVIYELI_ILAN_METNI_TR", ts, re.S):
            ihlal.append(f"P1 · Server {y} LEVELED_ITEM_NOT_TRADABLE'ı iki dilli sözle atmıyor (Terminal SELL yüzeyi sunucuSozu'na dayanır)")
    ui = yorumsuz(USER_ITEM.read_text(encoding="utf-8")) if USER_ITEM.is_file() else ""
    if not re.search(r"var seviyeliIlanRedi: Bool \{\s*level > 0 && availableQuantity > 0 && itemCode != \"GOLD\" && aktarilabilir\s*\}", ui):
        ihlal.append("P2 · UserItem.seviyeliIlanRedi (+N, aksi hâlde satılabilir) yok")
    sahne = yorumsuz(SAHNE.read_text(encoding="utf-8")) if SAHNE.is_file() else ""
    if not re.search(r"if isSellable \{.*?\} else if item\.seviyeliIlanRedi \{\s*Text\(AppLocale\.t\(\"" + re.escape(PAZAR_ANAHTAR) + r"\"\)\)", sahne, re.S):
        ihlal.append("P2 · ItemStageView +N eşyada «Sat» yerine sebep sözünü yazmıyor (isSellable'ın else kolu)")
    sec = yorumsuz(SECICI.read_text(encoding="utf-8")) if SECICI.is_file() else ""
    if not re.search(r"userVM\.userItems\.contains\(where: \{ \$0\.seviyeliIlanRedi \}\)\s*\?\s*\"" + re.escape(PAZAR_ANAHTAR) + r"\"\s*:\s*\"createstore\.empty\.listable\.body\"", sec):
        ihlal.append("P2 · CreateStoreItem boş durumu +N sebebini söylemiyor (createstore.empty.listable.body)")
    pvm = yorumsuz(PAZAR_VM.read_text(encoding="utf-8")) if PAZAR_VM.is_file() else ""
    for ad in ("isSellAnItemError", "isCreateOrderError"):
        if not re.search(r"let appError = ErrorMapper\.toAppError\(error\)\s*self\." + ad + r" = appError\.localizedMessage", pvm):
            ihlal.append(f"P3 · Terminal SELL {ad} sunucunun iki dilli sözünü (AppError.localizedMessage) çizmiyor")
    em = HATA_ESLEME.read_text(encoding="utf-8") if HATA_ESLEME.is_file() else ""
    if em.count("sunucuSozu: apiError.sunucuSozu") < 1:
        ihlal.append("P3 · ErrorMapper APIError'ın sunucuSozu'nu AppError'a taşımıyor")

    # ── H1–H2 · KARAR 131 bedel harcanır / malzeme tüketilir ───────────────
    for (anahtar, dil), bek in HARCANAN.items():
        v = tablo(LOC_TABLO[dil]).get(anahtar)
        if v != bek:
            ihlal.append(f"H1 · {dil} {anahtar} = {v!r} ≠ KARAR 131 §L {bek!r}")
    if tablo(LOC_TABLO["tr"]).get(HARCANAN_TR_SABIT[0]) != HARCANAN_TR_SABIT[1]:
        ihlal.append(f"H1 · tr {HARCANAN_TR_SABIT[0]} değişti — L-1 «TR değişmez»")
    for dil in ("en", "tr"):
        for a, v in tablo(LOC_TABLO[dil]).items():
            if a.startswith("forge.tut.fail.burned.desc") and re.search(r"(?i)consum|tükenir", v):
                ihlal.append(f"H1 · {dil} {a} eski fiili taşıyor (consumed/tükenir)")
    bekleyen = {(r[1], r[2]): r[3] for r in defter(ONAYSIZ) if len(r) >= 4}
    if bekleyen:
        ihlal.append(f"H2 · onaysız defter boş değil ({len(bekleyen)} satır) — onay 105'ten sonra 437-I defteri 0")
    onay105 = {r[1]: r for r in defter(ONAYLI) if len(r) >= 5 and r[2] == "onay 105"}
    for (anahtar, dil), bek in HARCANAN.items():
        r = onay105.get(anahtar)
        if not r or r[3 if dil == "tr" else 4] != sha(bek):
            ihlal.append(f"H2 · onay 105 satırı onaylı defterde yok ya da sha sapar: {anahtar} ({dil})")

    # ── D1 · defter ────────────────────────────────────────────────────────
    satirlar = [r for r in defter(ONAYLI) if len(r) >= 5]
    onayli = {(r[0], r[1]): r for r in satirlar}
    onaysiz = {(r[0], r[1]) for r in defter(ONAYSIZ) if len(r) >= 2}
    zorunlu = [("CryptoHighway/Localization/tr.lproj/Sefer.strings", a) for a, _ in SEFER_RET.values()]
    zorunlu += [("CryptoHighway/Localization/tr.lproj/Localizable.strings", a)
                for a in ("sk.ors.durum.kapali", PAZAR_ANAHTAR)]
    for z in zorunlu:
        if z not in onayli:
            ihlal.append(f"D1 · onaylı defterde yok: {z[1]}")
    for b, asgari in BILGI_ONAY.items():
        n = sum(1 for r in satirlar if r[2].split(" + ")[0] == b and r[0].endswith(".json"))  # «onay 94-S + 257»: ilk onay sayılır
        if n < asgari:
            ihlal.append(f"D1 · {b} ⓘ satırı {n} < {asgari} (vakum)")
    for (tr_yol, anahtar), r in onayli.items():
        if (tr_yol, anahtar) in onaysiz:
            ihlal.append(f"D1 · Server ikizi onaysız defterde: {anahtar}")
        tr, en = deger(tr_yol, anahtar)
        if tr is None or sha(tr) != r[3]:
            ihlal.append(f"D1 · {anahtar} TR baytı defter sha'sından saptı ({r[3]})")
        if en is None or sha(en) != r[4]:
            ihlal.append(f"D1 · {anahtar} EN baytı defter sha'sından saptı ({r[4]})")

    print("══════════════════════════════════════════════════════════════════════════")
    print(f"AYNA 437 — Server 410c · 436-S · 426 · 425a aynası (sunucu kökü: {sunucu.name})")
    print("══════════════════════════════════════════════════════════════════════════")
    for i in ihlal:
        print(f"🔴 {i}")
    if ihlal:
        print(f"\n🔴 {len(ihlal)} İHLAL")
        return 1
    print(f"✅ AYNA 437 — ihlal yok · sefer ret {len(SEFER_RET)} · para birimi {len(srv_para)} · "
          f"onaylı defter {len(satirlar)} satır · onaysız {len(bekleyen)} · KARAR 131 bayt {len(HARCANAN)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
