#!/usr/bin/env python3
"""ORTAK ROLLER NÖBETİ — Brif 543 · R3 I1 (orkestra 938ef051, 2026-10-31 · KARAR 141)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 Denetim (DENETIM-KAYIP-TRAIN-GORSEL-2026-10-28 · R3-PLAN §1): öğretmen cümlesi beş derste düz `.satirMetni`
 (pilotun `.karakter` rolü yok: amber sol çizgi + amber %6 zemin) · Train'de canlı rozet 0 çağrı · ölçek çubuğu ve
 vurgu kart kenarı yok. Bu nöbet DAVRANIŞLA kanıtlar (alt dize değil): saf kurallar (`SKKarakterGelisi` geliş anı,
 `SKOlcekOlcusu` oran/boyut) yalnız Foundation ile swiftc'de derlenir, fikstür çözülür, çıktı elle yazılmış
 beklenenle birebir (emsal `sk_son_sefer_537_guard` · `sk_defter_sunum_534_guard`).

═══ YASALAR ═══════════════════════════════════════════════════════════════
  D1 ÇÖZME — probe, kesilen saf bloklarla (`SKKarakterGelisi` · `SKOlcekOlcusu` · `SKTrainKalip`) YALNIZ Foundation'la
     derlenir (saf katman SwiftUI'ye dokunmaz) ve fikstür çözülür.
  D2 ÇIKTI — geliş kimliği + gecikme (5 ders × açık/bitti) · görünüm kararı (gizle/göster/koru) · oran/eşik sınırı
     (nil · NaN · ∞ · taşma · eksi) · boyut yüksekliği + zemin rolü — beklenenle birebir.
  P1 PİLOT — sabitler pilotun baytına çivili: `_zemin.css` `.karakter` (2 px amber · .06 · köşe 0 6 6 0 · iç 6/10)
     ↔ `SKKarakterSatiri`; P02 `.sonra … 2.4s` ↔ `p02Gecikmesi`; P03 `.sayac` 4 px + zemin çizgi ↔ `ince`; P04 `.olcek`
     6 px · `.buyuk` 10 px ↔ fikstür boyutları. Pilotun `.2s linear` geçişi RDL sözlüğünde yok → `RDLMotion.state`
     (bilinçli eşleme; pilot geçişi değişirse kırmızı, eşleme yeniden düşünülür).
  F1 FİKSTÜR — Server'a çivili: her dersin kalıbı Server `dersler/p0N.json` `kalip`ı; beş dersin EN+TR
     `sonucCumleleri`'si dolu (beşi de bu yoldan cümle çizer); P02 cümlesi yalnız sefer bitince (`kalip.kayit.ts`
     `cumle: bitti ?`) → bitiş ayrı geliştir. Kapsam: 5 ders × iki durum, üç karar, oran kenarları, üç boyut.
  K  KAPI — rol kuralı (c: SK ağacında; Classic'in kendi amber %6 yüzeyleri ayrı roldür): (a) `SKKarakterSatiri(` uygulamada
     yalnız izinli çağıranlarda (`IZINLI_KARAKTER_CAGIRANLARI`: `SKOgretmenCumlesi` + P02 bekleyen satırı, Brif 548 K3); (b) `SKOgretmenCumlesi(`
     tek çağrı, `SKKarne` gövdesinde, kalıp dalı olmadan; görünümde `Text(`/`.rdlYazi(`/ses yok, geliş `SKKarakterGelisi.karar`
     + tek `RDLMotion.akici(RDLMotion.reveal)`; görünüm kablosu ardışık çapalı (görev kimliği geliş + doluluk, `.koru` tek satır,
     reveal'in ardından `gorulen` yazımı — Fable D1); (c) amber %6 zemin başka dosyada elle dizilmez; (d) oynatıcının ilk satırı
     `canliBaslik` = `SKCanliRozeti` (nabızlı, tek) + `SKSanalDolarRozeti`, kaynak `SKTerminalBeslemeOkuyucu` (Coins ile
     aynı); (e) `SKYuzeyKarti` varsayılanı değişmedi: `vurgu: Color? = nil` ve vurgu katmanı çıkarılınca gövde a6812ae1
     gövdesiyle bayt bayt aynı; (f) `SKOlcekCubugu` oranı yalnız saf kuraldan, hareket `RDLMotion.honest` kapısından.
  B  BASIŞ (543-T8, 2026-10-31 · DEBUG çöküşü `AmbientGate` «ekran başına BİR sürücü», ölçüldü) — START tek dokunuşta
     İKİ kez itiyordu: SwiftUI hızlı dokunuşta `action`ı `isPressed`ten ÖNCE verir, eski mandal yalnız «basış önce»
     sırasını yutuyordu → yol `[P01, P01]`, iki oynatıcı, iki nabız (Release'te iki sürücü + iki `GET /sefer`). Saf
     `SKBasisKarari` (kesilip swiftc'de) olay dizileriyle: iki kaynak hangi sırayla gelirse gelsin bir dokunuş = bir
     ateş; iki dokunuş = iki ateş; yalnız-eylem (VoiceOver) ateşler; uzun basış (0,8 / 1,5 / 3 sn) bir ateş — basış TUTULURKEN
     gelen action yutulur (ölçülen sıra: eylem bırakıştan önce), bırakıştan sonra gelirse eşik bırakıştan sayılır (d1 · Fable K1). Kablo: mandalın iki girişi de önce `karar.gecer(` sorar, bırakış `karar.birakildi(simdi:` ile gelir,
     zamanlamaya bağlı sıfırlama görevi (`birakildi` · `Task`) yok; `pushSkTrainDers` aynı dersi üst üste itmez.
  V1 VAKUM — kaynaklar, pilot, Server okunur, kesimler bulunur; yoksa ÖLÇÜLEMEDİ (2).
Koşum: python3 tools/numbers/sk_ortak_roller_543_guard.py · Mutasyon: `sk_ortak_roller_543_mutasyon.py` (nöbet değildir).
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
sys.path.insert(0, str(BURASI.parent / "ortak"))
sys.path.insert(0, str(BURASI))
from sunucu_kok import ortak_kok  # noqa: E402
from sk_defter_sunum_534_guard import blok, bulunus, maske  # noqa: E402  (dize/yorum duyarlı Swift kesici)

KOK = Path(os.environ.get("SK_ORTAK_ROLLER_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SK = UYG / "SK"
KARAKTER = SK / "Bilesen/SKKarakterSatiri.swift"
# K (a) izinli çağıranlar (dosya → çağrı sayısı). Bilerek genişletilir, silinmez:
#  · SKKarne.swift › SKOgretmenCumlesi — beş dersin sonuç cümlesi (543).
#  · SKKalipKarnesi.swift › SKP02Karnesi — P02 bekleyen `.karakter` satırı (pilot P02:752; Brif 548 · orkestra eki K3).
# Brif 545 (orkestra eki 543 K2): P04 cümle gelene dek bekleyen karakter satırı (pilot P04:689, KARAR 141).
# Brif 549: P03 bekleyen satırı (pilot P03-T014:224), `SKKalipCagri` sefer açıkken tek kez.
# Brif 546: P05 bekleyen satırı (pilot P05-T030:693), `SKKalipTpSlTur` P05 kipinde tek kez.
# Brif 547 (orkestra eki 543 K2): P01 bekleyen satırı (pilot P01-T024:188-189), `SKKalipTpSlTur` P01 kipinde tek kez.
IZINLI_KARAKTER_CAGIRANLARI = {"SKKarne.swift": 1, "SKKalipKarnesi.swift": 1, "SKKalipBolge.swift": 1,
                               "SKKalipTpSlTur.swift": 2,
                               "SKKalipCagri.swift": 1,
                               # P06-PLAN I-P06a Dalga 2: P06 kare 3 bekleyen satırı (pilot P06-Y012:565), canlı seferde tek kez.
                               "SKKalipZamanaYayma.swift": 1,
                               # I-P09b: P09 kare 5 boş hâli (pilot P09-T012:631 `.karakter`), cümle 3 puanlanmış okumadan önce.
                               "SKP09Karnesi.swift": 1,
                               # I-P11b (P11-PLAN §6 S2 KARAR): P11 kare 5 bekleme satırı (pilot P11-T130:672-673), yalnız
                               # sefer sürerken ve cümle yokken; P11 kipi (`SKKalipTpSlTur` `.p11`) ÇİZMEZ (sayı 2 aynı kalır).
                               "SKP11Karnesi.swift": 1,
                               # I-P12b (P12-PLAN I-P12b · P11 S2 emsali): P12 bekleme satırı (pilot P12-T067:615-616), yalnız
                               # sefer sürerken ve cümle yokken.
                               "SKP12Karnesi.swift": 1,
                               # I-P15b: P15 kare 5 bekleme satırı (pilot P15-T099:858-859), yalnız sefer sürerken ve cümle yokken.
                               "SKP15Karnesi.swift": 1,
                               # I-P16c (S-P16-3): P16 karnesinin bekleme satırı (pilot k5-c1/c2, P15 emsali).
                               "SKP16Karnesi.swift": 1,
                               "SKP17Karnesi.swift": 1,
                               # I-P14b: P14 kare 3 bekleyen satırı (pilot P14-Y032 kare 3 / P06 emsali), canlı seferde tek kez.
                               "SKP14Kosu.swift": 1}
OLCEK = SK / "Bilesen/SKOlcekCubugu.swift"
KART = SK / "Bilesen/SKYuzeyKarti.swift"
KARNE = SK / "Train/SKKarne.swift"
OYNATICI = SK / "Train/SKDersOynatici.swift"
COINS = SK / "Coin/SKCoinsGovdesi.swift"
MODEL = SK / "Train/SKTrainModelleri.swift"
TUS = SK / "Bilesen/SKAksiyonTusu.swift"
ROUTER = UYG / "Routing/MainFlowRouter.swift"
PROBE = BURASI / "sk_ortak_roller_543_probe.swift"
FIKSTUR = BURASI / "sk_ortak_roller_543_fikstur.json"
PILOT = Path(os.environ.get("SK_PILOT_KOK") or KOK.parent / "icerik" / "pilotlar")
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
KESIM = [(KARAKTER, "enum SKKarakterGelisi"), (OLCEK, "enum SKOlcekOlcusu"),
         # I-P09c: ağ sayımları `SKHosgoruluSayim`ı benimser — protokol ve çözücüsü kesimle gelir.
         (MODEL, "protocol SKHosgoruluSayim"), (MODEL, "extension SKHosgoruluSayim"), (MODEL, "enum SKTrainKalip"),
         (TUS, "struct SKBasisKarari")]
SRV_KAYIT = "src/features/sk-train/kalip.kayit.ts"
SRV_DERS = "src/content/sk/train/dersler/{}.json"
DERSLER = ("P01", "P02", "P03", "P04", "P05")
YASALAR = ("D1", "D2", "P1", "F1", "K", "B", "V1")

# K(e): a6812ae1'deki `SKYuzeyKarti.body` bloğunun sha256'sı (vurgu katmanı çıkarılınca bayt bayt aynı kalmalı).
KART_GOVDE_TABANI = "5aa627c10f61a5d0f5c0855526b68ae1bb09aa3f88e37267011b84a2cb1c337d"
# #443: `baslikSarar` dalı (Train ders başlığı CÜMLE → sarar). Dal geri katlanınca (`false` dalı = a6812ae1 satırları)
# gövde yine bayt bayt tabana eşit olmalı: varsayılan görünüm değişmez. Dalın kendisini `x443_ax1_train_guard` C4 çiviler.
KART_SARMA_DALI = (
    ("HStack(alignment: baslikSarar ? .firstTextBaseline : .center, spacing: normalizeWidth(6)) {",
     "HStack(spacing: normalizeWidth(6)) {"),
    ("                        if baslikSarar {\n"
     "                            Text(dilAnahtari.map { AppLocale.t($0, value: baslik) } ?? baslik)\n"
     "                                .rdlYazi(.kartBasligi)\n"
     "                                .foregroundStyle(Color.rdlMetin)\n"
     "                                .skSatirSarar()\n"
     "                                .layoutPriority(1)   // Spacer'la eni paylaşmaz: cümle tüm satırı kullanır\n"
     "                        } else {\n"
     "                            Text(dilAnahtari.map { AppLocale.t($0, value: baslik) } ?? baslik)\n"
     "                                .rdlYazi(.kartBasligi)\n"
     "                                .foregroundStyle(Color.rdlMetin)\n"
     "                                .skTekSatir()\n"
     "                        }\n",
     "                        Text(dilAnahtari.map { AppLocale.t($0, value: baslik) } ?? baslik)\n"
     "                            .rdlYazi(.kartBasligi)\n"
     "                            .foregroundStyle(Color.rdlMetin)\n"
     "                            .skTekSatir()\n"),
)


def sarma_dalini_katla(g: str) -> str:
    for yeni, eski in KART_SARMA_DALI:
        if g.count(yeni) == 1:
            g = g.replace(yeni, eski, 1)
    return g


KART_VURGU_KATMANI = ("        .overlay {\n"
                      "            if let vurgu {\n"
                      "                RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi).stroke(vurgu, lineWidth: 1)\n"
                      "            }\n"
                      "        }\n")
# K(d): oynatıcı kaydırmasının ilk satırları ve canlı başlığın çağrıları (tam satır, sırayla).
OYNATICI_ILK = ["VStack(alignment: .leading, spacing: normalizeHeight(12)) {", "canliBaslik", "if let ders = durum.ders {"]
CANLI_SATIRLARI = [
    "SKTerminalBeslemeOkuyucu(sembol: sembol) { d, _, _ in",
    "SKCanliRozeti(durum: kalipCanli ?? d, nabiz: true, nabizAnahtari: \"train.oynatici.nabiz\", periyot: SKCanliRozeti.trainNabizPeriyodu)",
    "SKSanalDolarRozeti()",
]
OYNATICI_CAGRI = [
    "SKOynaticiCanliBasligi(sembol: Self.canliSembol(tur: durum.guncelTur, ders: durum.ders),",
    "kalipCanli: kalipCanli)",
    ".equatable()",
]
# K(b) görünüm kablosu (Fable D1): saf kural ölçülü; görünümün onu GERÇEKTEN kullandığı ardışık tam satırlarla.
#   görev kimliği yalnız geliş + doluluk (metin değil) · `.koru` dalı tek satır, yeniden animasyon yok ·
#   reveal'in hemen ardından görülen kimlik yazılır (yoksa `.koru` hiç oluşmaz).
OGRETMEN_GOREV = ["}", ".opacity(gorunur ? 1 : 0)",
                  ".task(id: GelisAnahtari(kimlik: gelis.kimlik, dolu: !metinler.isEmpty)) {"]
OGRETMEN_KORU = ["case .koru:", "gorunur = true", "case .goster(let gecikme):"]
OGRETMEN_GOSTER = ["RDLMotion.akici(RDLMotion.reveal) { gorunur = true }", "gorulen = gelis.kimlik"]
# K(b): karnedeki tek çağrı ve hemen önceki kod satırı (kalıp dalı yok).
KARNE_SATIRLARI = [
    "if let ders, !cumleler.isEmpty {",
    "Rectangle().fill(Color.rdlCizgi).frame(height: 1)",
    "SKOgretmenCumlesi(satirlar: cumleler, sablonlar: ders.sonucCumleleri,",
    "gelis: SKKarakterGelisi.gelis(kalip: ders.kart.kalip, seferId: sefer.id,",
    "seferAcik: sefer.durum == .acik))",
]


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def sirali_satirlar(govde: str, beklenen: list[str]) -> str | None:
    """Beklenen satırlar gövdede (yorum/dize maskeli kodda) bu sırayla, birebir (strip) var mı; yoksa ilk eksik."""
    kod = [s.strip() for s in govde.splitlines()]
    mk = [s.strip() for s in maske(govde).splitlines()]
    i = 0
    for b in beklenen:
        while i < len(kod) and not (kod[i] == b and mk[i]):
            i += 1
        if i == len(kod):
            return b
        i += 1
    return None


def ardisik_satirlar(govde: str, beklenen: list[str]) -> str | None:
    """Beklenen satırlar KOD satırları arasında ARDIŞIK (aralarında başka kod satırı yok); yoksa ilk sapma."""
    kod = [s.strip() for s, m in zip(govde.splitlines(), maske(govde).splitlines()) if m.strip()]
    for i in range(len(kod)):
        if kod[i] == beklenen[0]:
            if kod[i:i + len(beklenen)] == beklenen:
                return None
    return beklenen[0]


# ─── D1 · D2 ────────────────────────────────────────────────────────────────

def kesim_dosyasi(yasa: dict[str, list[str]]) -> str | None:
    parcalar = ["import Foundation\n"]
    for yol, imza in KESIM:
        b = blok(oku(yol), imza)
        if not b:
            yasa["V1"].append(f"kesim yok: `{imza}` ({yol.name})")
            return None
        parcalar.append(b)
    return "\n\n".join(parcalar) + "\n"


def probe(yasa: dict[str, list[str]]) -> None:
    kesim = kesim_dosyasi(yasa)
    if kesim is None:
        return
    if not PROBE.is_file():
        yasa["V1"].append(f"kaynak yok: {PROBE}")
        return
    ozet = hashlib.sha256(kesim.encode())
    ozet.update(PROBE.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-ortak-roller-543-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-ortak-roller-543-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), str(PROBE), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if derle.returncode != 0:
                hata = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi (saf blok yalnız Foundation'la derlenmeli): {hata[0][-220:]}")
                return
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        mm = re.match(r"\s*(D\d|B) (.*)", l)
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append(mm.group(2))
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"] or yasa["B"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and "PROBE ✅" not in kos.stdout:
        yasa["V1"].append("probe hüküm satırı yok")


# ─── P1 ─────────────────────────────────────────────────────────────────────

def css_kurali(css: str, secici: str) -> str | None:
    m = re.search(r"(?:^|[}\s])" + re.escape(secici) + r"\s*\{([^}]*)\}", css)
    return m.group(1) if m else None


def sabit(kaynak: str, ad: str) -> str | None:
    m = re.search(r"static let " + re.escape(ad) + r":\s*\w+\s*=\s*([0-9.]+)", maske_disi(kaynak))
    return m.group(1) if m else None


def maske_disi(kaynak: str) -> str:
    """Yorumları atar, sayı literallerini korur (sabit okuması için)."""
    mk = maske(kaynak)
    return "\n".join(k if m.strip() else "" for k, m in zip(kaynak.splitlines(), mk.splitlines()))


def pilot(yasa: dict[str, list[str]], fik: dict) -> None:
    zemin = oku(PILOT / "_zemin.css")
    p02 = next((oku(p) for p in sorted(PILOT.glob("P02-*.html"))), "")
    p03 = next((oku(p) for p in sorted(PILOT.glob("P03-*.html"))), "")
    p04 = next((oku(p) for p in sorted(PILOT.glob("P04-*.html"))), "")
    if not (zemin and p02 and p03 and p04):
        yasa["V1"].append(f"pilot okunamadı ({PILOT})")
        return
    kar, olc = oku(KARAKTER), oku(OLCEK)
    k = css_kurali(zemin, ".karakter")
    if not k:
        yasa["V1"].append("pilot `.karakter` kuralı yok")
        return
    beklenen = {"border-left:2px solid var(--amber)": ("cizgiGenisligi", "2"),
                "border-radius:0 6px 6px 0": ("koseYaricapi", "6")}
    for css, (ad, deger) in beklenen.items():
        if css not in k:
            yasa["P1"].append(f"pilot `.karakter` değişti: `{css}` yok — SKKarakterSatiri yeniden eşlenmeli")
        if sabit(kar, ad) != deger:
            yasa["P1"].append(f"SKKarakterSatiri.{ad} = {sabit(kar, ad)} ≠ pilot {deger} ({css})")
    if "background:rgba(255,194,75,.06)" not in k:
        yasa["P1"].append("pilot `.karakter` zemini amber .06 değil — SKKarakterSatiri dolgusu yeniden eşlenmeli")
    if "padding:6px 10px" not in k:
        yasa["P1"].append("pilot `.karakter` iç boşluğu `6px 10px` değil")
    mk = maske(kar)
    for satir in (".padding(.vertical, normalizeHeight(6))", ".padding(.horizontal, RDLOlcu.yogunKartIcBosluk)",
                  ".rdlYazi(.satirMetni)", ".fill(Color.brandAmber.opacity(0.06))",
                  "Rectangle().fill(Color.rdlAmber).frame(width: Self.cizgiGenisligi)"):
        if satir not in mk:
            yasa["P1"].append(f"SKKarakterSatiri: `{satir}` yok (pilot `.karakter` ölçüsü)")
    sonra = css_kurali(p02, ".sonra")
    gec = re.search(r"animation:\s*\w+\s+[.\d]+s\s+\w+\s+([.\d]+)s", sonra or "")
    if not gec:
        yasa["V1"].append("pilot P02 `.sonra` gecikmesi okunamadı")
    elif float(gec.group(1)) != float(sabit(kar, "p02Gecikmesi") or "nan"):
        yasa["P1"].append(f"SKKarakterGelisi.p02Gecikmesi {sabit(kar, 'p02Gecikmesi')} ≠ pilot P02 `.sonra` {gec.group(1)} s")
    yuk = {b["boyut"]: b["yukseklik"] for b in fik.get("boyut", [])}
    sayac, sayac_i = css_kurali(p03, ".sayac"), css_kurali(p03, ".sayac i")
    olcek, buyuk = css_kurali(p04, ".olcek"), css_kurali(p04, ".olcek.buyuk")
    for ad, kural, boyut in (("P03 .sayac", sayac, "ince"), ("P04 .olcek", olcek, "orta"), ("P04 .olcek.buyuk", buyuk, "buyuk")):
        h = re.search(r"height:(\d+)px", kural or "")
        if not h:
            yasa["V1"].append(f"pilot {ad} yüksekliği okunamadı")
        elif float(h.group(1)) != yuk.get(boyut):
            yasa["P1"].append(f"fikstür `{boyut}` {yuk.get(boyut)} pt ≠ pilot {ad} {h.group(1)} px")
    if not re.search(r"transition:\s*width\s+\.2s\s+linear", sayac_i or ""):
        yasa["P1"].append("pilot `.sayac i` geçişi `.2s linear` değil — `RDLMotion.state` eşlemesi yeniden düşünülmeli")
    if "var(--line)" not in (sayac or ""):
        yasa["P1"].append("pilot `.sayac` zemini çizgi rengi değil — `cizgiZemini` yeniden eşlenmeli")


# ─── F1 ─────────────────────────────────────────────────────────────────────

def fikstur(yasa: dict[str, list[str]], fik: dict, sunucu: Path) -> None:
    kayit = oku(sunucu / SRV_KAYIT)
    if not kayit:
        yasa["V1"].append(f"Server kaynağı okunamadı ({sunucu / SRV_KAYIT})")
        return
    if "cumle: bitti ? p02Cumleleri(" not in kayit:
        yasa["F1"].append("Server P02 cümlesi artık yalnız sefer bitince değil (`kalip.kayit.ts` `cumle: bitti ?`) — geliş kimliği yeniden eşlenmeli")
    kaliplar: dict[str, str] = {}
    for d in DERSLER:
        try:
            j = json.loads(oku(sunucu / SRV_DERS.format(d.lower())) or "null")
        except ValueError:
            j = None
        if not j:
            yasa["V1"].append(f"Server dersi okunamadı: {d}")
            continue
        kaliplar[d] = j.get("kalip")
        for dil in ("en", "tr"):
            if not (j.get("metin", {}).get(dil, {}).get("sonucCumleleri") or {}):
                yasa["F1"].append(f"{d} {dil}: Server `sonucCumleleri` boş — ders bu yoldan cümle çizmez")
    gelis = fik.get("gelis", [])
    for o in gelis:
        if kaliplar.get(o["dersId"]) and o["kalip"] != kaliplar[o["dersId"]]:
            yasa["F1"].append(f"{o['ad']}: kalıp {o['kalip']} ≠ Server {kaliplar[o['dersId']]}")
    for d in DERSLER:
        durumlar = {o["seferAcik"] for o in gelis if o["dersId"] == d}
        if durumlar != {True, False}:
            yasa["F1"].append(f"kapsam: {d} açık+bitti geliş örneği yok")
    sonuc = {o["beklenen"].split(":")[0] for o in fik.get("karar", [])}
    if sonuc != {"gizle", "goster", "koru"}:
        yasa["F1"].append(f"kapsam: karar sonuçları {sorted(sonuc)} (gizle/goster/koru olmalı)")
    if not any(o["beklenen"] == "goster:2.4" and o["gorulen"] for o in fik.get("karar", [])):
        yasa["F1"].append("kapsam: P02 sürerken görülen cümleden sonra bitiş gelişi örneği yok")
    girdiler = [o["girdi"] for o in fik.get("oran", [])]
    for ad, var in (("nil", None in girdiler), ("nan", "nan" in girdiler), ("inf", "inf" in girdiler),
                    ("> 1", any(isinstance(g, (int, float)) and g > 1 for g in girdiler)),
                    ("< 0", any(isinstance(g, (int, float)) and g < 0 for g in girdiler))):
        if not var:
            yasa["F1"].append(f"kapsam: oran kenarı `{ad}` yok")


# ─── K ──────────────────────────────────────────────────────────────────────

def kapi(yasa: dict[str, list[str]]) -> None:
    kar, olc, kart, karne, oyn, coins = (oku(p) for p in (KARAKTER, OLCEK, KART, KARNE, OYNATICI, COINS))
    if not all((kar, olc, kart, karne, oyn, coins)):
        yasa["V1"].append("kaynak okunamadı (SKKarakterSatiri · SKOlcekCubugu · SKYuzeyKarti · SKKarne · SKDersOynatici · SKCoinsGovdesi)")
        return
    # (a) + (c) uygulama taraması
    cagiran, amber6 = [], []
    for p in sorted(UYG.rglob("*.swift")):
        mk = maske(oku(p))
        if p != KARAKTER and "SKKarakterSatiri(" in mk:
            cagiran.append((p, mk.count("SKKarakterSatiri(")))
        if p != KARAKTER and SK in p.parents and re.search(r"(?:rdl|brand)Amber\.opacity\(\s*0?\.06\s*\)", mk):
            amber6.append(p.name)
    if sorted((p.name, n) for p, n in cagiran) != sorted(IZINLI_KARAKTER_CAGIRANLARI.items()):
        yasa["K"].append(f"(a) `SKKarakterSatiri(` çağıranları {[(p.name, n) for p, n in cagiran]} "
                         f"(izinli: {IZINLI_KARAKTER_CAGIRANLARI}, her biri tam o kadar)")
    if amber6:
        yasa["K"].append(f"(c) amber %6 zemin `SKKarakterSatiri` dışında elle dizilmiş: {amber6} (rol bileşeni kullanılmalı)")
    ogretmen = blok(karne, "struct SKOgretmenCumlesi")
    govde = blok(karne, "struct SKKarne")
    if not ogretmen or not govde:
        yasa["K"].append("(b) `SKOgretmenCumlesi` / `SKKarne` bloğu bulunamadı")
        return
    om = maske(ogretmen)
    # #361 · KARAR 171 N1: kutu = söz (`SKOgretmenSozu.kutular`); çizim yine tek rol bileşeninden.
    if "SKKarakterSatiri(metin: k.metin, ikinci: k.soluk, paragraflar: k.paragraflar)" not in om:
        yasa["K"].append("(a) `SKOgretmenCumlesi` sözü `SKKarakterSatiri(metin: k.metin, ikinci: k.soluk, paragraflar: k.paragraflar)` ile çizmiyor")
    for yasak in ("Text(", ".rdlYazi(", "withAnimation", "SKSes", "Haptic", "playSound"):
        if yasak in om:
            yasa["K"].append(f"(b) `SKOgretmenCumlesi` içinde `{yasak}` (rol bileşeni dışı çizim / yeni ses / kapısız animasyon)")
    for cap, n in (("SKKarakterGelisi.karar(", 1), ("RDLMotion.akici(RDLMotion.reveal)", 1), ("RDLMotion.akici(", 1),
                   (".task(", 1), ("gorulen =", 1)):
        if om.count(cap) != n:
            yasa["K"].append(f"(b) `SKOgretmenCumlesi`: `{cap}` {om.count(cap)} kez ({n} olmalı)")
    for ad, satirlar in (("görev kimliği yalnız geliş + doluluk", OGRETMEN_GOREV),
                         ("`.koru` dalı yeniden animasyonsuz", OGRETMEN_KORU),
                         ("reveal ardından görülen kimlik", OGRETMEN_GOSTER)):
        e = ardisik_satirlar(ogretmen, satirlar)
        if e:
            yasa["K"].append(f"(b) `SKOgretmenCumlesi` kablosu bozuk ({ad}): `{e}` çapası ardışık değil")
    disarida = [p.name for p in sorted(UYG.rglob("*.swift")) if p != KARNE and "SKOgretmenCumlesi(" in maske(oku(p))]
    if disarida or maske(karne).count("SKOgretmenCumlesi(") != 1 or maske(govde).count("SKOgretmenCumlesi(") != 1:
        yasa["K"].append(f"(b) `SKOgretmenCumlesi(` tek çağrı ve `SKKarne` gövdesinde olmalı (dışarıda: {disarida})")
    eksik = ardisik_satirlar(govde, KARNE_SATIRLARI)
    if eksik:
        yasa["K"].append(f"(b) karnede cümle çağrısı çapası yok ya da kalıp dalına girmiş: `{eksik}`")
    # (d) oynatıcı
    kaydirma = blok(oyn, "    private var kaydirma: some View")
    canli = blok(oyn, "struct SKOynaticiCanliBasligi: View, Equatable {")
    cagri = blok(oyn, "    private var canliBaslik: some View")
    # P02 perf (2026-11-05, kök f662e8c8): başlık kendi `Equatable` görünümünde, oynatıcı `.equatable()` ile çağırır —
    # oynatıcının gövdesi her değerlendirildiğinde besleme okuyucusu + rozet yeniden kurulmaz.
    if cagri and sirali_satirlar(cagri, OYNATICI_CAGRI) is not None:
        yasa["K"].append("(d) `canliBaslik` başlığı `SKOynaticiCanliBasligi(...).equatable()` ile çağırmıyor (P02 kaydırma perf)")
    if not kaydirma or not canli or not cagri:
        yasa["K"].append("(d) `kaydirma` / `canliBaslik` bulunamadı")
    else:
        e = ardisik_satirlar(kaydirma, OYNATICI_ILK)
        if e:
            yasa["K"].append(f"(d) oynatıcının ilk satırı `canliBaslik` değil: `{e}`")
        e = sirali_satirlar(canli, CANLI_SATIRLARI)
        if e:
            yasa["K"].append(f"(d) canlı başlık çapası yok: `{e}`")
    nabiz = sum(maske(oku(p)).count("nabiz: true") for p in sorted((SK / "Train").rglob("*.swift")))
    if nabiz != 1:
        yasa["K"].append(f"(d) Train'de nabızlı rozet {nabiz} (ekranın tek nabzı: 1)")
    if "SKTerminalBeslemeOkuyucu(sembol:" not in maske(coins) or "SKCanliRozeti(durum: durum)" not in maske(coins):
        yasa["K"].append("(d) Coins kaynağı değişti (`SKTerminalBeslemeOkuyucu` + `SKCanliRozeti`) — Train aynı kaynağı izlemeli")
    # (e) kart varsayılanı
    if bulunus(kart, "    var vurgu: Color? = nil") != 1:
        yasa["K"].append("(e) `SKYuzeyKarti`: `var vurgu: Color? = nil` yok (varsayılan nil olmalı)")
    kg = blok(kart, "    var body: some View {")
    if not kg or KART_VURGU_KATMANI not in kg:
        yasa["K"].append("(e) `SKYuzeyKarti.body`: vurgu katmanı (yalnız `if let vurgu`) bulunamadı")
    elif hashlib.sha256(sarma_dalini_katla(kg.replace(KART_VURGU_KATMANI, "", 1)).encode()).hexdigest() != KART_GOVDE_TABANI:
        yasa["K"].append("(e) `SKYuzeyKarti.body` vurgu katmanı dışında a6812ae1'den farklı — varsayılan görünüm değişti")
    # (f) ölçek çubuğu
    og = blok(olc, "struct SKOlcekCubugu")
    if not og:
        yasa["K"].append("(f) `SKOlcekCubugu` bulunamadı")
    else:
        m = maske(og)
        for cap in ("let o = SKOlcekOlcusu.oran(oran)", "SKOlcekOlcusu.esik(esik)", ".frame(width: g.size.width * o)",
                    ".animation(RDLMotion.honest(gecis), value: o)", "var gecis: Animation? = RDLMotion.state",
                    ".frame(height: y)", "let y = normalizeHeight(boyut.yukseklik)"):
            if cap not in m:
                yasa["K"].append(f"(f) `SKOlcekCubugu`: `{cap}` yok (oran yalnız saf kuraldan, hareket kapıdan)")
        if m.count("oran") != m.count("SKOlcekOlcusu.oran(oran)") + 2:  # `let oran` bildirimi + `oran(oran)` içindeki ad
            yasa["K"].append("(f) `SKOlcekCubugu`: `oran` saf kural dışında okunuyor")


# ─── B · basış kablosu (543-T8) ─────────────────────────────────────────────

MANDAL_BASIS = ["func basistan(_ eylem: () -> Void, haptik: Bool = true) {",
                "guard karar.gecer(.basis, simdi: CACurrentMediaTime()) else { return }"]
MANDAL_EYLEM = ["func eylemden(_ eylem: () -> Void, haptik: Bool = true) {",
                "guard karar.gecer(.eylem, simdi: CACurrentMediaTime()) else { return }"]
ROUTER_DERS = ["func pushSkTrainDers(id: String) {",
               "if case let .skTrainDers(mevcut) = activePath.last, mevcut == id { return }",
               "triggerNavLoading()", "activePath.append(.skTrainDers(id: id))"]


def basis(yasa: dict[str, list[str]], fik: dict) -> None:
    tus, rt = oku(TUS), oku(ROUTER)
    mandal = blok(tus, "final class SKBasisMandali")
    if not mandal:
        yasa["V1"].append("kesim yok: `final class SKBasisMandali`")
        return
    m = maske(mandal)
    for capa in (MANDAL_BASIS, MANDAL_EYLEM):
        e = ardisik_satirlar(mandal, capa)
        if e:
            yasa["B"].append(f"mandal yalnız saf kararla ateşlemeli: `{e}` çapası ardışık değil")
    if m.count("eylem()") != 2 or m.count("karar.gecer(") != 2:
        yasa["B"].append(f"mandalda `eylem()` {m.count('eylem()')} · `karar.gecer(` {m.count('karar.gecer(')} (iki giriş: ikisi de 2)")
    if "Task" in m or "basistaYandi" in maske(tus):
        yasa["B"].append("zamanlamaya bağlı sıfırlama döndü (`Task` / `basistaYandi`) — sıra varsayımı yasak")
    # 543-T8 d1 (Fable K1): bırakış saf karara gider (uzun basışta eşik bırakıştan sayılır).
    if "karar.birakildi(simdi: CACurrentMediaTime())" not in m:
        yasa["B"].append("mandal bırakışı saf karara iletmiyor (`karar.birakildi(simdi:`) — uzun basış iki ateş")
    if "if basili { mandal.basistan(basildi, haptik: haptik) } else { mandal.birakildi() }" not in maske(tus):
        yasa["B"].append("`SKBasisStili` bırakışı (`isPressed` → false) mandala iletmiyor")
    for cap in ("mandal.basistan(basildi", "mandal.eylemden(basildi"):
        if maske(tus).count(cap) != 1:
            yasa["B"].append(f"`{cap}` {maske(tus).count(cap)} kez (iki kaynak da mandaldan geçmeli: 1)")
    e = ardisik_satirlar(rt, ROUTER_DERS)
    if e:
        yasa["B"].append(f"`pushSkTrainDers` aynı dersi üst üste itiyor: `{e}` çapası ardışık değil")
    ad = {o["ad"] for o in fik.get("basis", [])}
    gerek = ("543-T8 olculen sira", "eski sira", "iki hizli dokunus · eylem once", "VoiceOver: yalniz eylem",
             "uzun basis 0.8 sn", "uzun basis 1.5 sn", "uzun basis 3 sn",
             "olculen uzun basis 1.5 sn", "olculen uzun basis 3 sn")
    eksik = [g for g in gerek if not any(a.startswith(g) for a in ad)]
    if eksik:
        yasa["B"].append(f"fikstür kapsamı daraldı: {eksik}")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        sunucu = ortak_kok("ev")
    except SystemExit:
        print("⚪ ÖLÇÜLEMEDİ — Server kökü çözülemedi")
        return 2
    try:
        fik = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    except (OSError, ValueError) as e:
        print(f"⚪ V1 fikstür okunamadı: {e}")
        print("⚪ ÖLÇÜLEMEDİ — sk_ortak_roller_543_guard")
        return 2
    probe(yasa)
    pilot(yasa, fik)
    fikstur(yasa, fik, sunucu)
    kapi(yasa)
    basis(yasa, fik)
    if yasa["V1"]:
        for s in yasa["V1"]:
            print(f"⚪ V1 {s}")
        print("⚪ ÖLÇÜLEMEDİ — sk_ortak_roller_543_guard")
        return 2
    kirmizi = [(y, s) for y in YASALAR for s in yasa[y]]
    if kirmizi:
        for y, s in kirmizi:
            print(f"🔴 {y} {s}")
        print(f"🔴 sk_ortak_roller_543_guard — {len(kirmizi)} ihlal")
        return 1
    n = sum(len(fik[k]) for k in ("gelis", "karar", "oran", "boyut", "basis"))
    print(f"✅ sk_ortak_roller_543_guard — {n} örnek (5 ders × açık/bitti · karar · oran · boyut · basış) · pilot + Server çivili (D1 D2 P1 F1 K B V1)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
