#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
GOLD HARCAMASININ İKİ UCU — ÖNCE ONAY, SONRA MAKBUZ (2026-09-09)

═══ KUSUR (ölçüldü, iddia değil) ══════════════════════════════════════════════
Uygulamada 22 `.confirmationDialog`/`.alert` yeri var. İki GOLD yüzeyinde
(vitrin slotu · isim rengi) SIFIRDI: ikisi de TEK DOKUNUŞTA ağ çağrısı
yapıyordu.

  · `ShowcaseManagement.slotSatinAlmaSeridi` → `hapticFeedback(); buySlot()`
  · `NameColorSheet` renk dairesi           → `hapticFeedback(); buyNameColor(...)`

Fiyat ikisinde de ekrandaydı — eksik olan ONAY ADIMI ve BAKİYE'ydi
(hiçbiri oyuncunun kendi Gold'unu göstermiyordu). Ve harcamanın öteki ucu
da sessizdi: sunucu makbuzu `CosmeticPurchaseResult.spentGold` gönderiyor,
istemci `lastPurchase`a İKİ yerde YAZIYOR ve SIFIR yerde OKUYORDU — alanın
kendi yorumu "kutlama/toast tetiklemek için" diyordu ama tetiklediği bir şey
yoktu ([[feedback_var_olmak_anlamli_degil]]).

⇒ Oyuncu ÖNCE onaysız ödüyor, SONRA makbuzsuz kalıyordu.

═══ KAPSAM TÜRETİLİR, ELLE YAZILMAZ ═══════════════════════════════════════════
🔴 Harcayan çağrıların listesi bu dosyada YAZILI DEĞİL. Nöbet önce
`CosmeticViewModel`i okuyup "gövdesinde `CosmeticService.shared.buy…`
çağıran fonksiyonlar" kümesini ÇIKARIR, sonra o adların TÜM uygulamadaki
çağrı yerlerini bulur. Yarın üçüncü bir Gold sink eklenirse nöbet onu
kendiliğinden kapsar — elle yazılan bir liste ilk yeni sink'te sessizce
ayrışırdı ([[feedback_hatirlamak_mekanizma_degil]]).

═══ "İÇİNDE Mİ" SORUSU METİNLE DEĞİL, PARANTEZLE ══════════════════════════════
*"Dosyada `confirmationDialog` geçiyor mu"* SÜS bir sorudur
([[feedback_varlik_sorgusu_kordur]]): aynı dosyada BAŞKA bir diyalog
olabilir ve harcama yine tek dokunuşta durur. Nöbet bu yüzden her
`.confirmationDialog(` / `.alert(` için parantez ve süslü parantez
eşleştirip EYLEM GÖVDESİNİN aralığını çıkarır; harcama çağrısının
KONUMU o aralıkların içinde değilse KIRMIZI.

═══ YASALAR ═══════════════════════════════════════════════════════════════════
  Y1  ONAY: türetilmiş her harcama çağrısı bir onay gövdesinin İÇİNDE.
  Y2  BAKİYE: harcayan her ekran oyuncunun Gold'unu okur; `cosmetic.balance`
      EN+TR tablolarında GEÇERLİ kayıt olarak var.
  Y3  MAKBUZ: `lastPurchase` yazılıp okunmayan bir alan olamaz; `spentGold`
      en az bir GÖRÜNÜR yüzeye ulaşır.
  Y4  BASKI DİLİ YASAK (E-05): onay/makbuz dizeleri kıtlık-aciliyet sözcüğü
      taşıyamaz. Onay adımı bir FREN'dir, bir upsell yüzeyi değil.
  Y5  VAKUM: türetme boş küme verirse KIRMIZI. `all([])` doğrudur ve bu bir
      hüküm değildir ([[feedback_vakum_basari]]).
  Y6  SK PAKET GİRİŞİ (M2 · I3-b, 2026-09-28; M2 §2.2 "paket girişine
      uygulanır"). Harcama ucu bu kez `SKPaketServisi`dir: gövdesinde
      `/sk/packs/open` geçen fonksiyonlar TÜRETİLİR; her çağrı yeri bir onay
      gövdesinin İÇİNDE (Y1), çağıran ekran bakiyeyi okur (Y2), makbuz
      anahtarı `sk.paket.makbuz` EN+TR'de ve bir yüzeyde okunur (Y3),
      `sk.paket.onay.*` / makbuz dizelerinde baskı dili yok (Y4). Türetme
      boşsa VAKUM (Y5).

Kullanım:  python3 tools/numbers/gold_harcama_onayi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import yorumsuz, strings_kayitlari  # noqa: E402

KOK = pathlib.Path(__file__).resolve().parents[2]
UYGULAMA = KOK / "CryptoHighway"
VM = UYGULAMA / "ViewModel/CosmeticViewModel.swift"
SERVIS = UYGULAMA / "Service/BackendService/CosmeticService.swift"
# Y6 — SK paket harcaması (gold/H2O), M2 · I3-b.
PAKET_SERVIS = UYGULAMA / "SK/Paket/SKPaketServisi.swift"
PAKET_UCU = "\"/sk/packs/open\""  # tırnaklı: "/sk/packs/openings" eşleşmesin (ölçüldü)
PAKET_MAKBUZ = "sk.paket.makbuz"
TABLOLAR = {
    "EN": UYGULAMA / "Localization/en.lproj/Localizable.strings",
    "TR": UYGULAMA / "Localization/tr.lproj/Localizable.strings",
}

# Oyuncunun Gold bakiyesinin TEK kaynağı (UserViewModel'in yayımladığı alan).
# K3 (2026-10-02): tek kaynak `UserViewModel.goldBakiyesi` (Gold 0 = 0,
# bilinmiyor = nil; `goldItem` yalnız UserViewModel içinde okunur —
# `gold_bakiye_bicimi_guard` G1).
BAKIYE_ALANI = "goldBakiyesi"
BAKIYE_ANAHTARI = "cosmetic.balance"
MAKBUZ_ALANI = "lastPurchase"
MAKBUZ_SAYISI = "spentGold"

# E-05 — ödeme kararının üstünde baskı aracı olamaz. Kelimeler DEĞER
# tarafında aranır; anahtar adı serbesttir.
BASKI_SOZCUKLERI = [
    "last chance", "son şans", "son sans", "hurry", "acele", "act now",
    "expires", "expiring", "sona eriyor", "bitiyor", "tükeniyor", "tukeniyor",
    "only ", "sadece ", "yalnızca ", "left!", "kaldı!", "limited time",
    "sınırlı süre", "sinirli sure", "don't miss", "kaçırma", "kacirma",
    "countdown", "geri sayım", "geri sayim", "final call",
]


def vakum(mesaj):
    print("🔴 VAKUM: " + mesaj)
    print("   Boş küme hüküm veremez; 'bulamadım' ile 'yok' AYRI şeylerdir.")
    return 2


def _es_parantez(metin, i, ac, kapa):
    """`metin[i]` açış işaretiyse eşleştir; kapanışın indeksini döndür."""
    if i >= len(metin) or metin[i] != ac:
        return -1
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == ac:
            d += 1
        elif metin[j] == kapa:
            d -= 1
            if d == 0:
                return j
    return -1


def _onay_gövdeleri(kod):
    """`.confirmationDialog(...) { … }` ve `.alert(...) { … }` EYLEM
    gövdelerinin (başlangıç, bitiş) aralıkları."""
    araliklar = []
    for m in re.finditer(r"\.(confirmationDialog|alert)\s*\(", kod):
        ac = kod.index("(", m.end() - 1)
        kapa = _es_parantez(kod, ac, "(", ")")
        if kapa == -1:
            continue
        j = kapa + 1
        while j < len(kod) and kod[j] in " \t\n":
            j += 1
        if j < len(kod) and kod[j] == "{":
            son = _es_parantez(kod, j, "{", "}")
            if son != -1:
                araliklar.append((j, son))
    return araliklar


def main():
    for ad, p in (("kozmetik ViewModel", VM), ("kozmetik servis", SERVIS)):
        if not p.exists():
            return vakum("%s dosyası yok — %s" % (ad, p))

    vm_kod = yorumsuz(VM.read_text(encoding="utf-8"))
    servis_kod = yorumsuz(SERVIS.read_text(encoding="utf-8"))
    ihlal = []

    # ═══ TÜRETME · HARCAYAN FONKSİYONLAR ═════════════════════════════════
    # Servisin GERÇEK satın alma uçları önce servisten çıkarılır.
    servis_uclari = set(re.findall(r"func\s+(buy\w*)\s*\(", servis_kod))
    if not servis_uclari:
        return vakum("`CosmeticService` içinde `buy…` ucu bulunamadı — Gold "
                     "harcama yolunun kendisi ölçülemiyor.")

    # ⚠ `func X([^)]*)` YETMEZ: bu VM'in imzaları parametre listesinin İÇİNDE
    #   hem parantez hem SÜSLÜ PARANTEZ taşıyor
    #   (`onDone: @escaping (Bool) -> Void = { _ in }`). İlk koşuda türetme tam
    #   bu yüzden boş küme verdi — ve nöbet yeşile değil VAKUMA düştü, yani
    #   doğru dala. Parametre listesi eşleştirilerek atlanır, gövde ondan
    #   SONRAKİ ilk `{` ile başlar.
    harcayanlar = set()
    for m in re.finditer(r"func\s+(\w+)\s*\(", vm_kod):
        ad = m.group(1)
        par_ac = vm_kod.index("(", m.end() - 1)
        par_kapa = _es_parantez(vm_kod, par_ac, "(", ")")
        if par_kapa == -1:
            continue
        govde_ac = vm_kod.find("{", par_kapa)
        if govde_ac == -1:
            continue
        govde_son = _es_parantez(vm_kod, govde_ac, "{", "}")
        govde = vm_kod[govde_ac:govde_son if govde_son != -1 else len(vm_kod)]
        if any(("CosmeticService.shared." + u) in govde for u in servis_uclari):
            harcayanlar.add(ad)
    if not harcayanlar:
        return vakum("`CosmeticViewModel` içinde servisin `buy…` ucunu çağıran "
                     "HİÇBİR fonksiyon bulunamadı — türetme boş küme verdi.")

    # ═══ TÜRETME · ÇAĞRI YERLERİ ═════════════════════════════════════════
    cagri_yerleri = {}   # dosya → [(ad, offset)]
    for p in sorted(UYGULAMA.rglob("*.swift")):
        if p.resolve() == VM.resolve():
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for ad in harcayanlar:
            for m in re.finditer(r"\.\s*" + re.escape(ad) + r"\s*\(", kod):
                cagri_yerleri.setdefault(p, []).append((ad, m.start(), kod))
    if not cagri_yerleri:
        return vakum("Türetilmiş harcama fonksiyonlarının (%s) HİÇBİR çağrı "
                     "yeri bulunamadı — ölçüm yapılmadı." % ", ".join(sorted(harcayanlar)))

    # ═══ Y1 · ONAY GÖVDESİNİN İÇİNDE Mİ ══════════════════════════════════
    toplam_cagri = 0
    for p, kayitlar in cagri_yerleri.items():
        kod = kayitlar[0][2]
        araliklar = _onay_gövdeleri(kod)
        for ad, off, _ in kayitlar:
            toplam_cagri += 1
            if not any(a <= off <= b for a, b in araliklar):
                ihlal.append(
                    "%s → `%s(` bir ONAY gövdesinin dışında (dosyada %d onay "
                    "gövdesi var). Tek dokunuşta ağ çağrısı = onaysız harcanmış "
                    "Gold." % (p.relative_to(KOK), ad, len(araliklar)))

        # ═══ Y2 · BAKİYE ═════════════════════════════════════════════════
        if BAKIYE_ALANI not in kod:
            ihlal.append(
                "%s Gold harcıyor ama oyuncunun bakiyesini (`%s`) HİÇ okumuyor "
                "— fiyatı gösterip bakiyeyi gizlemek, kararın yarısını gizlemektir."
                % (p.relative_to(KOK), BAKIYE_ALANI))

    # ═══ Y2b · BAKİYE DİZESİ İKİ DİLDE ═══════════════════════════════════
    tablolar = {}
    for dil, yol in TABLOLAR.items():
        if not yol.exists():
            return vakum("%s dize tablosu yok — %s" % (dil, yol))
        tablolar[dil] = strings_kayitlari(yol.read_text(encoding="utf-8"))
        if BAKIYE_ANAHTARI not in tablolar[dil]:
            ihlal.append("`%s` %s tablosunda GEÇERLİ kayıt olarak YOK — karışık "
                         "dilli bir para yüzeyi doğar." % (BAKIYE_ANAHTARI, dil))

    # ═══ Y3 · MAKBUZ OKUNUR ══════════════════════════════════════════════
    if MAKBUZ_SAYISI not in servis_kod:
        return vakum("`%s` sunucu sözleşmesinde YOK — makbuz ölçülemez."
                     % MAKBUZ_SAYISI)

    # ViewModel içinde `lastPurchase`ı OKUYAN (atama olmayan) kapılar.
    okuyucu_kapilar = set()
    for m in re.finditer(r"var\s+(\w+)\s*:[^\n{]*\{([^}]*)\}", vm_kod):
        if MAKBUZ_ALANI in m.group(2) and "=" not in m.group(2):
            okuyucu_kapilar.add(m.group(1))
    okuyucu_kapilar.discard(MAKBUZ_ALANI)
    if not okuyucu_kapilar:
        ihlal.append(
            "`%s` ViewModel'de yalnız YAZILIYOR: onu okuyan tek bir salt-okur "
            "kapı yok. Yazılıp okunmayan bir @Published, var olmakla anlamlı "
            "olmayı karıştırır." % MAKBUZ_ALANI)

    # Ve o kapılardan en az biri GERÇEK bir yüzeyde okunmalı.
    yuzeyde = 0
    for p in sorted(UYGULAMA.rglob("*.swift")):
        if p.resolve() == VM.resolve():
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        for kapi in okuyucu_kapilar:
            yuzeyde += len(re.findall(r"\.\s*" + re.escape(kapi) + r"\b", kod))
    if okuyucu_kapilar and yuzeyde == 0:
        ihlal.append(
            "Makbuz kapıları (%s) hiçbir ekranda okunmuyor — makbuz üretildi "
            "ama yüzeye çıkmıyor: harcamanın kapanışı yine sessiz."
            % ", ".join(sorted(okuyucu_kapilar)))

    # ═══ Y4 · BASKI DİLİ YASAK ═══════════════════════════════════════════
    denetlenen = 0
    for dil, kayitlar in tablolar.items():
        for anahtar, deger in kayitlar.items():
            if not (anahtar.startswith("cosmetic.confirm")
                    or anahtar.startswith("cosmetic.receipt")
                    or anahtar in (BAKIYE_ANAHTARI, "cosmetic.short")):
                continue
            denetlenen += 1
            d = deger.lower()
            for s in BASKI_SOZCUKLERI:
                if s in d:
                    ihlal.append(
                        "%s `%s` = %r baskı dili taşıyor (%r). Onay adımı bir "
                        "FREN'dir, bir upsell yüzeyi değil (E-05)."
                        % (dil, anahtar, deger, s))
    if denetlenen == 0:
        return vakum("Onay/makbuz dizelerinden HİÇBİRİ bulunamadı — baskı dili "
                     "denetimi boş kümede koştu.")

    # ═══ Y6 · SK PAKET GİRİŞİ ════════════════════════════════════════════
    if not PAKET_SERVIS.exists():
        return vakum("SK paket servisi yok — %s" % PAKET_SERVIS)
    paket_kod = yorumsuz(PAKET_SERVIS.read_text(encoding="utf-8"))
    paket_harcayan = set()
    for m in re.finditer(r"func\s+(\w+)\s*\(", paket_kod):
        par_ac = paket_kod.index("(", m.end() - 1)
        par_kapa = _es_parantez(paket_kod, par_ac, "(", ")")
        govde_ac = paket_kod.find("{", par_kapa) if par_kapa != -1 else -1
        if govde_ac == -1:
            continue
        govde_son = _es_parantez(paket_kod, govde_ac, "{", "}")
        if PAKET_UCU in paket_kod[govde_ac:govde_son if govde_son != -1 else len(paket_kod)]:
            paket_harcayan.add(m.group(1))
    if not paket_harcayan:
        return vakum("`SKPaketServisi` içinde `%s` ucunu çağıran fonksiyon yok — "
                     "paket harcaması ölçülemiyor." % PAKET_UCU)
    paket_cagri = 0
    for p in sorted(UYGULAMA.rglob("*.swift")):
        if p.resolve() == PAKET_SERVIS.resolve():
            continue
        kod = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        yerler = [(ad, m.start()) for ad in paket_harcayan
                  for m in re.finditer(r"\.\s*" + re.escape(ad) + r"\s*\(", kod)]
        if not yerler:
            continue
        araliklar = _onay_gövdeleri(kod)
        for ad, off in yerler:
            paket_cagri += 1
            if not any(a <= off <= b for a, b in araliklar):
                ihlal.append("Y6 %s → `%s(` onay gövdesinin dışında — paket tek "
                             "dokunuşta açılıyor." % (p.relative_to(KOK), ad))
        if BAKIYE_ALANI not in kod:
            ihlal.append("Y6 %s paket açıyor ama bakiyeyi (`%s`) okumuyor."
                         % (p.relative_to(KOK), BAKIYE_ALANI))
    if paket_cagri == 0:
        return vakum("Paket harcama fonksiyonlarının (%s) çağrı yeri yok."
                     % ", ".join(sorted(paket_harcayan)))
    for dil, kayitlar in tablolar.items():
        if PAKET_MAKBUZ not in kayitlar:
            ihlal.append("Y6 `%s` %s tablosunda yok — paket makbuzu karışık dilli."
                         % (PAKET_MAKBUZ, dil))
        for anahtar, deger in kayitlar.items():
            if not (anahtar.startswith("sk.paket.onay") or anahtar in (PAKET_MAKBUZ, "sk.paket.iadeMakbuzu")):
                continue
            denetlenen += 1
            for sz in BASKI_SOZCUKLERI:
                if sz in deger.lower():
                    ihlal.append("Y6 %s `%s` = %r baskı dili taşıyor (%r)." % (dil, anahtar, deger, sz))
    makbuz_yuzeyi = sum(
        1 for p in UYGULAMA.rglob("*.swift")
        if ('"%s"' % PAKET_MAKBUZ) in yorumsuz(p.read_text(encoding="utf-8", errors="replace")))
    if makbuz_yuzeyi == 0:
        ihlal.append("Y6 paket makbuzu (`%s`) hiçbir yüzeyde okunmuyor." % PAKET_MAKBUZ)

    if ihlal:
        print("🔴 GOLD HARCAMA ONAYI KIRILDI — %d ihlal:" % len(ihlal))
        for s in ihlal:
            print("   ✕ " + s)
        print("   Onaysız harcama ve makbuzsuz kapanış aynı sessiz kaybın iki")
        print("   ucudur: oyuncu ne aldığını görmeden ödüyor, ne ödediğini")
        print("   görmeden kapatıyor.")
        return 1

    print("✅ Gold harcamasının iki ucu kapalı: %d harcama çağrısı (%s) "
          "onay gövdesinin İÇİNDE · %d ekranda bakiye okunuyor · makbuz "
          "kapıları %s ve %d yerde yüzeye çıkıyor · %d onay/makbuz dizesinde "
          "baskı dili yok"
          % (toplam_cagri, ", ".join(sorted(harcayanlar)), len(cagri_yerleri),
             ", ".join(sorted(okuyucu_kapilar)), yuzeyde, denetlenen))
    print("   + SK paket girişi: %d çağrı (%s) onay gövdesinde · makbuz %d yüzeyde"
          % (paket_cagri, ", ".join(sorted(paket_harcayan)), makbuz_yuzeyi))
    return 0


sys.exit(main())
