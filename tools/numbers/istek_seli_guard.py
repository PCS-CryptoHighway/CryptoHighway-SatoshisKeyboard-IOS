#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
İSTEK SELİ NÖBETİ — yoklayan çağrı geri çekilmesiz ise 🔴 (2026-10-02)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
İzole sunucu 3062, Binance kapalı (IOS-STATS-SEKIL yan bulgusu, 10-02 00:35):
Fun grafiği `GET /market/chart`ı saniyede ~60 kez çağırdı (00:35:00–:23 her
saniye 58–61); ağ kalkanı (1.200/dk) 20 sn'de doldu, STATS dahil her uç 429
`RATE_LIMITED_NETWORK`. Binance açıkken aynı açılışta 7 çağrı. Kök
(`SKFiyatGrafigi`): gövdede kurulan `.onReceive(statePublisher…)` her çizimde
yeniden abone olur, `CurrentValueSubject` `.connected`ı TEKRAR verir, işleyici
`.task(id:)` anahtarını artırır → istek + yeniden çizim + yeniden abonelik …

═══ YASALAR ══════════════════════════════════════════════════════════════════
  S1 GERÇEK ZAMAN — `WSGeriCekilme.swift` + `IstekGeriCekilme.swift` +
     `istek_seli_probe.swift` swiftc ile derlenir ve KOŞAR (≥ 21 iddia, 0 düşen):
     boş yanıt 60 s → ≤ 8 istek · 429 → her bekleme ≥ tavan/2 · ekran kapalı → 0 ·
     400 cihaz sarsıntıyla dağılır (kontrol: sarsıntısız hepsi aynı saniyede).
  S2 TEKRAR DÖNGÜSÜ (bütün ağaç) — tekrar veren yayıncıya (`statePublisher`, ağaçta
     `CurrentValueSubject` olarak bildirilen her ad, `$x` izdüşümü) bağlı bir
     `.onReceive` kapanışı, aynı dosyadaki bir `.task(id:)` anahtarındaki adı
     yazıyorsa ÖNCEKİ DEĞER KİLİDİ taşımak zorunda: `guard x != son else { return }`
     ve `son = x`. Kilitsiz = kare başına istek.
  S3 GRAFİK TEK DÖNGÜ — `SKFiyatGrafigi`: `.task(id:)` gövdesi `IstekGeriCekilme.kos(`
     çağırır ve anahtar `etkin`i (görünür + önde) taşır; `getChart(` yalnız
     `yukle()` içinde, `yukle()` yalnız `getir:` kapanışından çağrılır; önde bilgisi
     `willResignActiveNotification`dan gelir (`scenePhase` bu uygulamada hep arkada).
  S4 /market/ YOKLAMASI — `/market/` ucu çağıran her dosya ya tek atışlıktır
     (dosyada yineleyen yapı yok) ya da `IstekGeriCekilme.` okur. `PriceTickService`:
     `tick()` istekten önce `sonrakiIzin` kapısından geçer; hata ve boş yanıt
     `basarisiz(` → `IstekGeriCekilme.gecikme(`.
  S5 YOKLAMA DEFTERİ (mandal) — ağaçtaki her yineleyen yapı (Timer.publish(every:),
     scheduledTimer(repeats: true), makeTimerSource, içinde Task.sleep olan
     `while !Task.isCancelled|true`) dosya başına sayılır; her dosya
     `istek_seli_envanter.tsv`de sayısı ve sınıfıyla durur. Yeni/sınıfsız yapı →
     🔴; `sabit-kadans` (ağ var, geri çekilme yok — AÇIK İSTİSNA) sayısı yalnız düşer.

⚠ ÖLÇÜLEMEDİ ≠ TEMİZ: swiftc yoksa, dosya yoksa ya da nüfus tabanın altındaysa 2.
Mutasyon: `python3 tools/numbers/istek_seli_mutasyon.py` (gölge ağaçta).
Elle: `--kok <CryptoHighway kopyası>` ile gölge ağaç ölçülür.
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
DEPO = BURASI.parents[1]
PROBE = BURASI / "istek_seli_probe.swift"
ENVANTER = BURASI / "istek_seli_envanter.tsv"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

GRAFIK = "SK/Terminal/SKFiyatGrafigi.swift"
TIK = "Service/RealTime/PriceTickService.swift"
POLITIKA = "Service/RealTime/IstekGeriCekilme.swift"
WS_POLITIKA = "Service/RealTime/WSGeriCekilme.swift"

# Vakum tabanları (2026-10-02 ölçümü yarısı civarı): körleşen keşif yeşil diyemez.
EN_AZ_TEKRARCI = 7        # ölçülen 15 (statePublisher + CurrentValueSubject + $published)
EN_AZ_MARKET = 4          # ölçülen 7 dosya (6 çağıran + MarketService)
EN_AZ_YAPI = 15           # ölçülen 29 yapı / 25 dosya


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", lambda m: "\n" * m.group(0).count("\n"), t, flags=re.S)
    # Dize içindeki `//` (URL) yorum sanılmasın: yalnız satırın dize dışı kısmı.
    satirlar = []
    for s in t.split("\n"):
        dizede = False
        kes = len(s)
        i = 0
        while i < len(s):
            c = s[i]
            if c == "\\" and dizede:
                i += 2
                continue
            if c == '"':
                dizede = not dizede
            elif not dizede and s.startswith("//", i):
                kes = i
                break
            i += 1
        satirlar.append(s[:kes])
    return "\n".join(satirlar)


def dengeli(t: str, bas: int, ac: str, kapa: str) -> int:
    """`t[bas] == ac` → eşleşen `kapa`nın indeksi; yoksa -1."""
    derin = 0
    i = bas
    dizede = False
    while i < len(t):
        c = t[i]
        if c == "\\" and dizede:
            i += 2
            continue
        if c == '"':
            dizede = not dizede
        elif not dizede:
            if c == ac:
                derin += 1
            elif c == kapa:
                derin -= 1
                if derin == 0:
                    return i
        i += 1
    return -1


# ── S2 ───────────────────────────────────────────────────────────────────────

def tekrarci_adlar(dosyalar: dict[str, str]) -> set[str]:
    adlar = {"statePublisher"}
    for t in dosyalar.values():
        adlar.update(re.findall(r"\b(?:let|var)\s+(\w+)\s*=\s*CurrentValueSubject\b", t))
    return adlar


def task_anahtar_adlari(t: str) -> set[str]:
    adlar: set[str] = set()
    for m in re.finditer(r"\.task\(\s*id:", t):
        ac = t.find("(", m.start())
        kapa = dengeli(t, ac, "(", ")")
        if kapa > 0:
            adlar.update(re.findall(r"[A-Za-z_]\w*", t[ac + 1:kapa]))
    adlar.discard("id")
    return adlar


def onreceive_kapanislari(t: str):
    """(satır, yayıncı metni, kapanış gövdesi) — `.onReceive(<arg>) { … }`."""
    for m in re.finditer(r"\.onReceive\(", t):
        ac = m.end() - 1
        kapa = dengeli(t, ac, "(", ")")
        if kapa < 0:
            continue
        arg = t[ac + 1:kapa]
        # `.onReceive(yayıncı, perform: { … })` biçimi (PositionsList).
        p = re.search(r",\s*perform:\s*\{", arg)
        if p:
            k = ac + 1 + p.end() - 1
            son = dengeli(t, k, "{", "}")
            if son > 0:
                yield t.count("\n", 0, m.start()) + 1, arg[:p.start()], t[k + 1:son]
            continue
        j = kapa + 1
        while j < len(t) and t[j] in " \t\n":
            j += 1
        if j >= len(t) or t[j] != "{":
            continue
        son = dengeli(t, j, "{", "}")
        if son < 0:
            continue
        yield t.count("\n", 0, m.start()) + 1, arg, t[j + 1:son]


def yazilan_adlar(govde: str) -> set[str]:
    adlar = set()
    for m in re.finditer(r"(?<![\w.])([A-Za-z_]\w*)\s*(\+=|-=|=(?!=))", govde):
        onu = govde[max(0, m.start() - 4):m.start()]
        if re.search(r"(let|var)\s*$", govde[max(0, m.start() - 6):m.start()]) or onu.endswith("!") or onu.endswith("<") or onu.endswith(">"):
            continue
        adlar.add(m.group(1))
    adlar.update(re.findall(r"(?<![\w.])([A-Za-z_]\w*)\.toggle\(\)", govde))
    return adlar


def kilitli(govde: str) -> bool:
    for m in re.finditer(r"guard\s+(\w+)\s*!=\s*(\w+)\s+else\s*\{\s*return\s*\}", govde):
        yeni, son = m.group(1), m.group(2)
        if re.search(rf"(?<![\w.]){re.escape(son)}\s*=\s*{re.escape(yeni)}\b", govde[m.end():]):
            return True
    return False


def tekrar_dongusu(ad: str, t: str, tekrarci: set[str]) -> tuple[int, list[str]]:
    """(tekrarcı onReceive sayısı, ihlaller)."""
    anahtar = task_anahtar_adlari(t)
    sayi = 0
    ihlal = []
    for satir, arg, govde in onreceive_kapanislari(t):
        tekrar = any(re.search(rf"\b{re.escape(a)}\b", arg) for a in tekrarci) or re.search(r"\$[A-Za-z_]\w*", arg)
        if not tekrar:
            continue
        sayi += 1
        hedef = sorted(yazilan_adlar(govde) & anahtar)
        if hedef and not kilitli(govde):
            ihlal.append(f"{ad}:{satir} tekrar veren yayıncı `.task(id:)` anahtarını yazıyor ({', '.join(hedef)}) "
                         f"ve önceki değer kilidi yok — yeniden abonelik başına istek")
    return sayi, ihlal


# Öz-sınav: dedektör ölçülen hatayı (taban `92cf0053`) yakalamalı, onarımı geçirmeli.
OZ_ESKI = '''
struct G: View {
    @State private var denemeSayaci = 0
    var body: some View {
        Color.clear
        .task(id: "\\(sembol)|\\(gorunur)|\\(denemeSayaci)") { await yukle() }
        .onReceive(RealTimeCenter.shared.service.statePublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)) { s in
            if s == .connected, gorunur, mumlar.isEmpty { denemeSayaci += 1 }
        }
    }
}
'''
OZ_YENI = OZ_ESKI.replace(
    "            if s == .connected, gorunur, mumlar.isEmpty { denemeSayaci += 1 }",
    "            guard s != sonSoket else { return }\n            sonSoket = s\n"
    "            if s == .connected, gorunur, mumlar.isEmpty { denemeSayaci += 1 }")


# ── S5 ───────────────────────────────────────────────────────────────────────

def yineleyen_yapilar(t: str) -> int:
    n = len(re.findall(r"Timer\s*\.publish\(\s*every:", t))
    n += len(re.findall(r"makeTimerSource\(", t))
    for m in re.finditer(r"Timer\s*\.scheduledTimer\(", t):
        ac = t.find("(", m.start())
        kapa = dengeli(t, ac, "(", ")")
        if kapa > 0 and re.search(r"repeats:\s*true", t[ac:kapa]):
            n += 1
    for m in re.finditer(r"\bwhile\s+(?:!Task\.isCancelled|true)\b[^{]*\{", t):
        ac = m.end() - 1
        kapa = dengeli(t, ac, "{", "}")
        if kapa > 0 and "Task.sleep" in t[ac:kapa]:
            n += 1
    return n


SINIFLAR = {"geri-cekilmeli", "sabit-kadans", "hata-durur", "ws-nabiz", "agsiz"}


def envanter_oku(yol: Path):
    satirlar = {}
    taban = None
    for s in yol.read_text(encoding="utf-8").splitlines():
        if s.startswith("# MANDAL sabit-kadans"):
            taban = int(s.split("=")[1].strip())
        if not s.strip() or s.startswith("#"):
            continue
        p = s.split("\t")
        if len(p) < 4:
            raise ValueError(f"bozuk satır: {s!r}")
        satirlar[p[0]] = (int(p[1]), p[2], p[3])
    return satirlar, taban


# ── S1 ───────────────────────────────────────────────────────────────────────

def fikstur_kos(kok: Path, probe: Path) -> tuple[bool, str]:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-sel-") as d:
        cikti = Path(d) / "probe"
        try:
            derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kok / WS_POLITIKA), str(kok / POLITIKA),
                                    str(probe), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=300)
        except subprocess.TimeoutExpired:
            return False, "derleme 300 s'de bitmedi — ÖLÇÜLEMEDİ"
        if derle.returncode != 0:
            return False, "derlenmedi: " + ((derle.stderr.strip().splitlines() or ["?"])[-1])
        try:
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired:
            return False, "fikstür 120 s'de bitmedi (sanal saat ilerlemiyor — sıfır gecikme?)"
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m or m.group(2) != "0" or int(m.group(1)) < 21:
        dusen = [l.strip() for l in kos.stdout.splitlines() if l.strip().startswith("✕")]
        return False, f"fikstür düştü (çıkış {kos.returncode}): " + ("; ".join(dusen[:3]) or kos.stdout[-200:])
    ozet = [l.strip("✓ ").strip() for l in kos.stdout.splitlines() if l.startswith("✓ B1") or l.startswith("✓ R2")]
    return True, f"{m.group(1)} iddia · " + " · ".join(ozet)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kok", type=Path, default=DEPO / "CryptoHighway")
    ap.add_argument("--envanter", type=Path, default=ENVANTER)
    ap.add_argument("--probe", type=Path, default=PROBE)
    a = ap.parse_args()
    kok: Path = a.kok
    for p in (kok / GRAFIK, kok / TIK, kok / POLITIKA, kok / WS_POLITIKA, a.probe, a.envanter):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p} yok")
            return 2
    dosyalar = {str(p.relative_to(kok)): yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
                for p in sorted(kok.rglob("*.swift"))}
    kirmizi: list[str] = []

    # S2 öz-sınav + ağaç
    tekrarci = tekrarci_adlar(dosyalar)
    _, eski_ihlal = tekrar_dongusu("öz-sınav", OZ_ESKI, {"statePublisher"})
    _, yeni_ihlal = tekrar_dongusu("öz-sınav", OZ_YENI, {"statePublisher"})
    if len(eski_ihlal) != 1 or yeni_ihlal:
        print(f"🔴 ÖLÇÜLEMEDİ: S2 öz-sınavı tutmadı (ölçülen hata {len(eski_ihlal)} ≠ 1 · onarım {len(yeni_ihlal)} ≠ 0)")
        return 2
    tekrarci_sayi = 0
    for ad, t in dosyalar.items():
        n, ihlal = tekrar_dongusu(ad, t, tekrarci)
        tekrarci_sayi += n
        kirmizi += [f"S2 {x}" for x in ihlal]
    if tekrarci_sayi < EN_AZ_TEKRARCI:
        print(f"🔴 ÖLÇÜLEMEDİ: S2 tekrar veren onReceive {tekrarci_sayi} < {EN_AZ_TEKRARCI} — keşif kör")
        return 2

    # S3
    g = dosyalar[GRAFIK]
    tm = re.search(r"\.task\(\s*id:", g)
    if not tm:
        kirmizi.append("S3 GRAFİK: `.task(id:)` yok")
    else:
        ac = g.find("(", tm.start())
        kapa = dengeli(g, ac, "(", ")")
        anahtar = g[ac:kapa + 1]
        j = g.find("{", kapa)
        govde = g[j:dengeli(g, j, "{", "}") + 1]
        if "IstekGeriCekilme.kos(" not in govde:
            kirmizi.append("S3 GRAFİK TEK DÖNGÜ: `.task(id:)` gövdesi `IstekGeriCekilme.kos(` çağırmıyor — geri çekilmesiz yükleme")
        if "etkin" not in anahtar:
            kirmizi.append("S3 GÖRÜNÜRLÜK: görev anahtarı `etkin`i (görünür + önde) taşımıyor — ekran kapalıyken istek sürebilir")
    if g.count("getChart(") != 1:
        kirmizi.append(f"S3 TEK ÇAĞRI: `getChart(` {g.count('getChart(')} kez (beklenen 1, `yukle()` içinde)")
    else:
        yf = re.search(r"func yukle\(\)[^{]*\{", g)
        if not yf or "getChart(" not in g[yf.end():dengeli(g, yf.end() - 1, "{", "}")]:
            kirmizi.append("S3 TEK ÇAĞRI: `getChart(` `yukle()` dışında")
    yukle_cagri = [m.start() for m in re.finditer(r"(?<!func )\byukle\(\)", g)]
    disarida = [i for i in yukle_cagri if not re.search(r"getir:\s*\{\s*await\s*$", g[max(0, i - 40):i])]
    if disarida:
        kirmizi.append(f"S3 KAÇAK YÜKLEME: `yukle()` {len(disarida)} yerde `getir:` dışından çağrılıyor — döngüyü atlar")
    if "willResignActiveNotification" not in g or "onde = false" not in g:
        kirmizi.append("S3 ÖNDE: `willResignActiveNotification` → `onde = false` yok — arkadayken istek sürer")

    # S4
    # Uç çağıranı: `MarketService.shared.…(` ya da `Endpoint(path: "/market/…`. Derin bağlantı
    # yolları (`/market/deployments`) uç değildir, sayılmaz.
    market = {ad: t for ad, t in dosyalar.items()
              if re.search(r"MarketService\.shared\.\w+\(|Endpoint\(\s*path:\s*\"/market/", t)}
    if len(market) < EN_AZ_MARKET:
        print(f"🔴 ÖLÇÜLEMEDİ: S4 /market/ çağıran dosya {len(market)} < {EN_AZ_MARKET} — keşif kör")
        return 2
    yineleyen_market = 0
    for ad, t in market.items():
        n = yineleyen_yapilar(t) + (1 if re.search(r"\.task\(\s*id:", t) and ad == GRAFIK else 0)
        if n == 0:
            continue
        yineleyen_market += 1
        if "IstekGeriCekilme." not in t:
            kirmizi.append(f"S4 /market/ YOKLAMASI: {ad} yineleyen yapı taşıyor ama `IstekGeriCekilme` okumuyor")
    tk = dosyalar[TIK]
    tf = re.search(r"private func tick\(\)\s*\{", tk)
    tick_govde = tk[tf.end():dengeli(tk, tf.end() - 1, "{", "}")] if tf else ""
    kapi = tick_govde.find("sonrakiIzin")
    istek = tick_govde.find("getPrices(")   # X227: yedek fiyat /market/prices (olcum); eskiden getTickers(
    if kapi < 0 or istek < 0 or kapi > istek:
        kirmizi.append("S4 TİK KAPISI: `tick()` `getPrices(`den önce `sonrakiIzin` kapısından geçmiyor")
    if tick_govde.count("basarisiz(") < 2:
        kirmizi.append(f"S4 TİK GERİ ÇEKİLME: hata + boş yanıt `basarisiz(` çağırmıyor ({tick_govde.count('basarisiz(')} < 2)")
    bf = re.search(r"func basarisiz\([^)]*\)\s*\{", tk)
    if not bf or "IstekGeriCekilme.gecikme(" not in tk[bf.end():dengeli(tk, bf.end() - 1, "{", "}")]:
        kirmizi.append("S4 TİK FORMÜL: `basarisiz` `IstekGeriCekilme.gecikme(` okumuyor — ikinci formül")

    # S5
    try:
        envanter, taban = envanter_oku(a.envanter)
    except ValueError as e:
        print(f"🔴 ÖLÇÜLEMEDİ: envanter {e}")
        return 2
    if taban is None:
        print("🔴 ÖLÇÜLEMEDİ: envanterde `# MANDAL sabit-kadans = N` yok")
        return 2
    yapi_toplam = 0
    for ad, t in dosyalar.items():
        n = yineleyen_yapilar(t)
        if n == 0:
            continue
        yapi_toplam += n
        if ad not in envanter:
            kirmizi.append(f"S5 SINIFSIZ YOKLAMA: {ad} {n} yineleyen yapı — `istek_seli_envanter.tsv`de yok "
                           f"(geri çekilme ekle ya da sınıfla)")
        elif envanter[ad][0] != n:
            kirmizi.append(f"S5 YAPI SAYISI DEĞİŞTİ: {ad} {n} (defter {envanter[ad][0]}) — yeni yoklama sınıflanmadı")
    for ad, (n, sinif, _) in envanter.items():
        if sinif not in SINIFLAR:
            kirmizi.append(f"S5 BİLİNMEYEN SINIF: {ad} `{sinif}`")
        if ad not in dosyalar or yineleyen_yapilar(dosyalar[ad]) == 0:
            kirmizi.append(f"S5 BAYAT DEFTER: {ad} artık yineleyen yapı taşımıyor — satırı kaldır")
        elif sinif in ("geri-cekilmeli", "ws-nabiz") and not re.search(r"IstekGeriCekilme\.|WSGeriCekilme\.", dosyalar[ad]):
            kirmizi.append(f"S5 SAHTE SINIF: {ad} `geri-cekilmeli` diyor ama geri çekilme politikası okumuyor")
    sabit = sum(1 for _, s, _ in envanter.values() if s == "sabit-kadans")
    if sabit > taban:
        kirmizi.append(f"S5 MANDAL: `sabit-kadans` {sabit} > taban {taban} — yeni geri çekilmesiz yoklama açık istisna olamaz")
    if yapi_toplam < EN_AZ_YAPI:
        print(f"🔴 ÖLÇÜLEMEDİ: S5 yineleyen yapı {yapi_toplam} < {EN_AZ_YAPI} — keşif kör")
        return 2

    # S1
    ok, fikstur = fikstur_kos(kok, a.probe)
    if not ok:
        kirmizi.append(f"S1 GERÇEK ZAMAN: {fikstur}")

    if kirmizi:
        print(f"🔴 İSTEK SELİ: {len(kirmizi)} ihlal")
        for k in kirmizi:
            print(f"   ✕ {k}")
        return 1
    print(f"✅ İSTEK SELİ: {fikstur} · tekrar veren onReceive {tekrarci_sayi} (kilitsiz anahtar yazımı 0) · "
          f"/market/ çağıran {len(market)} dosya, yineleyen {yineleyen_market} (hepsi geri çekilmeli) · "
          f"yoklama defteri {len(envanter)} dosya / {yapi_toplam} yapı · açık istisna sabit-kadans {sabit}/{taban}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
