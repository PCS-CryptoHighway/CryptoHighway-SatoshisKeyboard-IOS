#!/usr/bin/env python3
"""
HAREKET DÜĞMESİ — her efekt ailesinin bir kapatma düğmesi vardır.

═══ NİYE VAR (2026-09-14, Reader talebi) ═══════════════════════════════════

Reader: *"kapatma düğmesi olsun."*

ÖLÇÜM: `EffectsSettings` sekiz efekt ailesinin düğmesini taşıyor — pops ·
flashes · screenShake · glow · slash · ambient · celebrations (+ intensity ·
maxFPS · renderScale). Ama `RDLMotion` ile gelen **varış/oturma** ailesinin
düğmesi YOKTU.

⇒ Düğmesiz gönderilen bir efekt, oyuncunun **reddedemediği** bir efekttir.
  Bu oyunun kendi çizgisiyle çelişir: zorluk satılmaz, his dayatılmaz.

═══ ÜÇ YASA ═══════════════════════════════════════════════════════════════

Y1 · DÜĞME VAR: `kMotion` anahtarı + `motionOn` okuyucusu `EffectsSettings`te.

Y2 · TEK KAPIDAN GEÇER: `RDLMotion.honest` düğmeyi **İLK** sorar. Sıra önemli —
     oyuncunun AÇIK tercihi, sistemin genel ayarından daha spesifiktir.
     Ve `akici` düğme kapalıyken **pompa İSTEMEZ**: görünmeyecek kareler için
     pil yakmak, efektin kendisinden pahalıdır.

Y3 · OYUNCU GÖREBİLİR: `GraphicsSettingsView`de bir satırı ve EN+TR karşılığı
     olmalı. Kodda duran ama ekranda olmayan düğme, düğme DEĞİLDİR.

⚠ VAKUM: çıpalar çürürse yasa SUSMAZ — her blok kendi kaynağının
  bulunduğunu ayrıca doğrular.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AYAR = KOK / "CryptoHighway/Utils/EffectsSettings.swift"
HAREKET = KOK / "CryptoHighway/Extensions&Enums/RDLMotion.swift"
PANEL = KOK / "CryptoHighway/Components/Settings/GraphicsSettingsView.swift"

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")
UC_EGIK = re.compile(r"^\s*///[^\n]*$", re.M)


def yorumsuz(kod: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", UC_EGIK.sub("", kod)))


def y1_dugme_var() -> list[str]:
    if not AYAR.exists():
        return [f"ÖLÇÜLEMEDİ: {AYAR.name} yok — yasa kör."]
    g = yorumsuz(AYAR.read_text(encoding="utf-8"))
    h: list[str] = []
    if 'kMotion' not in g or '"fx.motion"' not in g:
        h.append("EffectsSettings: `kMotion = \"fx.motion\"` anahtarı YOK.")
    if "motionOn" not in g:
        h.append("EffectsSettings: `motionOn` okuyucusu YOK.")
    # VAKUM: dosya gerçekten efekt ayarları mı? (yanlış dosya → sahte yeşil)
    sayi = g.count('"fx.')
    if sayi < 8:
        h.append(f"VAKUM: yalnız {sayi} efekt anahtarı görüldü — dosya yanlış olabilir.")
    return h


def y2_tek_kapi() -> list[str]:
    if not HAREKET.exists():
        return [f"ÖLÇÜLEMEDİ: {HAREKET.name} yok — yasa kör."]
    ham = HAREKET.read_text(encoding="utf-8")
    g = yorumsuz(ham)
    h: list[str] = []

    # `honest` gövdesi
    i = g.find("static func honest(")
    if i < 0:
        h.append("ÖLÇÜLEMEDİ: `RDLMotion.honest` bulunamadı — çapa çürüdü.")
    else:
        govde = g[i:g.find("\n    }", i)]
        if "EffectsSettings.motionOn" not in govde:
            h.append("`honest` düğmeyi sormuyor — kapalıyken hareket yine olur.")
        else:
            # SIRA: düğme, Reduce Motion kapısından ÖNCE gelmeli.
            d = govde.find("EffectsSettings.motionOn")
            r = govde.find("isReduceMotionEnabled")
            if r >= 0 and d > r:
                h.append("`honest` düğmeyi Reduce Motion'dan SONRA soruyor — "
                         "oyuncunun açık tercihi, sistemin genel ayarından önce gelir.")

    # `akici` gövdesi — pompa kapalıyken istenmemeli
    j = g.find("static func akici")
    if j < 0:
        h.append("ÖLÇÜLEMEDİ: `RDLMotion.akici` bulunamadı — çapa çürüdü.")
    else:
        govde = g[j:g.find("\n    }", j)]
        if "EffectsSettings.motionOn" not in govde:
            h.append("`akici` düğme kapalıyken de 120 Hz pompası istiyor — "
                     "görünmeyecek kareler için pil yakılır.")
        else:
            d = govde.find("EffectsSettings.motionOn")
            p = govde.find("FrameRatePump.iste")
            if p >= 0 and d > p:
                h.append("`akici` pompayı düğmeden ÖNCE istiyor — sıra ters.")
    return h


def y3_oyuncu_gorebilir() -> list[str]:
    h: list[str] = []
    if not PANEL.exists():
        return [f"ÖLÇÜLEMEDİ: {PANEL.name} yok — yasa kör."]
    g = yorumsuz(PANEL.read_text(encoding="utf-8"))
    if "EffectsSettings.kMotion" not in g:
        h.append("GraphicsSettingsView: hareket düğmesi ekranda YOK — "
                 "kodda duran ama görünmeyen düğme, düğme değildir.")
    if "settings.graphics.fx.motion" not in g:
        h.append("GraphicsSettingsView: hareket satırının metin anahtarı YOK.")
    # VAKUM: panel gerçekten efekt paneli mi?
    if g.count("effectToggleRow(") < 6:
        h.append("VAKUM: panelde 6'dan az efekt satırı — dosya yanlış olabilir.")

    for dil in ("en", "tr"):
        yol = KOK / f"CryptoHighway/Localization/{dil}.lproj/Localizable.strings"
        t = yol.read_text(encoding="utf-8")
        for anahtar in ("settings.graphics.fx.motion",
                        "settings.graphics.fx.motion.detail"):
            if f'"{anahtar}"' not in t:
                h.append(f"{dil.upper()}: `{anahtar}` karşılığı YOK — "
                         "oyuncu düğmeyi kendi dilinde okuyamaz.")
    return h


def main() -> int:
    bloklar = [
        ("YASA-1 · hareket düğmesi VAR", y1_dugme_var()),
        ("YASA-2 · düğme TEK KAPIDAN geçer (ve pompadan ÖNCE)", y2_tek_kapi()),
        ("YASA-3 · oyuncu düğmeyi GÖREBİLİR (EN+TR)", y3_oyuncu_gorebilir()),
    ]
    kirmizi = 0
    for ad, bulgular in bloklar:
        if bulgular:
            kirmizi += len(bulgular)
            print(f"❌ {ad} — {len(bulgular)} bulgu")
            for b in bulgular:
                print(f"     · {b}")
        else:
            print(f"✅ {ad}")
    if kirmizi:
        print(f"\n🔴 HAREKET DÜĞMESİ KIRIK — {kirmizi} bulgu")
        print("   Düğmesiz efekt, oyuncunun reddedemediği efekttir.")
        return 1
    print("\n🟢 HAREKET DÜĞMESİ SAĞLAM — anahtar · tek kapı · görünür satır (EN+TR)")
    return 0


sys.exit(main())
