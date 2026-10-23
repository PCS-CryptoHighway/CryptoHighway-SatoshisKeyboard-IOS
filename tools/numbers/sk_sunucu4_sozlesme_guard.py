#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SERVER-4 İSTEMCİ SÖZLEŞMESİ NÖBETİ (iOS dalga-9, 2026-10-03)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Server-4 dalgası (`f772947a`) istemciye yeni kodlar ve alanlar indirdi. Her biri
iOS'ta tek satırla bağlandı; o satır sessizce düşerse oyuncu yanlış cümle görür
("Sunucuya ulaşılamadı" yalanı, ham `legend-lost` kodu, 0 görünen coin, satışa
sunulan kozmetik). Bu nöbet bağları sunucu kaynağına karşı tutar.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S1 · RANKED RET — `SKTerminalHatasi.sinifla` beş Ranked kodunu (RANKED_NOT_OPEN ·
       TRIAL_IN_RANKED · OWN_KEYBOARD_REQUIRED · ACCOUNT_LINK_REQUIRED ·
       MATCH_MODE) kendi durum koduyla kendi vakasına, vaka kendi
       `sk.terminal.hata.*` anahtarına çevirir; anahtar EN+TR tabloda var.
  S2 · KAPANIŞ SEBEBİ — `SKKapanisSebebi` ham değerleri Server
       `TerminalKapanisSebebi` birliğiyle BİREBİR; her vakanın etiketi EN+TR var.
  S3 · DEFTER AYNASI — `deneme-ve-dusus-defteri-icerik.json` › `kapanis_sebepleri`
       Server `KAPANIS_SEBEPLERI` ile birebir (sıra dahil).
  S4 · COİN ADEDİ — elde `quantityE8`/`availableQuantityE8`den okunur
       (`SKCoinEldeki`), uç `item.itemCode==COIN_<SEMBOL>`; COINS satırı adedi
       `SKCoinPara.e8Adedi` ile basar; `SK/Coin` altında `.quantity`/
       `.availableQuantity` (Int) OKUNMAZ.
  S5 · AKTARIM KİLİDİ (KARAR 46) — `UserItem.aktarilabilir` `sk.transferable`
       okur; `giftable` ve pazarın tek evi `UserItem.pazaraCikabilir` onu ister
       (iOS Blok 429: `ItemStageView.isSellable` ve `CreateStoreItem` iki süzgeci
       `pazaraCikabilir`i okur — kilit oradan geçer); `SK_ITEM_NOT_TRANSFERABLE` eşlenir ve EN/TR metni
       Server `SK_AKTARIM_METNI(_TR)` ile bayt bayt aynı.
  S6 · KEYS PAKET (KARAR 55) — `SKPaketParasi.keys` var, fiyat `keys` İSTEĞE BAĞLI
       (katalog vermezse sütun yok); `SKPaketHatasi.sinifla` 409
       PACK_CURRENCY_CLOSED · INSUFFICIENT_KEYS · GIFT_PACK_USED ve 400
       GIFT_PACK_COSMETIC_ONLY'yi kendi vakasına çevirir ("Sunucuya ulaşılamadı"
       yalanına düşmez); `/sk/wallet` `keysEarnable` + `keyUnits` çözülür.
Server kökü `tools/ortak/sunucu_kok` (tek kapı); çözülemezse ÖLÇÜLEMEDİ (2).
VAKUM: kaynak dosyalardan biri yoksa YEŞİL DEMEZ (2).
Mutasyon: `python3 tools/numbers/sk_sunucu4_sozlesme_mutasyon.py`.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TERMINAL = UYG / "SK/Terminal/SKTerminalServisi.swift"
PANEL = UYG / "SK/Terminal/SKPozisyonPaneli.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
DEFTER = KOK / "ContentPacks/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri-icerik.json"
COIN_MODEL = UYG / "SK/Coin/SKCoinModel.swift"
COIN_SERVIS = UYG / "SK/Coin/SKCoinServisi.swift"
COIN_GOVDE = UYG / "SK/Coin/SKCoinsGovdesi.swift"
USER_ITEM = UYG / "Model/UserItem.swift"
SAHNE = UYG / "View/Main/Profile/ProfileSubViews/ItemStageView.swift"
MAGAZA = UYG / "Components/Silkroad/CreateStoreItem.swift"
MAPPER = UYG / "Utils/ErrorMapper.swift"
PAKET = UYG / "SK/Paket/SKPaketServisi.swift"
CUZDAN = UYG / "SK/Uyanis/SKUyanisCuzdanServisi.swift"
PAKET_KODLARI = [(409, "PACK_CURRENCY_CLOSED", ".paraKapali"), (409, "INSUFFICIENT_KEYS", ".yetersiz(.keys)"),
                 (409, "GIFT_PACK_USED", ".hediyeKullanildi"), (400, "GIFT_PACK_COSMETIC_ONLY", ".hediyeYalnizKozmetik")]

RANKED = [  # (durum, kod, vaka, anahtar)
    (409, "RANKED_NOT_OPEN", "rankedKapali", "sk.terminal.hata.rankedKapali"),
    (409, "TRIAL_IN_RANKED", "denemeRanked", "sk.terminal.hata.deneme"),
    (409, "OWN_KEYBOARD_REQUIRED", "kendiKlavye", "sk.terminal.hata.kendiKlavye"),
    (403, "ACCOUNT_LINK_REQUIRED", "hesapBagla", "sk.terminal.hata.hesapBagla"),
    (409, "MATCH_MODE", "macModu", "sk.terminal.hata.macModu"),
]


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"(?m)//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        d += t[k] == "{"
        d -= t[k] == "}"
        if d == 0:
            return t[j:k + 1]
    return ""


def tablo(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', p.read_text(encoding="utf-8"), re.M))


def main() -> int:
    for p in (TERMINAL, PANEL, EN, TR, DEFTER, COIN_MODEL, COIN_SERVIS, COIN_GOVDE, USER_ITEM, SAHNE, MAGAZA, MAPPER, PAKET, CUZDAN):
        if not p.is_file():
            print(f"🔴 VAKUM: {p.relative_to(KOK)} yok")
            return 2
    sunucu = ortak_kok("ev")
    adapter = sunucu / "src/features/sk-terminal/terminal.adapter.ts"
    icerik = sunucu / "src/content/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri.icerik.ts"
    aktarim = sunucu / "src/features/sk-klavye/aktarim.rules.ts"
    for p in (adapter, icerik, aktarim):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: Server kaynağı yok — {p}")
            return 2

    k: list[str] = []
    en, tr = tablo(EN), tablo(TR)
    term = yorumsuz(TERMINAL.read_text(encoding="utf-8"))
    sinifla = govde(term, "static func sinifla(")
    anahtar = govde(term, "var metinAnahtari: String")

    # S1
    for durum, kod, vaka, ank in RANKED:
        if f'case ({durum}, "{kod}"): return .{vaka}' not in sinifla:
            k.append(f"S1 RANKED RET: `({durum}, \"{kod}\")` → `.{vaka}` eşlemesi yok")
        if f'case .{vaka}: return "{ank}"' not in anahtar:
            k.append(f"S1 RANKED RET: `.{vaka}` → `{ank}` anahtarı yok")
        for dil, tb in (("EN", en), ("TR", tr)):
            if ank not in tb:
                k.append(f"S1 RANKED RET: `{ank}` {dil} tabloda yok")

    # S2
    m = re.search(r"export type TerminalKapanisSebebi\s*=\s*([^\n]+)", adapter.read_text(encoding="utf-8"))
    sunucu_sebep = re.findall(r"'([a-z-]+)'", m.group(1)) if m else []
    if not sunucu_sebep:
        print("🔴 ÖLÇÜLEMEDİ: Server `TerminalKapanisSebebi` okunamadı")
        return 2
    panel = yorumsuz(PANEL.read_text(encoding="utf-8"))
    enum = govde(panel, "enum SKKapanisSebebi")
    ham = []
    for ad, deger in re.findall(r"case (\w+)(?:\s*=\s*\"([^\"]+)\")?", enum.split("var metinAnahtari")[0]):
        ham.append(deger or ad)
    if sorted(ham) != sorted(sunucu_sebep):
        k.append(f"S2 KAPANIŞ SEBEBİ: iOS {sorted(ham)} ≠ Server {sorted(sunucu_sebep)}")
    for ank in re.findall(r'return "(sk\.terminal\.sebep\.[\w]+)"', govde(enum, "var metinAnahtari")):
        for dil, tb in (("EN", en), ("TR", tr)):
            if ank not in tb:
                k.append(f"S2 KAPANIŞ SEBEBİ: `{ank}` {dil} tabloda yok")
    if "SKKapanisSebebi(rawValue:" not in govde(panel, "static func metin("):
        k.append("S2 KAPANIŞ SEBEBİ: `SKIslemSebebi.metin` çözücüden geçmiyor")

    # S3
    m = re.search(r"KAPANIS_SEBEPLERI[^=]*=\s*\[(.*?)\]", icerik.read_text(encoding="utf-8"), re.S)
    sunucu_defter = re.findall(r"'([A-Z_]+)'", m.group(1)) if m else []
    ios_defter = json.loads(DEFTER.read_text(encoding="utf-8")).get("kapanis_sebepleri", [])
    if not sunucu_defter or ios_defter != sunucu_defter:
        k.append(f"S3 DEFTER AYNASI: iOS {ios_defter} ≠ Server {sunucu_defter}")

    # S4
    model = yorumsuz(COIN_MODEL.read_text(encoding="utf-8"))
    eldeki = govde(model, "init?(_ satir: UserItem)")
    if "satir.quantityE8" not in eldeki or "satir.availableQuantityE8" not in eldeki:
        k.append("S4 COİN ADEDİ: `SKCoinEldeki` E8 alanlarından okumuyor")
    servis = yorumsuz(COIN_SERVIS.read_text(encoding="utf-8"))
    if "item.itemCode==COIN_" not in govde(servis, "func eldeleriTazele("):
        k.append("S4 COİN ADEDİ: `eldeleriTazele` coin satırını `itemCode==COIN_<SEMBOL>` ile sormuyor")
    gov = yorumsuz(COIN_GOVDE.read_text(encoding="utf-8"))
    es = govde(gov, "private var eldeSatiri")
    for alan in ("adetE8", "kullanilabilirE8"):
        if f"SKCoinPara.e8Adedi($0.{alan})" not in es:
            k.append(f"S4 COİN ADEDİ: COINS elde satırı `{alan}`i `SKCoinPara.e8Adedi` ile çözmüyor")
    for p in (COIN_MODEL, COIN_SERVIS, COIN_GOVDE):
        # UserItem okuması (`satir.`/`item.`/`$0.`); Kasa işleminin METİN `quantity`si ayrı tiptir.
        if re.search(r"\b(satir|item|userItem|\$0)\.(quantity|availableQuantity)\b", yorumsuz(p.read_text(encoding="utf-8"))):
            k.append(f"S4 COİN ADEDİ: {p.name} Int `quantity`/`availableQuantity` okuyor (coin satırında daima 0)")

    # S5
    ui = yorumsuz(USER_ITEM.read_text(encoding="utf-8"))
    if not re.search(r"var aktarilabilir: Bool \{ sk\?\.transferable != false \}", ui):
        k.append("S5 AKTARIM KİLİDİ: `UserItem.aktarilabilir` `sk.transferable` okumuyor")
    if not re.search(r"var giftable: Bool \{[^}]*aktarilabilir", ui):
        k.append("S5 AKTARIM KİLİDİ: `giftable` (hediye + takas) kilidi sormuyor")
    # Blok 429: pazar yüzeyleri kilidi tek evden (`pazaraCikabilir`) okur.
    pazar_evi = re.search(r"var pazaraCikabilir: Bool \{([^}]*)\}", ui)
    if not pazar_evi or not re.search(r"\baktarilabilir\b", pazar_evi.group(1)):
        k.append("S5 AKTARIM KİLİDİ: `UserItem.pazaraCikabilir` kilidi sormuyor")
    if "item.pazaraCikabilir" not in govde(yorumsuz(SAHNE.read_text(encoding="utf-8")), "private var isSellable"):
        k.append("S5 AKTARIM KİLİDİ: `ItemStageView.isSellable` kilidi (`pazaraCikabilir`) sormuyor")
    if yorumsuz(MAGAZA.read_text(encoding="utf-8")).count("$0.pazaraCikabilir") < 2:
        k.append("S5 AKTARIM KİLİDİ: `CreateStoreItem` iki süzgeçte kilidi (`pazaraCikabilir`) sormuyor")
    if '"SK_ITEM_NOT_TRANSFERABLE": (code: .conflict, key: "errors.sk.notTransferable")' not in MAPPER.read_text(encoding="utf-8"):
        k.append("S5 AKTARIM KİLİDİ: `SK_ITEM_NOT_TRANSFERABLE` ErrorMapper'da yok")
    kural = aktarim.read_text(encoding="utf-8")
    for ad, dil, tb in (("SK_AKTARIM_METNI", "EN", en), ("SK_AKTARIM_METNI_TR", "TR", tr)):
        m = re.search(ad + r"\s*=\s*\n?\s*([\"'])(.*?)\1", kural)
        if not m:
            print(f"🔴 ÖLÇÜLEMEDİ: Server `{ad}` okunamadı")
            return 2
        if tb.get("errors.sk.notTransferable") != m.group(2):
            k.append(f"S5 AKTARIM KİLİDİ: {dil} metni Server `{ad}` ile aynı değil")

    # S6
    paket = yorumsuz(PAKET.read_text(encoding="utf-8"))
    if not re.search(r"enum SKPaketParasi[^{]*\{[^}]*\bcase keys\b", paket):
        k.append("S6 KEYS PAKET: `SKPaketParasi.keys` yok")
    if not re.search(r"\blet keys: Int\?", paket):
        k.append("S6 KEYS PAKET: fiyat `keys` isteğe bağlı (`Int?`) çözülmüyor")
    ps = govde(paket, "static func sinifla(")
    for durum, kod, vaka in PAKET_KODLARI:
        m = re.search(r'case \(' + str(durum) + r', "' + kod + r'"\):\s*(?:return )?([^\n]*)', ps)
        if not m or (vaka not in m.group(1) and vaka not in ps[m.end():m.end() + 400].split("case (")[0]):
            k.append(f"S6 KEYS PAKET: `({durum}, \"{kod}\")` → `{vaka}` eşlemesi yok")
    cz = yorumsuz(CUZDAN.read_text(encoding="utf-8"))
    if "let keysEarnable: Bool?" not in cz or "let keyUnits: Int?" not in cz:
        k.append("S6 KEYS PAKET: `/sk/wallet` `keysEarnable`/`keyUnits` çözülmüyor")

    if k:
        for x in k:
            print(f"🔴 {x}")
        return 1
    print(f"✅ SERVER-4 SÖZLEŞMESİ: ranked ret {len(RANKED)} · kapanış sebebi {len(ham)} = Server · "
          f"defter aynası {len(ios_defter)} · coin adedi E8 · aktarım kilidi 4 yol + metin Server'la aynı · KEYS paket {len(PAKET_KODLARI)} kod")
    return 0


if __name__ == "__main__":
    sys.exit(main())
