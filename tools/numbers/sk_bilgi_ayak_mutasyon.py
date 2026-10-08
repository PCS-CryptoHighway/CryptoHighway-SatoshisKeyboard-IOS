#!/usr/bin/env python3
"""MUTASYON — `sk_bilgi_ayak_guard`: ⓘ ayağı yeniden kataloğa bağlanınca KIRMIZI mı?
M1 · kabın ayağı silinir (ayak yalnız glifte kalır) → kırmızı (Y1)
M2 · ayak `if katalog.hazir` İÇİNE taşınır → kırmızı (Y1)
M3 · 44'lük hedef yeniden `.frame` olur → kırmızı (Y2)
M4 · hedef `contentShape` taşması kalkar → kırmızı (Y2)
M5 · katalog görevi `.utility`ye döner → kırmızı (Y3)
M6 · `SKKabukSecimi.init` kataloğu başlatmaz → kırmızı (Y3)
M7 · bir çağıran `.frame(height: bilgiCapi)` kelepçesi vurur → kırmızı (Y4)
M8 · VAKUM: `body` adı değişir → kırmızı (yeşil kalamaz)
Sonda dosyalar birebir geri yüklenir ve nöbet yeşil olmalı.
Bu dosya nöbet DEĞİLDİR: kaynak YAZAR (koşucunun keşif kuyruğu bilerek yok).
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
G = KOK / "tools/numbers/sk_bilgi_ayak_guard.py"
SK = KOK / "CryptoHighway/SK"
DUGME = SK / "Bilgi/SKBilgiDugmesi.swift"
KATALOG = SK / "Bilgi/SKBilgiKatalog.swift"
SECIM = SK / "Kabuk/SKKabukSecimi.swift"
CAGIRAN = SK / "Bilesen/SKKotasyonSatiri.swift"

AYAK_KAP = "        .frame(width: RDLOlcu.bilgiCapi, height: RDLOlcu.bilgiCapi)\n    }\n}"
HEDEF = ".contentShape(Rectangle().inset(by: -hedefTasmasi).offset(y: dokunmaKaymasi))"


def kos() -> int:
    return subprocess.run([sys.executable, str(G)], capture_output=True).returncode


def main() -> int:
    asil = {p: p.read_text(encoding="utf-8") for p in (DUGME, KATALOG, SECIM, CAGIRAN)}
    d, k, s, c = (asil[p] for p in (DUGME, KATALOG, SECIM, CAGIRAN))
    for ad, metin, parca in (("ayak", d, AYAK_KAP), ("hedef", d, HEDEF),
                             ("öncelik", k, "Task.detached(priority: .userInitiated)"),
                             ("seçim", s, "if mod == .sk { SKBilgiKatalog.onyukle() }"),
                             ("çağıran", c, "SKBilgiDugmesi(kimlik: bilgi)\n")):
        if parca not in metin:
            print(f"🔴 ÇAPA YOK ({ad}): mutasyon uygulanamaz — kaynak değişti, sınav güncellenmeli")
            return 1
    sonuc = []

    def dene(ad: str, p: Path, yeni: str) -> None:
        p.write_text(yeni, encoding="utf-8")
        sonuc.append((ad, kos() == 1))
        p.write_text(asil[p], encoding="utf-8")

    try:
        dene("M1 kabın ayağı silindi", DUGME, d.replace(AYAK_KAP, "    }\n}"))
        dene("M2 ayak katalog kapısının içine taşındı", DUGME,
             d.replace(AYAK_KAP, "    }\n}").replace(
                 "                .buttonStyle(.plain)\n",
                 "                .buttonStyle(.plain)\n                .frame(width: RDLOlcu.bilgiCapi, height: RDLOlcu.bilgiCapi)\n"))
        dene("M3 44'lük hedef yeniden .frame", DUGME,
             d.replace(HEDEF, ".frame(width: normalize(44), height: normalize(44))\n                        " + HEDEF))
        dene("M4 hedef taşması kalktı", DUGME,
             d.replace(HEDEF, ".contentShape(Rectangle().offset(y: dokunmaKaymasi))"))
        dene("M5 katalog görevi .utility", KATALOG,
             k.replace("Task.detached(priority: .userInitiated)", "Task.detached(priority: .utility)"))
        dene("M6 SKKabukSecimi.init başlatmıyor", SECIM,
             s.replace("if mod == .sk { SKBilgiKatalog.onyukle() }", ""))
        dene("M7 çağıran kelepçe vurdu", CAGIRAN,
             c.replace("SKBilgiDugmesi(kimlik: bilgi)\n",
                       "SKBilgiDugmesi(kimlik: bilgi)\n                    .frame(height: RDLOlcu.bilgiCapi)\n", 1))
        dene("M8 VAKUM body adı değişti", DUGME, d.replace("var body: some View {", "var govde: some View {"))
    finally:
        for p, metin in asil.items():
            p.write_text(metin, encoding="utf-8")
    sonuc.append(("geri yüklendi → yeşil", kos() == 0))
    for ad, ok in sonuc:
        print(("✅ " if ok else "🔴 ") + ad)
    return 0 if all(ok for _, ok in sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
