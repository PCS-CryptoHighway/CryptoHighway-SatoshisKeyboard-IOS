#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
P09 OKUMA NÖBETİ — I-P09a (P09-PLAN §3 kabul «I-P09a»), kalıp `rejim` kare 1 sayaç + 2–3.

  O1 BANT KAYNAĞI — bantlar yalnız `onizleme.kutu` (kilitten önce) ve `okumalar[]` (kilitten sonra); grafikten fiyat
     okunmaz; başlangıç sunucunun bar zamanı `baslangic.bar(aralik)` (O6: istemci 16→4 bölmez, `/ 4` · `* 4` yok).
  O2 KİLİT — gövde `{rejim, kutuSonMumMs: kutu.sonMumMs}` ve yalnız `kilitAcik`ta; kilit `baglam.turAc` (POST
     /sefer/:id/tur); kilitten / BOX_CHANGED'den sonra önizleme tazelenir (`onizlemeTiki += 1`); hata satırı yazılır.
  O3 ARA HÂLLER — sebep satırı dört kod + OFFLINE (`SKP09Sunum.sebep`), SPACE geri sayımı sunucunun `sonrakiKilitMs`'i
     (`TimelineView` + `CountdownCadence`), LOCKING… · STARTS · SCORING… · kayıt bekleniyor («—») · VOID rozeti.
  O4 KURAL ANAHTARI — üç sütun İÇERİDE = YATAY · 1 ATR DIŞARI = TREND · ARASI = KARARSIZ + «puan yok» açıklaması.
  O5 RİTİM — önizleme yalnız `seferAcik && gorunur && onde`; bekleme `sonrakiKapanisMs`'ten; arka planda iz düşer.
  O6 DEBUG KAPISI — `-sk_p09_onizleme_gecikme` yalnız `#if DEBUG` içinde (Release'de yok); başlatma argümanı.
  O7 OLAY — doğru/yanlış sunucunun `olay.anahtar`ından; tost + ses yalnız görünür + öndeyken, turu kapatanda ses yok.
  O8 METİN — dosyalardaki her `sk.train.p09.*` · `sk.train.kart.okuma` anahtarı Server kataloğunda (iOS'ta doğan 0, A4).
  O9 SEGMENT — 15DK / 1SA tek grafikte (`SKSegmentSecici` + `SKTrainGrafikSunum.aralik(aralik)`).
  S  SAF — `P09-SAF` bloğu + modeller swiftc'de derlenir ve `sk_p09_okuma_probe.swift` koşar (≥ 20 iddia, 0 düşen).
  V  VAKUM — kaynaklar okunur, Server kökü çözülür; derleyici yoksa ÖLÇÜLEMEDİ (2).
Kök: `SK_P09_KOK` (mutasyon kopyası) yoksa depo. Mutasyon: `sk_p09_okuma_mutasyon.py` (nöbet değildir).
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_P09_KOK") or Path(__file__).resolve().parents[2])
ARAC = Path(__file__).resolve().parent
TRAIN = KOK / "CryptoHighway/SK/Train"
KALIP = TRAIN / "Kalip/SKKalipRejim.swift"
PARCA = TRAIN / "SKP09Parcalari.swift"
GRAFIK = TRAIN / "SKTrainGrafigi.swift"
MODELLER = TRAIN / "SKTrainModelleri.swift"
HAM = KOK / "CryptoHighway/SK/Ekranlar/SKM3KokYoklamasi.swift"
PROBE = ARAC / "sk_p09_okuma_probe.swift"
FIKSTUR = ARAC / "sk_p09_t9_fikstur.json"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")


def oku(p: Path) -> str:
    return p.read_text(encoding="utf-8") if p.is_file() else ""


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"(?m)//.*$", "", s)


def sunucu_kok() -> Path | None:
    ad = os.environ.get("SK_SUNUCU_WORKTREE", "Server")
    if "/" in ad or ad in (".", ".."):
        return None
    p = Path(__file__).resolve().parents[3] / ad
    return p if (p / "src/content/sk/i18n/en/train.json").is_file() else None


def saf_kos() -> tuple[bool | None, str]:
    ham = oku(HAM)
    m = re.search(r"\nenum SKHamJSON: Decodable \{.*?\n\}\n", ham, flags=re.S)
    b = re.search(r"// P09-SAF:BAS\n(.*?)// P09-SAF:SON", oku(PARCA), flags=re.S)
    if not m or not b or not PROBE.is_file() or not FIKSTUR.is_file():
        return None, "SKHamJSON / P09-SAF bloğu / probe / fikstür bulunamadı"
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-p09-") as d:
        k1, k2, out = Path(d) / "Ham.swift", Path(d) / "Saf.swift", Path(d) / "probe"
        k1.write_text("import Foundation\n" + m.group(0), encoding="utf-8")
        k2.write_text("import Foundation\n" + b.group(1), encoding="utf-8")
        try:
            r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(MODELLER), str(k1), str(k2), str(PROBE), "-o", str(out)],
                               capture_output=True, text=True, env=env, timeout=240)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            return None, f"derleyici çalışmadı: {e}"
        if r.returncode != 0:
            hatalar = [l.split("error:", 1)[1].strip() for l in r.stderr.splitlines() if "error:" in l]
            return False, "derlenmedi: " + ("; ".join(hatalar[:3]) or r.stderr[-200:])
        k = subprocess.run([str(out), str(FIKSTUR)], capture_output=True, text=True, timeout=60)
    mm = re.search(r"IDDIA (\d+) DUSEN (\d+)", k.stdout)
    if k.returncode != 0 or not mm or mm.group(2) != "0" or int(mm.group(1)) < 20:
        dusen = [l.strip() for l in k.stdout.splitlines() if l.strip().startswith("✕")]
        return False, "probe düştü: " + ("; ".join(dusen[:3]) or k.stdout[-200:])
    return True, f"{mm.group(1)} iddia"


def main() -> int:
    h: dict[str, list[str]] = {k: [] for k in ("V", "O1", "O2", "O3", "O4", "O5", "O6", "O7", "O8", "O9", "S")}
    kalip_ham, parca_ham = oku(KALIP), oku(PARCA)
    kalip, parca, grafik = yorumsuz(kalip_ham), yorumsuz(parca_ham), yorumsuz(oku(GRAFIK))
    if len(kalip) < 2000 or len(parca) < 2000 or len(grafik) < 2000:
        h["V"].append("kaynak okunamadı (SKKalipRejim / SKP09Parcalari / SKTrainGrafigi)")
    srv = sunucu_kok()
    if not srv:
        h["V"].append("Server kökü çözülmedi (SK_SUNUCU_WORKTREE)")

    # O1 · bant kaynağı
    bb = re.search(r"static func bantlar\(.*?\n    \}\n", parca, flags=re.S)
    bant = bb.group(0) if bb else ""
    if "o?.kutu" not in bant or "zs.filter(suruyor)" not in bant or "baslangic.bar(aralik)" not in bant or "k.baslangic.bar(aralik)" not in bant:
        h["O1"].append("bantlar yalnız önizleme kutusu + süren okumalardan, başlangıç sunucunun bar zamanından değil")
    if re.search(r"/\s*4\b|\*\s*4\b|/\s*16\b|IVMS", bant):
        h["O1"].append("bant hesabında istemci bölmesi (16→4) var")
    if "SKP09Saf.bantlar(onizleme: onizleme, okumalar: zs, aralik: aralik, cevrimdisi: cevrimdisi).map(Self.bant)" not in kalip \
            or "baslangicSn: b.baslangicSn" not in kalip:
        h["O1"].append("grafik bantları SKP09Saf.bantlar → SKTrainBandi.baslangicSn ile verilmiyor")
    if "var baslangicSn: TimeInterval? = nil" not in grafik or "SKTrainIsaretSunum.barMumlari(bar: $0, acilislar: acilislar)" not in grafik:
        h["O1"].append("SKTrainGrafigi bar zamanı seçeneği yok (varsayılan nil)")

    # O2 · kilit
    if '["rejim": .metin(r.rawValue), "kutuSonMumMs": .sayi(k.sonMumMs)]' not in parca or "o?.kilitAcik == true" not in parca:
        h["O2"].append("kilit gövdesi {rejim, kutuSonMumMs} değil ya da kapı kapalıyken gövde kuruluyor")
    if "kararHatasi = await baglam.turAc(govde)" not in kalip or "onizlemeTiki += 1" not in kalip:
        h["O2"].append("kilit turAc ile değil ya da sonrasında önizleme tazelenmiyor")
    if "if let h = kararHatasi {" not in kalip:
        h["O2"].append("kilit hata satırı (BOX_CHANGED · ret) yazılmıyor")

    # O3 · ara hâller
    for parca_adi, desen in (("MAXO", "kilit.MAXO"), ("SPACE", "sk.train.p09.kilit.SPACE"), ("HAZIR_DEGIL", "kilit.HAZIR_DEGIL"),
                             ("TUR_DOLU", "kilit.TUR_DOLU"), ("OFFLINE", "kilit.OFFLINE")):
        if desen not in parca:
            h["O3"].append(f"sebep satırı {parca_adi} yok")
    if "case .kapi(.SPACE, _, let hedef?) = s" not in kalip or "SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: hedef / 1_000)))" not in kalip \
            or "SKP09Sunum.kalan(hedef, simdi: SKTrainZaman.simdi(t.date))" not in kalip:
        h["O3"].append("SPACE geri sayımı sunucunun sonrakiKilitMs'ine uygulama saatiyle (SKTrainZaman) TimelineView/CountdownCadence ile değil")
    # d1 D1 · boş yuva sunucudan (`sayac.serbest`); istemci MAXO − açık hesaplamaz
    if "if let m = maxo, let s = g?.sayac.serbest {" not in kalip or re.search(r"m\s*-\s*a\b|maxo\s*-|MAXO\s*-", kalip + parca):
        h["O3"].append("«x OF 3 FREE» sunucunun `sayac.serbest`inden değil (istemci aritmetiği, KARAR 61)")
    # d1 D2 · sonuç rengi tek tablo, yalnız doğruluktan
    if "SKP09Rozet.renk(okuma)" not in parca or re.search(r"st\s*==\s*\.trend\s*\?", parca):
        h["O3"].append("PENCERE sayısı rengi doğruluk tablosundan değil (TREND sonucun adıdır)")
    # d1 Z3 · sunucu cevabı (429 · 5xx) OFFLINE değil
    if 'if case .server(let st, _)? = error as? APIError {\n                    onizlemeOkunamadi = false' not in kalip_ham:
        h["O3"].append("429/5xx önizleme hatası OFFLINE sayılıyor (KARAR 97)")
    for anahtar in ("sk.train.p09.kilitleniyor", "sk.train.p09.kayitBekleniyor"):
        if anahtar not in kalip:
            h["O3"].append(f"ara hâl `{anahtar}` yok")
    for anahtar in ("sk.train.p09.basliyor", "sk.train.p09.puanlaniyor"):
        if anahtar not in parca:
            h["O3"].append(f"ara hâl `{anahtar}` yok")
    if 'if kayitBekleniyor {\n                    Text(verbatim: "—")' not in parca_ham:
        h["O3"].append("kayıt beklenirken süren okuma canlı fiyatla gösteriliyor («—» değil)")

    # O3b · P10 KUYRUK K8: önizleme 4xx'i kendi satırı (tek sınıflandırıcı `SKP09Saf.sunucuHatasi` + sınıfın sözü)
    if "onizlemeSunucuHatasi = SKP09Saf.sunucuHatasi(durum: st)" not in kalip or "Text(verbatim: s.metin)" not in kalip \
            or "errors.backend.internal" in kalip or "429 ?" in kalip:
        h["O3"].append("önizleme HTTP durumu tek sınıflandırıcıdan / sınıfın sözünden değil (K8: 4xx «internal server error» olur)")
    if "case .istekReddi: return SKIstekReddiSatiri.metin" not in parca_ham or "case .sinirli: return SKIstekReddiSatiri.sinirliMetin" not in parca_ham:
        h["O3"].append("önizleme 4xx/429 satırı `SKIstekReddiSatiri` tek kaynağından değil (K8)")

    # O4 · kural anahtarı
    ka = re.search(r"struct SKP09KuralAnahtari: View \{.*?\n\}\n", parca, flags=re.S)
    k4 = ka.group(0) if ka else ""
    if not all(x in k4 for x in ('"sk.train.p09.kural.iceride"', "SKP09Sunum.karar(.YATAY)", '"sk.train.p09.kural.disari"',
                                  "SKP09Sunum.karar(.TREND)", '"sk.train.p09.kural.arasi"', "SKP09Sunum.durum(.mixed)",
                                  '"sk.train.p09.kural.puanYok"')):
        h["O4"].append("kural anahtarı üç sütun + puan yok açıklaması değil")
    if "SKP09KuralAnahtari()" not in kalip:
        h["O4"].append("kural anahtarı kilit panelinde çizilmiyor")

    # O5 · ritim
    if "private var onizlemeEtkin: Bool { seferAcik && gorunur && onde }" not in kalip \
            or "OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: onizlemeEtkin, tik: onizlemeTiki)" not in kalip:
        h["O5"].append("önizleme yalnız görünür + öndeyken + sefer ACIK değil")
    if "sonrakiKapanisMs: o.sonrakiKapanisMs" not in kalip or "max(1, (sonrakiKapanisMs - simdiMs) / 1_000)" not in parca:
        h["O5"].append("önizleme sunucunun sonrakiKapanisMs'inde tazelenmiyor")
    if not re.search(r"willResignActiveNotification\)\) \{ _ in\s*onde = false\s*oncekiIz = nil", kalip):
        h["O5"].append("arka plana geçişte olay izi düşmüyor (dönüşte eski olay çalabilir)")

    # O6 · DEBUG kapısı
    dm = re.search(r"#if DEBUG(.*?)#else(.*?)#endif", kalip_ham, flags=re.S)
    if not dm or '"-sk_p09_onizleme_gecikme"' not in dm.group(1) or "sk_p09_onizleme_gecikme" in dm.group(2) \
            or kalip_ham.count("sk_p09_onizleme_gecikme") != dm.group(0).count("sk_p09_onizleme_gecikme") + kalip_ham[:dm.start()].count("sk_p09_onizleme_gecikme"):
        h["O6"].append("DEBUG kapısı `-sk_p09_onizleme_gecikme` yalnız #if DEBUG içinde değil")
    if "UserDefaults" in kalip:
        h["O6"].append("kapı depoya yazan/okuyan anahtar (UserDefaults) — başlatma argümanı olmalı")

    # O7 · olay
    if 'a.hasSuffix(".dogru")' not in parca or 'a.hasSuffix(".yanlis")' not in parca:
        h["O7"].append("doğru/yanlış sunucunun olay anahtarından değil")
    if re.search(r"rejim\s*==\s*\.TREND|st\s*==\s*\.trend\s*&&", parca):
        h["O7"].append("istemci sonucu kendisi yargılıyor (KARAR 61)")
    if "guard gorunur, onde, let son = SKP09Saf.yeniSonuclar(eski: oncekiIz" not in kalip or "guard baglam.tur?.durum.bittiMi != true" not in kalip:
        h["O7"].append("tost/ses görünür+önde kapısı ya da turu kapatan sonuçta çift ses kuralı yok")

    # O8 · metin
    if srv:
        kat = {**json.loads(oku(srv / "src/content/sk/i18n/en/train.json") or "{}")}
        kat_tr = json.loads(oku(srv / "src/content/sk/i18n/tr/train.json") or "{}")
        for k in sorted(set(re.findall(r'"(sk\.train\.(?:p09\.[\w.]+|kart\.okuma))"', kalip + parca))):
            s = k[len("sk.train."):]
            if not any(x in kat for x in (s, s + "_other")) or not any(x in kat_tr for x in (s, s + "_other")):
                h["O8"].append(f"`{k}` Server kataloğunda yok (iOS'ta doğan anahtar)")

    # O9 · segment
    if '.init(deger: "1h", ad: AppLocale.t("sk.train.p09.segment.1h"' not in kalip or "SKTrainGrafikSunum.aralik(aralik)" not in kalip:
        h["O9"].append("15DK/1SA segmenti tek grafikte değil")

    ok, not_ = saf_kos()
    if ok is None:
        print(f"⚪ ÖLÇÜLEMEDİ — S: {not_}")
        return 2
    if not ok:
        h["S"].append(not_)

    hepsi = [f"{k} {m}" for k, ms in h.items() for m in ms]
    if hepsi:
        print("🔴 P09 OKUMA:")
        for x in hepsi:
            print("   ✕ " + x)
        return 1
    print(f"✅ P09 OKUMA: bant kaynağı + bar zamanı (O1) · kilit gövdesi/turAc/tazeleme (O2) · ara hâller (O3) · kural anahtarı (O4) · "
          f"ritim (O5) · DEBUG kapısı (O6) · olay (O7) · metin Server'da (O8) · 15DK/1SA (O9) · saf {not_} (S) · kök {srv.name if srv else '—'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
