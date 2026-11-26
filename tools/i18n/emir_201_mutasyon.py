#!/usr/bin/env python3
"""
MUTASYON SINAVI — emir_201_guard.py (iOS Blok 201, 2026-10-11)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
PANEL = UYG / "SK" / "Terminal" / "SKEmirPaneli.swift"
DEFTER = Path(__file__).with_name("emir201_onaysiz_tr.txt")
NOBET = Path(__file__).with_name("emir_201_guard.py")

EN_SATIR = '"terminal.order.optional" = "Stop-loss, take-profit and trailing stop are optional";\n'
TR_SATIR = '"terminal.order.optional" = "Zarar durdur, kâr al ve izleyen stop isteğe bağlıdır";\n'
CAGRI = 'SKYuzeyDurumu(metin: AppLocale.t("terminal.order.optional"))'
BILGI = '                SKBilgiDugmesi(kimlik: "terminal.orders")\n'
TRAIL_ETIKET = 'SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.trail", value: "TRAILING STOP"))'
TRAIL_BLOK = '''            SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.trail", value: "TRAILING STOP"))
            SKGirdiAlani(metin: Binding(get: { durum.trailMetni }, set: { durum.trailMetni = $0 }),
                         yerTutucu: AppLocale.t("sk.terminal.mesafe", value: "distance"), ek: "%", acik: !formKapali)
                .focused($odak, equals: .trail)
'''
NOT_BLOK = '''            // Web `OrderPanel` `order.optional` (Blok 201): dipnot TRAILING STOP alanının
            // altında, maliyetlerden önce; ⓘ terminal.orders etikette değil burada.
            HStack(spacing: normalizeWidth(6)) {
                SKYuzeyDurumu(metin: AppLocale.t("terminal.order.optional"))
                SKBilgiDugmesi(kimlik: "terminal.orders")
            }
'''

MUTASYONLAR = [
    ("M1 EN satırı silindi (eksiltme geri döner)", "E1", EN, EN_SATIR, ""),
    ("M2 EN web'den sapar (nokta eklendi)", "E1", EN, "stop are optional\";", "stop are optional.\";"),
    ("M3 TR başka söz", "E2", TR, "isteğe bağlıdır", "opsiyoneldir"),
    ("M4 TR satırı silindi", "E2", TR, TR_SATIR, ""),
    ("M5 onaylı satır deftere geri döner (Blok 212)", "E2", DEFTER, "\n# Blok 212 (", "\nterminal.order.optional\n# Blok 212 ("),
    ("M6 TR etiket sözü değişti, cümle eskide kaldı", "E3", TR,
     '"sk.terminal.trail" = "İZLEYEN STOP";', '"sk.terminal.trail" = "TAKİP EDEN STOP";'),
    ("M7 EN cümle etiket adını kaybetti", "E3", EN, "and trailing stop are", "and trail are"),
    ("M8 cümle sabit dizeye döner", "Y1", PANEL, CAGRI,
     'SKYuzeyDurumu(metin: "Stop-loss, take-profit and trailing stop are optional")'),
    ("M9 cümle TRAILING STOP alanının üstüne taşındı", "Y1", PANEL, TRAIL_BLOK + NOT_BLOK, NOT_BLOK + TRAIL_BLOK),
    ("M10 cümlenin ⓘ'si düştü", "Y1", PANEL, BILGI, ""),
    ("M11 ⓘ yine TRAILING STOP etiketinde (ikileme)", "Y2", PANEL, TRAIL_ETIKET,
     'SKYuzeyEtiketi(metin: AppLocale.t("sk.terminal.trail", value: "TRAILING STOP"), bilgi: "terminal.orders")'),
    ("M12 rol düştü: çıplak Text + etiket rolü", "Y3", PANEL, CAGRI,
     'Text(AppLocale.t("terminal.order.optional")).rdlYazi(.etiket)'),
    ("M13 gövdede kotasyon listesi tetiklerden önce", "Y1", PANEL,
     "            tetikler\n            SKKotasyonListesi(mod: mod)\n",
     "            SKKotasyonListesi(mod: mod)\n            tetikler\n"),
    ("C1 KONTROL yorumda çağrı (yorum taranmaz)", None, PANEL, TRAIL_BLOK,
     '            // eski yer: AppLocale.t("terminal.order.optional") "terminal.orders"\n' + TRAIL_BLOK),
    ("C2 KONTROL EN etiket kasası değişti (cümle sözü küçük harf)", None, EN,
     '"sk.terminal.trail" = "TRAILING STOP";', '"sk.terminal.trail" = "Trailing stop";'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            ok = rc == 0
            print(f"{'✅ yeşil kaldı' if ok else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            ok = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if ok else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if ok else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    sys.exit(calis())
