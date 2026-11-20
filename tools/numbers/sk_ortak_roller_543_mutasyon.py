#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_ortak_roller_543_guard.py (Brif 543 · R3 I1, 2026-10-31)

Nöbetin yasalarını birer mutasyonla sınar. M10 denetimin 0.8 bulgusunun (cümle düz `.satirMetni`), M13 0.1
bulgusunun (Train'de canlı rozet yok) birebir yeniden üretimidir.

  M1  D2 · P02 bitişi ayrı geliş değil (kimlik sefer başına tek; ara karnede görülen cümle bitişte gelmez)
  M2  D2 · P02 gecikmesi her kalıpta (öteki derslerde gecikme 0 olmalı)
  M3  D2 · aynı gelişte yeniden animasyon (`koru` → `goster`; P04 «her yeni sonuçla» ikinci animasyon)
  M4  D2 · boş cümlede gösteriliyor (`dolu` bekçisi söküldü)
  M5  D2 · oran sınırı söküldü (taşma çubuğu aşar)
  M6  D2 · NaN bekçisi söküldü
  M7  D2 · büyük çubuk 8 pt (pilot 10)
  M8  D1 · saf blok SwiftUI'ye dokunuyor (`Color` döndürüyor)
  M9  P1 · karakter zemini %10 (pilot .06)
  M10 K  · öğretmen cümlesi eski düz metne döndü (denetim 0.8)
  M11 K  · cümle çağrısı kalıp dalına girdi (yalnız P04)
  M12 K  · başka dosyada amber %6 zemin elle dizildi
  M13 K  · oynatıcıda canlı başlık yok (denetim 0.1)
  M14 K  · rozet nabzı kapalı
  M15 K  · kartın vurgu varsayılanı amber (öteki modüller değişir)
  M16 K  · kart gövdesi vurgu dışında değişti (köşe)
  M17 K  · #443 varsayılan (sarmayan) başlık dalı değişti
  M17 K  · ölçek çubuğu oranı ham okuyor (sınır atlanır)
  M18 K  · öğretmen cümlesinde kapısız animasyon (`withAnimation`)
  M19 F1 · fikstür P04 kalıbı Server'dan ayrıştı
  M20 F1 · fikstürden P03 bitti örneği düştü (kapsam daralır)
  M21 F1 · fikstürden NaN kenarı düştü
  M22 K  · ölçek çubuğu hareketi sözlük dışı (`.linear` çağrı yerinde, kapısız)
  M23 K  · görev kimliği metin (her metin değişiminde yeniden geliş — P04 regresyonu; Fable D1 A)
  M24 K  · `gorulen` yazımı silindi (`.koru` hiç oluşmaz; Fable D1 B)
  M25 K  · `.koru` dalında yeniden animasyon (Fable D1 C)
  M26 B  · mandal sıraya bağlı (yalnız «basış önce» yutulur — 543-T8 çöküşünün birebir kökü)
  M27 B  · eşik 0 (aynı dokunuşun ikinci kaynağı hiç yutulmaz)
  M28 B  · aynı kaynak da yutulur (iki hızlı dokunuş tek ateş)
  M29 B  · `pushSkTrainDers` çift itiş bekçisi söküldü
  M30 B  · zamanlamaya bağlı sıfırlama görevi döndü
  M31 B  · `action` yolu mandalı atlıyor
  M32 B  · `birakildi` damga tazelemez (uzun basış iki ateş — Fable K1 gerilemesi)
  M33 B  · bırakışta sıfırla (bekleyen düşer → bırakıştaki action ikinci ateş)
  M34 B  · `SKBasisStili` bırakışı mandala iletmiyor
  M35 B  · basılıyken gelen action yutulmuyor (ölçülen uzun basış sırası iki ateş)
  M36 B  · bırakış `basili`yi düşürmüyor (sonraki VoiceOver/yeni dokunuş yutulur)
  M37 K  · izinsiz dosyada `SKKarakterSatiri(` (Brif 548 K3: liste bilinçli genişledi, dışı kırmızı)
  M38 K  · izinli dosyada ikinci çağrı (sayı da çivili)

Pilot ve Server dosyaları bu oturumun değildir: salt okunur, mutasyona uğratılmaz (P1/F1'in karşı tarafı).

Her mutasyon: kaynağı geçici değiştir → nöbeti koş → çıkış 1 + beklenen yasanın satırı → `finally` içinde BAYT
BAYT geri yaz. Sonunda nöbet yeşil, `git status --porcelain` başlangıçtakiyle aynı.

⚠ Bu dosya nöbet DEĞİLDİR: kaynağı YAZAR, süite paralel giremez; koşucunun keşif deseni bilerek tek parça yazılmaz.
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_ortak_roller_543_guard.py")
SK = KOK / "CryptoHighway" / "SK"
KAR = SK / "Bilesen" / "SKKarakterSatiri.swift"
OLC = SK / "Bilesen" / "SKOlcekCubugu.swift"
KART = SK / "Bilesen" / "SKYuzeyKarti.swift"
KARNE = SK / "Train" / "SKKarne.swift"
OYN = SK / "Train" / "SKDersOynatici.swift"
DEFTER = SK / "Train" / "SKDefter.swift"
TUS = SK / "Bilesen" / "SKAksiyonTusu.swift"
ROUTER = KOK / "CryptoHighway" / "Routing" / "MainFlowRouter.swift"
FIKSTUR = Path(__file__).with_name("sk_ortak_roller_543_fikstur.json")
KALIP_KARNE = SK / "Train" / "SKKalipKarnesi.swift"
SINYAL = SK / "Train" / "Kalip" / "SKKalipSinyal.swift"

YENI_SATIR = "                SKKarakterSatiri(metin: k.metin, ikinci: k.soluk, paragraflar: k.paragraflar)\n"
ESKI_SATIR = ("                Text(verbatim: m)\n"
              "                    .rdlYazi(.satirMetni)\n"
              "                    .foregroundStyle(Color.rdlMetin)\n")
CAGRI = ("                if let ders, !cumleler.isEmpty {\n"
         "                    Rectangle().fill(Color.rdlCizgi).frame(height: 1)\n")
CAGRI_DAL = ("                if let ders, !cumleler.isEmpty {\n"
             "                    Rectangle().fill(Color.rdlCizgi).frame(height: 1)\n"
             "                    if ders.kart.kalip == .bolge {}\n")


def fikstur_degistir(f):
    def m(metin: str) -> str:
        v = json.loads(metin)
        f(v)
        return json.dumps(v, ensure_ascii=False, indent=1)
    return m


def p04_kalip(v):
    for o in v["gelis"]:
        if o["dersId"] == "P04":
            o["kalip"] = "cagri"


def p03_bitti_dus(v):
    v["gelis"] = [o for o in v["gelis"] if not (o["dersId"] == "P03" and not o["seferAcik"])]


def nan_dus(v):
    v["oran"] = [o for o in v["oran"] if o["girdi"] != "nan"]


# (ad, beklenen yasa öneki, dosya, eski, yeni) — eski/yeni dize ya da metin→metin işlevi.
MUTASYONLAR = [
    ("M1 P02 bitişi ayrı geliş değil", "D2", KAR, 'seferId + (seferAcik ? "·acik" : "·bitti")', "seferId"),
    ("M2 P02 gecikmesi her kalıpta", "D2", KAR, "return Gelis(kimlik: seferId, gecikme: 0)",
     "return Gelis(kimlik: seferId, gecikme: seferAcik ? 0 : p02Gecikmesi)"),
    ("M3 aynı gelişte yeniden animasyon", "D2", KAR, "gorulen == gelis.kimlik ? .koru :", "gorulen == gelis.kimlik ? .goster(gecikme: 0) :"),
    ("M4 dolu bekçisi söküldü", "D2", KAR, "        guard dolu else { return .gizle }\n", ""),
    ("M5 oran sınırı söküldü", "D2", OLC, "        return min(1, max(0, deger))\n    }\n\n    /// Eşik",
     "        return deger\n    }\n\n    /// Eşik"),
    ("M6 NaN bekçisi söküldü", "D2", OLC, "        guard let deger, deger.isFinite else { return 0 }",
     "        guard let deger else { return 0 }"),
    ("M7 büyük çubuk 8 pt", "D2", OLC, "case .buyuk: return 10", "case .buyuk: return 8"),
    ("M8 saf blok SwiftUI", "D1", OLC, "        var cizgiZemini: Bool { self == .ince }",
     "        var cizgiZemini: Bool { self == .ince }\n        var renk: Color { .clear }"),
    ("M9 karakter zemini %10", "P1", KAR, ".fill(Color.brandAmber.opacity(0.06))", ".fill(Color.brandAmber.opacity(0.10))"),
    ("M10 eski düz metin (0.8)", "K", KARNE, YENI_SATIR, ESKI_SATIR),
    ("M11 kalıp dalı", "K", KARNE, CAGRI, CAGRI_DAL),
    ("M12 amber %6 elle", "K", DEFTER, "import SwiftUI\n",
     "import SwiftUI\n\nprivate let _amber543 = Color.rdlAmber.opacity(0.06)\n"),
    ("M13 canlı başlık yok (0.1)", "K", OYN, "                canliBaslik\n", ""),
    ("M14 nabız kapalı", "K", OYN, "SKCanliRozeti(durum: kalipCanli ?? d, nabiz: true,", "SKCanliRozeti(durum: kalipCanli ?? d, nabiz: false,"),
    ("M22 hareket sözlük dışı", "K", OLC, ".animation(RDLMotion.honest(gecis), value: o)",
     ".animation(.linear(duration: 0.2), value: o)"),
    # Fable D1 (DENETIM-INIS-543): nöbetten yeşil geçen üç görünüm mutantı.
    ("M23 görev kimliği metin (A)", "K", KARNE,
     ".task(id: GelisAnahtari(kimlik: gelis.kimlik, dolu: !metinler.isEmpty)) {", ".task(id: metinler.joined()) {"),
    ("M24 gorulen yazımı silindi (B)", "K", KARNE, "                gorulen = gelis.kimlik\n", ""),
    ("M25 .koru dalında yeniden animasyon (C)", "K", KARNE,
     "            case .koru:\n                gorunur = true\n",
     "            case .koru:\n                gorunur = false\n                RDLMotion.akici(RDLMotion.state) { gorunur = true }\n"),
    # 543-T8 · basış (B)
    ("M26 mandal sıraya bağlı", "B", TUS, "if let b = bekleyen, b.kaynak != kaynak, simdi - b.an < Self.esik {",
     "if let b = bekleyen, b.kaynak == .basis, kaynak == .eylem, simdi - b.an < Self.esik {"),
    ("M27 eşik 0", "B", TUS, "static let esik: Double = 0.6", "static let esik: Double = 0"),
    ("M28 aynı kaynak yutulur", "B", TUS, "if let b = bekleyen, b.kaynak != kaynak, simdi - b.an < Self.esik {",
     "if let b = bekleyen, simdi - b.an < Self.esik {"),
    ("M29 çift itiş bekçisi yok", "B", ROUTER,
     "        if case let .skTrainDers(mevcut) = activePath.last, mevcut == id { return }\n", ""),
    ("M30 sıfırlama görevi döndü", "B", TUS, "    private var karar = SKBasisKarari()\n",
     "    private var karar = SKBasisKarari()\n    func birakildi() { Task { @MainActor in } }\n"),
    ("M31 action mandalı atlıyor", "B", TUS, "mandal.eylemden(basildi, haptik: basisHaptigi)", "basildi()"),
    # 543-T8 d1 · Fable K1 (uzun basış)
    ("M32 birakildi damga tazelemez", "B", TUS,
     "        if let b = bekleyen, b.kaynak == .basis { bekleyen = (.basis, simdi) }\n", ""),
    ("M33 bırakışta sıfırla", "B", TUS,
     "        if let b = bekleyen, b.kaynak == .basis { bekleyen = (.basis, simdi) }\n",
     "        if let b = bekleyen, b.kaynak == .basis { bekleyen = nil }\n"),
    ("M35 basılıyken yutma yok", "B", TUS,
     "        if let b = bekleyen, b.kaynak == .basis, kaynak == .eylem, basili {\n",
     "        if let b = bekleyen, b.kaynak == .basis, kaynak == .eylem, basili, false {\n"),
    ("M36 bırakış basili düşürmüyor", "B", TUS, "        basili = false\n", ""),
    ("M34 stil bırakışı iletmiyor", "B", TUS,
     "if basili { mandal.basistan(basildi, haptik: haptik) } else { mandal.birakildi() }",
     "if basili { mandal.basistan(basildi, haptik: haptik) }"),
    ("M15 vurgu varsayılanı amber", "K", KART, "    var vurgu: Color? = nil", "    var vurgu: Color? = .rdlAmber"),
    ("M16 kart gövdesi değişti", "K", KART, "        .cardStyle(accent: aksan)", "        .cardStyle(cornerRadius: 8, accent: aksan)"),
    ("M17 #443 varsayılan başlık dalı değişti", "K", KART,
     "                                .foregroundStyle(Color.rdlMetin)\n                                .skTekSatir()\n                        }",
     "                                .foregroundStyle(Color.rdlMetin)\n                                .skSatirSarar()\n                        }"),
    ("M17 oran ham okunuyor", "K", OLC, ".frame(width: g.size.width * o)", ".frame(width: g.size.width * (oran ?? 0))"),
    ("M18 kapısız animasyon", "K", KARNE, "RDLMotion.akici(RDLMotion.reveal) { gorunur = true }\n                gorulen",
     "withAnimation(.easeOut) { gorunur = true }\n                gorulen"),
    # Brif 548 K3: K (a) izinli çağıranlar listesi bilinçli genişledi — dışı ve fazlası yine kırmızı.
    ("M37 izinsiz çağıran (P02 sinyal)", "K", SINYAL, "    // MARK: - Durum\n",
     "    // MARK: - Durum\n\n    private var _k548: some View { SKKarakterSatiri(metin: \"\") }\n"),
    ("M38 izinli dosyada ikinci çağrı", "K", KALIP_KARNE, "// MARK: - P03\n",
     "private struct _K548: View { var body: some View { SKKarakterSatiri(metin: \"\") } }\n\n// MARK: - P03\n"),
    # P02 perf (2026-11-05): başlık yalıtımı — `.equatable()` düşer ya da görünüm Equatable olmaktan çıkarsa kırmızı.
    ("M39 başlık equatable değil (P02 perf)", "K", OYN, "                               kalipCanli: kalipCanli)\n            .equatable()\n",
     "                               kalipCanli: kalipCanli)\n"),
    ("M40 başlık oynatıcının içinde (eski)", "K", OYN, "struct SKOynaticiCanliBasligi: View, Equatable {",
     "struct SKOynaticiCanliBasligi: View {"),
    ("M19 fikstür P04 kalıbı ayrıştı", "F1", FIKSTUR, fikstur_degistir(p04_kalip), None),
    ("M20 fikstür P03 bitti düştü", "F1", FIKSTUR, fikstur_degistir(p03_bitti_dus), None),
    ("M21 fikstür NaN düştü", "F1", FIKSTUR, fikstur_degistir(nan_dus), None),
]


def git_durumu() -> str:
    return subprocess.run(["git", "status", "--porcelain"], cwd=KOK, capture_output=True, text=True).stdout


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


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
            tuttu = kod == 1 and any(l.startswith(f"🔴 {yasa}") for l in cikti.splitlines())
            gecen += tuttu
            ilk = next((l for l in cikti.splitlines() if l.startswith("🔴 ")), cikti.splitlines()[-1] if cikti else "")
            satirlar.append(f"{'✅' if tuttu else '❌'} {ad} → çıkış {kod} · {ilk[:150]}")
    finally:
        for d, b in asil.items():
            d.write_bytes(b)
    for s in satirlar:
        print(s)
    son_kod, son = kos()
    temiz = git_durumu() == git_once
    print(f"\nmutasyon {gecen}/{len(MUTASYONLAR)} · nöbet sonra çıkış {son_kod} · ağaç {'aynı' if temiz else 'DEĞİŞTİ'}")
    return 0 if gecen == len(MUTASYONLAR) and son_kod == 0 and temiz else 1


if __name__ == "__main__":
    raise SystemExit(main())
