#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_sinyal_seridi_550_guard.py (R3 I8 · Brif 550, 2026-10-31)

Nöbetin yasalarını birer mutasyonla sınar (brif: sinyal 0 → şerit yok · kalan yukarı yuvarlama · dokunma hedefi).

  M1  D2 · kalan AŞAĞI yuvarlanır (pilot `Math.ceil` değil; son saniyede "0:00" görünür)
  M2  D2 · biten pencere yine metin üretir (`saniye > 0` → `>= 0`)
  M3  D2 · nabız 0'da da `/sinyaller` sorulur (görüldü damgası boşuna; sinyal 0 → şerit yok bozulur)
  M4  D2 · oynatıcı öndeyken şerit yine çizilir (pilot kare 3)
  M5  D2 · ilk biten değil son biten seçilir
  M6  D2 · eşitlikte sonraki öne geçer (sunucu sırası bozulur)
  M7  D2 · biten teklif atlanmaz (`kalanMs > 0` süzgeci söküldü)
  M8  D2 · dokunma hedefi 44 → 32 pt
  M9  D2 · rozet yönü takas (LONG → SHORT anahtarı)
  M10 D2 · TR kalan anahtarı katalogdan düştü (varsayılana düşmez, `⟂`)
  M11 K  · `/sinyaller` kapıdan ÖNCE sorulur (sıra bozuk)
  M12 K  · aktiflik kapısı söküldü (arkadayken damga)
  M13 K  · yoklama döngüsü eklendi (`Timer.publish(every:`)
  M14 K  · şeride ses eklendi
  M15 K  · şerit kökte de bağlandı (kökte ilk ek görünüm güncellenmedi — 550 ölçümü)
  M16 K  · ikinci bağlama (Train kökünde de şerit)
  M17 K  · dokunuş Train dünyasına geçmeden itiyor (yanlış yığın)
  M18 K  · saf blok saat okuyor (`Date()`)
  M19 K  · şerit rayın ÜSTÜNE taşındı (üst bar altı değil)
  M22 K  · tek uçuş söküldü (beş dünya + itilen ekran → beş GET)
  M23 K  · şerit kendi depo örneğini kuruyor (tek depo değil)
  M24 K  · kap boş `Group` (teklif yokken `.task` koşmaz — 550 ölçümü)
  M27 K  · eşitlik kapısı söküldü (aynı teklif beş çubuğu yeniden kurar · K7)
  M28 K  · teklif kapı dışında atanıyor (K7)
  M29 K  · pencere sonu yeniden denemesi söküldü (K8)
  M30 K  · dikey pay söküldü (dokunma alanı görünen ~26 pt < 44 · K9)
  M35 K  · alta taşan dokunma şekli geri geldi (d1 hâli, kartın payını yakalar · K9)
  M36 K  · pay tek yanlı (yalnız alta; üst = alt değil · K9)
  M31 K  · şerit yine kart kabuğu yerine başka kap (K2 çapası)
  M32 D2 · pay yarıya indi (dokunma alanı < 44)
  M37 D2 · en az pay söküldü (görünen ≥ 44'te pay 0/negatif)
  M33 D2 · eşitlik toleransı 2 sn (1 sn kayma "aynı" sayılır)
  M34 D2 · eşitlikte yön bakılmıyor (LONG → SHORT yayınlanmaz)
  M25 K  · Train içi dokunuşun hissi söküldü (sessiz dokunuş)
  M26 K  · his her dokunuşta (dünya geçişinde çift his)
  M20 F1 · fikstürden oynatıcı-önde örneği düştü (kapsam daralır)
  M21 F1 · fikstür sinyal anahtarı Server'dan ayrıştı (`yon` → `side`)

Server F1 çapaları (SinyalDto · AcikSinyalDto.kalanMs · nabız · görüldü damgası) Server worktree'si bu oturumun
olmadığı için burada mutasyona uğratılmaz; nöbet Server kaynağını salt okur.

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
NOBET = Path(__file__).with_name("sk_sinyal_seridi_550_guard.py")
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
SERIT = KABUK / "SKSinyalSeridi.swift"
KOKU = KABUK / "SKKokKabuk.swift"
CUBUK = KABUK / "SKKabuk.swift"
TRAINKOK = KOK / "CryptoHighway" / "SK" / "Train" / "SKTrainKoku.swift"
TR = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"
SURE = KOK / "CryptoHighway" / "SK" / "Servis" / "SKM3Istemci.swift"
FIKSTUR = Path(__file__).with_name("sk_sinyal_seridi_550_fikstur.json")

GATE = ("        guard SKSinyalSeridiSunum.sorulur(acikSinyal: home.nabiz.acikSinyal) else {\n"
        "            yaz(nil, an: Date())\n"
        "            return true\n"
        "        }\n"
        "        guard let liste = try? await SKTrainServisi.ortak.sinyaller() else { return false }\n")
GATE_TERS = ("        guard let liste = try? await SKTrainServisi.ortak.sinyaller() else { return false }\n"
             "        guard SKSinyalSeridiSunum.sorulur(acikSinyal: home.nabiz.acikSinyal) else {\n"
             "            yaz(nil, an: Date())\n"
             "            return true\n"
             "        }\n")
CAM = ("            SKRaySatiri(dunya: dunya, etkinCip: etkinCip)\n"
       "            // R3 I8 · KARAR 144: P02 bekleyen sinyal şeridi (teklif yokken 0 pt; gerekçe `SKSinyalSeridi` başlığı).\n"
       "            SKSinyalSeridi()\n")
CAM_TERS = ("            SKSinyalSeridi()\n"
            "            SKRaySatiri(dunya: dunya, etkinCip: etkinCip)\n")


def fikstur_degistir(f):
    def m(metin: str) -> str:
        v = json.loads(metin)
        f(v)
        return json.dumps(v, ensure_ascii=False, indent=1)
    return m


def onde_dus(v):
    v["gorunur"] = [o for o in v["gorunur"] if not (o["ondekiDers"] and o["teklif"] and o["ondekiDers"] == o["teklif"]["dersId"])]


def anahtar_ayir(v):
    for o in v["secim"]:
        for s in o["sinyaller"]:
            s["sinyal"]["side"] = s["sinyal"].pop("yon")


# (ad, beklenen yasa öneki, dosya, eski, yeni) — eski/yeni dize ya da metin→metin işlevi.
MUTASYONLAR = [
    ("M1 kalan aşağı yuvarlanır", "D2", SERIT, "saniye > 0 ? SKM3Bicim.sure(saniye) : nil", "saniye > 0 ? SKM3Bicim.sure(saniye.rounded(.down)) : nil"),
    ("M2 biten pencere metin üretir", "D2", SERIT, "saniye > 0 ? SKM3Bicim.sure(saniye) : nil", "saniye >= 0 ? SKM3Bicim.sure(saniye) : nil"),
    ("M3 nabız 0'da sorulur", "D2", SERIT, "        acikSinyal > 0\n", "        acikSinyal >= 0\n"),
    ("M4 oynatıcı öndeyken çizilir", "D2", SERIT, "        return ondekiDers != t.dersId\n", "        return true\n"),
    ("M5 son biten seçilir", "D2", SERIT, "if let s = secilen, s.kalanMs <= t.kalanMs { continue }", "if let s = secilen, s.kalanMs >= t.kalanMs { continue }"),
    ("M6 eşitlikte sonraki", "D2", SERIT, "if let s = secilen, s.kalanMs <= t.kalanMs { continue }", "if let s = secilen, s.kalanMs < t.kalanMs { continue }"),
    ("M7 biten atlanmaz", "D2", SERIT, "for t in teklifler where t.kalanMs > 0 {", "for t in teklifler {"),
    ("M8 dokunma hedefi 32", "D2", SERIT, "static let dokunmaHedefi: Double = 44", "static let dokunmaHedefi: Double = 32"),
    # I-P09c d1: yön üç hâl `switch` — takas iki vakanın sözü arasında.
    ("M9 yön takas", "D2", SERIT, "case .long: yon = t(\"sk.terminal.long\", \"LONG\")", "case .long: yon = t(\"sk.terminal.short\", \"SHORT\")"),
    ("M10 TR kalan anahtarı düştü", "D2", TR, "\"sk.train.p02.serit.kalan\" = \"%@ kaldı\";\n", ""),
    ("M11 /sinyaller kapıdan önce", "K", SERIT, GATE, GATE_TERS),
    ("M12 aktiflik kapısı söküldü", "K", SERIT, "        guard UIApplication.shared.applicationState == .active else { return true }\n", ""),
    ("M13 yoklama döngüsü", "K", SERIT, "        .task(id: tetik) { await depo.oku() }\n",
     "        .task(id: tetik) { await depo.oku() }\n        .onReceive(Timer.publish(every: 15, on: .main, in: .common).autoconnect()) { _ in Task { await depo.oku() } }\n"),
    ("M14 şeride ses", "K", SERIT, "            ac(t.dersId)\n", "            SFXManager.shared.playEnhanced(SFX.action, haptic: .light)\n            ac(t.dersId)\n"),
    ("M15 kökte de bağlama", "K", KOKU, "            SKCekmece(acik: $cekmeceAcik)\n", "            SKSinyalSeridi()\n\n            SKCekmece(acik: $cekmeceAcik)\n"),
    ("M16 ikinci bağlama", "K", TRAINKOK, "import SwiftUI\n",
     "import SwiftUI\n\nprivate struct _Serit550: View { var body: some View { SKSinyalSeridi() } }\n"),
    ("M17 dünya geçişsiz itiş", "K", SERIT, "        if dunya != .train { sekmeSec(.train) }\n", ""),
    ("M18 saf blok saat okur", "K", SERIT, "        guard let t, saniye > 0 else { return false }\n",
     "        guard let t, saniye > 0, Date() > .distantPast else { return false }\n"),
    ("M19 şerit rayın üstünde", "K", CUBUK, CAM, CAM_TERS),
    ("M22 tek uçuş söküldü", "K", SERIT, "        if let u = ucus {\n            return await u.value\n        }\n", ""),
    ("M27 eşitlik kapısı söküldü (K7)", "K", SERIT, "        guard !SKSinyalSeridiSunum.ayni(teklif, okundu: okundu, yeni, okundu: an) else { return }\n", ""),
    ("M28 kapı dışı atama (K7)", "K", SERIT, "        yaz(secilen, an: an)\n", "        teklif = secilen\n"),
    ("M29 yeniden deneme söküldü (K8)", "K", SERIT, "            if await self.oku() { return }\n            try? await Task.sleep(for: Self.yenidenDeneme)\n            guard !Task.isCancelled else { return }\n            await self.oku()\n", "            await self.oku()\n"),
    ("M30 dikey pay söküldü (K9: dokunma < 44)", "K", SERIT, "            .padding(.vertical, pay)\n", ""),
    ("M35 alta taşan şekil geri (K9 d1 hâli)", "K", SERIT, "            .contentShape(Rectangle())\n", "            .contentShape(Rectangle())\n            .contentShape(Rectangle().offset(y: 12))\n"),
    ("M36 tek yanlı pay (K9)", "K", SERIT, "            .padding(.vertical, pay)\n", "            .padding(.bottom, pay * 2)\n"),
    ("M31 şerit yine kart (K2)", "K", SERIT, "            .cardStyle(accent: .rdlVurgu)\n", "            .modifier(_Kart550())\n"),
    ("M32 pay yarı (D2: dokunma < 44)", "D2", SERIT, "        max(enAzPay, (dokunmaHedefi - gorunur) / 2)\n", "        max(enAzPay, (dokunmaHedefi - gorunur) / 4)\n"),
    ("M37 en az pay söküldü (D2)", "D2", SERIT, "        max(enAzPay, (dokunmaHedefi - gorunur) / 2)\n", "        (dokunmaHedefi - gorunur) / 2\n"),
    ("M33 eşitlik toleransı gevşek (D2)", "D2", SERIT, "            return abs(ab.timeIntervalSince(bb)) < 1\n", "            return abs(ab.timeIntervalSince(bb)) < 2\n"),
    ("M34 eşitlikte yön bakılmıyor (D2)", "D2", SERIT, "            guard x.dersId == y.dersId, x.yon == y.yon else { return false }\n", "            guard x.dersId == y.dersId else { return false }\n"),
    ("M23 şeridin kendi deposu", "K", SERIT, "    @ObservedObject private var depo = SKSinyalSeridiDeposu.ortak\n",
     "    @StateObject private var depo = SKSinyalSeridiDeposu()\n"),
    ("M25 Train içi his söküldü", "K", SERIT, "            if dunya == .train { hapticFeedback(style: .light) }\n", ""),
    ("M26 çift his", "K", SERIT, "            if dunya == .train { hapticFeedback(style: .light) }\n", "            hapticFeedback(style: .light)\n"),
    ("M24 kap boş Group", "K", SERIT, "        VStack(spacing: 0) {\n            Color.clear.frame(height: 0)\n", "        Group {\n"),
    ("M20 fikstür oynatıcı-önde düştü", "F1", FIKSTUR, fikstur_degistir(onde_dus), None),
    ("M21 fikstür anahtarı ayrıştı", "F1", FIKSTUR, fikstur_degistir(anahtar_ayir), None),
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
