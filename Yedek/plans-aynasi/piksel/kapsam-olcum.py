#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KAPSAM NÖBETİ — kapı-denetiminin PAYDASINI ve SINIF DENGESİNİ ölçer.

KUSUR NEYDİ (PK-surec-18):
    `kapi-dogrulama.json` başlığında `denetlenen: 468` ve `hedef: 468` yan yana
    duruyordu. İki sayı eşit olduğu için rapor "hedefin tamamı denetlendi" diye
    okunuyordu — oysa `hedef` ELLE yazılmış bir sabitti: PAYDA, PAYIN KENDİSİYDİ.

NASIL GÖRÜNÜYORDU:
    "468 gerek KAPI-DENETLENMİŞ" cümlesi tek başına doğru ama kapsamı yanıltıcı.
    Gerçek külliyat `anayasa.json > kurallar` = 3691 kural. Gerçek kapsam
    468/3691 = %12,7. Dokuz sınıfın ALTISI (surec 760 · teknik 705 · doktrin 569 ·
    dil 409 · gorsel 324 · skill-hukmu 115) HİÇ denetlenmedi — yani
    "KAPISIZ 299 / KISMEN 129" dağılımı külliyatın %87,3'ü hakkında SUSUYOR.
    Atlama SIRALI da değil SEÇİCİ: doktrin bandı (GEREK-0295…0863) denetlenen ID
    aralığının (GEREK-0003…1378) TAM İÇİNDE ve yine sıfır denetlenmiş.

NEDEN BU ÇÖZÜM:
    Paydayı elle yazılmış sabit olmaktan çıkarıp külliyattan TÜRETİYORUZ; ve
    "kapsam" iddiasını prozadan alıp SAYIYA bağlıyoruz (sınıf başına ≥%10 eşiği).
    Böylece bir sonraki denetim turu "tamamlandı" diyemez: eksik sınıfı ADIYLA
    basan kırmızı bir kapı önce onu keser.

KAPI NE OKUR: ÜRETİLMİŞ dosyaları (anayasa.json + kapi-dogrulama.json).
              Denetimi KOŞAN kodu değil — kendi kurulumunu ölçmez.

KULLANIM:
    python3 kapsam-olcum.py                # KAPI (salt-okur). Eşik altı → exit 1
    python3 kapsam-olcum.py --yaz          # `hedef` türetir + `kapsam` bloğu yazar
    python3 kapsam-olcum.py --mutasyon     # kapının KENDİ mutasyon kanıtı (9 mutasyon)
    python3 kapsam-olcum.py --kapi X.json --anayasa Y.json   # fikstüre karşı koş

NOT — bu kapı BUGÜN KIRMIZI yanar ve yanması DOĞRUDUR: 6 sınıf sıfır denetlenmiş.
Sabit-kırmızı olmadığı `--mutasyon` M1 ile kanıtlanır (dengeli örneklemde YEŞİL).
"""

import argparse
import copy
import json
import math
import os
import shutil
import subprocess
import sys
import tempfile

BURASI = os.path.dirname(os.path.abspath(__file__))
VARSAYILAN_KAPI = os.path.join(BURASI, "kapi-dogrulama.json")
VARSAYILAN_ANAYASA = os.path.join(BURASI, "anayasa.json")
VARSAYILAN_ESIK = 0.10

# Kapsam bloğu bu cümleyi SAYIYLA taşır (adım 3). Prozanın kendisi de burada
# üretilir ki rapor dili ile ölçüm ayrışamasın.
UYARI_KALIBI = (
    "\"{denetlenen} gerek KAPI-DENETLENMİŞ\" ifadesi TEK BAŞINA kullanılamaz: "
    "kapsam {denetlenen}/{toplam} = %{oran} · {sifirSayisi} sınıf SIFIR "
    "({sifirlar}). `hedef` artık elle yazılmış sabit değil, "
    "anayasa.json > kurallar toplamından TÜRETİLİR. "
    "NOT: atlama sıralı değil SEÇİCİdir — doktrin bandı {doktrinBand} "
    "denetlenen ID aralığının ({denetlenenBand}) TAM İÇİNDE ve yine 0 denetlenmiş."
)


def yukle(yol, etiket):
    if not os.path.exists(yol):
        print(f"KIRMIZI · {etiket} bulunamadı: {yol}")
        sys.exit(1)
    with open(yol, encoding="utf-8") as f:
        return json.load(f)


def olc(anayasa, kapi):
    """Kapsamı KAYNAKTAN yeniden hesaplar (saklanmış `kapsam` bloğuna GÜVENMEZ).

    Böylece blok elle şişirilirse kapı tutarsızlığı yakalar.
    """
    kurallar = anayasa.get("kurallar")
    sonuclar = kapi.get("sonuclar")

    hatalar = []

    # ── VAKUM KORUMASI ────────────────────────────────────────────────────────
    # Aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip olmasın: boş külliyat,
    # boş denetim ya da boş sınıf kümesi "hepsi tamam" DEMEZ — kırmızı yakar.
    if not isinstance(kurallar, list) or len(kurallar) == 0:
        hatalar.append("VAKUM · anayasa.json > kurallar BOŞ ya da liste değil")
    if not isinstance(sonuclar, list) or len(sonuclar) == 0:
        hatalar.append("VAKUM · kapi-dogrulama.json > sonuclar BOŞ ya da liste değil")
    if hatalar:
        return None, hatalar

    # Sınıf kümesi ANAYASADAN gelir, denetlenenlerden DEĞİL. Counter 9 anahtardan
    # azını döndürürse eksik anahtar sessizce kaybolmaz, 0 olarak yazılır.
    sinifOf = {}
    toplam = {}
    for k in kurallar:
        s = k.get("sinif")
        if not s:
            hatalar.append(f"VAKUM · kural {k.get('id')} sınıfsız (sinif alanı boş)")
            continue
        sinifOf[k.get("id")] = s
        toplam[s] = toplam.get(s, 0) + 1

    if not toplam:
        hatalar.append("VAKUM · anayasada HİÇ sınıf yok — eşik listesi boş, all([]) yalanı")
        return None, hatalar

    denetlenen = {s: 0 for s in toplam}  # ← eksik anahtar = 0, "yok" değil
    gorulen = set()
    eslenmeyen = []
    mukerrer = []
    bandIds = []
    for r in sonuclar:
        rid = r.get("id")
        bandIds.append(rid)
        if rid in gorulen:
            mukerrer.append(rid)
            continue
        gorulen.add(rid)
        s = sinifOf.get(rid)
        if s is None:
            eslenmeyen.append(rid)  # sınıflanamayan damga her sayımdan sessizce düşer
            continue
        denetlenen[s] += 1

    if eslenmeyen:
        hatalar.append(
            f"VAKUM · {len(eslenmeyen)} damga anayasada YOK, sınıflanamıyor "
            f"(ilk 5: {eslenmeyen[:5]}) — sınıf sayımı bu kadar EKSİK sayardı"
        )
    if mukerrer:
        hatalar.append(
            f"VAKUM · {len(mukerrer)} mükerrer damga id'si (ilk 5: {mukerrer[:5]}) — "
            "sayımı ŞİŞİRİR"
        )

    olcum = {
        "toplamKural": len(kurallar),
        "toplamDamga": len(gorulen),
        "sinifToplam": toplam,
        "sinifDenetlenen": denetlenen,
        "denetlenenBand": (min(bandIds), max(bandIds)) if bandIds else (None, None),
        "sinifBand": {},
    }
    for k in kurallar:
        s = k.get("sinif")
        if not s:
            continue
        lo, hi = olcum["sinifBand"].get(s, (k["id"], k["id"]))
        olcum["sinifBand"][s] = (min(lo, k["id"]), max(hi, k["id"]))
    return olcum, hatalar


def kapsam_blogu(olcum, esik):
    toplam = olcum["sinifToplam"]
    denet = olcum["sinifDenetlenen"]
    genelToplam = olcum["toplamKural"]
    genelDenet = olcum["toplamDamga"]
    oran = round(genelDenet / genelToplam * 100, 1)

    siniflar = {}
    for s in sorted(toplam):
        d = denet.get(s, 0)  # eksik anahtar 0 — "yok" değil
        siniflar[s] = {
            "toplam": toplam[s],
            "denetlenen": d,
            "oran": round(d / toplam[s] * 100, 1),
            "esik": math.ceil(toplam[s] * esik),
            "band": list(olcum["sinifBand"].get(s, [None, None])),
        }
    sifirlar = [s for s in sorted(siniflar) if siniflar[s]["denetlenen"] == 0]
    dbAd = olcum["sinifBand"].get("doktrin", (None, None))

    uyari = UYARI_KALIBI.format(
        denetlenen=genelDenet,
        toplam=genelToplam,
        oran=str(oran).replace(".", ","),
        sifirSayisi=len(sifirlar),
        sifirlar=" · ".join(f"{s} {siniflar[s]['toplam']}" for s in sifirlar) or "yok",
        doktrinBand=f"{dbAd[0]}…{dbAd[1]}",
        denetlenenBand=f"{olcum['denetlenenBand'][0]}…{olcum['denetlenenBand'][1]}",
    )

    return {
        "olcum": "kapsam-olcum.py",
        "esikOran": esik,
        "toplamKural": genelToplam,
        "denetlenenKural": genelDenet,
        "kapsamOran": oran,
        "denetlenenBand": list(olcum["denetlenenBand"]),
        "sifirSinifSayisi": len(sifirlar),
        "sifirSiniflar": sifirlar,
        "siniflar": siniflar,
        "uyari": uyari,
    }


def kapi_kos(kapiVeri, olcum, blok, esik, kapiYolu):
    """Salt-okur hüküm. Her iddiayı BASAR; basılmayan iddiadan hüküm çıkmaz."""
    bulgular = []
    print("═══ KAPSAM NÖBETİ ═══")
    print(f"kaynak : {kapiYolu}")

    # ── İDDİA 1 · `hedef` TÜRETİLMİŞ mi, elle yazılmış sabit mi? ──────────────
    hedef = kapiVeri.get("hedef")
    beklenen = olcum["toplamKural"]
    ok1 = hedef == beklenen
    print(f"İDDİA-1 hedef == len(anayasa.kurallar) → {hedef} == {beklenen} "
          f"{'✓' if ok1 else '✗'}")
    if not ok1:
        bulgular.append(
            f"`hedef` = {hedef} · külliyat {beklenen}. Payda ELLE YAZILMIŞ SABİT — "
            f"denetlenen ({kapiVeri.get('denetlenen')}) ile eşitlenirse rapor kendi "
            f"kapsamını %100 ilan eder."
        )

    # ── İDDİA 2 · `kapsam` bloğu VAR ve KAYNAKLA TUTARLI mı? ──────────────────
    saklanan = kapiVeri.get("kapsam")
    ok2 = isinstance(saklanan, dict) and saklanan.get("siniflar")
    print(f"İDDİA-2 kapsam bloğu var → {'✓' if ok2 else '✗'}")
    if not ok2:
        bulgular.append(
            "`kapsam` bloğu YOK. \"468 gerek KAPI-DENETLENMİŞ\" iddiası sayıyla "
            "taşınmıyor → `python3 kapsam-olcum.py --yaz`"
        )
    else:
        tutarsiz = []
        for s, v in blok["siniflar"].items():
            sv = saklanan["siniflar"].get(s)
            if not sv or sv.get("toplam") != v["toplam"] or sv.get("denetlenen") != v["denetlenen"]:
                tutarsiz.append(f"{s}(saklı={sv} · gerçek={v['denetlenen']}/{v['toplam']})")
        if saklanan.get("denetlenenKural") != blok["denetlenenKural"] or \
           saklanan.get("toplamKural") != blok["toplamKural"]:
            tutarsiz.append(
                f"genel(saklı={saklanan.get('denetlenenKural')}/{saklanan.get('toplamKural')} · "
                f"gerçek={blok['denetlenenKural']}/{blok['toplamKural']})"
            )
        if not str(saklanan.get("uyari", "")).strip():
            tutarsiz.append("uyari BOŞ — rapor dili düzeltmesi yazılmamış")
        print(f"İDDİA-3 kapsam bloğu KAYNAKLA tutarlı → {'✓' if not tutarsiz else '✗'}")
        if tutarsiz:
            bulgular.append("`kapsam` bloğu BAYAT/ŞİŞİRİLMİŞ: " + " ; ".join(tutarsiz))

    # ── İDDİA 4 · SINIF-DENGELİ ÖRNEKLEM (her sınıftan ≥ %esik) ──────────────
    print(f"\n{'sınıf':13} {'toplam':>7} {'denetlenen':>11} {'oran':>7} "
          f"{'eşik(%'+str(int(esik*100))+')':>10}  hüküm")
    eksik = []
    for s in sorted(blok["siniflar"]):
        v = blok["siniflar"][s]
        gecti = v["denetlenen"] >= v["esik"]
        if not gecti:
            eksik.append((s, v))
        print(f"{s:13} {v['toplam']:>7} {v['denetlenen']:>11} {v['oran']:>6.1f}% "
              f"{v['esik']:>10}  {'✓' if gecti else '✗ EKSİK'}")
    print(f"\nGENEL kapsam: {blok['denetlenenKural']}/{blok['toplamKural']} = "
          f"%{blok['kapsamOran']} · SIFIR sınıf: {blok['sifirSinifSayisi']} "
          f"({' · '.join(blok['sifirSiniflar']) or 'yok'})")

    if eksik:
        for s, v in eksik:
            bulgular.append(
                f"SINIF EKSİK · {s}: {v['denetlenen']}/{v['toplam']} "
                f"(eşik {v['esik']}, açık {v['esik'] - v['denetlenen']}) "
                f"band {v['band'][0]}…{v['band'][1]}"
            )
    return bulgular


def yaz(kapiYolu, kapiVeri, blok, olcum):
    """Alan EKLER — mevcut alanları yeniden yazmaz.

    Tek istisna `hedef`: adım 1 gereği elle yazılmış sabitten TÜRETİLMİŞ değere
    döner. Eski değer `hedefEski`de saklanır (DÖNÜŞTÜR-SİLME).
    """
    # Bu üç alan KAPININ YÖNETTİĞİ alanlardır; kopya döngüsünde ATLANIR.
    # (Aksi hâlde ikinci `--yaz` koşusunda döngü taze bloğun üstüne SAKLI/BAYAT
    #  bloğu geri yazardı — sessiz bayatlama.)
    YONETILEN = ("hedef", "hedefEski", "hedefKaynak", "kapsam")
    turetilen = olcum["toplamKural"]
    eskiHedef = kapiVeri.get("hedef")
    # İlk türetmede kaybolan sabit saklanır; sonraki koşularda saklanan korunur.
    hedefEski = eskiHedef if (eskiHedef is not None and eskiHedef != turetilen) \
        else kapiVeri.get("hedefEski")

    yeni = {}
    for k, v in kapiVeri.items():
        if k in YONETILEN:
            if k == "hedef":  # yönetilen blok, alanın DURDUĞU yere yazılır
                yeni["hedef"] = turetilen
                if hedefEski is not None:
                    yeni["hedefEski"] = hedefEski
                yeni["hedefKaynak"] = \
                    "anayasa.json > kurallar (len) — kapsam-olcum.py türetir"
                yeni["kapsam"] = blok
            continue
        yeni[k] = v
    if "hedef" not in yeni:  # hedef alanı hiç yoksa da bloğu düşürme
        yeni["hedef"] = turetilen
        yeni["hedefKaynak"] = "anayasa.json > kurallar (len) — kapsam-olcum.py türetir"
        yeni["kapsam"] = blok
    with open(kapiYolu, "w", encoding="utf-8") as f:
        f.write(json.dumps(yeni, indent=1, ensure_ascii=False))
    print(f"YAZILDI · {kapiYolu} → hedef={yeni['hedef']} + kapsam bloğu "
          f"({len(blok['siniflar'])} sınıf)")


def mutasyon(anayasaYolu):
    """Kapının KENDİ mutasyon kanıtı — fikstür üzerinde, gerçek dosyaya DOKUNMAZ.

    Bir kapı kendi kurulumunu ölçmemeli: burada kapı ALT SÜREÇ olarak çağrılır ve
    GERÇEK exit kodu okunur (fonksiyon dönüşü değil) — exit 0 yalanı imkânsız.
    M1 kapının SABİT-KIRMIZI olmadığını kanıtlar; M2..M9 her iddianın kendi
    kusurunu yakaladığını.
    """
    anayasa = yukle(anayasaYolu, "anayasa.json")
    kurallar = anayasa["kurallar"]
    tmp = tempfile.mkdtemp(prefix="kapsam-mut-")
    ben = os.path.abspath(__file__)

    # YEŞİL FİKSTÜR: her sınıftan %12 örneklem (eşik %10 → geçmeli)
    bySinif = {}
    for k in kurallar:
        bySinif.setdefault(k["sinif"], []).append(k["id"])
    sonuclar = []
    for s, ids in bySinif.items():
        for i in ids[: math.ceil(len(ids) * 0.12)]:
            sonuclar.append({"id": i, "hukum": "KAPISIZ", "kanit": "fikstür"})
    taban = {"denetlenen": len(sonuclar), "hedef": 999, "dagilim": {}, "sonuclar": sonuclar}
    yol = os.path.join(tmp, "yesil.json")
    with open(yol, "w", encoding="utf-8") as f:
        json.dump(taban, f, ensure_ascii=False)
    subprocess.run([sys.executable, ben, "--kapi", yol, "--anayasa", anayasaYolu, "--yaz"],
                   capture_output=True)
    yesil = json.load(open(yol, encoding="utf-8"))

    gecti = []

    def kos(ad, veri, bekle, aranan, anaYol=anayasaYolu):
        y = os.path.join(tmp, ad + ".json")
        with open(y, "w", encoding="utf-8") as f:
            json.dump(veri, f, ensure_ascii=False)
        p = subprocess.run([sys.executable, ben, "--kapi", y, "--anayasa", anaYol],
                           capture_output=True, text=True)
        cikti = p.stdout + p.stderr
        ok = p.returncode == bekle and (aranan in cikti)
        print(f"{ad:32} exit={p.returncode} (beklenen {bekle}) "
              f"{'✓' if ok else '✗ ' + repr(aranan) + ' bulunamadı'}")
        gecti.append(ok)

    print("═══ MUTASYON BATARYASI ═══")
    # M1 · SABİT-KIRMIZI DEĞİL — dengeli örneklemde kapı YEŞİL yanar
    kos("M1-yesil-taban", yesil, 0, "YEŞİL")
    # M2 · hedef yeniden elle yazılmış sabit olur
    m = copy.deepcopy(yesil); m["hedef"] = m["denetlenen"]
    kos("M2-hedef-elle-sabit", m, 1, "ELLE YAZILMIŞ SABİT")
    # M3 · kapsam bloğu silinir
    m = copy.deepcopy(yesil); m.pop("kapsam", None)
    kos("M3-kapsam-blogu-yok", m, 1, "`kapsam` bloğu YOK")
    # M4 · blok şişirilir (sonuclar aynı, blok "tam kapsam" iddia eder)
    m = copy.deepcopy(yesil)
    for v in m["kapsam"]["siniflar"].values():
        v["denetlenen"] = v["toplam"]
    m["kapsam"]["denetlenenKural"] = m["kapsam"]["toplamKural"]
    kos("M4-blok-sisirilmis", m, 1, "BAYAT/ŞİŞİRİLMİŞ")
    # M5 · TEK sınıfın damgaları çekilir → o sınıf ADIYLA basılmalı
    m = copy.deepcopy(yesil)
    sil = {k["id"] for k in kurallar if k["sinif"] == "doktrin"}
    m["sonuclar"] = [r for r in m["sonuclar"] if r["id"] not in sil]
    m["kapsam"]["siniflar"]["doktrin"]["denetlenen"] = 0
    m["kapsam"]["denetlenenKural"] = len(m["sonuclar"])
    kos("M5-tek-sinif-cekildi", m, 1, "SINIF EKSİK · doktrin: 0/")
    # M6 · VAKUM: sonuclar boş — all([]) "hepsi tamam" DEMEMELİ
    m = copy.deepcopy(yesil); m["sonuclar"] = []
    kos("M6-vakum-sonuclar-bos", m, 1, "sonuclar BOŞ")
    # M7 · VAKUM: külliyat boş
    bos = os.path.join(tmp, "anayasa-bos.json")
    with open(bos, "w", encoding="utf-8") as f:
        json.dump({"kurallar": []}, f)
    kos("M7-vakum-anayasa-bos", yesil, 1, "kurallar BOŞ", anaYol=bos)
    # M8 · VAKUM: sınıflanamayan damga sessizce DÜŞMEMELİ
    m = copy.deepcopy(yesil)
    m["sonuclar"] = m["sonuclar"] + [{"id": "GEREK-9999", "hukum": "KAPISIZ"}]
    kos("M8-vakum-eslenmeyen-damga", m, 1, "anayasada YOK, sınıflanamıyor")
    # M9 · VAKUM: mükerrer damga sayımı ŞİŞİRMEMELİ
    m = copy.deepcopy(yesil)
    m["sonuclar"] = m["sonuclar"] + [dict(m["sonuclar"][0])]
    kos("M9-vakum-mukerrer-damga", m, 1, "mükerrer damga")

    # M10 · YAZICI TAZELİĞİ: dosyada zaten `kapsam` varken ikinci `--yaz`,
    # taze bloğun üstüne SAKLI bloğu geri yazmamalı (kopya döngüsü hatası).
    m = copy.deepcopy(yesil)
    sil = {k["id"] for k in kurallar if k["sinif"] == "doktrin"}
    m["sonuclar"] = [r for r in m["sonuclar"] if r["id"] not in sil]
    y = os.path.join(tmp, "M10.json")
    with open(y, "w", encoding="utf-8") as f:
        json.dump(m, f, ensure_ascii=False)      # ← saklı blok doktrin>0 diyor
    subprocess.run([sys.executable, ben, "--kapi", y, "--anayasa", anayasaYolu, "--yaz"],
                   capture_output=True)
    sonra = json.load(open(y, encoding="utf-8"))
    taze = sonra["kapsam"]["siniflar"]["doktrin"]["denetlenen"] == 0
    print(f"{'M10-yazici-tazeligi':32} doktrin denetlenen="
          f"{sonra['kapsam']['siniflar']['doktrin']['denetlenen']} (beklenen 0) "
          f"{'✓' if taze else '✗ SAKLI BLOK GERİ YAZILDI'}")
    gecti.append(taze)

    shutil.rmtree(tmp, ignore_errors=True)
    # VAKUM: batarya HİÇ mutasyon koşmadıysa "hepsi geçti" DEMEZ
    if len(gecti) != 10:
        print(f"\nKIRMIZI · batarya {len(gecti)}/10 mutasyon koştu — eksik")
        sys.exit(1)
    print(f"\nMUTASYON: {sum(gecti)}/10 geçti")
    sys.exit(0 if all(gecti) else 1)


def main():
    ap = argparse.ArgumentParser(description="Kapı-denetimi kapsam nöbeti")
    ap.add_argument("--kapi", default=VARSAYILAN_KAPI)
    ap.add_argument("--anayasa", default=VARSAYILAN_ANAYASA)
    ap.add_argument("--esik", type=float, default=VARSAYILAN_ESIK)
    ap.add_argument("--yaz", action="store_true", help="hedef türet + kapsam bloğu yaz")
    ap.add_argument("--mutasyon", action="store_true", help="kapının kendi mutasyon kanıtı")
    a = ap.parse_args()

    if a.mutasyon:
        mutasyon(a.anayasa)

    anayasa = yukle(a.anayasa, "anayasa.json")
    kapiVeri = yukle(a.kapi, "kapi-dogrulama.json")

    olcum, vakum = olc(anayasa, kapiVeri)
    if olcum is None:
        print("═══ KAPSAM NÖBETİ ═══")
        for h in vakum:
            print("  ✗ " + h)
        print("\nKIRMIZI · ölçüm yapılamadı (vakum)")
        sys.exit(1)

    blok = kapsam_blogu(olcum, a.esik)

    if a.yaz:
        yaz(a.kapi, kapiVeri, blok, olcum)
        kapiVeri = yukle(a.kapi, "kapi-dogrulama.json")  # diskten YENİDEN oku

    bulgular = kapi_kos(kapiVeri, olcum, blok, a.esik, a.kapi) + vakum

    if bulgular:
        print("\n── BULGULAR ──")
        for b in bulgular:
            print("  ✗ " + b)
        print(f"\nKIRMIZI · {len(bulgular)} bulgu")
        sys.exit(1)

    print("\nYEŞİL · payda türetilmiş, kapsam bloğu tutarlı, 9 sınıfın hepsi eşik üstü")
    sys.exit(0)


if __name__ == "__main__":
    main()
