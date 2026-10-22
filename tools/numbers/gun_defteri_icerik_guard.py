#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""GÜN DEFTERİ (THE DAY LEDGER) — içerik nöbeti (2026-09-11 · hat 21.6).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Gün defteri bir SESSİZ KAYBI kapatmak için doğdu: sunucu `tickSeasonXp`
içinde `if (used >= cfg.dailyCap) return;` ile HXP'yi SÖYLEMEDEN düşürüyor.
Bir kaybı kapatmaya gelen yüzeyin kendisi yalan söylerse, kusur ikiye katlanır
— bu nöbet tam olarak bunu imkânsız kılar: defter SUNUCU sayısını okur ya da
o satırı HİÇ basmaz; hiçbir parçası satılmaz; hiçbir sayacı nabız atmaz.

Denetlediği yüzey:
  ContentPacks/gun-defteri/gun-defteri-icerik.json          (iOS tek kaynak)
  ContentPacks/gun-defteri/DayLedger.{en,tr}.strings.pending
  CryptoHighway/Components/DayLedger/DayLedgerReading.swift  (saf çekirdek)
  tools/numbers/gun_defteri_probe.swift                      (çalışan sınav)
  sunucu deposu (AYNA + ROL sorgusu) — bakılmayan yer yeşil sayılmaz

═══ YİRMİ YASA ═════════════════════════════════════════════════════════════
 Y0  VAKUM              kalem/dize/sınav sayımı 0 ise nöbet KIRMIZI. "0/0
                        yeşil" bir başarı değil körlüktür.
 Y1  KANALSIZ İÇERİK    her satır ve her metin, KAPALI kanal kümesinden bir
                        kanal adı taşır. Kanalsız içerik ölü içeriktir.
 Y2  KANAL KANITI CANLI kanal adı sunucuda ROLÜYLE bulunur: tanım sembolü
                        tanım dosyasında, çağrı kalıbı çağrı dosyasında ve
                        mount satırı `app.ts`te SÜTUN 0'da (girintili mount
                        bir `if` bloğunun içindedir ⇒ koşullu ⇒ bayraksız
                        DEĞİL). Varlık sorgusu kördür; rol sorgusu ısırır.
 Y3  KAZANILAN≠SATIN AL. `gorselDil=KAZANIM` ⟺ `token=brandGold`; token
                        Color.swift'te TANIMLI; bu yüzeyde satın alınabilir
                        öge sayısı 0 ⇒ nötr rozet de yok.
 Y4  SATILMAZ           `satis.satilir=false`; fiyat/price/iap/sku/gold_bedeli
                        anahtarı JSON'da doğmaz; çekirdek yasak afordansları
                        REDDEDER.
 Y5  LFA DONUK          `lfa_etkisi` altı alan "yok" + tap_zone "sıfır temas";
                        çekirdek SwiftUI/Timer/LFAStore/gesture İTHAL ETMEZ.
 Y6  SAHTE ACİLİYET YOK oyuncuya görünen metinde geri sayım / "son şans"
                        sözlüğü YASAK. ⚠ "00:00 UTC" İHLAL DEĞİLDİR: mutlak
                        saat bir ROTASYON BEYANIDIR (emsal `daily.ch.rule4`).
 Y7  SAKİNLEŞTİRME YOK  "merak etme / sorun değil / rahat ol" YASAK. Zorluk
                        bir bedel değil bir MÜLKİYET KANITIDIR.
 Y8  SUÇLAMA YOK        kaçırılan gün GÖRÜNÜR ve SUÇLANMAZ.
 Y9  ERTELEME YOK       telafi yolu `null`, parayla/reklamla `false`; streak
                        freeze / telafi jetonu / gün atlama sözlüğü YASAK.
 Y10 DÖRT RİTİM         tam 4 ritim, tam BİRİ dönmez; dönmeyenin saati YOK
                        (`saatSembolu=null`); dönenlerin sembolü SUNUCUDA
                        gerçekten yaşar.
 Y11 SAYAÇ SUNUCUDAN    her satırın kaynağı `src/` ile başlar ve sembolü o
                        dosyada geçer; iOS ucu bu depoda TANIMLI; çekirdekte
                        ELLE YAZILMIŞ TAVAN (50/30/25/10) YOK — defter,
                        düzeltmeye geldiği kusuru tekrar edemez.
 Y12 AYNA               iOS JSON'u sunucu bildiriminin BİREBİR kopyasıdır
                        (ritim · satır · metin · hareket · UX · yasak sözlük ·
                        almadığımız). İki gerçek olmaz.
 Y13 HAREKET KÜNYESİ    her an: durum + Reduce Motion hâli + yaşam döngüsü;
                        CANLI ⇒ RDLMotion token'ı GERÇEKTEN var + kare
                        bütçesi yazılı; PARK ⇒ token null + sebep yazılı;
                        `repeatForever` yok; çekirdekte ham `withAnimation(`
                        yok.
 Y14 DİL PARİTESİ + [K]  EN/TR anahtar kümeleri BİREBİR; [K] satırı iki
                        dosyada AYNI; tekrar eden anahtar yok; çekirdeğin
                        döndürdüğü her `dayLedger.*` anahtarı TANIMLI (ölü
                        anahtar ekrana ham basar); dizede karşılıksız anahtar
                        kalmaz.
 Y15 UX                 hedef alanı ≥44pt; ana yol ≤2 dokunuş; salt-okunur
                        satır düğme TAKLİDİ yapmaz; boş durum metni satın
                        almaya GÖTÜRMEZ.
 Y16 KOTA DÜRÜSTLÜĞÜ    "kota doldu" TESELLİSİ score · P1X · drop üçünü ADIYLA
 Y16b SABİT SAYI/METRİK duyuru cümlesi metrik adını ve sayıyı GÖVDESİNDE
                        taşıyamaz — biçim belirteçleriyle DIŞARIDAN alır
                        sayar ve HXP'nin yarına kaldığını söyler; tavanın
                        OLAY saydığı (puan değil) yazılıdır ve ×2 tavanı
                        oynatmaz.
 Y17 ÖLÜ VARIŞ YOK      bayraklı satır karanlıkta TAMAMEN gizlenir; yüzey
                        çizilmediği sürece çekirdek kendi klasörü DIŞINDAN
                        çağrılmaz.
 Y18 ÇEKİRDEK SINAVI    `xcrun swiftc` ile çekirdek + sınav DERLENİR ve
                        ÇALIŞIR; derlenmeyen çekirdek kanıt değildir.
 Y19 SESSİZ KAYIP ÇAPASI sunucudaki `if (used >= cfg.dailyCap) return;` hâlâ
                        `tickSeasonXp` gövdesinde. Kalkarsa bu içerik yeniden
                        OKUNMALIDIR — defterin varlık sebebi odur.

═══ MUTASYON KANITI ════════════════════════════════════════════════════════
  tools/numbers/gun_defteri_mutasyon.py — her mutasyon KENDİ yasasını kırar,
  KONTROL örnekleri yeşil kalır; yedek DİSKE mutasyondan ÖNCE yazılır.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools/numbers"))

from gun_defteri_ayna_okur import AynaYok, bildirimi_oku, sunucu_koku, yorumlari_sok  # noqa: E402

ICERIK = KOK / "ContentPacks/gun-defteri/gun-defteri-icerik.json"
DIZE_EN = KOK / "ContentPacks/gun-defteri/DayLedger.en.strings.pending"
DIZE_TR = KOK / "ContentPacks/gun-defteri/DayLedger.tr.strings.pending"
CEKIRDEK_DIZIN = KOK / "CryptoHighway/Components/DayLedger"
CEKIRDEK = CEKIRDEK_DIZIN / "DayLedgerReading.swift"
SINAV = KOK / "tools/numbers/gun_defteri_probe.swift"
RENK = KOK / "CryptoHighway/Extensions&Enums/Color.swift"
RDL = KOK / "CryptoHighway/Extensions&Enums/RDLMotion.swift"
KAYNAK_DIZIN = KOK / "CryptoHighway"

hatalar: list[str] = []


def kir(yasa: str, mesaj: str) -> None:
    hatalar.append(f"✕ {yasa}: {mesaj}")


# ═══════════════════════════════════════════════════════════════════════════
# Yardımcılar
# ═══════════════════════════════════════════════════════════════════════════
DIZE_SATIRI = re.compile(r'^\s*(?:/\*\s*\[K\]\s*\*/\s*)?"([^"]+)"\s*=\s*"(.*)";\s*$')
K_ISARETI = re.compile(r'^\s*/\*\s*\[K\]\s*\*/')


def dizeleri_oku(yol: Path) -> tuple[dict[str, str], set[str], list[str]]:
    """(anahtar→değer, [K] anahtarları, ham anahtar listesi) — YORUM DEĞİL, DEĞER okunur."""
    esle: dict[str, str] = {}
    k_blok: set[str] = set()
    sira: list[str] = []
    for satir in yol.read_text(encoding="utf-8").splitlines():
        e = DIZE_SATIRI.match(satir)
        if not e:
            continue
        anahtar, deger = e.group(1), e.group(2)
        esle[anahtar] = deger
        sira.append(anahtar)
        if K_ISARETI.match(satir):
            k_blok.add(anahtar)
    return esle, k_blok, sira


def swift_yorumsuz(yol: Path) -> str:
    return yorumlari_sok(yol.read_text(encoding="utf-8"))


def oyuncuya_gorunen(veri: dict, en: dict[str, str], tr: dict[str, str]) -> list[tuple[str, str]]:
    """Oyuncunun GÖRDÜĞÜ metinlerin tamamı — (kaynak, metin).

    Kapsam DIŞI: `yasak_sozlukler` (yasağın kendisi), `almadigimiz` /
    `reddedilenler` / `niye_var` / `kalan` (bunlar NE ALMADIĞIMIZI anlatır ve
    yasak sözcükleri BİZZAT alıntılar — [[feedback_yorum_kodu_taklit_eder]]).
    """
    cikti: list[tuple[str, str]] = []
    for m in veri["metinler"]:
        cikti.append((f"metin:{m['kimlik']}:EN", m["enMetin"]))
        if m["trMetin"]:
            cikti.append((f"metin:{m['kimlik']}:TR", m["trMetin"]))
    for r in veri["ritimler"]:
        cikti.append((f"ritim:{r['ritim']}:EN", r["enSaat"]))
        cikti.append((f"ritim:{r['ritim']}:TR", r["trSaat"]))
        cikti.append((f"ritim:{r['ritim']}:adEN", r["enAd"]))
        cikti.append((f"ritim:{r['ritim']}:adTR", r["trAd"]))
    for s in veri["satirlar"]:
        cikti.append((f"satir:{s['kimlik']}:EN", s["enAd"]))
        cikti.append((f"satir:{s['kimlik']}:TR", s["trAd"]))
    for d in veri["ios_dizeler"]:
        cikti.append((f"ios:{d['anahtar']}:EN", d["EN"]))
        cikti.append((f"ios:{d['anahtar']}:TR", d["TR"]))
    for anahtar, deger in en.items():
        cikti.append((f"dize-en:{anahtar}", deger))
    for anahtar, deger in tr.items():
        cikti.append((f"dize-tr:{anahtar}", deger))
    return cikti


# Mutlak saat beyanı — yasak DEĞİL. "00:00 UTC" bir rotasyon bildirimidir.
SAAT_MUAFI = re.compile(r"\d{2}:\d{2}\s*UTC")


def sozluk_tara(yasa: str, sozluk: list[str], metinler: list[tuple[str, str]]) -> None:
    for kaynak, metin in metinler:
        kucuk = metin.lower()
        for kelime in sozluk:
            if kelime.lower() in kucuk:
                # Yalnız mutlak saat cümlesi muaf (Y6).
                if yasa.startswith("Y6") and SAAT_MUAFI.search(metin) and kelime.lower() in ("countdown", "geri sayım"):
                    continue
                kir(yasa, f"{kaynak} → yasak sözcük {kelime!r}: {metin[:70]!r}")


# ═══════════════════════════════════════════════════════════════════════════
def main() -> int:
    # ── Dosyalar var mı (VAKUM'un ilk hâli) ────────────────────────────────
    for yol in (ICERIK, DIZE_EN, DIZE_TR, CEKIRDEK, SINAV, RENK, RDL):
        if not yol.is_file():
            print(f"🔴 dosya yok: {yol}")
            return 1

    veri = json.loads(ICERIK.read_text(encoding="utf-8"))
    en, en_k, en_sira = dizeleri_oku(DIZE_EN)
    tr, tr_k, tr_sira = dizeleri_oku(DIZE_TR)
    cekirdek_kod = swift_yorumsuz(CEKIRDEK)

    # ── Y0 VAKUM ───────────────────────────────────────────────────────────
    sayimlar = {
        "satirlar": len(veri.get("satirlar", [])),
        "metinler": len(veri.get("metinler", [])),
        "ritimler": len(veri.get("ritimler", [])),
        "hareket": len(veri.get("hareket", [])),
        "almadigimiz": len(veri.get("almadigimiz", [])),
        "dize-en": len(en),
        "dize-tr": len(tr),
    }
    for ad, n in sayimlar.items():
        if n == 0:
            kir("Y0 VAKUM", f"{ad} sayımı 0 — 'ihlal yok' değil, körlük")
    if sayimlar["satirlar"] < 4:
        kir("Y0 VAKUM", f"defter {sayimlar['satirlar']} satırla doğamaz (dört ritim en az dört satır ister)")

    # ── Y12 AYNA (önce: ayna yoksa geri kalan ölçüm anlamsız) ─────────────
    try:
        ayna = bildirimi_oku()
    except AynaYok as e:
        kir("Y12 AYNA", str(e))
        ayna = None

    if ayna:
        AYNA_ALANLARI = [
            "ritim_adlari",
            "kanallar",
            "kanal_kanitlari",
            "kalici_kanitlari",
            "sessiz_kayip",
            "tavan_neyi_sayar",
            "erteleme",
            "satis",
            "kacirilan_gun",
            "ux",
            "almadigimiz",
            "yasak_sozlukler",
            "kazanim_tokenlari",
            "satin_alim_tokenlari",
        ]
        for alan in AYNA_ALANLARI:
            if veri.get(alan) != ayna.get(alan):
                kir("Y12 AYNA", f"`{alan}` sunucu bildirimiyle AYRIŞMIŞ — iki gerçek olamaz")
        # Liste kalemleri: aynadaki alanlar birebir; iOS ekleri (anahtar/ios_*) hariç.
        for ad, ekler in (
            ("ritimler", {"anahtar_saat", "anahtar_baslik", "satis"}),
            ("satirlar", {"anahtar", "ios_sembol", "ios_dosya", "ios_durum", "ios_uc", "satis"}),
            ("metinler", {"anahtar", "K_BLOK", "satis"}),
            ("hareket", {"ios_olcum", "ios_dosya", "surekli_maliyet_ms"}),
        ):
            sunucu = ayna[ad]
            ios = veri.get(ad, [])
            if len(sunucu) != len(ios):
                kir("Y12 AYNA", f"{ad}: sunucuda {len(sunucu)}, iOS'ta {len(ios)} kalem")
                continue
            for s, i in zip(sunucu, ios):
                sade = {k: v for k, v in i.items() if k not in ekler}
                if sade != s:
                    kimlik = i.get("kimlik") or i.get("ritim") or "?"
                    fark = [k for k in set(sade) | set(s) if sade.get(k) != s.get(k)]
                    kir("Y12 AYNA", f"{ad}/{kimlik}: ayrışan alan(lar) {sorted(fark)}")

    # ── Y1 KANALSIZ İÇERİK YOK ─────────────────────────────────────────────
    kanallar = set(veri["kanallar"])
    if not kanallar:
        kir("Y1 KANALSIZ İÇERİK", "kanal kümesi boş")
    for s in veri["satirlar"]:
        if s.get("kanal") not in kanallar:
            kir("Y1 KANALSIZ İÇERİK", f"satır {s['kimlik']} kanalsız/kapalı-küme dışı: {s.get('kanal')!r}")
    for m in veri["metinler"]:
        if m.get("kanal") not in kanallar:
            kir("Y1 KANALSIZ İÇERİK", f"metin {m['kimlik']} kanalsız: {m.get('kanal')!r}")

    # ── Y2 KANAL KANITI CANLI (ROL sorgusu) ────────────────────────────────
    try:
        skok = sunucu_koku()
    except AynaYok as e:
        kir("Y2 KANAL KANITI", str(e))
        skok = None

    if skok:
        app_ts = (skok / "src/app.ts").read_text(encoding="utf-8").splitlines()
        kanitli = set()
        for k in veri["kanal_kanitlari"]:
            kanitli.add(k["kanal"])
            tanim = skok / k["tanimDosyasi"]
            cagri = skok / k["cagriDosyasi"]
            if not tanim.is_file():
                kir("Y2 KANAL KANITI", f"{k['kanal']}: tanım dosyası yok ({k['tanimDosyasi']})")
            elif k["tanimSembolu"] not in tanim.read_text(encoding="utf-8"):
                kir("Y2 KANAL KANITI", f"{k['kanal']}: tanım sembolü YOK ({k['tanimSembolu']})")
            if not cagri.is_file():
                kir("Y2 KANAL KANITI", f"{k['kanal']}: çağrı dosyası yok ({k['cagriDosyasi']})")
            elif k["cagriKalibi"] not in cagri.read_text(encoding="utf-8"):
                kir("Y2 KANAL KANITI", f"{k['kanal']}: ÇAĞRI kalıbı YOK ({k['cagriKalibi']}) — varlık ≠ rol")
            # mount SÜTUN 0'da mı: girintili mount bir koşulun içindedir.
            #
            # ⚠ Satır sonu yorumu SÖKÜLÜR: `app.use('/season', seasonRouter);
            #   // FAZ-3 …` kodu koşulsuzdur, yorumu değil KODU ölçüyoruz.
            #   İlk hâl yorumu da eşleştirmeye çalıştı ve CANLI bir mount'u
            #   "hiç yok" diye kırmızı yaktı — yorum kodu taklit eder.
            def kod_kismi(satir: str) -> str:
                return re.sub(r"\s*//.*$", "", satir).rstrip()

            sutun0 = any(kod_kismi(s) == k["mountSatiri"] and not s[:1].isspace() for s in app_ts)
            if not sutun0:
                girintili = any(kod_kismi(s).strip() == k["mountSatiri"] for s in app_ts)
                kir(
                    "Y2 KANAL KANITI",
                    f"{k['kanal']}: mount satırı sütun 0'da DEĞİL"
                    + (" (girintili ⇒ koşul içinde)" if girintili else " (hiç yok)"),
                )
        kullanilan = {s["kanal"] for s in veri["satirlar"]} | {m["kanal"] for m in veri["metinler"]}
        for k in sorted(kullanilan - kanitli - {"ETKINLIK"}):
            kir("Y2 KANAL KANITI", f"{k}: kullanılıyor ama KANITI YOK (kanal_kanitlari'nda satırı yok)")

    # ── Y3 KAZANILAN ≠ SATIN ALINAN ────────────────────────────────────────
    renk_kod = RENK.read_text(encoding="utf-8")
    kazanim_tokenlari = set(veri["kazanim_tokenlari"])
    notr = set(veri["token_aynasi"]["notr_ios"])
    for kalem in list(veri["satirlar"]) + list(veri["metinler"]):
        kimlik = kalem.get("kimlik", "?")
        if kalem.get("gorselDil") == "KAZANIM":
            if kalem.get("token") not in kazanim_tokenlari:
                kir("Y3 KAZANILAN≠SATIN ALINAN", f"{kimlik}: KAZANIM ama token {kalem.get('token')!r}")
            if kalem.get("token") in notr:
                kir("Y3 KAZANILAN≠SATIN ALINAN", f"{kimlik}: kazanıma NÖTR token verilmiş")
        elif kalem.get("token") in kazanim_tokenlari:
            kir("Y3 KAZANILAN≠SATIN ALINAN", f"{kimlik}: satın alınana KAZANIM token'ı verilmiş")
    # Token iki yerden doğabilir: Color.swift sabiti YA DA varlık kataloğu
    # (`color-text-muted-dark2.colorset` → `colorTextMutedDark2`). İlk hâl
    # yalnız ilkine baktı ve CANLI iki token'ı "tanımsız" ilan etti —
    # yokluk iddiası KAPSAM ister.
    def _kamel(ad: str) -> str:
        parcalar = ad.split("-")
        return parcalar[0] + "".join(p[:1].upper() + p[1:] for p in parcalar[1:])

    katalog = KOK / "CryptoHighway/Assets.xcassets/Colors"
    varlik_tokenlari = {_kamel(p.name[: -len(".colorset")]) for p in katalog.glob("*.colorset")}
    # M1-B1 (2026-09-21): token'lar tema-indeksli olunca şekil `static let`ten
    # `static var …{ TemaYonetici.palet.<rol> }`e döndü ve bu satır körleşti.
    # Şekil bilgisi artık `tools/ortak/rdl_tokenlari.py`de TEK yerde.
    sys.path.insert(0, str(KOK / "tools" / "ortak"))
    from rdl_tokenlari import tanimli_mi          # noqa: E402
    for t in kazanim_tokenlari | notr:
        if not tanimli_mi(t, renk_kod) and t not in varlik_tokenlari:
            kir("Y3 KAZANILAN≠SATIN ALINAN", f"token ne Color.swift'te ne varlık kataloğunda TANIMLI: {t}")
    if veri["ux"]["satinAlinabilirOgeSayisi"] != 0:
        kir("Y3 KAZANILAN≠SATIN ALINAN", "bu yüzeyde satın alınabilir öge doğmuş")

    # ── Y4 SATILMAZ ────────────────────────────────────────────────────────
    if veri["satis"].get("satilir") is not False:
        kir("Y4 SATILMAZ", "satis.satilir false değil")
    ham_json = ICERIK.read_text(encoding="utf-8")
    for yasak_anahtar in ('"price"', '"fiyat"', '"iap"', '"sku"', '"gold_bedeli"', '"productId"'):
        if yasak_anahtar in ham_json:
            kir("Y4 SATILMAZ", f"JSON'da para anahtarı doğmuş: {yasak_anahtar}")
    for afordans in veri["satis"]["yasakAfordanslar"]:
        if afordans not in cekirdek_kod:
            kir("Y4 SATILMAZ", f"çekirdek yasak afordansı tanımıyor (reddedemez): {afordans}")

    # ── Y5 LFA DONUK ───────────────────────────────────────────────────────
    for alan in ("combo", "drop", "tier", "siralama", "quantum", "pasif"):
        if veri["lfa_etkisi"].get(alan) != "yok":
            kir("Y5 LFA DONUK", f"lfa_etkisi.{alan} != 'yok'")
    if veri["lfa_etkisi"].get("tap_zone") != "sıfır temas":
        kir("Y5 LFA DONUK", "tap_zone 'sıfır temas' değil")
    for yasak in ("import SwiftUI", "import UIKit", "LFAStore", "Timer", "DispatchQueue", "Gesture", "TimelineView"):
        if yasak in cekirdek_kod:
            kir("Y5 LFA DONUK", f"çekirdek saf değil: {yasak}")

    # ── Y6/Y7/Y8/Y9 YASAK SÖZLÜKLER ────────────────────────────────────────
    gorunen = oyuncuya_gorunen(veri, en, tr)
    sozluk_tara("Y6 SAHTE ACİLİYET", veri["yasak_sozlukler"]["aciliyet"], gorunen)
    sozluk_tara("Y7 SAKİNLEŞTİRME", veri["yasak_sozlukler"]["sakinlestirme"], gorunen)
    sozluk_tara("Y9 ERTELEME", veri["yasak_sozlukler"]["erteleme"], gorunen)
    sozluk_tara("Y8 SUÇLAMA", veri["yasak_sozlukler"]["suclama"], gorunen)
    if veri["kacirilan_gun"].get("gorunur") is not True:
        kir("Y8 SUÇLAMA", "kaçırılan gün GÖRÜNMÜYOR — defter olanı yazar")
    if veri["kacirilan_gun"].get("suclama") is not False:
        kir("Y8 SUÇLAMA", "kaçırılan güne suçlama iliştirilmiş")
    if "takvimSuclamasi: Bool = false" not in cekirdek_kod:
        kir("Y8 SUÇLAMA", "çekirdek suçlama kapısını kaybetmiş (takvimSuclamasi)")
    if veri["erteleme"].get("telafiYolu") is not None:
        kir("Y9 ERTELEME", "telafi yolu doğmuş — kota bittiğinde tek yol yarındır")
    for alan in ("parayla", "reklamla"):
        if veri["erteleme"].get(alan) is not False:
            kir("Y9 ERTELEME", f"kota {alan} yenilenebilir görünüyor")

    # ── Y10 DÖRT RİTİM · TEK DÖNMEYEN ──────────────────────────────────────
    ritimler = veri["ritimler"]
    if len(ritimler) != 4:
        kir("Y10 DÖRT RİTİM", f"{len(ritimler)} ritim var (4 olmalı)")
    donmeyen = [r for r in ritimler if not r["doner"]]
    if len(donmeyen) != 1:
        kir("Y10 DÖRT RİTİM", f"dönmeyen katman sayısı {len(donmeyen)} (tam 1 olmalı)")
    for r in ritimler:
        if r["doner"]:
            if not r["saatSembolu"]:
                kir("Y10 DÖRT RİTİM", f"{r['ritim']}: dönen ritmin saati adsız")
            elif skok:
                dosya = skok / (r["saatDosyasi"] or "")
                if not dosya.is_file() or r["saatSembolu"] not in dosya.read_text(encoding="utf-8"):
                    kir("Y10 DÖRT RİTİM", f"{r['ritim']}: saat sembolü sunucuda YOK ({r['saatSembolu']})")
        else:
            if r["saatSembolu"] is not None or r["saatDosyasi"] is not None:
                kir("Y10 DÖRT RİTİM", f"{r['ritim']}: dönmeyen katmana saat verilmiş")
    if "case kalici" not in cekirdek_kod or "doner: Bool { self != .kalici }" not in cekirdek_kod:
        kir("Y10 DÖRT RİTİM", "çekirdek dönmeyen katmanı kaybetmiş")

    # ── Y11 SAYAÇ SUNUCUDAN ────────────────────────────────────────────────
    for s in veri["satirlar"]:
        if not s["kaynakDosyasi"].startswith("src/"):
            kir("Y11 SAYAÇ SUNUCUDAN", f"{s['kimlik']}: kaynak sunucu değil ({s['kaynakDosyasi']})")
        elif skok:
            d = skok / s["kaynakDosyasi"]
            if not d.is_file() or s["kaynakSembolu"] not in d.read_text(encoding="utf-8"):
                kir("Y11 SAYAÇ SUNUCUDAN", f"{s['kimlik']}: kaynak sembolü sunucuda YOK ({s['kaynakSembolu']})")
        ios_dosya = KOK / s["ios_dosya"]
        if not ios_dosya.is_file():
            kir("Y11 SAYAÇ SUNUCUDAN", f"{s['kimlik']}: iOS ucu yok ({s['ios_dosya']})")
        else:
            govde_ios = ios_dosya.read_text(encoding="utf-8")
            # `Tip.alan` biçimi: iki parça da AYRI AYRI aranır — Swift'te tip
            # ve alanı yan yana yazılmaz, bu yüzden düz metin araması CANLI
            # bir ucu "tanımsız" ilan ederdi.
            for parca in s["ios_sembol"].split("."):
                if parca not in govde_ios:
                    kir(
                        "Y11 SAYAÇ SUNUCUDAN",
                        f"{s['kimlik']}: iOS sembolünün parçası TANIMLI DEĞİL ({parca} ∈ {s['ios_sembol']})",
                    )
    for tavan in ("50", "30", "25", "10"):
        if re.search(rf"\b{tavan}\b", cekirdek_kod):
            kir(
                "Y11 SAYAÇ SUNUCUDAN",
                f"çekirdekte elle yazılmış tavan literali {tavan} — ikiz tablo geri geliyor",
            )

    # ── Y13 HAREKET KÜNYESİ ────────────────────────────────────────────────
    rdl_kod = RDL.read_text(encoding="utf-8")
    ceremony = 0
    for h in veri["hareket"]:
        for alan in ("reduceMotion", "yasamDongusu"):
            if not h.get(alan):
                kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: {alan} yazılmamış")
        if h["repeatForever"]:
            kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: repeatForever bu yüzeyde YASAK")
        if h["durum"] == "CANLI":
            token = h.get("rdlToken") or ""
            if not token.startswith("RDLMotion."):
                kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: CANLI ama RDL token'ı yok ({token!r})")
            elif f"static let {token.split('.')[-1]}" not in rdl_kod:
                kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: RDLMotion'da böyle bir token YOK ({token})")
            if not h.get("kareButcesi"):
                kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: CANLI ama kare bütçesi yazılmamış")
            if token.endswith("ceremony"):
                ceremony += 1
        elif h["durum"] == "PARK":
            if h.get("rdlToken") is not None:
                kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: PARK ama token taşıyor")
            if not h.get("parkSebebi"):
                kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: PARK ama sebebi YAZILMAMIŞ")
        else:
            kir("Y13 HAREKET KÜNYESİ", f"{h['kimlik']}: bilinmeyen durum {h['durum']!r}")
    if ceremony > 1:
        kir("Y13 HAREKET KÜNYESİ", f"tek yüzeyde {ceremony} ceremony — tören enflasyonu")
    if "withAnimation(" in cekirdek_kod:
        kir("Y13 HAREKET KÜNYESİ", "çekirdekte ham withAnimation( — Reduce Motion kapısını atlar")
    if "repeatForever" in cekirdek_kod:
        kir("Y13 HAREKET KÜNYESİ", "çekirdekte repeatForever")
    # Kare bütçesi KODLA çivili mi (proza yetmez):
    if "varisTavaniSn: Double = 0.21" not in cekirdek_kod:
        kir("Y13 HAREKET KÜNYESİ", "çekirdek varış tavanını (0.21 sn) kaybetmiş")
    if "if reduceMotion { return 0 }" not in cekirdek_kod:
        kir("Y13 HAREKET KÜNYESİ", "çekirdek Reduce Motion dalını kaybetmiş")

    # ── Y14 DİL PARİTESİ + [K] MÜHRÜ ───────────────────────────────────────
    if set(en) != set(tr):
        eksik_tr = sorted(set(en) - set(tr))
        eksik_en = sorted(set(tr) - set(en))
        kir("Y14 DİL PARİTESİ", f"anahtar kümeleri ayrışmış · TR'de yok: {eksik_tr[:4]} · EN'de yok: {eksik_en[:4]}")
    for ad, sira in (("EN", en_sira), ("TR", tr_sira)):
        tekrar = {a for a in sira if sira.count(a) > 1}
        if tekrar:
            kir("Y14 DİL PARİTESİ", f"{ad} dosyasında TEKRAR EDEN anahtar: {sorted(tekrar)[:4]}")
    if en_k != tr_k:
        kir("Y14 DİL PARİTESİ", f"[K] mührü ayrışmış: EN {sorted(en_k)} · TR {sorted(tr_k)}")
    for anahtar in en_k & tr_k:
        if en.get(anahtar) != tr.get(anahtar):
            kir("Y14 DİL PARİTESİ", f"[K] satırı ÇEVRİLMİŞ: {anahtar}")
    json_anahtarlari = (
        {s["anahtar"] for s in veri["satirlar"]}
        | {m["anahtar"] for m in veri["metinler"]}
        | {r["anahtar_saat"] for r in veri["ritimler"]}
        | {r["anahtar_baslik"] for r in veri["ritimler"]}
        | {d["anahtar"] for d in veri["ios_dizeler"]}
    )
    for anahtar in sorted(json_anahtarlari - set(en)):
        kir("Y14 DİL PARİTESİ", f"JSON anahtarı dizede YOK: {anahtar}")
    for anahtar in sorted(set(en) - json_anahtarlari):
        kir("Y14 DİL PARİTESİ", f"dizede ÖKSÜZ anahtar (JSON'da karşılığı yok): {anahtar}")
    cekirdek_anahtarlari = set(re.findall(r'"(dayLedger\.[A-Za-z0-9_.]+)"', cekirdek_kod))
    if not cekirdek_anahtarlari:
        kir("Y0 VAKUM", "çekirdek hiç dize anahtarı döndürmüyor — sözleşme boş")
    for anahtar in sorted(cekirdek_anahtarlari - set(en)):
        kir("Y14 DİL PARİTESİ", f"çekirdeğin döndürdüğü anahtar TANIMSIZ (ekrana ham basar): {anahtar}")

    # ── Y15 UX ─────────────────────────────────────────────────────────────
    ux = veri["ux"]
    if ux["minHedefPt"] < 44:
        kir("Y15 UX", f"hedef alanı {ux['minHedefPt']}pt < 44pt")
    if ux["dokunusSayisi"] > 2:
        kir("Y15 UX", f"ana yol {ux['dokunusSayisi']} dokunuş (≤2 olmalı)")
    if ux["saltOkunurDugmeTaklidiYapar"] is not False:
        kir("Y15 UX", "salt-okunur satır düğme taklidi yapıyor")
    izinli = set(veri["satis"]["gercekAfordanslar"])
    if not set(ux["dugmeSayanlar"]).issubset(izinli):
        kir("Y15 UX", f"düğme sayılanlar gerçek afordans listesinde değil: {ux['dugmeSayanlar']}")
    bos = next((m for m in veri["metinler"] if m["kimlik"] == "bos-durum"), None)
    if bos is None:
        kir("Y15 UX", "boş durum metni YOK")
    else:
        for satis_dili in ("buy", "satın al", "upgrade", "unlock", "subscribe", "premium"):
            if satis_dili in bos["enMetin"].lower() or satis_dili in (bos["trMetin"] or "").lower():
                kir("Y15 UX", f"boş durum satışa götürüyor: {satis_dili!r}")

    # ── Y16 KOTA DÜRÜSTLÜĞÜ ────────────────────────────────────────────────
    # Cümle İKİYE ayrıldı (2026-09-12): duyuru ile teselli AYRI kapsamlarda.
    #   `kota-doldu`      → dolan satırı ADIYLA anar, KENDİ sayılarını taşır
    #   `kota-doldu-hxp`  → sessiz kaybın tesellisi; YALNIZ HXP satırı için
    # Teselli `gun.zincir` (günlük görev zinciri) için YANLIŞTIR — o bir HXP
    # kotası değildir. Tek cümlede tutmak, doğru anda basılan yanlış bir
    # cümle üretiyordu.
    kota = next((m for m in veri["metinler"] if m["kimlik"] == "kota-doldu"), None)
    teselli = next((m for m in veri["metinler"] if m["kimlik"] == "kota-doldu-hxp"), None)
    if kota is None:
        kir("Y16 KOTA DÜRÜSTLÜĞÜ", "'kota doldu' metni YOK — sessiz kayıp söze dökülmemiş")
    if teselli is None:
        kir("Y16 KOTA DÜRÜSTLÜĞÜ", "'kota doldu · HXP tesellisi' metni YOK — sessiz kayıp söze dökülmemiş")
    else:
        for kelime in veri["sessiz_kayip"]["etkilenmeyenler"]:
            if kelime.lower() not in teselli["enMetin"].lower():
                kir("Y16 KOTA DÜRÜSTLÜĞÜ", f"EN tesellisi etkilenmeyeni ADIYLA saymıyor: {kelime}")
        # Birleşim 1022: Server 318 TR adları ayrı listede (`etkilenmeyenlerTr`: skor · $ · düşüş).
        for kelime in veri["sessiz_kayip"].get("etkilenmeyenlerTr", veri["sessiz_kayip"]["etkilenmeyenler"]):
            if kelime.lower() not in (teselli["trMetin"] or "").lower():
                kir("Y16 KOTA DÜRÜSTLÜĞÜ", f"TR tesellisi etkilenmeyeni ADIYLA saymıyor: {kelime}")
        if veri["sessiz_kayip"]["kaybolan"].lower() not in teselli["enMetin"].lower():
            kir("Y16 KOTA DÜRÜSTLÜĞÜ", "ne bekleyeceği (HXP) yazılmamış")

    # ── Y16b · SABİT SAYI / SABİT METRİK YASAĞI ────────────────────────────
    # 🔴 2026-09-12 ölçümü: duyuru cümlesi metriğin ADINI ("OMEGATSU") ve
    #   sayılarını ("50 of 50") GÖVDESİNDE taşıyordu ama basılma koşulu
    #   "HERHANGİ bir kota doldu" idi. Karede dolan satır `Daily login 1/1`di
    #   ve ekran iki satır yukarıdaki kendi sayısını yalanlıyordu.
    #   ⇒ Cümle satırı ve sayıları DIŞARIDAN almak ZORUNDA.
    if kota is not None:
        for dil, metin in (("EN", kota["enMetin"]), ("TR", kota["trMetin"] or "")):
            if "%1$@" not in metin:
                kir("Y16b SABİT METRİK", f"{dil} duyurusu dolan satırı DIŞARIDAN almıyor (%1$@ yok)")
            if "%2$d" not in metin or "%3$d" not in metin:
                kir("Y16b SABİT SAYI", f"{dil} duyurusu sayıları DIŞARIDAN almıyor (%2$d/%3$d yok)")
            for basamak in ("50", "80", "30", "25"):
                govde = metin.replace("%1$@", "").replace("%2$d", "").replace("%3$d", "")
                if basamak in govde:
                    kir("Y16b SABİT SAYI",
                        f"{dil} duyurusu gövdesinde SABİT sayı taşıyor: {basamak}")
        # Çekirdek yasası: teselli KAPSAMI ölçülüyor mu.
        if "hxpTesellisiGerekliMi" not in cekirdek_kod:
            kir("Y16b KAPSAM", "çekirdek HXP teselli kapısını taşımıyor — teselli her satırda basılır")
    tavan = veri["tavan_neyi_sayar"]
    if tavan.get("sayilan") != "olay" or tavan.get("tavanDegisirMi") is not False:
        kir("Y16 KOTA DÜRÜSTLÜĞÜ", "tavanın OLAY saydığı / ×2'de oynamadığı bildirimi bozulmuş")
    if "tavanDegisirMi(carpanAktif: Bool) -> Bool { false }" not in cekirdek_kod:
        kir("Y16 KOTA DÜRÜSTLÜĞÜ", "çekirdek ×2 kapısını kaybetmiş (tavan oynayabilir görünüyor)")

    # ── Y17 ÖLÜ VARIŞ YOK ──────────────────────────────────────────────────
    for s in veri["satirlar"]:
        if s["bayraklar"] and s["karanliktaGizlenir"] is not True:
            kir("Y17 ÖLÜ VARIŞ", f"{s['kimlik']}: bayraklı satır karanlıkta gizlenmiyor")
        if not s["bayraklar"] and s["karanliktaGizlenir"] is True:
            kir("Y17 ÖLÜ VARIŞ", f"{s['kimlik']}: bayraksız satır 'karanlıkta gizlenir' demiş")
    tipler = ("DayLedgerReading", "DayLedgerRitim", "DayLedgerKota", "DayLedgerSatir", "DayLedgerOkuma")
    disarida: list[str] = []
    for yol in KAYNAK_DIZIN.rglob("*.swift"):
        if CEKIRDEK_DIZIN in yol.parents or yol == CEKIRDEK:
            continue
        govde = yol.read_text(encoding="utf-8", errors="ignore")
        if any(t in govde for t in tipler):
            disarida.append(str(yol.relative_to(KOK)))
    if disarida:
        kir("Y17 ÖLÜ VARIŞ", f"yüzey yokken çekirdek dışarıdan çağrılmış: {disarida[:3]}")

    # ── Y18 ÇEKİRDEK SINAVI (derle + koş) ──────────────────────────────────
    swiftc = shutil.which("swiftc") or "/usr/bin/xcrun"
    with tempfile.TemporaryDirectory() as gecici:
        g = Path(gecici)
        shutil.copy(CEKIRDEK, g / CEKIRDEK.name)
        shutil.copy(SINAV, g / "main.swift")  # üst-seviye ifade YALNIZ main.swift'te serbest
        ikili = g / "sinav"
        komut = (
            [swiftc, "swiftc"] if swiftc.endswith("xcrun") else [swiftc]
        ) + ["-O", str(g / "main.swift"), str(g / CEKIRDEK.name), "-o", str(ikili)]
        try:
            derleme = subprocess.run(komut, capture_output=True, text=True, timeout=300)
        except Exception as e:  # noqa: BLE001
            kir("Y18 ÇEKİRDEK SINAVI", f"derleyici çalıştırılamadı: {e}")
            derleme = None
        if derleme is not None:
            if derleme.returncode != 0:
                ilk = [s for s in derleme.stderr.splitlines() if "error:" in s][:3]
                kir("Y18 ÇEKİRDEK SINAVI", f"DERLENMEDİ — kanıt değil. {ilk}")
            else:
                kosum = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=120)
                if kosum.returncode != 0:
                    dusen = [s.strip() for s in kosum.stdout.splitlines() if "✕" in s][:4]
                    kir("Y18 ÇEKİRDEK SINAVI", f"sınav KIRMIZI: {dusen}")
                elif "KIRMIZI YOK" not in kosum.stdout:
                    kir("Y18 ÇEKİRDEK SINAVI", "sınav çıktısı hüküm basmıyor (vakum)")

    # ── Y19 SESSİZ KAYIP ÇAPASI ────────────────────────────────────────────
    if skok:
        sk = veri["sessiz_kayip"]
        dosya = skok / sk["dosya"]
        if not dosya.is_file():
            kir("Y19 SESSİZ KAYIP", f"çapa dosyası yok: {sk['dosya']}")
        else:
            govde = dosya.read_text(encoding="utf-8")
            if sk["kalip"] not in govde:
                kir(
                    "Y19 SESSİZ KAYIP",
                    f"çapa kalıbı YOK ({sk['kalip']}) — kayıp kapandıysa bu içerik YENİDEN OKUNMALI",
                )
            if f"{sk['fonksiyon']}" not in govde:
                kir("Y19 SESSİZ KAYIP", f"çapa fonksiyonu YOK: {sk['fonksiyon']}")

    # ── Hüküm ──────────────────────────────────────────────────────────────
    if hatalar:
        print(f"🔴 GÜN DEFTERİ NÖBETİ: {len(hatalar)} ihlal")
        for h in hatalar[:40]:
            print(f"   {h}")
        if len(hatalar) > 40:
            print(f"   … +{len(hatalar) - 40} ihlal daha")
        return 1

    print(
        "✅ GÜN DEFTERİ: 20 yasa yeşil · "
        f"{sayimlar['satirlar']} satır · {sayimlar['metinler']} metin · "
        f"{sayimlar['ritimler']} ritim (1 dönmeyen) · {sayimlar['hareket']} hareket · "
        f"{sayimlar['dize-en']}/{sayimlar['dize-tr']} dize · çekirdek derlendi ve koştu"
    )
    return 0


sys.exit(main())
