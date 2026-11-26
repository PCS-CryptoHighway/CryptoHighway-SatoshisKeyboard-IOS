#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
UYANIŞ ZAMANLAYICISI NÖBETİ — bitiş anı tekdüze saatten, ⓘ açıkken bekler
(orkestra denetimi 1–2 · 2026-09-26)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Uyanışın vuruş süreleri A3'tür (onboarding-beats, `sk_anatomi_guard`), ama A3
yalnız SABİTLERİ ölçer. Sabit doğru olup süre yine uzayabilir: eski 50 ms
adımlı zamanlayıcı süreleri %7–9 uzatıyordu (1800→1940 · 5200→5660 ·
8000→8700 ms). Ve ⓘ açıkken sonuç sheet'in ARKASINDA oynuyordu. İkisi de
kodda "doğru görünen" şeylerdi — bu nöbet ölçer.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  Z1 ZAMAN — `SKUyanisZamanlayici.swift` + `sk_uyanis_zamanlayici_probe.swift`
     swiftc ile derlenir ve KOŞAR (≥ 23 D iddiası + ≥ 2 G, 0 düşen).
     D · MANTIK (sahte saat enjekte, #523): kaç uyku, hangi bitiş anı istendi
     KESİN (±0 ms) sınanır — nominal 1000 ms tek uyku t=1000; 600 ms iş 100'de
     duraklat, 400 ms açık → sürdür() TAM 400, tek yeni uyku t=1000; iki iş tek
     canlı uyku; düşürülen iş koşmaz; duraklatılmışken yazılan iş ötelenir;
     ikinci duraklat no-op; iptal edilen görev geç uyansa da bir şey yapmaz
     (D7). Yükten bağımsızdır.
     G · GERÇEK SAAT (varsayılan saat + `Task.sleep`): iş koşar, ERKEN koşmaz,
     kaba tavan +500 ms; sıkı tavan ±(30 + Z0 taban) yalnız 1 dk yük < 60
     iken iddia, üstünde «ölçülemedi: yük» (yük ~150'de oynuyordu — #523).
  Z2 VARSAYILAN ÇİVİSİ — varsayılan saat `{ ContinuousClock.now }`, varsayılan
     uyku `Task.sleep(until: an, tolerance: .zero, clock: .continuous)` ve
     `guard !Task.isCancelled, …` metni aynen durur; dosyada tek `Task.sleep(`
     ve tek `ContinuousClock.now` (sahte saat varsayılanı çağırmaz).
  Z2 TEK UYKU — zamanlayıcı dosyasında `Task.sleep(until:` tekdüze saatle
     (`clock: .continuous`) uyur; `Task.sleep(for:` ile adım adım sayan döngü YOK.
  Z3 VURUŞ DEĞİŞİNCE DÜŞER — akışta `gec(` gövdesi `vurus = yeni` yazmadan
     ÖNCE `zamanlayicilariDusur()` çağırır; `terminaliAc()` de çağırır.
  Z4 ⓘ AÇIKKEN SONUÇ BEKLER — `sonucaGec(` ve `arcadeSonucaGec(` gövdeleri
     `gec(.strikeResult)` / `gec(.arcadeResult)` yazmadan önce `bilgiAcik`
     kapısından geçer ve `bekleyenGosterim`e yazar; `bilgiDurumu(acik:)`
     kapanışta `bekleyenGosterim`i koşturur; kök ⓘ isteğini `bilgiDurumu(acik:`
     ile bildirir.
  Z5 PARÇACIK SAYFANIN ALTINDA — `SKUyanisRoot` ZStack'inde `SKParcacikKatmani`
     `SKBilgiSayfasi`den ÖNCE (altında) durur.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc yoksa ya da dosya bulunamazsa 2 döner.
Mutasyon (elle, DURUM.md C5h; #523'te yeniden ölçüldü): `surdur()`daki
`bitis += gecen` kaldırılınca D2 (t=1000 → 600) KIRMIZI; `kur()`daki
`gorev?.cancel()` kaldırılınca (çift uyku) D3 KIRMIZI; uyku 50 ms adımlı
döngüye çevrilince D1 (20 istek) KIRMIZI; `duraklat()`/`dusur()` uykuyu
iptal etmeyince D2/D4 KIRMIZI; `gec(`teki `zamanlayicilariDusur()`
kaldırılınca Z3 KIRMIZI; varsayılan uykuya `tolerance: .seconds(1)` → Z2
çivisi KIRMIZI; `guard !Task.isCancelled` kaldırılınca D7 KIRMIZI.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
ZAMANLAYICI = KAYNAK / "SK/Uyanis/SKUyanisZamanlayici.swift"
AKIS = KAYNAK / "SK/Uyanis/SKUyanisAkisi.swift"
ROOT = KAYNAK / "SK/Uyanis/SKUyanisRoot.swift"
PROBE = Path(__file__).resolve().parent / "sk_uyanis_zamanlayici_probe.swift"
VARSAYILAN_CIVILERI = (
    "simdi: @escaping () -> ContinuousClock.Instant = { ContinuousClock.now }",
    "try? await Task.sleep(until: an, tolerance: .zero, clock: .continuous)",
    "guard !Task.isCancelled, let self, self.duraklamaAni == nil else { return }",
)
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str:
    """`imza` ile başlayan fonksiyonun gövdesi — bir sonraki `\n    }\n`e kadar."""
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("\n    }\n", i)
    return t[i:j] if j > 0 else t[i:]


def fikstur_kos() -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-zaman-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(ZAMANLAYICI), str(PROBE),
                                "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=240)
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1])
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    d_sayisi = sum(1 for l in kos.stdout.splitlines() if l.strip().startswith(("✓ D", "✕ D")))
    if kos.returncode != 0 or not m or m.group(2) != "0" or d_sayisi < 23 or int(m.group(1)) < d_sayisi + 2:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
    olcumler = [l.strip() for l in kos.stdout.splitlines()
                if "Z0 ham" in l or "Z1 nominal" in l or "Z2 600 ms" in l or "ölçülemedi: yük" in l]
    return True, f"{m.group(1)} iddia ({d_sayisi} sahte saat) · " + " · ".join(olcumler)


def main() -> int:
    for p in (ZAMANLAYICI, AKIS, ROOT, PROBE):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    kirmizi: list[str] = []
    z = yorumsuz(ZAMANLAYICI.read_text(encoding="utf-8"))
    if "Task.sleep(until:" not in z or "clock: .continuous" not in z:
        kirmizi.append("Z2 TEK UYKU YOK: `Task.sleep(until:` + `clock: .continuous` bulunamadı")
    # Z2 VARSAYILAN ÇİVİSİ (#523 denetçi-3): sahte saat varsayılan uykuyu
    # çağırmaz; üretimin saati ve uyku hassasiyeti metinle kilitlenir.
    for ifade in VARSAYILAN_CIVILERI:
        if ifade not in z:
            kirmizi.append(f"Z2 VARSAYILAN DEĞİŞTİ: `{ifade}` bulunamadı")
    if z.count("Task.sleep(") != 1 or z.count("ContinuousClock.now") != 1:
        kirmizi.append(f"Z2 VARSAYILAN DEĞİŞTİ: tek `Task.sleep(` ({z.count('Task.sleep(')}) ve tek "
                       f"`ContinuousClock.now` ({z.count('ContinuousClock.now')}) olmalı")
    if re.search(r"while[^\n]*\{\s*[^}]*Task\.sleep\(for:", z, flags=re.S):
        kirmizi.append("Z2 ADIM ADIM SAYIM: zamanlayıcı `Task.sleep(for:` ile döngüde sayıyor")
    a = yorumsuz(AKIS.read_text(encoding="utf-8"))
    gec = govde(a, "private func gec(")
    if not gec or "zamanlayicilariDusur()" not in gec or gec.find("zamanlayicilariDusur()") > gec.find("vurus = yeni"):
        kirmizi.append("Z3 BAYAT ZAMANLAYICI: `gec(` `vurus = yeni`den önce `zamanlayicilariDusur()` çağırmıyor")
    if "zamanlayicilariDusur()" not in govde(a, "func terminaliAc()"):
        kirmizi.append("Z3 ÇIKIŞTA DÜŞMÜYOR: `terminaliAc()` `zamanlayicilariDusur()` çağırmıyor")
    for ad, gecis in (("sonucaGec(", "gec(.strikeResult)"), ("arcadeSonucaGec(", "gec(.arcadeResult)")):
        g = govde(a, f"private func {ad}")
        kapi = g.find("if bilgiAcik")
        if not g or kapi < 0 or "bekleyenGosterim = " not in g or gecis not in g or kapi > g.find(gecis):
            kirmizi.append(f"Z4 SONUÇ SHEET ARKASINDA: `{ad}` `{gecis}`den önce `bilgiAcik` kapısıyla "
                           "`bekleyenGosterim`e yazmıyor")
    bd = govde(a, "func bilgiDurumu(acik: Bool)")
    if "bekleyenGosterim" not in bd or "surdur()" not in bd or "duraklat()" not in bd:
        kirmizi.append("Z4 KAPANIŞTA OYNAMIYOR: `bilgiDurumu(acik:)` duraklat/sürdür + `bekleyenGosterim` koşturmuyor")
    r = yorumsuz(ROOT.read_text(encoding="utf-8"))
    if "akis.bilgiDurumu(acik:" not in r:
        kirmizi.append("Z4 KÖK BİLDİRMİYOR: `SKUyanisRoot` `akis.bilgiDurumu(acik:` çağırmıyor")
    pk, bs = r.find("SKParcacikKatmani("), r.find("SKBilgiSayfasi(")
    if pk < 0 or bs < 0 or pk > bs:
        kirmizi.append("Z5 PARÇACIK SAYFANIN ÜSTÜNDE: `SKParcacikKatmani` `SKBilgiSayfasi`den sonra (üstte) çiziliyor")
    ok, fikstur = fikstur_kos()
    if not ok:
        kirmizi.append(f"Z1 GERÇEK ZAMAN: {fikstur}")
    if kirmizi:
        print(f"🔴 UYANIŞ ZAMANLAYICISI: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ UYANIŞ ZAMANLAYICISI: {fikstur} · tek uyku · vuruşta düşer · ⓘ açıkken sonuç bekler · parçacık sayfanın altında")
    return 0


if __name__ == "__main__":
    sys.exit(main())
