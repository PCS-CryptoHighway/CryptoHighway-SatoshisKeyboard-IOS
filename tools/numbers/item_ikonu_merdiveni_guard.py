#!/usr/bin/env python3
"""
İTEM İKONU MERDİVENİ — hiçbir eşya BOŞ çizilemez.
(2026-09-08, indeks:21.1)

═══ KALEM NE İSTİYOR ══════════════════════════════════════════════════════════
`indeks:21.1` = *"ikon ↔ item mutabakatı (87 ↔ 41, **önce sınıflandır**)"*.
"Önce sınıflandır" talimatı kalemin kendi içinde yazılı ve doğru: 41 bir
EKSİK DEĞİL.

ÖLÇÜM: `ItemIcon.localAsset(for:)` 41 kod için elle yazılmış YEREL VEKTÖR
(SVG) döndürüyor; gerisi `imageUrl`e düşüyor. Yani 41, "87'nin 41'i yapıldı"
değil, "41'i yerel vektör, gerisi sunucu görseli" demek. Dosyanın kendi
başlığı bunu yazıyor: *"prod item görselleri Firebase items/'ta raster;
foto-AI raster bu ortamda üretilemez, ama vektör ikon elle yazılır."*

═══ ASIL KORUNAN ŞEY: ÜÇ KADEMELİ GERİ DÜŞÜŞ ═════════════════════════════════
`ItemIcon.content` bir MERDİVENDİR ve her basamağı sessiz kaybı kapatır:

  1. Bilinen kod          → yerel SVG
  2. Bilinmeyen + URL var → `item-default` ARKADA, `KFImage` ÜSTÜNE biner.
                            Spinner YOK; URL yavaş/başarısızsa default KALIR.
  3. URL yok              → `item-default` (kendi yorumu: "boş görünmesin")

Yani bir eşya HİÇBİR yolda boş çizilemez. Bu bir cila değil bir SESSİZ KAYIP
kapısıdır: envanterinde bir şeyi olan oyuncu, o şeyin YERİNDE OLMADIĞINI
görürse sahipliğinden şüphe eder — ve şüphe, kaybın kendisinden önce gelir.

🔴 VE BU MERDİVENİ HİÇBİR NÖBET KORUMUYORDU (ölçüldü: `grep -rl ItemIcon
tools/` yalnız iki taban/izin dosyası döndürüyor, tek bir kapı yok). Üç
satırlık bir düzenleme —`else` dalını silmek— eşyaları görünmez yapardı ve
derleme geçerdi.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Dosya ve `content` gövdesi ÖNCE aranır; biri yoksa çıkış 2. Eşleme sayısı da
eşik altındaysa çıkış 2 — "0 eşleme buldum, temiz" bir ölçüm değildir.

Kullanım:  python3 tools/numbers/item_ikonu_merdiveni_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IKON = "CryptoHighway/Components/Common/ItemIcon.swift"
VARSAYILAN = "item-default"


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    ZORUNLU: bu dosyanın gerekçe yorumları `item-default`ı ve `imageUrl`u
    ADIYLA anıyor ("boş görünmesin"). Soyulmazsa nöbet bir yorumu KOD
    sanardı ([[feedback_yorum_kodu_taklit_eder]]).
    """
    cikti = []
    i, n, durum = 0, len(kaynak), "normal"
    while i < n:
        ch, ikili = kaynak[i], kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum, i = "satir", i + 2
                cikti.append("  ")
                continue
            if ikili == "/*":
                durum, i = "blok", i + 2
                cikti.append("  ")
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            cikti.append("\n" if ch == "\n" else " ")
            if ch == "\n":
                durum = "normal"
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum, i = "normal", i + 2
                cikti.append("  ")
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"' or ch == "\n":
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod, desen):
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def main():
    p = KOK / IKON
    if not p.exists():
        print(f"🔴 VAKUM: dosya yok — {IKON}")
        print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
        return 2
    kod = _yorum_soy(p.read_text(encoding="utf-8"))

    icerik = _govde(kod, re.compile(r"private\s+var\s+content\s*:"))
    if icerik is None:
        print("🔴 VAKUM: `content` gövdesi ayrıştırılamadı.")
        return 2

    esleme = _govde(kod, re.compile(r"static\s+func\s+localAsset\s*\("))
    if esleme is None:
        print("🔴 VAKUM: `localAsset(for:)` gövdesi ayrıştırılamadı.")
        return 2
    kod_sayisi = len(re.findall(r'case\s+"', esleme))
    if kod_sayisi < 20:
        print(f"🔴 VAKUM: yalnız {kod_sayisi} item eşlemesi bulundu (≥20 beklenir).")
        print("   '0 eşleme buldum, temiz' bir ölçüm DEĞİLDİR.")
        return 2

    ihlal = []

    # ═══ Y1 · ÜÇÜNCÜ BASAMAK: URL YOKKEN DE BİR ŞEY ÇİZİLİR ══════════════
    # `else` dalı silinirse eşya GÖRÜNMEZ olur ve derleme GEÇER.
    if icerik.count(VARSAYILAN) < 2:
        ihlal.append(
            f"`ItemIcon.content` `{VARSAYILAN}`ı {icerik.count(VARSAYILAN)} kez "
            "kullanıyor (≥2 gerekir: biri URL'li dalın ARKASI, biri URL'siz "
            "dalın kendisi). Bir basamak düşerse eşya BOŞ çizilir ve derleme "
            "geçer — envanterinde bir şeyi olan oyuncu onun YERİNDE OLMADIĞINI "
            "görür.")

    # ═══ Y2 · İKİNCİ BASAMAK: DEFAULT ARKADA, UZAK GÖRSEL ÜSTÜNDE ════════
    if "KFImage" not in icerik:
        ihlal.append(
            "`ItemIcon.content` uzak görseli (`KFImage`) hiç çizmiyor — bilinen "
            "olmayan her eşya kalıcı olarak jenerik ikona düşer, sunucudaki "
            "gerçek görseli hiç görünmez.")
    m_zstack = re.search(r"ZStack\s*\{", icerik)
    if m_zstack is None:
        ihlal.append(
            "`ItemIcon.content` içinde `ZStack` YOK — ikinci basamağın tasarımı "
            "'default ARKADA, KFImage ÜSTÜNE biner'. Katman kalkarsa yükleme "
            "sırasında BOŞLUK doğar (dosyanın kendi kararı: 'spinner YOK').")

    # ═══ Y3 · SPINNER YASAĞI ═════════════════════════════════════════════
    if "ProgressView" in icerik:
        ihlal.append(
            "`ItemIcon.content` `ProgressView` çiziyor — dosyanın kayıtlı kararı "
            "'`item-default` ARKADA durur (spinner YOK)'. Spinner, eşyanın "
            "yerinde olup olmadığını belirsiz bırakır; jenerik ikon en azından "
            "'burada bir şey var' der.")

    # ═══ Y4 · BİLİNMEYEN KOD `nil` DÖNER (uydurma asset YOK) ═════════════
    if "return nil" not in esleme:
        ihlal.append(
            "`localAsset(for:)` bilinmeyen kodda `nil` DÖNMÜYOR — eşleşmeyen bir "
            "koda asset adı uydurmak, var olmayan bir dosyayı istemektir ve "
            "SwiftUI bunu sessizce boş çizer.")

    if ihlal:
        print(f"🔴 İTEM İKONU MERDİVENİ KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Hiçbir eşya BOŞ çizilemez. Bu bir cila değil bir SESSİZ KAYIP")
        print("   kapısıdır: sahipliğinden şüphe, kaybın kendisinden önce gelir.")
        return 1

    print(f"✅ İtem ikonu merdiveni sağlam: {kod_sayisi} yerel eşleme · "
          f"bilinmeyen kod → uzak görsel (default ARKADA, spinner YOK) · "
          f"URL yoksa jenerik ikon — boş çizim YOK")
    return 0


sys.exit(main())
