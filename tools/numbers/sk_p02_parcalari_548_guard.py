#!/usr/bin/env python3
"""P02 PARÇALARI NÖBETİ — iOS Brif 548 (R3 I6 · orkestra 938ef051)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 P02 bakiye eğrisi, mini sefer kartı ve son 5 sonuç dizisi sunucunun karnesini (`p02Karnesi`) çizer; istemci
 hesap yapmaz (§3.11 · KARAR 61 · KARAR 146). Alt dize taraması anlamı kanıtlayamaz (534-d6 dersi): bu nöbet
 saf katmanı (`SKP02Sunum`, `SKP02Parcalari.swift` `P02-SAF:BAS…SON`) swiftc'de derler ve Server fonksiyonunun
 GERÇEK çıktısıyla (fikstür tsx ile üretildi) elle yazılmış beklenen tabloyu karşılaştırır.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe derlenir, fikstür çözülür.
  D2 ÇIKTI — eğri (noktalar = `egri[]` birebir · düşüş penceresi · dip etiketi EN/TR, NULL YOLU: alan yok/null →
     etiket yok · gün ayraçları UTC · rol · ölçek · sayaç · TOTAL yoksa eksen) · mini kart (bakiye · değişim %,
     KARAR 39 başlangıç 0 → bakiye/yüzde yok, işlem yok → «—») · dizi (son 5, eskiden yeniye, 0 → ✕, ≤ 5) ·
     son sinyal (son P02 olayı kaçırmaysa türü).
  F1 FİKSTÜR — her karne anahtarı Server `p02Karnesi` dönüşünde VAR; `egri[]` öğe anahtarları Server'ın.
  K  KAPI — (a) görünümler sayı türetmez: `SKP02Parcalari.swift`in saf blok dışı kısmında `bakiyeP1x`/`P1x`
     üstünde aritmetik yok, `degisimYuzde`/`geriCikisYuzde` okuyan tek yer saf blok; (b) saf blok yalnız Foundation
     (SwiftUI/Color/View yok); (c) ses/animasyon yok (SFX · Haptic · withAnimation · RDLMotion); (d) yükseklikler
     pilotun: mini 40 · k4 96 · k5 140; (e) `SKKalipSinyal` grafiği teklife kapılı değil (`grafikSembolu` SYM
     sabitine düşer — 544 K2: her teklifte yeni WKWebView yok) ve açık işlem çizgileri tek seviye tablosundan
     (`SKTrainRolSunum.seviyeCizgisi` giriş/tp/sl); (f) mini kart + sonuç dizisi + son sinyal satırı bağlı;
     (g) P02 karnesi `varMi`de ve iflas rozeti zarar + `sk.train.p02.seferBitti`; bekleyen `.karakter` satırı
     `SKKarakterSatiri` ile, yalnız `ACIK`ta; `SKKarne` eksene dersin `TOTAL`ını verir; (h) `SKRozet.sembol` varsayılan nil ve
     sembol dalları çıkarılınca gövde a086315f'tekiyle birebir (bugünkü rozet aynı).
  V1 VAKUM — kaynaklar okunur, fikstür ≥ 5 karne, Server kökü çözülür; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_p02_parcalari_548_guard.py · Mutasyon: `sk_p02_parcalari_548_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
sys.path.insert(0, str(BURASI.parent / "ortak"))
import sk_defter_sunum_534_guard as d534  # noqa: E402  (Swift sözcük çözümleyicisi + kesim kümesi tek yerde)
from sunucu_kok import ortak_kok  # noqa: E402

KOK = d534.KOK
UYG = KOK / "CryptoHighway"
TRAIN = UYG / "SK" / "Train"
PARCA = TRAIN / "SKP02Parcalari.swift"
SINYAL = TRAIN / "Kalip" / "SKKalipSinyal.swift"
KARNE = TRAIN / "SKKalipKarnesi.swift"
PROBE = BURASI / "sk_p02_parcalari_548_probe.swift"
FIKSTUR = next(p for p in (KOK / "tools/numbers/sk_p02_parcalari_548_fikstur.json", BURASI / "sk_p02_parcalari_548_fikstur.json") if p.is_file())
SRV_SINYAL = "src/features/sk-train/kalip/sinyal-seferi.ts"
YASALAR = ("D1", "D2", "F1", "K", "V1")
BAS, SON = "// P02-SAF:BAS", "// P02-SAF:SON"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"okunamadı: {p.name}")
        return ""


def saf_blok(t: str) -> str | None:
    i, j = t.find(BAS), t.find(SON)
    return t[i + len(BAS):j] if 0 <= i < j else None


def probe(yasa: dict[str, list[str]], saf: str) -> None:
    kesim = d534.kesim_dosyasi(yasa)
    if kesim is None:
        return
    kaynaklar = [d534.SUNUM, *d534.CEKIRDEK, PROBE]
    eksik = [str(k) for k in kaynaklar if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return
    kesim += "\n" + saf
    ozet = hashlib.sha256(kesim.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-p02-parcalari-548-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p02-548-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), *map(str, kaynaklar), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=d534.DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        m = re.match(r"\s*(D\d) (.*)", l)
        if m and m.group(1) in yasa:
            yasa[m.group(1)].append(m.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


def fikstur(yasa: dict[str, list[str]], sunucu: Path) -> None:
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    ts = d534.yorumsuz_ts((sunucu / SRV_SINYAL).read_text(encoding="utf-8"))
    if "export function p02Karnesi(" not in ts:
        yasa["V1"].append("Server `p02Karnesi` bulunamadı")
        return
    i = ts.find("export function p02Karnesi(")
    j = ts.find("  return {", i)
    don = d534.dengeli(ts, ts.index("{", j)) if i >= 0 and j > i else ""
    anahtarlar = set(re.findall(r"^    (\w+):", don, re.M)) | set(re.findall(r"^    (\w+),\s*$", don, re.M))
    if len(f["karneler"]) < 5:
        yasa["V1"].append(f"fikstür {len(f['karneler'])} karne (< 5)")
    for ad, k in f["karneler"].items():
        for a in k:
            if a not in anahtarlar:
                yasa["F1"].append(f"{ad}: `{a}` Server p02Karnesi dönüşünde yok")
        if ad.startswith("kesirli-"):
            continue  # K4: sözleşme dışı kenar (sunucu üretmez); yalnız istemci reddini sınar
        for e in k.get("egri", []):
            if set(e) != {"islem", "bakiyeP1x", "zamanMs"}:
                yasa["F1"].append(f"{ad}: egri öğesi anahtarları {sorted(e)} Server'ınkiyle aynı değil")
    for gerek in ("egri", "degisimYuzde", "geriCikisYuzde", "dususDipP1x", "dususIslem", "tepeIslem", "dususTepeP1x", "enDerinDususYuzde", "iflasEsigiP1x", "bugun"):
        if gerek not in anahtarlar:
            yasa["F1"].append(f"Server p02Karnesi `{gerek}` vermiyor")
    for v in f["egri"]:
        if v["karne"] not in f["karneler"]:
            yasa["V1"].append(f"eğri vakası `{v['ad']}` karnesi yok")
    if not any(v["en"] is None and v["dusus"] for v in f["egri"]):
        yasa["V1"].append("dip etiketi NULL YOLU vakası yok")
    if not any(v["esik"] is None and v["karne"].startswith("kesirli") for v in f["egri"]) or not f.get("egriYok"):
        yasa["V1"].append("K4 tam-sayı reddi vakaları (kesirli eşik / kesirli bakiye) yok")
    if not any(v["bas"] == 0 for v in f["mini"]):
        yasa["V1"].append("KARAR 39 başlangıç 0 vakası yok")
    if not any(v["beklenen"] for v in f["gun"]) or not any(v["beklenen"] is None and v["karne"] for v in f["gun"]):
        yasa["V1"].append("gün doldu vakaları iki yönlü değil")
    if not any(len(v["kapanan"]) > 5 for v in f["dizi"]):
        yasa["V1"].append("dizi > 5 vakası yok")


def kapi(yasa: dict[str, list[str]], ham: str, saf: str) -> None:
    disari = d534.yorumsuz(ham.replace(saf, ""))
    sm = d534.maske(saf)
    # (a)
    for desen, ne in ((r"P1x\s*[-+*/]|[-+*/]\s*\w*P1x\b", "P1X aritmetiği"), (r"\bdegisimYuzde\b|\bgeriCikisYuzde\b|\bdususDipP1x\b", "karne alanı okuma"),
                      (r"/\s*100\b", "birim bölmesi")):
        if re.search(desen, d534.maske(disari)):
            yasa["K"].append(f"(a) saf blok dışında {ne} (yalnız `SKP02Sunum` okur/çevirir)")
    # (b)
    for yasak in ("SwiftUI", "Color", "View", "AppLocale"):
        if re.search(rf"\b{yasak}\b", sm):
            yasa["K"].append(f"(b) saf blokta `{yasak}` (Foundation dışı)")
    # (c)
    for yasak in ("SFXManager", "Haptic", "withAnimation", "RDLMotion", "playEnhanced"):
        if yasak in d534.maske(ham):
            yasa["K"].append(f"(c) P02 parçalarında `{yasak}` (pilotta ses/animasyon yok)")
    # (d)
    if "SKP02BakiyeEgrisi(egri: e, yukseklik: 40, mini: true)" not in disari:
        yasa["K"].append("(d) mini kart eğrisi 40 pt mini değil")
    k = d534.yorumsuz(oku(KARNE, yasa))
    if "yukseklik: durum == SKTrainSeferDurumu.acik.rawValue ? 96 : 140" not in k:
        yasa["K"].append("(d) karne eğrisi k4 96 / k5 140 değil")
    # (e)
    s = d534.yorumsuz(oku(SINYAL, yasa))
    body = d534.blok(s, "    var body: some View") or ""
    if "if let s = grafikSembolu {" not in body or "cizgiler: kanalCizgileri + islemCizgileri" not in body:
        yasa["K"].append("(e) SKKalipSinyal grafiği `grafikSembolu` + kanal/işlem çizgileriyle kurulmuyor")
    gs = d534.blok(s, "    private var grafikSembolu: String?") or ""
    if 'baglam.ders.sabitler["SYM"]' not in gs:
        yasa["K"].append("(e) grafik sembolü teklif yokken SYM sabitine düşmüyor (her teklifte yeni WKWebView)")
    ic = d534.blok(s, "    private var islemCizgileri: [SKFiyatCizgisi]") or ""
    if "[R.seviyeCizgisi(.giris, g.fiyat), R.seviyeCizgisi(.tp, g.tp), R.seviyeCizgisi(.sl, g.sl)].map(R.fiyatCizgisi)" not in ic \
            or "SKTrainP02GorunurDurumu(t.gorunurDurum)?.giris" not in ic:
        yasa["K"].append("(e) açık işlem çizgileri sunucunun `giris`inden tek seviye tablosuyla değil")
    # (f)
    if "SKP02MiniSeferKarti(sefer: baglam.sefer, toplam: SKP02Sunum.toplam(baglam.ders.sabitler))" not in body:
        yasa["K"].append("(f) mini sefer kartı bağlı değil")
    kk = d534.blok(s, "    private func kararKarti(") or ""
    if "SKP02SonucDizisi(sonuclar: SKP02Sunum.sonucDizisi(SKP02Sunum.kapananlar(baglam.sefer.turlar)))" not in kk:
        yasa["K"].append("(f) sonuç dizisi karar kartında değil")
    sd = d534.blok(ham, "struct SKP02SonucDizisi: View") or ""
    if not re.search(r'\.accessibilityElement\(children: \.ignore\)\s*\.accessibilityLabel\(Text\(kazanc \? AppLocale\.t\("sk\.train\.p02\.sonuc\.kazanc"'
                     r'[^)]*\)\s*: AppLocale\.t\("sk\.train\.p02\.sonuc\.kayip"', sd):
        yasa["K"].append("(f) sonuç rozeti VoiceOver'a sessiz (K5: rozet başına kazanç/kayıp etiketi yok)")
    bs = d534.blok(s, "    private var bekliyorSeridi: some View") or ""
    bs += d534.blok(s, "    private func bekliyorGovdesi(") or ""
    if "bekliyorGovdesi(araKarne: baglam.sefer.araKarne, turlar: baglam.sefer.turlar)" not in bs:
        yasa["K"].append("(f) bekleyen şerit sunucunun açık karnesini ve turlarını okumuyor")
    if not re.search(r'if let gun = SKP02Sunum\.gunDoldu\(araKarne, dil: AppLocale\.paraDili\) \{\s*HStack\(spacing: normalizeWidth\(8\)\) \{\s*'
                     r'SKRozet\(metin: AppLocale\.t\("sk\.train\.p02\.gunTamam", gun\), renk: \.rdlSoluk\)', bs) or "bekleyenSinyalYok" not in bs:
        yasa["K"].append("(f) «Day done» rozeti sunucunun `bugun`inden soluk değil / gün dolmadıysa bekleyen satıra düşmüyor")
    by = d534.blok(s, "    private func bekleyenSinyalYok(") or ""
    if "SKP02Sunum.sonSinyal(turlar)" not in by or '"sk.train.p02.sonSinyal"' not in by:
        yasa["K"].append("(f) «Last signal» satırı bekleyen şeritte değil")
    # (g)
    # I-P06b: liste P06 ile genişledi; kural P02'nin listede olması.
    if not re.search(r'static func varMi\(_ dersId: String\) -> Bool \{ \[[^\]]*"P02"[^\]]*\]\.contains\(dersId\) \}', k):
        yasa["K"].append("(g) P02 karnesi `varMi`de değil")
    p2 = d534.blok(k, "private struct SKP02Karnesi: View") or ""
    if not re.search(r'if durum == SKTrainSeferDurumu\.iflas\.rawValue \{\s*SKRozet\(metin: AppLocale\.t\("sk\.train\.p02\.seferBitti"[^)]*\), renk: \.rdlZarar\)', p2):
        yasa["K"].append("(g) iflas rozeti zarar «Campaign over» değil / iflas'a kapılı değil")
    if not re.search(r'if durum == SKTrainSeferDurumu\.acik\.rawValue \{\s*SKKarakterSatiri\(metin: AppLocale\.t\("sk\.train\.p02\.cumleBekliyor"', p2):
        yasa["K"].append("(g) bekleyen `.karakter` satırı `SKKarakterSatiri` ile ve yalnız ACIK'ta değil")
    kr = d534.yorumsuz(oku(TRAIN / "SKKarne.swift", yasa))
    # I-P06b: çağrı P06 parametreleriyle (`ucretOrani:` · `sablonlar:`) uzadı; kural eksene TOTAL verilmesi.
    if "SKKalipKarnesi(dersId: id, karne: k, toplam: SKP02Sunum.toplam(ders?.sabitler ?? [:])" not in kr:
        yasa["K"].append("(g) SKKarne P02 eğrisine dersin TOTAL'ını vermiyor (eksen pilot `span` değil)")
    if p2.count("SKKarakterSatiri(") != 1:
        yasa["K"].append("(g) P02 karnesinde `SKKarakterSatiri` tek değil (bitiş cümlesi SKKarne'nin)")


# K (h) SKRozet `sembol` eki (Brif 548 · orkestra ONAY): sembol dalları çıkarılınca gövde a086315f'teki gövdeyle birebir.
# #458 (AX1 rozet %87'ye küçülüyordu, «küçültme yok» kuralı): kanon güncellendi — yazı ve sembol `skSatirSarar(dogalEn: true)`
# (doğal en, ölçek tabanı yok), boy `frame(minHeight:)` (L'de bugünkü 18 pt aynı, AX1'de büyür).
ROZET = UYG / "SK" / "Bilesen" / "SKRozet.swift"
ROZET_SEMBOL_DALI = """
            if let sembol {
                Image(systemName: sembol)
                    .rdlYazi(.rozet)
                    .skSatirSarar(dogalEn: true)
                    .accessibilityHidden(true)
            }"""
ROZET_KANON = """
    var body: some View {
        HStack(spacing: normalize(4)) {
            if nokta {
                Circle().fill(renk).frame(width: normalize(6), height: normalize(6))
            }
            RDLCarpanliMetin(metin)
                .rdlYazi(.rozet)
                .skSatirSarar(dogalEn: true)
        }
        .foregroundStyle(bicim == .dolgu ? murekkep : renk)
        .rdlTusIcBoslugu(.rozet, 6)
        .frame(minHeight: RDLOlcu.rozetYuksekligi)
        .background(bicim == .dolgu ? renk : .clear,
                    in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .overlay {
            if bicim == .cerceve {
                RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                    .stroke(renk.opacity(0.6), lineWidth: 1)
            }
        }
        .fixedSize()
    }"""


def rozet(yasa: dict[str, list[str]]) -> None:
    r = d534.yorumsuz(oku(ROZET, yasa))
    if not re.search(r"^    var sembol: String\? = nil$", r, re.M):
        yasa["K"].append("(h) SKRozet `sembol` varsayılanı nil değil (bugünkü rozet değişir)")
        return
    govde = d534.blok(r, "    var body: some View") or ""
    duz = lambda t: " ".join(t.split())
    g = duz(govde)
    if duz(ROZET_SEMBOL_DALI) not in g:
        yasa["K"].append("(h) SKRozet sembol dalı tablodaki biçimde değil")
        return
    g = g.replace(duz(ROZET_SEMBOL_DALI), "", 1)
    m = re.search(r"if !metin\.isEmpty \|\| sembol == nil \{ (RDLCarpanliMetin\(metin\) \.rdlYazi\(\.rozet\) \.skSatirSarar\(dogalEn: true\)) \}", g)
    if not m:
        yasa["K"].append("(h) SKRozet metni `sembol == nil` iken koşulsuz çizilmiyor")
        return
    g = " ".join((g[:m.start()] + m.group(1) + g[m.end():]).split())
    if g != duz(ROZET_KANON):
        yasa["K"].append("(h) SKRozet gövdesi sembol eki dışında a086315f'ten farklı (bugünkü rozet bayt bayt aynı kalmalı)")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
        (sunucu / SRV_SINYAL).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    ham = oku(PARCA, yasa)
    saf = saf_blok(ham) if ham else None
    if not saf:
        print("🔴 ÖLÇÜLEMEDİ: SKP02Parcalari.swift / P02-SAF bloğu yok")
        return 2
    fikstur(yasa, sunucu)
    kapi(yasa, ham, saf)
    rozet(yasa)
    probe(yasa, saf)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_p02_parcalari_548: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    print(f"✅ sk_p02_parcalari_548: {len(YASALAR)} yasa yeşil · {len(f['karneler'])} Server karnesi · "
          f"{len(f['egri'])} eğri · {len(f['mini'])} mini · {len(f['gun'])} gün · {len(f['dizi'])} dizi · {len(f['sonSinyal'])} son sinyal vakası EN+TR (Server {sunucu.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
