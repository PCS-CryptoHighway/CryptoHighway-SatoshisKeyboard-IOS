"""
H16 CÜZDAN KEYS + BAĞLAMA NÖBETİ — sk-orkestra #95 (S2-e' cüzdan DTO eşi; Server DURUM.md:4694 devri)

═══ YASALAR ══════════════════════════════════════════════════════════════════
  K1 KEYS SATIRI: cüzdan sheet'i ACTIVITY'nin ÜSTÜNDE `SKUyanisCuzdanKeysSatiri` çizer; miktar
     `balances.keyUnits`'ten `SKKeysBicim.metin` ile (`SKUyanisKeysSatiri.miktar`), ⓘ `craft.lanes` (web ile aynı).
  K2 DÜRÜST: servis açık değilse ya da `keyUnits` yoksa miktar `nil` → OFFLINE sözü; satırda sabit sayı yok.
  K3 SINIFLAMA: `sinifla` Firebase `.providerAlreadyLinked`'i `.zatenBagli`ya çevirir (`.ulasilamadi`ya düşmez).
  K4 BAĞLAMA: `SKCuzdanBaglayici.bagla` `.zatenBagli`da sunucu adımına geçer (yalnız o durumda yutar).
  K5 SORU HAKKI: connect geçişi `connectPrompt?.canAsk` okur (#378 `SKUyanisBaglantiKarari.sor`).
  K6 SÖZ: `uyanis.cuzdan.keys.not` EN/TR = web `src/i18n/{en,tr}/account.json` `token.keysInGame` (web deposu
     yoksa BİLGİ satırı); `enYedek` = en.lproj (uyanis_tek_kaynak ayrıca ölçer).

Mutasyon: `h16_cuzdan_keys_mutasyon.py` (`SK_H16_KOK` kopya ağaca bakar).
"""
from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = Path(os.environ.get("SK_H16_KOK", KOK / "CryptoHighway"))
WEB = Path(os.environ.get("SK_H16_WEB", KOK.parent / "CryptoHighwayApp" / "src" / "i18n"))
DOSYA = {
    "sahne": "SK/Uyanis/SKUyanisBaglantiSahnesi.swift",
    "servis": "SK/Uyanis/SKUyanisCuzdanServisi.swift",
    "akis": "SK/Uyanis/SKUyanisAkisi.swift",
    "metin": "SK/Uyanis/SKUyanisMetin.swift",
    "en": "Localization/en.lproj/SKUyanis.strings",
    "tr": "Localization/tr.lproj/SKUyanis.strings",
}


def yorumsuz(s: str) -> str:
    return "\n".join(re.sub(r"(?<!:)//.*$", "", x) for x in s.splitlines())


def blok(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    j = s.find("{", i)
    d = 0
    for k in range(j, len(s)):
        if s[k] == "{":
            d += 1
        elif s[k] == "}":
            d -= 1
            if d == 0:
                return s[i:k + 1]
    return ""


def deger(strings: str, anahtar: str) -> str | None:
    m = re.search(rf'^"{re.escape(anahtar)}" = "(.*)";$', strings, re.M)
    return m.group(1) if m else None


def main() -> int:
    k: dict[str, str] = {}
    for ad, rel in DOSYA.items():
        p = UYG / rel
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
        k[ad] = p.read_text(encoding="utf-8")
    kir: list[str] = []
    sahne = yorumsuz(k["sahne"])
    # K1
    gov = blok(sahne, "private var govde: some View")
    i_keys, i_act = gov.find("SKUyanisCuzdanKeysSatiri()"), gov.find("SKUyanisCuzdanHareketleri()")
    if i_keys < 0 or i_act < 0 or i_keys > i_act:
        kir.append("K1 KEYS satırı sheet'te ACTIVITY'nin üstünde değil")
    satir = blok(sahne, "private struct SKUyanisCuzdanKeysSatiri: View")
    if "SKUyanisKeysSatiri.miktar(acik: servis.acik, keyUnits: servis.durum?.balances?.keyUnits," not in satir:
        kir.append("K1 miktar `servis.durum?.balances?.keyUnits`'ten okunmuyor")
    if 'SKBilgiDugmesi(kimlik: "craft.lanes")' not in satir:
        kir.append("K1 ⓘ `craft.lanes` değil (web `Wallet.tsx` ile aynı kimlik)")
    kural = blok(sahne, "enum SKUyanisKeysSatiri")
    if "return SKKeysBicim.metin(keyUnits, dil: dil)" not in kural:
        kir.append("K1 miktar `SKKeysBicim.metin` ile biçimlenmiyor")
    # K2
    if "guard acik == true, let keyUnits else { return nil }" not in kural:
        kir.append("K2 servis kapalı / alan yokken miktar `nil` değil (sayı uydurulur)")
    if 'Text(verbatim: miktar ?? SKUyanisMetin.t("uyanis.rozet.cevrimdisi"))' not in satir:
        kir.append("K2 miktar yokken OFFLINE sözü yazılmıyor")
    if re.search(r"\b\d+[.,]\d{2,}\b", satir + kural):
        kir.append("K2 KEYS satırında sabit sayı var")
    # K3
    sin = blok(yorumsuz(k["servis"]), "static func sinifla(")
    if not re.search(r"case \.providerAlreadyLinked:\s*return \.zatenBagli", sin):
        kir.append("K3 `sinifla` `.providerAlreadyLinked`'i `.zatenBagli`ya çevirmiyor (`.ulasilamadi`ya düşer)")
    # K4
    bag = blok(yorumsuz(k["servis"]), "static func bagla(_ s: SKCuzdanSaglayici, kimlik:")
    lk = bag.find("_ = try await user.link(with: credential)")
    sv = bag.find("try await SKCuzdanServisi.ortak.bagla(s)")
    if "guard hata == .zatenBagli else { throw hata }" not in bag or not (0 <= lk < sv):
        kir.append("K4 `bagla` `.zatenBagli`da sunucu adımına geçmiyor")
    # K5
    ak = yorumsuz(k["akis"])
    if ak.count("SKUyanisBaglantiKarari.sor(bagli: d?.connected == true, canAsk: d?.connectPrompt?.canAsk)") < 2 \
            or "static func sor(bagli: Bool, canAsk: Bool?) -> Bool { !bagli && canAsk != false }" not in ak:
        kir.append("K5 connect geçişi `connectPrompt?.canAsk` okumuyor (#378 kararı)")
    # K6
    en_n, tr_n = deger(k["en"], "uyanis.cuzdan.keys.not"), deger(k["tr"], "uyanis.cuzdan.keys.not")
    if '"uyanis.cuzdan.keys.not": "' + (en_n or "∅") + '"' not in k["metin"]:
        kir.append("K6 `enYedek` ≠ en.lproj (uyanis.cuzdan.keys.not)")
    if deger(k["en"], "uyanis.cuzdan.keys") != "KEYS" or deger(k["tr"], "uyanis.cuzdan.keys") != "KEYS":
        kir.append("K6 KEYS etiketi iki dilde «KEYS» değil (ürün adı çevrilmez)")
    bilgi = "web deposu yok (BİLGİ)"
    w_en, w_tr = WEB / "en" / "account.json", WEB / "tr" / "account.json"
    if w_en.is_file() and w_tr.is_file():
        we = json.loads(w_en.read_text(encoding="utf-8")).get("token.keysInGame")
        wt = json.loads(w_tr.read_text(encoding="utf-8")).get("token.keysInGame")
        if (we, wt) != (en_n, tr_n):
            kir.append(f"K6 söz web'den sapıyor: iOS ({en_n!r}, {tr_n!r}) ≠ web ({we!r}, {wt!r})")
        bilgi = "web ile aynı"
    if kir:
        print(f"🔴 H16 CÜZDAN KEYS: {len(kir)} ihlal")
        for x in kir:
            print(f"   ✕ {x}")
        return 1
    print(f"✅ H16 CÜZDAN KEYS — K1–K6 · KEYS satırı ACTIVITY üstünde, SKKeysBicim · OFFLINE dürüst · "
          f"providerAlreadyLinked → sunucu adımı · canAsk okunuyor · söz {bilgi}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
