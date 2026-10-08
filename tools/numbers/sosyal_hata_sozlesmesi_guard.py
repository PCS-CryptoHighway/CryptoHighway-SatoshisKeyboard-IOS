#!/usr/bin/env python3
"""
SOSYAL HATA SÖZLEŞMESİ NÖBETİ — sunucunun her sosyal kodu telefonda bir CÜMLEYE düşer (10.7, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`ErrorMapper.backendErrorMap` 51 kod tanıyordu, SOSYAL kod SIFIR: friend · gift ·
barter · clash ailelerinin 47 kodlu + 23 kodsuz hatası telefonda sunucunun İngilizce
cümlesi olarak basılıyordu. İndeks "yüzey yok" diyordu; ölçüldü: `pushFriends` 5
yerden açılıyor, hediye/takas sheet'leri oradan — hata oyuncuya ULAŞIYORDU.
Kapanış iki uçlu: sunucu friend.service 12 hataya kod (sunucu testi
tests/social/hata-kodu-sozlesmesi.test.ts), iOS 52 kod → anahtar + EN + TR.

═══ YASALAR (çapraz depo, worktree ÖNCE) ═════════════════════════════════════
  Y1  Sunucu sosyal ailelerinde (friend·gift·barter·clash + photon/room'daki invite)
      HttpError'a geçen ya da motor sonucu `kod:` ile taşınan her `'[AİLE]_…'` kodu
      `backendErrorMap`te bir girdiye sahip.
      ⚠ İLK TARAYICI ÜÇ YERDEN KÖRDÜ (2026-09-10, aynı gün ölçüldü): virgülle biten
      çok satırlı çağrı (`BARTER_BAD_QUANTITY`) · değişkenle geçen motor kodu (8 CLASH_,
      `clash.engine` → `clash.service:208`) · başka dizinde yaşayan aile (6 INVITE_,
      photon/room). "52 kod, hepsi eşli" yeşili 15 kodu görmüyordu.
  Y2  Her girdinin `key`i EN ve TR `Localizable.strings`te VAR (boş değil).
  Y3  VAKUM: sunucu kökü yok ya da < 30 kod → ölçüm yok.
Yorumlar sökülerek ölçülür.
"""
import os
import re
import sys
sys.path.insert(0, str(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "ortak")))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KAYNAK = os.path.join(IOS, "CryptoHighway")
MAPPER = os.path.join(KAYNAK, "Utils", "ErrorMapper.swift")
EN = os.path.join(KAYNAK, "Localization", "en.lproj", "Localizable.strings")
TR = os.path.join(KAYNAK, "Localization", "tr.lproj", "Localizable.strings")
SUNUCU = [str(p) for p in ortak_adaylar("ev")]
# (önek, sunucu dizini) — invite ailesi photon/room içinde yaşar (oda daveti).
AILELER = [("friend", "friend"), ("gift", "gift"), ("barter", "barter"), ("clash", "clash"), ("invite", "photon/room")]


def yorumsuz(s):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def sunucu_koku():
    for k in SUNUCU:
        if os.path.isdir(os.path.join(k, "src", "features", "friend")):
            return k
    return None


def main() -> int:
    kok = sunucu_koku()
    if kok is None:
        print("🔴 VAKUM: sunucu deposu bulunamadı — sözleşme ölçülemez"); return 1
    kodlar = set()
    for a, dizin in AILELER:
        d = os.path.join(kok, "src", "features", dizin)
        for kk, _, fs in os.walk(d):
            for f in fs:
                if f.endswith(".ts") and not f.endswith(".test.ts"):
                    s = yorumsuz(open(os.path.join(kk, f), encoding="utf-8", errors="replace").read())
                    # (a) HttpError çağrısında son argüman — virgülle bitebilir (`'KOD',\n)`)
                    kodlar.update(re.findall(r"new HttpError\([^;]*?'(%s_[A-Z_]+)'\s*,?\s*\)" % a.upper(), s, flags=re.S))
                    # (b) motor sonucu `kod: 'KOD'` — servis bunu değişkenle HttpError'a geçirir
                    #     (clash.service `throw new HttpError(400, d.mesaj, undefined, d.kod)`)
                    kodlar.update(re.findall(r"kod:\s*'(%s_[A-Z_]+)'" % a.upper(), s))
    if len(kodlar) < 30:
        print("🔴 VAKUM: yalnız %d sosyal kod bulundu (≥30 bekleniyor) — tarama yola çıkmamış" % len(kodlar)); return 1
    m = yorumsuz(open(MAPPER, encoding="utf-8").read())
    girdiler = dict(re.findall(r'"([A-Z_]+)":\s*\(\s*code:\s*\.\w+,\s*key:\s*"([^"]+)"\s*\)', m))
    en = open(EN, encoding="utf-8").read()
    tr = open(TR, encoding="utf-8").read()
    ihlal = []
    for kod in sorted(kodlar):
        if kod not in girdiler:
            ihlal.append("Y1 `%s` backendErrorMap'te YOK — telefonda ham İngilizce basılır" % kod); continue
        anahtar = girdiler[kod]
        for ad, tablo in (("EN", en), ("TR", tr)):
            if not re.search(r'^"%s"\s*=\s*"[^"]+";' % re.escape(anahtar), tablo, flags=re.M):
                ihlal.append("Y2 `%s` → `%s` %s tablosunda YOK" % (kod, anahtar, ad))
    if ihlal:
        print("🔴 SOSYAL HATA SÖZLEŞMESİ: %d ihlal" % len(ihlal))
        for s in ihlal[:20]:
            print("   ✕ %s" % s)
        return 1
    print("✅ SOSYAL HATA SÖZLEŞMESİ — sunucu %d kod · hepsi eşli · EN+TR tam · kök %s" % (len(kodlar), os.path.basename(kok)))
    return 0


sys.exit(main())
