"""
SK KAPALI ≠ OFFLINE NÖBETİ (2026-10-12, Blok 208)

TF-203 karesi: `/sk/events` 404 (`SK_EVENTS_ENABLED` kapalı) iken ekran
"OFFLINE · NOT CONNECTED" diyordu. Sunucu cevap vermişti; özellik kapalıydı.
Aynı rol: Arcade salonu, MergeFall, BtcFall bitiş satırı, Manipulation board
kartı, Kaynak İzi ve Fight Arena'nın Kata merdiveni (`available:false` →
sonsuz iskelet). Doğru söz onaylı `sk.m3.durum.kapali` ("NOT OPEN ON THIS
SERVER" · "BU SUNUCUDA AÇIK DEĞİL"); LFK `kapali` emsali.

  O1 · OFFLINE metnini basan her satır (`SKM3KokDurumu.offline.metin` ya da
       `"sk.m3.durum.offline"`) ya aynı satırda kapalı ayrımını taşır
       (`kapali ?` / `== .modulKapali ?` / `durum.satir ??`), ya 404 olmayan
       bir `case` satırıdır (`.offline` · `.ulasilamadi` · `.hesapGerekli`),
       ya da aşağıdaki gerekçeli İZİN listesindedir.
  O2 · `.modulKapali` OFFLINE'a eşlenmez (aynı satırda `case .modulKapali`
       ve OFFLINE anahtarı/metni).
  O3 · çapalar: yedi yüzeyin 404 → kapalı yolu kodda durur.
  O4 · 404'ü yutan `try?` okumaları geri gelmez (board, kaynak izi, MergeFall).

Sayım "404→OFFLINE eşlemesi" = O2 + O3 + O4 ihlali; hedef 0.
⚠ KAPSAM: metin yolunu okur; ekranı ÇİZMEZ (kare: karne/events-208).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_KAPALI_KOK") or Path(__file__).resolve().parents[2])
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KAYNAK = KOK / "CryptoHighway"
OFFLINE = re.compile(r'SKM3KokDurumu\.offline\.metin|"sk\.m3\.durum\.offline"')
AYRIM = re.compile(r'kapali\s*\?|==\s*\.modulKapali\s*\?|durum\.satir\s*\?\?')
DURUM_CASE = re.compile(r'^\s*case\s+\.(offline|ulasilamadi|hesapGerekli)\b')

# (dosya, satırda geçen parça) → gerekçe. Satır numarası değil: kayınca bozulmaz.
IZIN = {
    ("SK/BtcFall/SKBtcFallKatmanlari.swift", "if !SKM3Istemci.istenebilir"):
        "adres/oturum yok — istek atılamaz, gerçekten OFFLINE",
    ("View/Main/Games/FightArena/DojoGateView.swift", "SKYuzeyDurumu(metin: SKM3KokDurumu.offline.metin)"):
        "`okunamadi` dalı: home hiç okunamadı (ağ); available:false üstteki dalda KAPALI",
}

CAPALAR = [
    ("SK/Servis/SKEventServisi.swift", r"kapali\s*=\s*SKEventHatasi\.sinifla\(error\)\s*==\s*\.modulKapali",
     "Events listesi 404'ü `kapali` işaretine çevirmiyor"),
    ("SK/Servis/SKEventServisi.swift", r'case \.modulKapali: return \("sk\.m3\.durum\.kapali"',
     "SKEventHatasi.modulKapali metni kapalı anahtarı değil"),
    ("SK/Ekranlar/Events/SKEventsKoku.swift", r"servis\.kapali \? SKM3KokDurumu\.kapali\.metin",
     "Events başlık kartı kapalı sözünü seçmiyor"),
    ("SK/Servis/SKArcadeSalonServisi.swift", r"kapali\s*=\s*SKArcadeHatasi\.sinifla\(error\)\s*==\s*\.modulKapali",
     "Arcade salonu 404'ü `kapali` işaretine çevirmiyor"),
    ("SK/Ekranlar/Arcade/SKArcadeKoku.swift", r"servis\.kapali \? SKM3KokDurumu\.kapali\.metin",
     "Arcade başlık kartı kapalı sözünü seçmiyor"),
    ("SK/MergeFall/SKMergeFallOyunu.swift", r"kapali\s*=\s*SKMfHata\.sinifla\(hata\)\s*==\s*\.modulKapali",
     "MergeFall okuması 404'ü `kapali` işaretine çevirmiyor"),
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift", r"boardDurumu\s*=\s*SKPiyasaDurumu\.hatadan\(error\)",
     "Manipulation board düşüşünün sebebini tutmuyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"self\?\.durum\s*=\s*Self\.kapaliMi\(error\)\s*\?\s*\.kapali\s*:\s*\.offline",
     "Kaynak İzi kaydı 404'ü KAPALI'ya çevirmiyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"\n\s*durum\s*=\s*Self\.kapaliMi\(error\)\s*\?\s*\.kapali\s*:\s*\.offline",
     "Kaynak İzi canlı ölçümü 404'ü KAPALI'ya çevirmiyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"modulKapali:\s*http\.statusCode\s*==\s*404",
     "Kaynak İzi `getir` HTTP durumunu taşımıyor"),
    ("SK/KaynakIzi/SKIzKodu.swift", r"case \.kapali:\s*\n\s*durumCumlesi\(SKM3KokDurumu\.kapali\.metin",
     "Kaynak İzi balonu kapalı sözünü çizmiyor"),
    ("View/Main/Games/FightArena/DojoGateView.swift",
     r"if let home = vm\.home, !home\.available \{[^}]*SKM3KokDurumu\.kapali\.metin",
     "Kata merdiveni available:false iken kapalı sözünü çizmiyor"),
    ("ViewModel/FightArenaViewModel.swift", r"if case \.failure = sonuc, self\?\.home == nil \{ self\?\.okunamadi = true \}",
     "Fight Arena home düşüşü sessiz"),
]

YUTANLAR = [
    ("SK/Ekranlar/Manipulation/SKManipulationEkrani.swift", r"board\s*=\s*try\?\s*await",
     "Manipulation board okuması 404'ü `try?` ile yutuyor"),
    ("SK/KaynakIzi/SKKaynakIziDeposu.swift", r"try\?\s*await\s+Self\.getir",
     "Kaynak İzi okuması HTTP durumunu `try?` ile yutuyor"),
    ("SK/MergeFall/SKMergeFallOyunu.swift", r"async let \w+ = try\?\s*SKMergeFallServisi",
     "MergeFall okuması 404'ü `try?` ile yutuyor"),
]


def oku(rel: str) -> str | None:
    p = KAYNAK / rel
    return yorumsuz(p.read_text(encoding="utf-8")) if p.exists() else None


def main() -> int:
    hata: list[str] = []
    satir_sayisi = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        rel = str(p.relative_to(KAYNAK))
        kod = yorumsuz(p.read_text(encoding="utf-8"))
        for no, s in enumerate(kod.splitlines(), 1):
            if re.search(r"case\s+\.modulKapali\b", s) and OFFLINE.search(s):
                hata.append(f"O2 {rel}:{no} `.modulKapali` OFFLINE'a eşleniyor")
                continue
            if not OFFLINE.search(s):
                continue
            satir_sayisi += 1
            if AYRIM.search(s) or DURUM_CASE.search(s):
                continue
            if any(rel == d and parca in s for (d, parca) in IZIN):
                continue
            hata.append(f"O1 {rel}:{no} OFFLINE metni kapalı ayrımı olmadan basılıyor: {s.strip()[:90]}")
    for rel, desen, neden in CAPALAR:
        kod = oku(rel)
        if kod is None:
            hata.append(f"O3 KAYNAK YOK: {rel}")
        elif not re.search(desen, kod, re.S):
            hata.append(f"O3 {rel}: {neden}")
    for rel, desen, neden in YUTANLAR:
        kod = oku(rel)
        if kod is not None and re.search(desen, kod):
            hata.append(f"O4 {rel}: {neden}")
    if satir_sayisi == 0:
        hata.append("O1 OFFLINE satırı bulunamadı — desen ya da kök bozuk (0 = ölçülemedi, yeşil değil)")
    if hata:
        print(f"🔴 SK KAPALI ≠ OFFLINE — {len(hata)} ihlal:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK KAPALI ≠ OFFLINE: {satir_sayisi} OFFLINE satırı ayrımlı/gerekçeli · "
          f"{len(CAPALAR)} çapa · 404→OFFLINE eşlemesi 0")
    return 0


sys.exit(main())
