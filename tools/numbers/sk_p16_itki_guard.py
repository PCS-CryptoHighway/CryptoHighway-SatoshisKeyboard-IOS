#!/usr/bin/env python3
"""sk_p16_itki_guard — I-P16a (P16-PLAN §3 · kabul I-P16a) P16 «Impulse: four paths» nöbet + çağrı ekranı.

Kaynak kodda «doğru görünen» satır davranışı kanıtlamaz (534-d6 dersi): bu nöbet saf katmanı (`SKP16Sunum`,
`SKP16Parcalari.swift` `P16-SAF:BAS…SON`) swiftc'de derleyip Server'ın Zod şemasıyla doğrulanmış (I-P16a-1
`sk_p16_sozlesme_zod.ts`) `p16Izleme` · `gorunurDurum` · `sonuc` yanıtlarıyla (fikstür `sk_p16_t9_fikstur.json`) sınar.

Yasalar:
  D1 · probe derlenir ve fikstür çözülür.
  D2 · davranış: biçim (kat · gövde · ok) EN+TR · kip önceliği (okuma düştü › çağrı › izleme null › ısınma › bekleme) ·
       sekme sözü (çağrı ↑ · kayıt n/12 · mum n/12 M'de kıstırılır · ölçü · yok) ve rolü · bu mum ✓ (≥ RANGE_K ·
       > VOL_K kesin · ≥ BODY_MIN; sabitsiz ✓ yok) · son itkiler (üç sembol, en yeni üstte, ≤ 3) · sayaç oranı (ceil,
       0…1) · alt satır (talimat · seçimsiz · kayıt · puan · İSABET/ISKA · KARARSIZ · VOID sebebe göre) · tuş rolü.
  K  · kablo: kalıp iskelet değil; kip/sekme/üçlü/bu mum/çağrı saf katmandan; dört yol tuşu literal anahtarla, alt alta,
       bileşen haptiği kapalı (4); karar gövdesi `SKTrainItkiIstek.karar`; 409 `WINDOW_CLOSED` tuşların yerinde;
       geri sayım `sonKararMs`ten; ekranda itki/yol hesabı yok (T1: eşik sabiti yalnız saf katmanda, HESAP İSTİSNASI
       başlıkta yazılı); oynatıcı `kararVer` P16 tahmin kilidi (`bolgeKilidi: ders?.kart.kalip == .itki`, §4 S8).
  S  · sözlük: ekranın çağırdığı her anahtar EN + TR `Localizable.strings`te.
  R  · Server: `ITKI_YOLLARI` sırası = `SKP16Sunum.yollar`; `ItkiGorunurDurumSemasi` alanları ekranın okuduğu alanları
       taşır; VOID sebepleri (`nodata` kalıpta, `offline` motor kopuşu) Server'da.
  V1 · vakum: dosya/blok/kaynak yoksa ölçülemedi.

Koşum: python3 tools/numbers/sk_p16_itki_guard.py · Mutasyon: `sk_p16_itki_mutasyon.py` (nöbet değildir).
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
PARCA = TRAIN / "SKP16Parcalari.swift"
EKRAN = TRAIN / "Kalip" / "SKKalipItki.swift"
OYN = TRAIN / "SKDersOynatici.swift"
PROBE = BURASI / "sk_p16_itki_probe.swift"
FIKSTUR = BURASI / "sk_p16_t9_fikstur.json"
STRINGS = {d: UYG / f"Localization/{d}.lproj/Localizable.strings" for d in ("en", "tr")}
SRV_SEMA = "src/features/sk-train/train.schema.ts"
SRV_ITKI = "src/features/sk-train/kalip/itki.ts"
SRV_MOTOR = "src/features/sk-train/tur.service.ts"
YASALAR = ("D1", "D2", "K", "S", "R", "V1")
BAS, SON = "// P16-SAF:BAS", "// P16-SAF:SON"
YOLLAR = ("DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ")
ASGARI_IDDIA = 60


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"okunamadı: {p.name}")
        return ""


def saf_blok(t: str) -> str | None:
    i, j = t.find(BAS), t.find(SON)
    return t[i + len(BAS):j] if 0 <= i < j else None


def probe(yasa: dict[str, list[str]], saf: str) -> int:
    kesim = d534.kesim_dosyasi(yasa)
    if kesim is None:
        return 0
    kaynaklar = [d534.SUNUM, *d534.CEKIRDEK, PROBE]
    eksik = [str(k) for k in kaynaklar if not k.is_file()]
    if eksik:
        yasa["V1"].append(f"kaynak yok: {eksik}")
        return 0
    kesim += "\n" + saf + "\n"
    ozet = hashlib.sha256(kesim.encode())
    for k in kaynaklar:
        ozet.update(k.read_bytes())
    onbellek = Path(tempfile.gettempdir()) / f"sk-p16-itki-{ozet.hexdigest()[:16]}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-p16-itki-") as d:
            kes = Path(d) / "kesim.swift"
            kes.write_text(kesim, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(kes), *map(str, kaynaklar), "-o", str(cikti)],
                                       capture_output=True, text=True, env=dict(os.environ, DEVELOPER_DIR=d534.DEVELOPER_DIR), timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return 0
            if derle.returncode != 0:
                h = [l for l in derle.stderr.splitlines() if "error:" in l] or derle.stderr.strip().splitlines() or ["?"]
                yasa["D1"].append(f"probe derlenmedi: {h[0][-220:]}")
                return 0
            cikti.replace(onbellek)
    kos = subprocess.run([str(onbellek), str(FIKSTUR)], capture_output=True, text=True, timeout=120)
    for l in kos.stdout.splitlines():
        m = re.match(r"\s*(D\d) (.*)", l)
        if m and m.group(1) in yasa:
            yasa[m.group(1)].append(m.group(2))
    m = re.search(r"PROBE ✅ (\d+) iddia", kos.stdout)
    if kos.returncode != 0 and not (yasa["D1"] or yasa["D2"]):
        yasa["D1"].append(f"probe çöktü (çıkış {kos.returncode}): {kos.stderr.strip()[-200:]}")
    elif kos.returncode == 0 and not m:
        yasa["V1"].append("probe hüküm satırı yok")
    n = int(m.group(1)) if m else 0
    if m and n < ASGARI_IDDIA:
        yasa["V1"].append(f"probe {n} iddia < {ASGARI_IDDIA} (vakum)")
    return n


def kablo(yasa: dict[str, list[str]], ekran: str, parca: str, oyn: str) -> None:
    e = d534.yorumsuz(ekran)
    p = d534.yorumsuz(parca)
    o = d534.yorumsuz(oyn)
    if "SKKalipIskeleti()" in e:
        yasa["K"].append("SKKalipItki iskelet çiziyor")
    for imza in ("SKP16Sunum.kip(", "SKP16SembolSekmeleri(", "SKP16Uclusu(", "SKP16BuMumGovdesi(", "SKP16Sunum.altSozu(",
                 "SKP16Sunum.tusRolu(", "SKP16Sunum.sayacOrani(", "SKP16Sunum.cagriOlculeri(", "SKP16Sunum.cagriSatiri(",
                 "SKP16Sunum.kapSozu(kapDurum(t), m: m)", "SKP16Sunum.kap("):
        if imza not in e:
            yasa["K"].append(f"ekran `{imza}` çağırmıyor (saf katman atlandı)")
    for imza in ("SKP16Sunum.sekme(", "SKP16Sunum.olcuSatirlari(", "SKP16Sunum.sonItkiler(", "SKP16Sunum.sekmeRolu("):
        if imza not in p + e:
            yasa["K"].append(f"`{imza}` çağrısı yok")
    tuslar = [m for m in re.finditer(r"SKAksiyonTusu\(", e)]
    yol_tusu = 0
    for m in tuslar:
        c = d534.dengeli(e, m.end() - 1, "(", ")")
        for y in YOLLAR:
            if f'AppLocale.t("sk.train.p16.yol.{y}"' in c:
                yol_tusu += 1
                if "basisHaptigi: false" not in c:
                    yasa["K"].append(f"{y} tuşu bileşen haptiği açık")
                if "acik: acik" not in c:
                    yasa["K"].append(f"{y} tuşu kilit kapısından geçmiyor (`acik: acik`)")
    if yol_tusu != 4:
        yasa["K"].append(f"dört yol tuşu {yol_tusu} (4 olmalı)")
    for y in YOLLAR:
        if f"await karar(t, .{y})" not in e:
            yasa["K"].append(f"{y} tuşu kendi yolunu yollamıyor")
    if "let acik = canli && !mesgul && secim == nil" not in e:
        yasa["K"].append("tuş kilidi: canlı + meşgul değil + seçimsiz değil")
    if "SKTrainItkiIstek.karar(yol)" not in e or "baglam.kararVer(t.id, govde)" not in e:
        yasa["K"].append("karar gövdesi SKTrainItkiIstek.karar değil")
    if "if kararHatasi == .pencereKapali { kapananTur = t.id }" not in e or "SKTrainHatasi.pencereKapali.metin" not in e:
        yasa["K"].append("409 WINDOW_CLOSED tuşların yerinde söylenmiyor")
    if "Double($0.sonKararMs) / 1000" not in e or "CountdownSchedule(deadline: canli ? bitis : nil)" not in e:
        yasa["K"].append("geri sayım sunucunun sonKararMs'inden değil")
    if "SKTrainRolSunum.geriSayimRengi(kalan: kalan)" not in e:
        yasa["K"].append("geri sayım 535-a rengi değil")
    for yasak in ("RANGE_K", "VOL_K", "BODY_MIN", "wilder", "Atr(", "atr("):
        if yasak in e:
            yasa["K"].append(f"T1: ekranda itki hesabı izi `{yasak}` (eşik yalnız saf katmanda)")
    if "**HESAP İSTİSNASI (pilot :713-715 «✓»):**" not in parca[:parca.find(BAS)]:
        yasa["K"].append("SKP16Parcalari başlığında ✓ HESAP İSTİSNASI gerekçesi yok")
    kv = o[o.find("func kararVer("):]
    kv = kv[:kv.find("\n    }\n")]
    if "kabulSesi(oncekiDolum: once, tur, bolgeKilidi: ders?.kart.kalip == .itki)" not in kv:
        yasa["K"].append("oynatıcı kararVer P16 tahmin kilidi sesine bağlı değil (§4 S8)")
    # S-P16-1n: çağrı satırı aralığı yönle sıralar (pilot :668-669), fiyatlar sunucunun `tur.karar`ı; kapanış satırı ölçü bloğunda.
    cs = p[p.find("static func cagriSatiri("):]
    cs = cs[:cs.find("\n    }\n")]
    if "aralikSirasi(yon: yon, alt: alt, ust: ust)" not in cs or 'AppLocale.t("sk.train.p16.cagri.satir"' not in cs:
        yasa["K"].append("çağrı satırı aralığı yönle sıralamıyor ya da `p16.cagri.satir` değil")
    if 't.karar[alan]?.sayi' not in e:
        yasa["K"].append("çağrı satırı fiyatı sunucunun `tur.karar`ından değil")
    ob = e[e.find("private func olcuBlogu("):]
    ob = ob[:ob.find("\n    }\n")]
    if "Text(verbatim: kap)" not in ob:
        yasa["K"].append("kapanış satırı (`c-kap`) ölçü bloğunda değil")
    ks = p[p.find("static func kapSozu("):]
    ks = ks[:ks.find("\n    }\n")]
    for k in ("kapanisNotu", "okunuyor", "kararYok", "kararMumu", "kayitBorsa"):
        if f'"sk.train.p16.{k}"' not in ks:
            yasa["K"].append(f"kapanış satırı `p16.{k}` çizmiyor")
    dk = d534.yorumsuz((TRAIN / "SKDersKarti.swift").read_text(encoding="utf-8"))
    if 'AppLocale.plural("sk.train.kart.itki"' not in dk or "mumEtiketi(i.aralik), i.sayi)" not in dk:
        yasa["K"].append("ders kartı süre satırı `kart.itki` çoğulundan değil (p3 = `p11.mum.<aralik>`, çoğul `sayi`da)")
    if 'Image(systemName: "checkmark")' not in p:
        yasa["K"].append("✓ SF Symbol değil")


def sozluk(yasa: dict[str, list[str]], ekran: str, parca: str) -> int:
    anahtarlar = set(re.findall(r'"(sk\.[A-Za-z0-9_.]+)"', d534.yorumsuz(ekran) + d534.yorumsuz(parca)))
    if len(anahtarlar) < 30:
        yasa["V1"].append(f"yalnız {len(anahtarlar)} anahtar (vakum)")
    for d, yol in STRINGS.items():
        t = oku(yol, yasa)
        var = set(re.findall(r'^"([^"]+)"\s*=', t, re.M))
        for a in sorted(anahtarlar - var):
            yasa["S"].append(f"{d}: `{a}` yok")
    return len(anahtarlar)


def sunucu(yasa: dict[str, list[str]], kok: Path, parca: str) -> None:
    sema = d534.yorumsuz_ts((kok / SRV_SEMA).read_text(encoding="utf-8"))
    m = re.search(r"export const ITKI_YOLLARI = \[([^\]]*)\]", sema)
    srv = re.findall(r"'([A-Z_]+)'", m.group(1)) if m else []
    m2 = re.search(r'static let yollar = \[([^\]]*)\]', parca)
    ios = re.findall(r'"([A-Z_]+)"', m2.group(1)) if m2 else []
    if not srv or srv != ios:
        yasa["R"].append(f"ITKI_YOLLARI {srv} ≠ SKP16Sunum.yollar {ios}")
    g = sema[sema.find("ItkiGorunurDurumSemasi"):]
    g = g[:g.find(".strict()")]
    for alan in ("sym", "yon", "itkiMumMs", "ol", "sonKararMs", "yol", "mumSayisi", "kayitBekleniyor"):
        if not re.search(rf"\b{alan}\s*:", g):
            yasa["R"].append(f"ItkiGorunurDurumSemasi `{alan}` alanı yok")
    itki = (kok / SRV_ITKI).read_text(encoding="utf-8")
    if "void: 'nodata'" not in itki:
        yasa["R"].append("itki.ts VOID `nodata` yok")
    # Vitrin (YALNIZ DEBUG): Swift gömüsü JSON fikstürüyle bayt bayt (fikstür Server şemalarıyla `sk_p16_vitrin_zod.ts`).
    vj = BURASI / "sk_p16_vitrin_fikstur.json"
    vs = TRAIN / "SKP16VitrinFiksturu.swift"
    if not vj.is_file() or not vs.is_file() or ('#"""\n' + vj.read_text(encoding="utf-8") + '\n"""#') not in vs.read_text(encoding="utf-8"):
        yasa["R"].append("vitrin gömüsü sk_p16_vitrin_fikstur.json ile bayt bayt değil")
    motor = (kok / SRV_MOTOR).read_text(encoding="utf-8")
    if "'offline'" not in motor:
        yasa["R"].append("tur.service.ts kopuş VOID `offline` yok")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    try:
        kok = ortak_kok("ev")
        (kok / SRV_SEMA).read_text(encoding="utf-8")
    except (OSError, SystemExit) as e:
        print(f"🔴 ÖLÇÜLEMEDİ: Server kökü/dosyası okunamadı: {e}")
        return 2
    parca = oku(PARCA, yasa)
    saf = saf_blok(parca) if parca else None
    if not saf:
        print("🔴 ÖLÇÜLEMEDİ: SKP16Parcalari.swift / P16-SAF bloğu yok")
        return 2
    ekran = oku(EKRAN, yasa)
    oyn = oku(OYN, yasa)
    kablo(yasa, ekran, parca, oyn)
    n_anahtar = sozluk(yasa, ekran, parca)
    sunucu(yasa, kok, parca)
    n_iddia = probe(yasa, saf)
    kirmizi = sum(len(v) for v in yasa.values())
    if kirmizi:
        print(f"🔴 sk_p16_itki_guard: {kirmizi} bulgu")
        for y in YASALAR:
            for b in yasa[y]:
                print(f"  {y} {b}")
        return 1
    f = json.loads(FIKSTUR.read_text(encoding="utf-8"))
    print(f"✅ sk_p16_itki_guard: {len(YASALAR)} yasa yeşil · probe {n_iddia} iddia · Server fikstürü "
          f"{len(f['izleme'])} izleme + {len(f['gorunurDurum'])} görünür + {len(f['sonuc'])} sonuç · {n_anahtar} anahtar EN+TR "
          f"(Server {kok.name})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
