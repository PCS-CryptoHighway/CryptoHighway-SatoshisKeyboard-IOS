#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_p02_parcalari_548_guard.py (Brif 548 · R3 I6, 2026-10-31)

Nöbetin yasalarını birer mutasyonla sınar (brif: dip etiketi null yolu · dizi uzunluğu ≤ 5 · KARAR 39 başlangıç 0).

  M1  D2 · dip etiketi null yolu söküldü (`geriCikisYuzde` yoksa istemci 0 yazar)
  M2  D2 · dip etiketi istemcide hesaplandı (tepe ÷ dip − 1)
  M3  D2 · dizi tavanı söküldü (son 5 değil, hepsi)
  M4  D2 · dizide 0 kazanç sayıldı (pilot 0 → ✕)
  M5  D2 · dizi sırası ters (yeniden eskiye)
  M6  D2 · KARAR 39 bekçisi söküldü (başlangıç 0 → bakiye/yüzde çizilir)
  M7  D2 · işlem yokken yüzde çizilir (pilot «—»)
  M8  D2 · ½ END eşiği istemcide çarpıldı (sunucu vermese de çizilir)
  M9  D2 · gün ayracı UTC günü yerine saat
  M10 D2 · gün doldu `girilen > sinir` (5/5'te rozet yok)
  M11 D2 · son sinyal sıraya değil dizi sırasına bakıyor
  M12 D2 · eğri rengi sondan değil tepe bakiyeden
  M13 D2 · düşüş penceresi sunucunun değil sabit 0'dan
  M14 D1 · saf blok SwiftUI'ye dokunuyor
  M15 K  · görünüm P1X'i kendi böldü (birim çevirisi saf blok dışında)
  M16 K  · grafik teklife kapılı (her teklifte yeni WKWebView — 544 K2 geri döndü)
  M17 K  · açık işlem TP çizgisi tablo dışı renk
  M18 K  · mini kart bağlı değil
  M19 K  · iflas rozeti zarar değil
  M20 K  · bekleyen karakter satırı biten seferde de
  M21 K  · P02 parçalarına ses eklendi
  M22 K  · karne eğrisi k5 yüksekliği 96
  M23 F1 · fikstüre Server'da olmayan alan girdi
  M24 V1 · fikstürden null yolu vakası düştü (kapsam daralır)
  M25 K  · SKKarne eksene TOTAL vermiyor
  M26 K  · SKRozet sembol varsayılanı dolu (bugünkü rozet değişir)
  M27 K  · SKRozet metni koşula bağlandı
  M28 K  · SKRozet gövdesi sembol eki dışında değişti
  M29 D2 · P1X tam-sayı reddi söküldü (kesirli eşik/bakiye kırpılıp çizilir — K4)
  M30 K  · sonuç rozetinin VoiceOver etiketi söküldü (K5)

Server dosyaları bu oturumun değildir: salt okunur, mutasyona uğratılmaz (F1'in karşı tarafı).
Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT
BAYT geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_p02_parcalari_548_guard.py")
TRAIN = KOK / "CryptoHighway" / "SK" / "Train"
PARCA = TRAIN / "SKP02Parcalari.swift"
SINYAL = TRAIN / "Kalip" / "SKKalipSinyal.swift"
KARNE = TRAIN / "SKKalipKarnesi.swift"
SKKARNE = TRAIN / "SKKarne.swift"
ROZET = KOK / "CryptoHighway" / "SK" / "Bilesen" / "SKRozet.swift"
FIKSTUR = Path(__file__).with_name("sk_p02_parcalari_548_fikstur.json")


def fikstur_degistir(f):
    def m(metin: str) -> str:
        v = json.loads(metin)
        f(v)
        return json.dumps(v, ensure_ascii=False, indent=1)
    return m


def yabanci_alan(v):
    v["karneler"]["acik-3"]["iflasYuzdesi"] = 50


def null_vakasi_dus(v):
    v["egri"] = [e for e in v["egri"] if not (e["en"] is None and e["dusus"])]


MUTASYONLAR = [
    ("M1 dip null yolu söküldü", "D2", PARCA,
     'k["geriCikisYuzde"]?.sayi.flatMap { $0.isFinite ? SKSayi.yuzde($0, dil: dil, hane: 1) + " ↑" : nil }',
     'SKSayi.yuzde(k["geriCikisYuzde"]?.sayi ?? 0, dil: dil, hane: 1) + " ↑"'),
    ("M2 dip etiketi istemcide", "D2", PARCA,
     'k["geriCikisYuzde"]?.sayi.flatMap { $0.isFinite ? SKSayi.yuzde($0, dil: dil, hane: 1) + " ↑" : nil }',
     'dusus.map { SKSayi.yuzde((Double($0.tepeP1x) / Double($0.dipP1x) - 1) * 100, dil: dil, hane: 0) + " ↑" }'),
    ("M3 dizi tavanı yok", "D2", PARCA, ".suffix(diziUzunlugu).map", ".map"),
    ("M4 sıfır kazanç", "D2", PARCA, "map { $0.netP1x > 0 }", "map { $0.netP1x >= 0 }"),
    ("M5 dizi ters", "D2", PARCA, "k.sorted { $0.sira < $1.sira }.suffix", "k.sorted { $0.sira > $1.sira }.prefix"),
    ("M6 KARAR 39 bekçisi yok", "D2", PARCA,
     '        guard baslangicP1x != 0 else { return MiniKart(bakiye: nil, degisim: "—", degisimDegeri: nil) }\n', ""),
    ("M7 işlem yokken yüzde", "D2", PARCA, "let d = n > 0 ? k?", "let d = n >= 0 ? k?"),
    ("M8 eşik istemcide", "D2", PARCA, 'let esik = tam(k["iflasEsigiP1x"]?.sayi)', "let esik: Int? = baslangic / 2"),
    ("M9 ayraç saatle", "D2", PARCA, "(a / 86_400_000).rounded(.down) != (b / 86_400_000).rounded(.down)",
     "(a / 3_600_000).rounded(.down) != (b / 3_600_000).rounded(.down)"),
    ("M10 gün doldu katı", "D2", PARCA, "s > 0, g >= s else", "s > 0, g > s else"),
    ("M11 son sinyal dizi sırası", "D2", PARCA, "switch turlar.max(by: { $0.sira < $1.sira })?.durum {", "switch turlar.last?.durum {"),
    ("M12 renk tepeden", "D2", PARCA, "rol: son >= baslangic ? .veri : .zarar",
     "rol: degerler.max()! > Double(baslangic) ? .veri : .zarar"),
    ("M13 düşüş tepesi 0", "D2", PARCA, "dusus = Dusus(tepeIslem: ti, dipIslem: di,", "dusus = Dusus(tepeIslem: 0, dipIslem: di,"),
    ("M14 saf blok SwiftUI", "D1", PARCA, "    enum SonSinyal: Equatable { case gecerli, hata }",
     "    enum SonSinyal: Equatable { case gecerli, hata }\n    static var renk: Color { .clear }"),
    ("M15 görünüm P1X bölüyor", "K", PARCA, "                        Text(verbatim: b)\n",
     "                        Text(verbatim: b + String(sefer.bakiyeP1x / 100))\n"),
    ("M16 grafik teklife kapılı", "K", SINYAL,
     '        if case .metin(let s) = baglam.ders.sabitler["SYM"]?.deger ?? .yok { return s }\n', ""),
    ("M17 TP tablo dışı", "K", SINYAL, "R.seviyeCizgisi(.tp, g.tp)", "R.seviyeCizgisi(.giris, g.tp)"),
    ("M18 mini kart yok", "K", SINYAL,
     "            SKP02MiniSeferKarti(sefer: baglam.sefer, toplam: SKP02Sunum.toplam(baglam.ders.sabitler))\n", ""),
    ("M19 iflas rozeti nötr", "K", KARNE, 'value: "Campaign over"), renk: .rdlZarar)', 'value: "Campaign over"), renk: .rdlSoluk)'),
    ("M20 karakter her durumda", "K", KARNE, "            if durum == SKTrainSeferDurumu.acik.rawValue {\n                SKKarakterSatiri(",
     "            if durum != nil {\n                SKKarakterSatiri("),
    ("M21 ses eklendi", "K", PARCA, "    var body: some View {\n        HStack(spacing: normalizeWidth(6)) {\n            SKYuzeyEtiketi(metin: \"LAST RESULTS\"",
     "    var body: some View {\n        HStack(spacing: normalizeWidth(6)) {\n            let _ = SFXManager.shared\n            SKYuzeyEtiketi(metin: \"LAST RESULTS\""),
    ("M22 k5 96 pt", "K", KARNE, "? 96 : 140)", "? 96 : 96)"),
    ("M25 eksen TOTAL'sız", "K", SKKARNE, "SKKalipKarnesi(dersId: id, karne: k, toplam: SKP02Sunum.toplam(ders?.sabitler ?? [:]),",
     "SKKalipKarnesi(dersId: id, karne: k, toplam: nil,"),
    ("M26 rozet sembol varsayılanı dolu", "K", ROZET, "    var sembol: String? = nil", '    var sembol: String? = "circle"'),
    ("M27 rozet metni sembolle de gizli", "K", ROZET, "if !metin.isEmpty || sembol == nil {", "if sembol == nil {"),
    ("M28 rozet gövdesi değişti", "K", ROZET, ".stroke(renk.opacity(0.6), lineWidth: 1)", ".stroke(renk.opacity(0.5), lineWidth: 1)"),
    ("M29 tam-sayı reddi yok (K4)", "D2", PARCA, "guard let d, d.isFinite, d == d.rounded() else { return nil }\n        return Int(exactly: d)",
     "guard let d, d.isFinite else { return nil }\n        return Int(d)"),
    ("M30 rozet VoiceOver'a sessiz (K5)", "K", PARCA, "                        .accessibilityElement(children: .ignore)\n", ""),
    ("M23 fikstürde yabancı alan", "F1", FIKSTUR, fikstur_degistir(yabanci_alan), None),
    ("M24 null vakası düştü", "V1", FIKSTUR, fikstur_degistir(null_vakasi_dus), None),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True, env=dict(os.environ), timeout=900)
    out = r.stdout + r.stderr
    # Nöbetin bulgu satırları `  <YASA> …` biçiminde; ilk sözcük yasa adı.
    return r.returncode, out


def main() -> int:
    git_once = git_durumu()
    asil = {m[2]: m[2].read_bytes() for m in MUTASYONLAR}
    satirlar, gecen = [], 0
    try:
        for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
            metin = asil[dosya].decode("utf-8")
            if callable(eski):
                degisik = eski(metin)
            else:
                if metin.count(eski) < 1:
                    satirlar.append(f"⚪ {ad}: çapa yok — mutasyon uygulanamadı")
                    continue
                degisik = metin.replace(eski, yeni, 1)
            if degisik == metin:
                satirlar.append(f"⚪ {ad}: değişiklik yok")
                continue
            dosya.write_text(degisik, encoding="utf-8")
            try:
                kod, cikti = kos()
            finally:
                dosya.write_bytes(asil[dosya])
            bulgu = [l.strip() for l in cikti.splitlines() if l.startswith("  ")]
            tuttu = kod == 1 and any(l.split(" ", 1)[0] == yasa for l in bulgu)
            gecen += tuttu
            ilk = next((l for l in bulgu if l.split(" ", 1)[0] == yasa), bulgu[0] if bulgu else cikti.strip().splitlines()[-1])
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} → çıkış {kod} · {ilk[:150]}")
    finally:
        for d, b in asil.items():
            d.write_bytes(b)
    for s in satirlar:
        print(s)
    son_kod, _ = kos()
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra çıkış {son_kod} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and son_kod == 0 and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())
