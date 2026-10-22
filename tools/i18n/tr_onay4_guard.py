#!/usr/bin/env python3
"""
TR ONAY 4 NÖBETİ — DENETIM-TR-ONAY-4-2026-10-12.md §L iOS (iOS Blok 212
`sk-ios-ayna-212`; KARAR 57 · 81 · 90 · 91 · 92)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Taze göz okuması (Blok 204) aynı rolün iOS'ta iki-üç sözle yazıldığını
 ölçtü: Stance Chamber kapıda İngilizce, sayfada «Duruş Odası» (G-1) ·
 Modifier aynı ekranda «Değiştirici» ↔ «MODİFİYE» (G-2) · hata cümleleri
 çoğunlukla "sen", resmi CH'den kalan 15 satırı "siz" (G-3 → KARAR 92) ·
 «kar al» (kar = snow) ↔ etiket KÂR AL (G-4). EN kesme işareti aynı
 satırın aynasında bir yüzeyde ’ öbüründe ' (§H → KARAR 91: iki dilde de
 tek karakter, düz '). ⓘ'de okunmayan üçüncü taraf adı (Pyth, F13 →
 KARAR 90). Bu nöbet düzeltilen her rolün yeniden ayrışmasını yakalar.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 BEKLENEN + DEFTER — 19 TR satırı denetim metninde bayt bayt; Blok 229'da
     ONAY'landı (Blok 226 TR onay 6 §A 19/19) → `tr_onay4_onaysiz_tr.txt`de
     kalmaz; defterde BEKLENEN dışı satır da yok.
  H1 HATA HİTABI — TR `errors.*` değerlerinde "siz" eki (-ınız/-iniz/-unuz/
     -ünüz) ve 2. çoğul emir (deneyin · yapın · girin · kullanın …) 0.
     Gerekçeli istisna yalnız H1_ISTISNA'da (çoğul özne, hitap değil; bayatlarsa 🔴).
  H2 KÂR AL — TR değerlerde «kar al» 0 (yalnız «kâr al»).
  H3 DURUŞ ODASI — TR değerlerde «STANCE CHAMBER» 0.
  H4 DEĞİŞTİRİCİ — TR değerlerde «modifiye» 0.
  K1 KESME (KARAR 91) — EN+TR tablo değerlerinde (.strings + .stringsdict)
     ve ⓘ JSON'da harf’harf kıvrık kesme 0. Gerekçeli istisna yalnız
     ISTISNA'da (bayatlarsa 🔴). Anahtar metni (Swift'in aradığı EN cümle)
     sayılmaz: anahtar değişirse çağrı kopar.
  K3 SİLME SAYFALARI (iOS Blok 218) — iki onay sayfasının gövdesi nokta
     anahtardan: Friends `friends.remove.body` (yeni; EN düz kesme, TR
     DENETIM-SOR-S S37 «sen» bayt bayt) · Trade `market.delete.body` (aynı rolün
     Caravan'daki anahtarı; title zaten `market.delete.title`) · Pro arama
     `market.delete.body` (aynı rol; ham EN literaldi, TR'de İngilizce
     basıyordu). Üç Swift dosyasında `description:` literali yok; iki
     tabloda bu rollerin cümle-anahtarı (kıvrık ya da düz) yok.
  K2 PYTH (KARAR 90) — ⓘ JSON ve tablo değerlerinde «Pyth» 0 (okunmayan
     kaynak adı oyuncuya gösterilmez; rol adı «on-chain price oracle»).
  K5 SWIFT METNİ (Blok 253) — Swift string literal'lerinde (yorum dışı) harf’harf
     kıvrık kesme 0: EN yedek metinler (`…Metin.t("anahtar", "EN")`, `XMetin`
     sözlükleri) tablo ve Server ile aynı karakteri taşır. Sayılmaz: ham
     regex literal'i `#"…"#` (oyuncu girdisini eşler, iki biçimi de tutar) ve
     bir EN tablosunda ANAHTAR olan literal (cümle-anahtar; K1 kuralı).
  V1 VAKUM — tablo ≥ 20 · TR errors.* ≥ 50 · ⓘ JSON ≥ 60 · K1 taranan değer ≥ 5000 ·
     K5 Swift dosyası ≥ 500.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
LOC = UYG / "Localization"
BILGI = UYG / "SK" / "Bilgi"
DEFTER = KOK / "tools" / "i18n" / "tr_onay4_onaysiz_tr.txt"

# DENETIM-TR-ONAY-4 §G-1 · §G-2 · §G-3 · §G-4 (Localizable.strings TR).
BEKLENEN: dict[str, str] = {
    "fight.gate.stanceChamber": "DURUŞ ODASI",
    "MODIFIER": "DEĞİŞTİRİCİ",
    "Today's Modifier": "Bugünün Değiştiricisi",
    "errors.auth.invalidEmail": "Lütfen geçerli bir e-posta adresi gir",
    "errors.auth.weakPassword": "Şifre çok zayıf. Lütfen en az 6 karakter kullan",
    "errors.auth.wrongPassword": "Yanlış şifre. Lütfen tekrar dene",
    "errors.auth.tooManyRequests": "Çok fazla deneme yapıldı. Lütfen daha sonra tekrar dene",
    "errors.auth.network": "Ağ hatası. Bağlantını kontrol edip tekrar dene",
    "errors.auth.invalidCredential": "E-posta veya şifren doğru değil! Lütfen tekrar dene",
    "errors.auth.requiresRecentLogin": "Bu işlem için yeni bir kimlik doğrulama gerekiyor. Lütfen tekrar giriş yap",
    "errors.backend.validation": "Lütfen girdiğin bilgileri kontrol edip tekrar dene",
    "errors.backend.expiredToken": "Oturumunun süresi doldu. Lütfen tekrar giriş yap",
    "errors.backend.limitReached": "Bu işlem için limite ulaştın",
    "errors.http.unauthorized": "Yetkisiz. Lütfen tekrar giriş yap",
    "errors.http.forbidden": "Bu işlemi gerçekleştirmek için yetkin yok",
    "errors.http.tooManyRequests": "Çok fazla istek. Lütfen daha sonra tekrar dene",
    "errors.http.serverError": "Sunucu hatası. Lütfen daha sonra tekrar dene",
    "errors.social.friendRequestExists": "Bu oyuncuyla zaten bekleyen bir arkadaşlık isteğin var.",
    "errors.tpsl.takeProfitOutOfBand": "Bu kâr al seviyesi pozisyonun izin verdiği aralığın dışında.",
}

# K1 gerekçeli istisna: (tablo yolu, anahtar) → neden. Boşaltmak serbest; eklemek karar.
ISTISNA = {
    ("tr.lproj/Localizable.strings", "accept_terms_and_privacy"):
        "hukuki onay cümlesi (Kullanım Koşulları · Gizlilik Sözleşmesi) — hukuki metin Reader'da; "
        "kesme düzeltmesi Reader onayıyla",
    # Server içerik aynası (DayLedger 5 + Sefer 1) Blok 253'te kapandı: Server 216 (2687fae7)
    # kaynağı düz ' yaptı, iOS aynası bayt bayt izledi.
    # Blok 336: tr.lproj/Sefer.strings sefer.empty düz ' ile indi (Server 318 baytı; ayna ölçüsü
    # sefer_icerik_guard Y3 SERVER_ONCE) → istisna silindi.
    # iOS Blok 218: Friends.swift · Trade.swift cümle-anahtarları nokta anahtara göçtü (K3); istisnası kalmadı.
}

# K3 (iOS Blok 218): sayfa → gövde anahtarı; değerler bayt bayt (EN düz kesme, KARAR 91). TR: friends.remove.body
# = DENETIM-SOR-S-2026-10-15 S37 (sen, KARAR 92 yolu); market.delete.body TR'si iOS Blok 224'ün (S39) → None, sabitlenmez.
SILME_SAYFALARI = {
    "View/Main/Profile/ProfileSubViews/Friends.swift": "friends.remove.body",
    "View/Main/Profile/ProfileSubViews/Trade.swift": "market.delete.body",
    # Aynı rol, üçüncü yer: Pro arama sayfasının kendi ilanını silme onayı ham EN literaldi (düz kesme →
    # tabloda anahtar yok → TR'de İngilizce basıyordu).
    "View/Main/Pro/ProSearchView.swift": "market.delete.body",
}
SILME_DEGER = {
    "friends.remove.body": ("You'll no longer see this player in your friends list.",
                            "Artık bu oyuncuyu arkadaş listende görmeyeceksin."),
    "market.delete.body": ("This will remove your listing from the market.\\n You can't undo this action.",
                           None),
}
SILME_CUMLELERI = ("no longer see this player", "remove your listing from the market")

# H1 gerekçeli istisna: anahtar → neden (bayatlarsa 🔴).
H1_ISTISNA = {
    "errors.social.friendAlready":
        "«Zaten arkadaşsınız.» hitap değil, çoğul özne (sen + öbür oyuncu); DENETIM-TR-ONAY-4 §G-3 15 satıra almadı",
}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
KIVRIK = re.compile(r"(?<=\w)’(?=\w)")
SWIFT_LIT = re.compile(r'"((?:[^"\\]|\\.)*)"')
SIZ_EKI = re.compile(r"[ıiuü]n[ıiuü]z")
SIZ_EMIR = re.compile(r"\b(?:\w+y[ıiuü]n|yapın|girin|kullanın|edin|seçin|olun|alın|verin|bakın)\b")


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def main() -> int:
    bulgu: list[str] = []
    tablolar = {p: tablo(p) for p in sorted(LOC.glob("*.lproj/*.strings"))}
    sozluk = {p: DICT_DEGER.findall(p.read_text(encoding="utf-8"))
              for p in sorted(LOC.glob("*.lproj/*.stringsdict"))}
    tr_deger = [(p, a, v) for p, t in tablolar.items() if p.parent.name == "tr.lproj" for a, v in t.items()]
    tr_deger += [(p, "<stringsdict>", v) for p, l in sozluk.items() if p.parent.name == "tr.lproj" for v in l]
    tr_loc = tablolar.get(LOC / "tr.lproj" / "Localizable.strings", {})
    en_loc = tablolar.get(LOC / "en.lproj" / "Localizable.strings", {})

    # D1
    for a, t in BEKLENEN.items():
        if tr_loc.get(a) != t:
            bulgu.append(f"D1 TR {a} «{tr_loc.get(a)}» ≠ «{t}»")
        if a not in en_loc:
            bulgu.append(f"D1 EN {a} tabloda yok (anahtar silinmez — eksiltme yasak)")
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            s = s.split("#", 1)[0].strip()
            if s:
                defter.add(s)
    # Blok 229: 19/19 ONAY (Blok 226 DENETIM-TR-ONAY-6 §A) → satırlar defterden çıktı; değerler yukarıda sabit.
    for a in BEKLENEN:
        if a in defter:
            bulgu.append(f"D1 {a} onaylı (TR onay 6 §A) ama {DEFTER.name}'de kalmış")
    for a in sorted(defter - set(BEKLENEN)):
        bulgu.append(f"D1 defterde beklenmeyen satır {a}")

    # H1 — H4
    hata_sayisi = 0
    h1_goruldu: set[str] = set()
    for p, a, v in tr_deger:
        k = tr_kucuk(v)
        if a.startswith("errors."):
            hata_sayisi += 1
            if a in H1_ISTISNA:
                h1_goruldu.add(a)
            elif SIZ_EKI.search(k) or SIZ_EMIR.search(k):
                bulgu.append(f"H1 {p.name} {a} «{v}» siz hitabı (KARAR 92: hata rolü sen)")
        if re.search(r"\bkar al", k):
            bulgu.append(f"H2 {p.name} {a} «{v}» «kar al» (tek söz «kâr al»)")
        if "stance chamber" in k:
            bulgu.append(f"H3 {p.name} {a} «{v}» «STANCE CHAMBER» (tek söz DURUŞ ODASI)")
        if "modifiye" in k:
            bulgu.append(f"H4 {p.name} {a} «{v}» «modifiye» (tek söz değiştirici)")

    for a, neden in H1_ISTISNA.items():
        if a not in h1_goruldu or not SIZ_EKI.search(tr_kucuk(tr_loc.get(a, ""))):
            bulgu.append(f"H1 İSTİSNA BAYAT: {a} — sil ({neden[:40]}…)")

    # K1 · K2
    taranan = 0
    goruldu: set[tuple[str, str]] = set()
    for p, t in tablolar.items():
        ad = f"{p.parent.name}/{p.name}"
        for a, v in t.items():
            taranan += 1
            if KIVRIK.search(v):
                if (ad, a) in ISTISNA:
                    goruldu.add((ad, a))
                else:
                    bulgu.append(f"K1 {ad} {a} «{v[:70]}» kıvrık kesme ’ (KARAR 91: düz ')")
            if "Pyth" in v:
                bulgu.append(f"K2 {ad} {a} «Pyth» (KARAR 90)")
    for p, l in sozluk.items():
        for v in l:
            taranan += 1
            if KIVRIK.search(v):
                bulgu.append(f"K1 {p.parent.name}/{p.name} «{v[:70]}» kıvrık kesme ’ (KARAR 91)")
            if "Pyth" in v:
                bulgu.append(f"K2 {p.parent.name}/{p.name} «Pyth» (KARAR 90)")
    bilgi = sorted(BILGI.rglob("*.json"))
    for p in bilgi:
        metin = p.read_text(encoding="utf-8")
        n = len(KIVRIK.findall(metin))
        if n:
            bulgu.append(f"K1 ⓘ {p.relative_to(BILGI)} {n} kıvrık kesme ’ (KARAR 91; Server ⓘ aynası bayat mı?)")
        if "Pyth" in metin:
            bulgu.append(f"K2 ⓘ {p.relative_to(BILGI)} «Pyth» (KARAR 90 — F13)")
    for (ad, a), neden in ISTISNA.items():
        if (ad, a) not in goruldu:
            bulgu.append(f"K1 İSTİSNA BAYAT: {ad} {a} artık kıvrık kesme taşımıyor — sil ({neden[:40]}…)")

    # K3
    for dosya, anahtar in SILME_SAYFALARI.items():
        kaynak = (UYG / dosya).read_text(encoding="utf-8")
        if f'AppLocale.t("{anahtar}")' not in kaynak:
            bulgu.append(f"K3 {dosya} gövdeyi {anahtar} ile okumuyor")
        if re.search(r'description:\s*"', kaynak):
            bulgu.append(f"K3 {dosya} `description:` literal cümle (cümle-anahtar geri döndü)")
    for dil, t in (("en", en_loc), ("tr", tr_loc)):
        for a in t:
            if any(c in a for c in SILME_CUMLELERI):
                bulgu.append(f"K3 {dil} cümle-anahtar «{a[:60]}» tabloda kaldı")
    for a, (en_v, tr_v) in SILME_DEGER.items():
        if en_loc.get(a) != en_v:
            bulgu.append(f"K3 EN {a} «{en_loc.get(a)}» ≠ «{en_v}»")
        if tr_v is not None and tr_loc.get(a) != tr_v:
            bulgu.append(f"K3 TR {a} «{tr_loc.get(a)}» ≠ «{tr_v}»")

    # K5 — Swift literal'leri
    en_anahtar = {a for p, t in tablolar.items() if p.parent.name == "en.lproj" for a in t}
    swift = sorted(UYG.rglob("*.swift"))
    for p in swift:
        for n, satir in enumerate(p.read_text(encoding="utf-8").split("\n"), 1):
            if satir.lstrip().startswith("//"):
                continue
            for m in SWIFT_LIT.finditer(satir):
                lit = m.group(1)
                if m.start() > 0 and satir[m.start() - 1] == "#":
                    continue
                if KIVRIK.search(lit) and lit not in en_anahtar:
                    bulgu.append(f"K5 {p.relative_to(UYG)}:{n} «{lit[:70]}» kıvrık kesme ’ (KARAR 91: düz ')")

    # V1
    for ad, sayi, alt in (("tablo", len(tablolar), 20), ("TR errors.*", hata_sayisi, 50),
                          ("ⓘ JSON", len(bilgi), 60), ("K1 taranan değer", taranan, 5000),
                          ("K5 Swift dosyası", len(swift), 500)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = (f"tablo {len(tablolar)} · TR errors.* {hata_sayisi} · ⓘ JSON {len(bilgi)} · "
            f"K1 taranan {taranan} · istisna K1 {len(ISTISNA)} · H1 {len(H1_ISTISNA)}")
    if bulgu:
        print(f"🔴 tr_onay4_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ tr_onay4_guard: DURUŞ ODASI · DEĞİŞTİRİCİ · hata rolü sen · kâr al · kesme düz · Pyth 0; "
          f"19 satır onaylı (TR onay 6 §A), defter boş [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
