#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""L2 EŞİK — eşiğin ADI, İKİZİ ve ÇIKIŞ KAPISI (indeks:8.2).

Kaynak: `Doctrine/TRUE_POWER_CHAIN_NESTING.md` §3.3(a) + D-5.

    "L2 — EŞİK (Threshold): Eşikler zaten ekonomik olgu; icat edilmez,
     **isimlendirilir** ve kutlanır."
    §3.3(a): alert başlığı `"Keyboard Required"` → **`"THE HAND IS EMPTY"`**;
     `"required"` / `"locked"` sözlükten çıkar; mekanik doğruluk satırı
     (*"Leverage = Keyboard level + 1"*) AYNEN KALIR — dürüstlük + Apple.
    D-5: `"LOCKED"` stringi, eşiğe GERİ SAYIM, kıtlık/aciliyet dili — RED.

🔴 VE ÖLÇÜM ASIL KUSURU BAŞKA YERDE BULDU (2026-09-08): eşiğin ÇIKIŞ KAPISI
ÖLÜYDÜ. `Market.swift` KEYBOARD_REQUIRED dalının CTA'sı (*"Go to Activity"*)
`.activity` sekmesini seçiyordu; o sekme C-15 mührüyle KAYITLI DEĞİL
(`showActivityTab = false`, `.tag(.activity)` bloğu silinmiş). İşlem
açamayan oyuncunun tek çıkışı hiçbir yere gitmiyordu — ve aynı kusur
ikizinde (`LongShortSheet`) 2026-07-05'te kapatılmıştı
([[feedback_ikiz_ekran]]).

Beş yasa:
  Y1  EŞİĞİN ADI: zincir eşiği başlıkları doktrin adını taşır, bürokratik
      sözcüğü (`Required` / `Gerekli`) TAŞIMAZ.
  Y2  İKİZ PARİTESİ: iki eşik başlığı her dilde AYNI değeri taşır. (Ayrışma
      gerçekten yaşandı: EN'de ikisi de 'Keyboard Required' iken TR'de
      'Klavye Gerekli' ve 'Keyboard Gerekli' idi.)
  Y3  MEKANİK DOĞRULUK KORUNUR: sözleşme cümlesi hâlâ `level + 1` diyor ve
      simüle çerçeveyi taşıyor. İsimlendirme dürüstlüğün YERİNE GEÇMEZ.
  Y4  ÖLÜ VARIŞ YOK: hiçbir yüzey `show<X>Tab = false` olan bir sekmeye
      rotalayamaz. **Bu yasa genel** — bir dahaki mühür yeni bir ölü CTA
      doğurursa aynı gün kırmızı yanar.
  Y5  D-5: eşik yüzeylerinde geri sayım / kıtlık / aciliyet dili YOK.

⚠ 'DROP LOCKED' BANNER'I KAPSAM DIŞIDIR ve bu bir muafiyet değil bir ROL
ayrımıdır: orada 'locked' ESİRGEME değil MÜHÜRLEME anlamındadır (Ultimate
basıldığında combo backend'de kilitlenir = kazanıldı). Sözcük eşleşiyor,
rol eşleşmiyor ([[feedback_ham_sayi_yaniltir]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"
TAB = "CryptoHighway/View/MainTabView.swift"
TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# Zincir eşiğinin İKİ başlığı (ikiz).
ESIK_BASLIK = ["trade.keyboard.required.title", "market.err.keyboardRequired"]
# Mekanik doğruluğu taşıyan cümle — isimlendirme bunu YUTAMAZ.
SOZLESME = "trade.leverage.contract.alert"

DOKTRIN_ADI = "THE HAND IS EMPTY"
BUROKRATIK = re.compile(r"\b(Required|Gerekli)\b", re.I)
# D-5 · geri sayım / kıtlık / aciliyet
D5 = re.compile(r"\b(hurry|last chance|only \d+ left|expires in|son şans|"
                r"acele|tükeniyor|kalan süre)\b", re.I)

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
# `router.selectedBottomTab = .activity`
ROTA = re.compile(r"\b(?:router\.)?selectedBottomTab\s*=\s*\.([A-Za-z]+)")


def _yorum_soy(kaynak: str) -> str:
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _tablo(yol: Path) -> dict:
    out = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def main() -> int:
    tablolar = {a: _tablo(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az, kör ölçüm.")
            return 2

    tab_p = KOK / TAB
    if not tab_p.exists():
        print(f"🔴 VAKUM: sekme dosyası yok — {TAB}")
        return 2
    tabkod = _yorum_soy(tab_p.read_text(encoding="utf-8"))

    swiftler = sorted(AGAC.rglob("*.swift"))
    if len(swiftler) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swiftler)} .swift — çok az.")
        return 2

    ihlal = []

    # ═══ Y1 · EŞİĞİN ADI ═════════════════════════════════════════════════
    for anahtar in ESIK_BASLIK:
        for dil, t in tablolar.items():
            deger = t.get(anahtar)
            if not deger:
                ihlal.append(f"`{anahtar}` {dil.upper()} tablosunda YOK.")
                continue
            if BUROKRATIK.search(deger):
                ihlal.append(
                    f"`{anahtar}` {dil.upper()} değeri hâlâ bürokratik: "
                    f"'{deger}'. Eşik bir ENGEL adı değil bir HÂL adıdır — "
                    f"doktrin onu '{DOKTRIN_ADI}' diye çağırır. 'Required' "
                    "oyuncuya yanlış bir şey yaptığını söyler; hâl adı ise "
                    "nerede olduğunu söyler.")

    # ═══ Y2 · İKİZ PARİTESİ ══════════════════════════════════════════════
    for dil, t in tablolar.items():
        degerler = {a: t.get(a) for a in ESIK_BASLIK}
        farkli = set(v for v in degerler.values() if v)
        if len(farkli) > 1:
            ihlal.append(
                f"İKİZ AYRIŞMASI ({dil.upper()}): aynı eşik iki farklı adla "
                f"anılıyor {degerler}. Tek yerde düzeltilen kusur ikizinde "
                "yaşar; oyuncu iki ekranda iki farklı şey sanır.")

    # ═══ Y3 · MEKANİK DOĞRULUK KORUNUR ═══════════════════════════════════
    for dil, t in tablolar.items():
        deger = t.get(SOZLESME) or ""
        if "+ 1" not in deger.replace("+1", "+ 1"):
            ihlal.append(
                f"`{SOZLESME}` {dil.upper()} değeri kaldıraç kuralını (`level "
                "+ 1`) SÖYLEMİYOR. İsimlendirme dürüstlüğün yerine geçemez — "
                "Apple da oyuncu da mekaniğin ne olduğunu görmeli.")

    # ═══ Y4 · ÖLÜ VARIŞ YOK (asıl yasa) ══════════════════════════════════
    kapali = set()
    for m in re.finditer(r"let\s+show([A-Za-z]+)Tab\s*=\s*false", tabkod):
        kapali.add(m.group(1)[0].lower() + m.group(1)[1:])
    if not kapali:
        print("🔴 VAKUM: kapalı sekme bulunamadı — `show<X>Tab` deseni değişmiş "
              "olabilir; ölü varış yasası ÖLÇEMEZ hâle gelir.")
        return 2
    # İNİŞ (2026-09-11, omurga): kapalılık BAYRAKTAN değil KAYITTAN okunur. `show<X>Tab = false`
    # TALEP-50'nin "çubuk düğmesi yok" çivisidir; sekme çubuğu artık hiç çizilmiyor ve VİTRİN
    # (`.activity`) EV'in öteki yüzü olarak `.tag(BottomTab.activity)` ile KAYITLI — oraya rota
    # ölü değil, tek tuşun ta kendisidir. Kayıtlı bir tag'e rota ÖLÜ VARIŞ sayılmaz.
    kayitli = set(re.findall(r"\.tag\((?:BottomTab)?\.([A-Za-z]+)\)", tabkod))
    kapali -= kayitli
    # KALİBRASYON: `.lfa` hâlâ hem bayrağı kapalı hem kayıtsız — yasa ölçmeye devam ediyor.
    if "lfa" not in kapali:
        print("🔴 KALİBRASYON: `.lfa` kapalı-ve-kayıtsız olmalıydı (bayrak false, tag yok) — ölçü çürümüş.")
        return 2

    for f in swiftler:
        govde = _yorum_soy(f.read_text(encoding="utf-8", errors="ignore"))
        for no, satir in enumerate(govde.splitlines(), 1):
            m = ROTA.search(satir)
            if m and m.group(1) in kapali:
                ihlal.append(
                    f"ÖLÜ VARIŞ — {f.relative_to(KOK)}:{no} `.{m.group(1)}` "
                    f"sekmesine rotalıyor ama o sekme KAPALI "
                    f"(`show{m.group(1)[0].upper()}{m.group(1)[1:]}Tab = false`, "
                    "`.tag` kayıtlı değil). Düğmeye basan oyuncu hiçbir yere "
                    "gitmez; eşiğin çıkış kapısı yoksa eşik bir DUVARDIR.")

    # ═══ Y5 · D-5 ════════════════════════════════════════════════════════
    for anahtar in ESIK_BASLIK + [SOZLESME]:
        for dil, t in tablolar.items():
            deger = t.get(anahtar) or ""
            if D5.search(deger):
                ihlal.append(
                    f"`{anahtar}` {dil.upper()} değerinde kıtlık/aciliyet dili "
                    f"var: '{deger}'. D-5 KALICI RED — eşik bir sayaç değil.")

    if ihlal:
        print("🔴 L2 EŞİK KIRIK")
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print(f"✅ L2 eşik tutuyor: 2 ikiz başlık × 2 dil doktrin adını taşıyor "
          f"('{DOKTRIN_ADI}') · ikiz paritesi tam · mekanik doğruluk (`level "
          f"+ 1`) yerinde · {len(swiftler)} .swift'te kapalı sekmeye rota 0 "
          f"(kapalı: {sorted(kapali)}) · kıtlık dili 0")
    return 0


sys.exit(main())
