#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — YAZI ROLÜ (G7/G10 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader (2026-09-13): *"baştan sonra kopuk bir deneyim veriyor."*

Dört alfabe ölçeğe çekildikten SONRA (yarıçap 21→9 · punto 41→20 · boşluk
64→13 · harf aralığı 20→6) geriye asıl kusur kaldı ve o bir SAYI kusuru
değildi:

    ⚠ Oyunun 5 gerçek yazı ROLÜ var ama mono ailesinde 22 ayrı İMZA vardı.
      Kopukluk "çok imza" değil, imzaların role KARŞILIK GELMEMESİYDİ.
      Oyuncunun gözü "bu şekil şu anlama gelir" diye ÖĞRENEMİYOR.

Süpürge: **440 saha · 135 dosya → 5 rol** (`.rdlYazi(_:)`).

🔴 İLK ÖLÇÜMÜM %20'SİNİ GÖRÜYORDU (kendi nöbetimde bulundu, 2026-09-14):
   iki daraltma 290 sahayı gizlemişti —
     · yalnız `monoOlcekli` arandı → ham `.system(design:.monospaced)`
       yazılışındaki 363 saha görünmedi (o yazılış DAHA YAYGINDI)
     · `.font` ile `.tracking` BİTİŞİK olmalı denildi → arasına
       `.foregroundStyle` giren 263 saha görünmedi
   "elle kurulan 6" bir ölçüm değil ARACIN KAPSAMININ yansımasıydı.
   ⇒ Bu nöbet artık İKİ yazılışı da ve aralarında ≤3 modifier olan
     sahaları da tarar.

═══ YASALAR ════════════════════════════════════════════════════════════════
  R1  ROL SİLİNMEZ. `RDLYaziRolu` beş rolü de taşır (bolum · satir · eylem
      · ad · mantra). Biri sessizce kaybolursa çağıranlar derlenmez ama
      DAHA ÖNCE biri "sadeleştirme" diye rolü ezip hepsini tek reçeteye
      bağlayabilir — o zaman kopukluk geri gelir, kimse görmez.
  R2  KASA ROLE BAĞLIDIR. `.bolum` `.satir` `.eylem` BÜYÜK harfe çevrilir;
      `.ad` ve `.mantra` DOKUNULMAZ (bir ad ve bir vecize CÜMLEDİR).
  R3  KASA YERELE DUYARLI YAPILIR. Bileşende `.uppercased()` GEÇMEZ —
      Türkçe'de `i → I` (noktasız) üretirdi. (hüküm 21.179)
  R4  ELLE KURULAN MONO EYEBROW ARTMAZ. Bileşen dışında kalan mono
      `Text + ağır punto(8-11) + tracking` sahası `MONO_TABAN`ı aşamaz.
      İKİ yazılış da sayılır (`monoOlcekli` ve `.system(design:.monospaced)`)
      ve aralarında ≤3 modifier olabilir.
      ⚠ INTER ailesi bu sayıya GİRMEZ ve bu KASITLIDIR: metinleri ölçüldü
        (`barter.sheet.title` · `clash.lobby.title` · `friends.gift.cta` ·
        `lfa.drop.locked.banner`) — bunlar BAŞLIK ve CTA'dır, eyebrow
        DEĞİL. Mono'ya çevirmek gerçek rolleri yok ederdi.
  R5  GÖSTERİLEN METİN SWIFT'TE BÜYÜTÜLMEZ. `Text(x.uppercased())` sayısı
      `UPPERCASED_TABAN`ı aşamaz. `String.uppercased()` YERELE DUYARSIZDIR:
      Türkçe'de `i → I` (noktasız). "Bildirimler" → "BILDIRIMLER", doğrusu
      "BİLDİRİMLER". Doğru yol `.textCase(.uppercase)`.
      ⚠ MUAF OLANLAR ÖLÇÜLDÜ ve sayıya DAHİLDİR (mandal onları da tutar):
        sembol/para kodu (`symbol` · `side` · `set.rawValue`) ASCII'dir,
        sunucudan gelen ürün adları (`pack.name` · `tier.name`) İngilizce
        veridir — ikisi de Türkçe kuralından etkilenmez. Bir de ANAHTAR
        üreten bir çağrı var (`SideMenuView`: uppercase hâli sözlük
        anahtarıdır) ve o KASITLIDIR, yerele duyarlı yapmak satırı
        çevrilemez kılar.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  `RDLYazi.swift` yoksa ölçülecek bir dil yoktur → kırmızı.
  V2  Hiç `rdlYazi(` çağrısı yoksa süpürge YAPILMAMIŞTIR; "0 elle kurulan"
      o zaman iyi haber değil KÖRLÜKTÜR.
  V3  ÇIPA: `fikstur/YaziRoluFiksturu.swift.ornek` elle kurulmuş bir mono
      eyebrow taşır. Sayımda görünmezse R4 taraması kördür.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Bir rolün DOĞRU seçildiğini söylemez; rol ADLARININ kaynakta yazılı
    olduğunu ve kasanın role bağlı kaldığını sayar. Eşleşmenin kendisi
    `karne/rol-eslesme.txt`te satır satır denetlenebilir (51'i anahtar
    adından okundu, 24'ü puntodan TAHMİN edildi ve öyle işaretlendi).
  · Inter ailesi ölçülmez (yukarıdaki gerekçe).
  · Bitişik OLMAYAN (`.font` ile `.tracking` arasına başka satır giren)
    sahalar sayılmaz — 654 `.tracking` kullanımının tamamı taranmaz.
"""

from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
BILESEN = KAYNAK / "Extensions&Enums/RDLYazi.swift"
CIPA = Path(__file__).resolve().parent / "fikstur/YaziRoluFiksturu.swift.ornek"

# ── ROL KAYDI ─────────────────────────────────────────────────────────────
# İlk beşi 1.3'ün grameri (2026-09-14). Yedi yenisi M1-B1'de (2026-09-21)
# plan §0.3'ün "Rol kuralları" hükmünden doğdu (etiket · rozet · düğme · tuş ·
# kart başlığı · büyük değer · satır metni). Nöbet yeni rolleri KENDİLİĞİNDEN
# kabul etmez — kayıt elle büyür, çünkü R2'nin işi tam da "bir rol sessizce
# kasa değiştirdi mi" sorusudur.
#
# ⚠ SAYI, AD VE VECİZE BÜYÜTÜLMEZ: `.buyukDeger` ve `.satirMetni` dokunulmaz
#   tarafta durur — bir bakiyeyi ya da bir satır cümlesini büyük harfe
#   çevirmek onu bağırtır ve Türkçe'de `i → I` kazası yapar (hüküm 21.179).
# `bilgi` (2026-09-22, denetim #8): ⓘ glifinin rolü — kasasız, aralıksız.
ROLLER = ("bolum", "satir", "eylem", "ad", "mantra",
          "etiket", "rozet", "dugme", "tus",
          "kartBasligi", "buyukDeger", "ekranDegeri", "satirMetni", "bilgi", "istem")
# `ekranDegeri` (M1-E · E-0, DENETIM-M1B #17): büyük değerin 20 px ekran başı kademesi.
# `istem` (2026-09-25, denetim D): uyanış istemi, M0 ölçüsü 12 · 0,3 em · büyük.
BUYUK_ROLLER = ("bolum", "satir", "eylem", "etiket", "rozet", "dugme", "tus", "istem")
# `sonucDegeri` (M1-C4d, 2026-09-25): strike'ın kahraman sayısı — sayı cümle gibi dokunulmazdır.
DOKUNULMAZ_ROLLER = ("ad", "mantra", "kartBasligi", "buyukDeger", "ekranDegeri", "sonucDegeri", "satirMetni", "bilgi")
MONO_TABAN = 0          # ÖLÇÜLDÜ 2026-09-14, GENİŞ süpürgeden SONRA
                        # (dar taramada 6 görünüyordu; gerçek kapsam 365'ti)
UPPERCASED_TABAN = 0    # 2026-09-30 (sk-dil-tarama): 14 → 0. Çıplak `.uppercased()`
                        # kodda kalmadı; her büyütme `buyukHarf(.dil|.kod)` ile
                        # yerelini yazar (`buyuk_harf_yereli_guard`).
                        # Eski not — ÖLÇÜLDÜ 2026-09-14, düzeltmeden SONRA (başta 29):
                        # 15'i eyebrow sahasından söküldü, 3'ü elle düzeltildi
                        # (HeaderView · TopNavigatorBar · DisclaimerModal).
                        # Kalan 14'ün 13'ü ASCII kod ya da sunucudan gelen
                        # İngilizce ürün adı; 1'i (SideMenuView) sözlük
                        # ANAHTARI üretir ve KASITLIDIR.

# İKİ YAZILIŞ + aralarında ≤3 modifier (ilk desen ikisini de kaçırıyordu)
ELLE_MONO = re.compile(
    r"\.font\(\s*\.(?:monoOlcekli\(\s*normalize\((?P<p1>\d+)\)"
    r"[^\n]*?weight:\s*\.(?P<w1>\w+)\s*\)"
    r"|system\(size:\s*normalize\((?P<p2>\d+)\)\s*,[^\n]*?weight:\s*\.(?P<w2>\w+)"
    r"[^\n]*?design:\s*\.monospaced\s*\))\s*\)[ \t]*\n"
    r"(?:[ \t]*\.(?!tracking\()[^\n]*\n){0,3}?"
    r"[ \t]*\.tracking\((?P<tr>-?\d+(?:\.\d+)?)\)")
BUYUTME = re.compile(r"Text\([^\n]*?\.uppercased\(\)")


def suz(t: str) -> str:
    """ÖNCE satır yorumu, SONRA blok (2026-09-13 dersi)."""
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def elle_kurulan(kokler: list[Path]) -> tuple[Counter, list[str], list[str]]:
    imza: Counter = Counter()
    yer: list[str] = []
    buyutme: list[str] = []
    for kk in kokler:
        dosyalar = sorted(kk.rglob("*.swift")) if kk.is_dir() else [kk]
        for p in dosyalar:
            if p.resolve() == BILESEN.resolve():
                continue            # bileşenin KENDİ reçetesi sayılmaz
            try:
                t = suz(p.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            for m in ELLE_MONO.finditer(t):
                punto = int(m.group("p1") or m.group("p2"))
                agirlik = m.group("w1") or m.group("w2")
                if not (8 <= punto <= 11):
                    continue
                if agirlik not in ("black", "bold", "semibold", "heavy"):
                    continue
                imza[(punto, agirlik, float(m.group("tr")))] += 1
                satir = t[:m.start()].count("\n") + 1
                try:
                    ad = p.relative_to(KOK)
                except ValueError:
                    ad = p.name
                yer.append(f"{ad}:{satir}")
            for m in BUYUTME.finditer(t):
                satir = t[:m.start()].count("\n") + 1
                try:
                    ad = p.relative_to(KOK)
                except ValueError:
                    ad = p.name
                buyutme.append(f"{ad}:{satir}")
    return imza, yer, buyutme


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V1 ───────────────────────────────────────────────────────────────
    if not BILESEN.exists():
        print(f"🔴 VAKUM V1 — bileşen YOK: {BILESEN.relative_to(KOK)}")
        print("   Ölçülecek bir dil yok; 'elle kurulan 0' burada iyi haber DEĞİL.")
        return 1
    kaynak = BILESEN.read_text(encoding="utf-8")
    govde = suz(kaynak)

    # ── K1 · BÜYÜK DEĞERİN İKİ KADEMESİ (DENETIM-M1B #17, M1-E · E-0) ────
    # §0.3: "Büyük değer … 18 px kart değeri / 20 px ekran başı". İki kademe
    # de puntosuyla ölçülür; biri kaybolur ya da sayısı kayarsa kırmızı.
    for rol, beklenen in (("buyukDeger", 18), ("ekranDegeri", 20)):
        m = re.search(rf"case \.{rol}: return (\d+)", govde)
        if not m or int(m.group(1)) != beklenen:
            print(f"🔴 K1 · BÜYÜK DEĞER KADEMESİ — `.{rol}` punto "
                  f"{m.group(1) if m else 'YOK'} (beklenen {beklenen}, §0.3)")
            return 1

    # ── V2 ───────────────────────────────────────────────────────────────
    kullanim = 0
    kullanan_dosya = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            t = suz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        n = len(re.findall(r"\.rdlYazi\(", t))
        if n:
            kullanim += n
            kullanan_dosya += 1
    if kullanim == 0:
        print("🔴 VAKUM V2 — hiç `.rdlYazi(` çağrısı YOK; süpürge yapılmamış.")
        return 1

    # ── V3 ───────────────────────────────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa yok: {CIPA}")
        return 1
    c_imza, _, _ = elle_kurulan([CIPA])
    if not c_imza:
        print("🔴 VAKUM V3 — ÇIPADA elle kurulmuş mono eyebrow GÖRÜLMEDİ. R4 taraması kör.")
        return 1

    imza, yer, buyutme = elle_kurulan([KAYNAK])
    elle = sum(imza.values())

    print(f"ⓘ YAZI ROLÜ: `.rdlYazi(` **{kullanim} çağrı · {kullanan_dosya} dosya**")
    print(f"   elle kurulan MONO eyebrow: {elle} (taban {MONO_TABAN}) · "
          f"{len(imza)} imza")
    print(f"   çıpa görüldü: {sorted(c_imza)} ✓")
    print(f"   Swift'te büyütülen metin `Text(x.uppercased())`: {len(buyutme)} "
          f"(taban {UPPERCASED_TABAN})")
    print("   ⚠ INTER ailesi bu sayıya GİRMEZ (başlık/CTA, eyebrow değil)")
    if rapor and imza:
        print("\n   ── elle kalanlar ──")
        for y in yer:
            print(f"   · {y}")

    kirmizi = False

    # ── R1 ───────────────────────────────────────────────────────────────
    eksik = [r for r in ROLLER if not re.search(rf"\bcase {r}\b", govde)]
    if eksik:
        print(f"🔴 R1 ROL SİLİNMİŞ: {' · '.join(eksik)}")
        print("   Rolleri tek reçeteye ezmek kopukluğu geri getirir.")
        kirmizi = True

    # ── R2 ───────────────────────────────────────────────────────────────
    m = re.search(r"var kasa:[^\n]*\n(?P<govde>(?:.*\n)*?\s*\}\s*\n)", govde)
    if not m:
        print("🔴 R2 — `var kasa` bulunamadı; kasa artık role bağlı DEĞİL.")
        kirmizi = True
    else:
        kasa = m.group("govde")
        buyuk_satir = next((s for s in kasa.splitlines() if ".uppercase" in s), "")
        nil_satir = next((s for s in kasa.splitlines()
                          if "return nil" in s), "")
        # `.uppercase` dönen dalda BÜYÜK roller, `nil` dönen dalda
        # DOKUNULMAZ roller olmalı. Dallar `case a, b, c:` biçiminde.
        def dal_rolleri(satirlar: list[str], hedef: str) -> set[str]:
            bulunan: set[str] = set()
            son_case: list[str] = []
            for s in satirlar:
                cm = re.match(r"\s*case\s+(.+?):", s)
                if cm:
                    son_case = re.findall(r"\.(\w+)", cm.group(1))
                if hedef in s and son_case:
                    bulunan |= set(son_case)
            return bulunan

        satirlar = kasa.splitlines()
        buyuk = dal_rolleri(satirlar, ".uppercase")
        dokunulmaz = dal_rolleri(satirlar, "return nil")
        if set(BUYUK_ROLLER) != buyuk:
            print(f"🔴 R2 BÜYÜK-HARF ROLLERİ KAYDI: beklenen {set(BUYUK_ROLLER)} · "
                  f"bulunan {buyuk or 'hiç'}")
            kirmizi = True
        if set(DOKUNULMAZ_ROLLER) != dokunulmaz:
            print(f"🔴 R2 DOKUNULMAZ ROLLER KAYDI: beklenen {set(DOKUNULMAZ_ROLLER)} · "
                  f"bulunan {dokunulmaz or 'hiç'}")
            print("   Bir AD ya da bir VECİZE büyütülürse bağırır ve anlamı bozulur.")
            kirmizi = True
        _ = (buyuk_satir, nil_satir)

    # ── R3 ───────────────────────────────────────────────────────────────
    if ".uppercased(" in govde:
        print("🔴 R3 `.uppercased()` KULLANILMIŞ — yerele duyarlı DEĞİL.")
        print("   Türkçe'de `i → I` (noktasız) üretir: `İSTATİSTİK` değil `ISTATISTIK`.")
        print("   Doğrusu `.textCase(.uppercase)` (hüküm 21.179).")
        kirmizi = True

    # ── R5 ───────────────────────────────────────────────────────────────
    if len(buyutme) > UPPERCASED_TABAN:
        print(f"🔴 R5 SWIFT'TE BÜYÜTME MANDALI KIRILDI: "
              f"{len(buyutme)} > {UPPERCASED_TABAN}")
        print("   `String.uppercased()` yerele duyarsızdır: Türkçe'de i → I")
        print("   (noktasız). Doğrusu `.textCase(.uppercase)`.")
        for y in buyutme[:12]:
            print(f"   · {y}")
        kirmizi = True
    elif len(buyutme) < UPPERCASED_TABAN:
        print(f"🟢 R5 MANDAL SIKILABİLİR: {len(buyutme)} < {UPPERCASED_TABAN}")

    # ── R4 ───────────────────────────────────────────────────────────────
    if elle > MONO_TABAN:
        print(f"🔴 R4 ELLE KURULAN MONO EYEBROW MANDALI KIRILDI: {elle} > {MONO_TABAN}")
        for y in yer[:12]:
            print(f"   · {y}")
        kirmizi = True
    elif elle < MONO_TABAN:
        print(f"🟢 R4 MANDAL SIKILABİLİR: {elle} < {MONO_TABAN}")

    return 1 if kirmizi else 0


sys.exit(main())
