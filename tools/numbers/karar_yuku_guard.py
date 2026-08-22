#!/usr/bin/env python3
"""
KARAR YÜKÜ NÖBETİ — `confirmationDialog` bir ONAYDIR, bir MENÜ değildir.
(2026-08-22, PK-gorsel-06)

═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════════════
Oyunun en sık dokunulan kararları — item KUŞANMA/SÖKME ve OTURUM KAPATMA —
`.confirmationDialog` içinde soruluyor. Bu yüzeyin GÖRSEL bir yasası YOKTU:
`~/.claude/plans/piksel/gerek-ham.json` GÖRSEL sınıfının 328 gereğinde
"confirmationDialog" 0 isabet (aynı kümede "sheet" 7, "overlay" 11, "host" 12 —
yani tarama sağlam, boşluk gerçek). Yüzey tümüyle sahipsiz DEĞİLDİ: SÜREÇ ve
DOKTRİN sınıfındaki üç gerek onu ADIYLA SAYIYOR ("… + 6 `confirmationDialog` …")
ama saymak bir yasa değildir — kaç seçenek sunulabileceğini hiçbiri söylemiyor.

Ve iki ayrı sessiz kayma mümkündü:
  · SAYI KAYMASI — yeni bir ekran sekizinci dialog'u ekler, kimse görmez.
    (Bu bir varsayım değil: bu tur ölçüldüğünde sayı 6'dan 7'ye ÇIKMIŞTI —
    `SwitchAccountSheet` PK-guvenlik-11 ile ikinci dialog'unu kazandı ve
    `yuzeyler.json` hâlâ `adet: 1` diyordu. Harita bir tur içinde bayatladı.)
  · YÜK KAYMASI — var olan bir dialog'a dördüncü, beşinci seçenek eklenir.
    Onay kutusu sessizce bir menüye dönüşür; oyuncu "onaylıyorum" sanarken
    bir listeden SEÇİM yapmaya başlar. Yıkıcı (`role: .destructive`) kolun
    yanında ne kadar çok seçenek varsa yanlış kola basma olasılığı o kadar
    büyür — ve buradaki yıkıcı kollar KUŞAM SÖKME ve OTURUM KAPATMA.

═══ NEDEN `rdl_alert_guard.py` BUNU GÖREMİYOR (İKİZ DEĞİL) ════════════════════
Kardeş nöbet `confirmationDialog`ı ADIYLA ve KASITLA mandalının dışında
tutuyor (kendi başlığı: *"`confirmationDialog` bu mandalın konusu DEĞİLDİR"*) —
çünkü o turda kayıtlı bir dal yeni bir dialog EKLEMEK zorundaydı ve tek sayaç
doğru yapılmış işin üstüne kırmızı yakardı. Sonuç: `.alert(` mandallı,
`.confirmationDialog(` mandalsız. O nöbet dialog'u SAYIP BASIYOR (görünürlük),
bu nöbet onu YARGILIYOR. Ve ekseni de başka: orada soru "sistem kutusu mu",
burada soru "kutuda kaç karar var".

Yorum soyma ise KOPYALANMADI, house yardımcısı `muhur_envanter_guard.kodu_ayikla`
İTHAL EDİLDİ (aynı dizinde iki nöbet daha onu böyle kullanıyor). Kardeşteki
`_yorumlari_soy` ithal EDİLEMEZ: o dosya modül düzeyinde `sys.exit(main())`
çağırır — import etmek yorumlayıcıyı öldürürdü.

═══ NE ÖLÇER — İKİ BAĞIMSIZ KAYNAK ════════════════════════════════════════════
  BEYAN  : `~/.claude/plans/piksel/yuzeyler.json` · `sinif == "dialog"` → adet
  GERÇEK : `CryptoHighway/**/*.swift` taraması

Kapı kendi kurulumunu ölçmez: taban JSON'dan, sayı KODDAN gelir. İkisi
ayrışırsa nöbet ayrışmayı ADIYLA basar.

═══ YASA (üç madde) ═══════════════════════════════════════════════════════════
1. BEYAN = GERÇEK. Her dosyanın koddaki dialog sayısı, haritadaki `adet` ile
   AYNI olmalı. Bildirilmemiş dosyada dialog → kırmızı.
   Neden EŞİTLİK (tek yönlü mandal değil): bu harita 5 araç tarafından
   OKUNUYOR (ölçüldü: `sim_cercevesi_guard` · `muhur_envanter_guard` ·
   `yuzey_an_guard` · `lfa_kontrol_envanteri_guard` · `tools/i18n/strings_doctor`).
   Bayat bir harita yalnız bu nöbeti değil, beşini birden sessizce yanıltır.
   Emsal: `lfa_kontrol_envanteri_guard` de kod ile haritayı EŞİT tutar.

2. KARAR YÜKÜ ≤ 3. Bir dialog en çok üç iptal-dışı seçenek sunabilir.
   Dördüncüsü bir menüdür ve menünün yeri `.sheet`tir — orada başlık, alt
   metin ve kaydırma vardır; onay kutusunda yoktur.
   İptal (`role: .cancel`) sayılmaz. Bu dışarıda bırakma BU NÖBETİN İCADI
   DEĞİL: `yuzeyler.json` · `LFAGame#dialog` · `kontrolDisi` alanı zaten
   yazıyor — *"KAPANIŞ, eylem değil … nöbet de aynı kuralı uygular"*.
   Nöbet o yazılı kuralı MEKANİK olarak uygular.

3. DİNAMİK BLOK BİLDİRİLİR. Butonları çalışma anındaki bir koleksiyondan
   üreten blok (`ForEach(vm.liste)`) STATİK ÖLÇÜLEMEZ. Sessizce "1 buton"
   sayılmaz — ayrı listelenir ve `DINAMIK_BEYAN`da gerekçesiyle bildirilmiş
   olmalı. Sınırı SAYIYLA yazılmış `ForEach(1...3)` ise ÖLÇÜLEBİLİR: 3 sayılır
   (`ItemStageView` böyle ve yasanın tam sınırında duruyor — 3/3).

═══ VAKUM KORUMASI — İLK KOŞAN BU ═════════════════════════════════════════════
Bu aracın başarısızlığı başarısıyla aynı şekle sahip olabilirdi: yol yanlışsa
ya da desen kayarsa tarama 0 dialog döner ve "yük yok, tebrikler" derdi.

🔴 ÇAPA SENTETİKTİR, GÜNÜN DURUMU DEĞİL. Nöbet önce GÖMÜLÜ bir kaynağı ayrıştırır;
o kaynakta bilerek ekilmişler var: 4 butonlu bir dialog · sınırı sayılı ForEach ·
çalışma-anı ForEach'i · satır yorumunda ve blok yorumunda kod taklidi eden
`.confirmationDialog(` · bir DİZENİN İÇİNE gömülmüş TAM bir sahte dialog ·
bir dizenin içinde TEK BAŞINA duran `}` · ve bir dizenin içinde BAŞKA bir dize
(`\\(x ?? "Empty")`, gerçek `ItemStageView` şekli). Dedektör ekilenlerin
TAMAMINI beklendiği gibi bulmazsa depoya hiç bakılmadan çıkış 2.

🔴 BU ÇAPANIN İLK HÂLİ SESSİZDİ — ölçülerek düzeltildi. İlk sürümde dize
taklidi yalnız `Text(".confirmationDialog(")` idi. Maskeleme KAPATILARAK
sınandığında (mutasyon) nöbet YEŞİL kaldı: taklit ayrıştırılamıyor, blok
üretmiyor ve SESSİZCE düşüyordu — aracın başarısızlığı başarısıyla aynı şekle
sahipti. Yerine iki ekim kondu ve ikisi de maskeleme kalkınca ÖLÇÜLEBİLİR
FARK üretir:
  · dizeye gömülü TAM dialog → maskesiz sahte bir blok DOĞURUR (`$sahte3`)
  · ilk butonun metnindeki tek `}` → maskesiz gövde ayracını ERKEN kapatır,
    4 buton 1'e düşer.

Ardından: taranan `.swift` dosya sayısı basılır (200'ün altı → 2) ve bulunan
dialog sayısı basılır (0 → 2).

Kullanım:  python3 tools/numbers/karar_yuku_guard.py [--strict]
           (`--strict` TEK MODUN adıdır; nöbetin gevşek modu YOKTUR —
            gevşek koşmak, koşmamanın sessiz hâlidir.)
Çıkış   :  0 yeşil · 1 regresyon · 2 vakum
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ENVANTER = Path.home() / ".claude" / "plans" / "piksel" / "yuzeyler.json"

sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    from muhur_envanter_guard import kodu_ayikla  # noqa: E402
except ImportError as hata:  # pragma: no cover
    print("🔴 VAKUM: house yorum-soyucusu ithal edilemedi "
          f"(muhur_envanter_guard.kodu_ayikla) — {hata}")
    print("   Yorum soyulmadan sayım YAPILMAZ: bir yorum kodu taklit edebilir.")
    sys.exit(2)

# ── YASA SABİTLERİ
KARAR_TAVANI = 3          # iptal-dışı seçenek üst sınırı (yasa madde 2)
EN_AZ_DOSYA = 200         # vakum: bu depo 574 .swift taşıyor
SINIF = "dialog"

DIYALOG = re.compile(r"(?<![A-Za-z0-9_])confirmationDialog\s*\(")
BUTON = re.compile(r"(?<![A-Za-z0-9_])Button\s*[({]")
FOREACH = re.compile(r"(?<![A-Za-z0-9_])ForEach\s*\(")
IPTAL = re.compile(r"role\s*:\s*\.cancel")
SUNULAN = re.compile(r"isPresented\s*:\s*\$([A-Za-z_][A-Za-z0-9_]*)")
SAYI_ARALIGI = re.compile(r"^\s*(\d+)\s*(\.\.\.|\.\.<)\s*(\d+)\s*$")
ETIKETLI_KAPANIS = re.compile(r"\s*[A-Za-z_][A-Za-z0-9_]*\s*:\s*\{")

# ── DİNAMİK BLOK BİLDİRİMİ (yasa madde 3)
# Anahtar: (harita yolu, `isPresented: $sembol`). Bulgu SEMBOLLE çapalanır —
# satır numarası sessizce kayar ve kalemi yanlışlıkla "açık" gösterir.
DINAMIK_BEYAN: dict[tuple[str, str], str] = {
    ("View/Main/Game/LFAGame.swift", "showPassiveSheet"):
        "Seçenekler `badgeSlot.availablePassives` ile SUNUCUDAN gelir; uzunluğu "
        "derleme anında yazılamaz. LFA DONUK olduğu için bu liste ürün kararıyla "
        "kısaltılamaz da — ölçülemezliği bir eksik değil, mekaniğin gerçeğidir. "
        "Yine de SESSİZ değil: burada adıyla bildirilir ve ölçülemez olarak basılır.",
}


# ═══════════════════════════════════════════════════════════════════════════
# AYRIŞTIRICI
# ═══════════════════════════════════════════════════════════════════════════

def dizeleri_maskele(kod: str) -> str:
    """Dize literallerinin GÖVDESİNİ boşlukla değiştirir; uzunluk KORUNUR.

    Neden gerekli — iki ayrı körlük:
      · Bir dize kodu taklit edebilir: `Text(".confirmationDialog(")` sayıma
        girerse nöbet olmayan bir yüzey uydurur.
      · Dize içindeki parantez/küme ayraç eşleştirmesini BOZAR.

    🔴 İNTERPOLASYON ÇERÇEVESİ YAZILDI, SINANDI, SİLİNDİ — kayıt burada duruyor
    ki bir sonraki okuyucu onu sezgiyle geri koymasın. `ItemStageView` şunu
    yazıyor:  Button("Slot \\(slot) — \\(current?.displayName ?? "Empty")")
    "Naif maskeleyici `"Empty"`nin ilk tırnağını 'dize bitti' sanar ve satırı
    ters çevirir" diye bir çerçeve (`\\(` görünce koda dön, parantez sıfırlanınca
    dizeye dön) eklenmişti. ÖLÇÜLDÜ: çerçeve KAPATILIP üç ayrı şekil denendi —
    (a) gerçek `ItemStageView` şekli, (b) aynı satırda ikinci buton,
    (c) çok satırlı gövdeli, İKİ iç-tırnaklı interpolasyon — ÜÇÜNDE DE ölçüm
    HİÇ DEĞİŞMEDİ. Sebebi de anlaşıldı: `?? "x")"` şekli tırnakları ÇİFT
    bırakır (kapa-aç-kapa) ve naif okuma kendini onarır; onarılamadığı yerde de
    kapanmamış dize SATIR SONUNDA kesilir, hasar satıra hapsolur.
    Yani çerçeve HİÇBİR mutasyonla yanlışlanamıyordu: var olan ama anlamlı
    olduğu gösterilemeyen kod. Silindi.
    """
    cikti = list(kod)
    n = len(kod)
    i = 0
    while i < n:
        ch = kod[i]
        if kod.startswith('"""', i):
            j = i + 3
            while j < n and not kod.startswith('"""', j):
                if kod[j] != "\n":
                    cikti[j] = " "
                j += 1
            i = min(j + 3, n)
            continue
        if ch == '"':
            i = _dize_maskele(kod, cikti, i)
            continue
        i += 1
    return "".join(cikti)


def _dize_maskele(kod: str, cikti: list[str], bas: int) -> int:
    """Tek tırnaklı dizeyi maskeler, kapanıştan SONRAKİ indisi döner."""
    n = len(kod)
    i = bas + 1
    while i < n:
        ch = kod[i]
        if ch == "\n":            # kapanmamış dize — kaynak bozuk, satırda kes
            return i + 1
        if ch == "\\" and i + 1 < n:
            # Kaçış (`\"`, `\\`, `\(`) İKİ karakterdir; tek tek okunursa `\"`
            # dizeyi erken kapatır. İnterpolasyon için AYRI çerçeve YOK —
            # gerekçesi ve ölçümü yukarıdaki `dizeleri_maskele` notunda.
            cikti[i] = " "
            cikti[i + 1] = " "
            i += 2
            continue
        if ch == '"':
            return i + 1
        cikti[i] = " "
        i += 1
    return n


def _eslesen(metin: str, i: int, ac: str, kapa: str) -> int:
    """`metin[i] == ac` iken eşleşen kapanışın indisini döner (yoksa -1)."""
    derinlik = 0
    n = len(metin)
    while i < n:
        if metin[i] == ac:
            derinlik += 1
        elif metin[i] == kapa:
            derinlik -= 1
            if derinlik == 0:
                return i
        i += 1
    return -1


def _ilk_dolu(metin: str, i: int) -> int:
    n = len(metin)
    while i < n and metin[i] in " \t\n\r":
        i += 1
    return i


def cagri_uzanimi(metin: str, bas: int) -> tuple[int, int, int]:
    """Bir çağrının TAM uzanımını çözer: `Ad(arg) { … } etiket: { … }`.

    Döner: (arg_bas, arg_son, uzanim_sonu). Arg listesi yoksa arg_bas=arg_son=-1.
    Etiketli ardıl kapanışlar (`label:`, `message:`, `actions:`) uzanıma DAHİL.

    ⚠ DÜRÜSTLÜK NOTU: bu ardıl-kapanış dalı MUTASYONLA sınandı (regex'i kör
    edildi) ve bugünkü şekillerin HİÇBİRİNDE sayımı değiştirmedi — imleç asla
    geri gitmediği için `label:` kapanışının atlanması çift sayım üretmiyor.
    Yani "şu kusuru kapatıyor" diye bir İDDİA taşımıyor; uzanım yürütücüsünün
    sözleşmesi "çağrının TAMAMI" olduğu için ve bedeli tek regex olduğu için
    duruyor. İddia etmediği şeyi kanıtlamış gibi göstermemek için yazıldı.
    """
    i = _ilk_dolu(metin, bas)
    while i < len(metin) and metin[i] not in "({":
        i += 1
    arg_bas = arg_son = -1
    if i < len(metin) and metin[i] == "(":
        arg_bas = i
        arg_son = _eslesen(metin, i, "(", ")")
        if arg_son < 0:
            return arg_bas, -1, len(metin)
        i = arg_son + 1
    son = i
    while True:
        j = _ilk_dolu(metin, i)
        if j < len(metin) and metin[j] == "{":
            kapanis = _eslesen(metin, j, "{", "}")
            if kapanis < 0:
                return arg_bas, arg_son, len(metin)
            son = kapanis + 1
            eslesme = ETIKETLI_KAPANIS.match(metin, son)
            if eslesme:
                i = eslesme.end() - 1
                continue
            return arg_bas, arg_son, son
        return arg_bas, arg_son, son


def _ilk_arguman(metin: str) -> str:
    """Parantez içindeki İLK argümanı döner (üst düzey virgüle kadar)."""
    derinlik = 0
    for k, ch in enumerate(metin):
        if ch in "([{":
            derinlik += 1
        elif ch in ")]}":
            derinlik -= 1
        elif ch == "," and derinlik == 0:
            return metin[:k]
    return metin


def bloklari_coz(kod_maskeli: str) -> list[dict]:
    """Maskeli kaynaktan dialog bloklarını çözer.

    Her blok: {sembol, yuk, dinamik, dinamik_kaynak, dogrudan, foreach}
    """
    bloklar: list[dict] = []
    for m in DIYALOG.finditer(kod_maskeli):
        arg_bas, arg_son, _ = cagri_uzanimi(kod_maskeli, m.end() - 1)
        if arg_son < 0:
            continue
        argumanlar = kod_maskeli[arg_bas + 1:arg_son]
        sembol_m = SUNULAN.search(argumanlar)
        sembol = sembol_m.group(1) if sembol_m else "?"

        # EYLEM KAPANIŞI = arg listesinden sonraki İLK `{ … }`.
        # `} message: { … }` bilinçli olarak DIŞARIDA: mesaj metin taşır,
        # karar taşımaz; sayıma girseydi yük sunum biçimine göre şişerdi.
        j = _ilk_dolu(kod_maskeli, arg_son + 1)
        if j >= len(kod_maskeli) or kod_maskeli[j] != "{":
            continue
        kapanis = _eslesen(kod_maskeli, j, "{", "}")
        if kapanis < 0:
            continue
        govde_bas, govde_son = j + 1, kapanis

        # ── ForEach uzanımları (blok gövdesinde, iç içe olanlar tekil)
        foreachler = []
        i = govde_bas
        while i < govde_son:
            fm = FOREACH.search(kod_maskeli, i, govde_son)
            if not fm:
                break
            f_arg_bas, f_arg_son, f_son = cagri_uzanimi(kod_maskeli, fm.end() - 1)
            if f_arg_son < 0:
                break
            ilk = _ilk_arguman(kod_maskeli[f_arg_bas + 1:f_arg_son])
            aralik = SAYI_ARALIGI.match(ilk)
            if aralik:
                bas_i, tur, son_i = int(aralik.group(1)), aralik.group(2), int(aralik.group(3))
                kardinalite = son_i - bas_i + (1 if tur == "..." else 0)
            else:
                kardinalite = None      # ÇALIŞMA ANI — statik ölçülemez
            foreachler.append({
                "bas": fm.start(), "son": min(f_son, govde_son),
                "kardinalite": kardinalite, "kaynak": " ".join(ilk.split()),
                "buton": 0,
            })
            i = min(f_son, govde_son)

        # ── Butonlar. İç içe olanlar (bir Button'ın `label:` kapanışındaki)
        # ebeveyne yazılır, ikinci kez SAYILMAZ.
        dogrudan = 0
        i = govde_bas
        while i < govde_son:
            bm = BUTON.search(kod_maskeli, i, govde_son)
            if not bm:
                break
            b_arg_bas, b_arg_son, b_son = cagri_uzanimi(kod_maskeli, bm.end() - 1)
            arg_metni = kod_maskeli[b_arg_bas + 1:b_arg_son] if b_arg_son > 0 else ""
            iptal_mi = bool(IPTAL.search(arg_metni))
            if not iptal_mi:
                sahip = next((f for f in foreachler
                              if f["bas"] <= bm.start() < f["son"]), None)
                if sahip is not None:
                    sahip["buton"] += 1
                else:
                    dogrudan += 1
            i = max(min(b_son, govde_son), bm.end())

        statik = dogrudan + sum(f["kardinalite"] * f["buton"]
                                for f in foreachler if f["kardinalite"] is not None)
        dinamikler = [f for f in foreachler if f["kardinalite"] is None and f["buton"]]
        bloklar.append({
            "sembol": sembol,
            "yuk": statik,
            "dogrudan": dogrudan,
            "dinamik": bool(dinamikler),
            "dinamik_kaynak": dinamikler[0]["kaynak"] if dinamikler else "",
            "foreach": foreachler,
        })
    return bloklar


def dosyayi_coz(ham: str) -> list[dict]:
    """Ham Swift kaynağından blok listesi. Yorum soyma → dize maskeleme."""
    return bloklari_coz(dizeleri_maskele(kodu_ayikla(ham)))


# ═══════════════════════════════════════════════════════════════════════════
# VAKUM — SENTETİK ÇAPA (günün durumundan bağımsız)
# ═══════════════════════════════════════════════════════════════════════════

SENTETIK = '''
import SwiftUI

// .confirmationDialog("YORUM TAKLİDİ", isPresented: $sahte) { Button("x") {} }
/* .confirmationDialog("BLOK YORUM TAKLİDİ", isPresented: $sahte2) {} */

struct SentetikSahne: View {
    var body: some View {
        Text("gomulu: .confirmationDialog(\\"t\\", isPresented: $sahte3) { Button(\\"z\\") {} }")
            .confirmationDialog("dort", isPresented: $bir, titleVisibility: .visible) {
                Button("dizede tek kume } — ayrac tuzagi") {}
                Button("a") {}
                Button(role: .destructive) { yik() } label: { Text("b") }
                Button("c") {}
                Button(AppLocale.t("common.cancel"), role: .cancel) {}
            }
            .confirmationDialog("sinirli", isPresented: $iki) {
                ForEach(1...3, id: \\.self) { s in
                    Button("Slot \\(s) — \\(ad ?? "Empty")") { sec(s) }
                }
                Button(AppLocale.t("common.cancel"), role: .cancel) {}
            } message: {
                Text("mesaj kapanisi karar TASIMAZ")
            }
            .confirmationDialog("calisma-ani", isPresented: $uc) {
                ForEach(vm.hepsi, id: \\.self) { p in
                    Button(p) { sec(p) }
                }
                Button(AppLocale.t("common.cancel"), role: .cancel) {}
            }
            .confirmationDialog("interpolasyon", isPresented: $dort) {
                Button("Slot \\(s) — \\(ad ?? "Empty")") {
                    sec(s)
                }
                Button("ikinci") {}
                Button(AppLocale.t("common.cancel"), role: .cancel) {}
            }
    }
}
'''

# Ekilenlerin BEKLENEN karşılığı. (sembol, yuk, dinamik)
SENTETIK_BEKLENEN = [
    ("bir", 4, False),      # 4 iptal-dışı + 1 iptal → yük 4 (tavanı AŞAR)
    ("iki", 3, False),      # ForEach(1...3) × 1 buton = 3; `message:` sayılmaz
    ("uc", 0, True),        # çalışma-anı koleksiyonu → statik ölçülemez
    ("dort", 2, False),     # iç tırnaklı interpolasyon sayımı BOZMAZ
]

# `$dort` şekli UYDURMA DEĞİL, gerçek koddan alındı: `ItemStageView` bugün
# `Button("Slot \\(slot) — \\(current?.displayName ?? "Empty")") { … }` yazıyor —
# yani bir dizenin İÇİNDE başka bir dize. Bu ekimin işi sayımın o şekilden
# etkilenmediğini ÇİVİLEMEK: maskeleyici bir gün "sadeleştirilirse" beklenen 2
# tutmaz ve nöbet kendi körlüğünü kendisi bildirir.


def vakum_sentetik() -> list[str]:
    """Dedektörü GÖMÜLÜ kaynakla sınar. Boş liste = dedektör görüyor."""
    kusur: list[str] = []
    bloklar = dosyayi_coz(SENTETIK)
    olculen = [(b["sembol"], b["yuk"], b["dinamik"]) for b in bloklar]
    if olculen != SENTETIK_BEKLENEN:
        kusur.append(f"sentetik kaynakta beklenen {SENTETIK_BEKLENEN}, "
                     f"ölçülen {olculen}")
    # Taklitlerin HİÇBİRİ sayıma girmemeli — ayrıca ADIYLA sınanır.
    for sahte in ("sahte", "sahte2", "sahte3"):
        if any(b["sembol"] == sahte for b in bloklar):
            kusur.append(f"`${sahte}` sayıldı — yorum/dize taklidi kodu geçti")
    return kusur


# ═══════════════════════════════════════════════════════════════════════════

def beyani_oku() -> dict[str, int] | None:
    """`yuzeyler.json` · sinif==dialog → {dosya: adet}. Okunamazsa None."""
    try:
        veri = json.loads(ENVANTER.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None
    beyan: dict[str, int] = {}
    for y in veri.get("yuzeyler", []):
        if y.get("sinif") == SINIF:
            beyan[y["dosya"]] = beyan.get(y["dosya"], 0) + int(y.get("adet", 0))
    return beyan


def kodu_tara() -> tuple[dict[str, list[dict]], int]:
    """Döner: ({rel_yol: bloklar}, taranan_dosya_sayisi)."""
    bulgu: dict[str, list[dict]] = {}
    taranan = 0
    for yol in sorted(KAYNAK.rglob("*.swift")):
        if any(p in str(yol) for p in ("/build/", "DerivedData", "/Pods/")):
            continue
        taranan += 1
        try:
            ham = yol.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            continue
        if "confirmationDialog" not in ham:   # hız: 574 dosyadan ~6'sı geçer
            continue
        bloklar = dosyayi_coz(ham)            # yorum/dize taklidi burada elenir
        if bloklar:
            bulgu[str(yol.relative_to(KAYNAK))] = bloklar
    return bulgu, taranan


def main() -> int:
    ayrist = argparse.ArgumentParser(add_help=True)
    ayrist.add_argument("--strict", action="store_true",
                        help="tek modun adı; nöbetin gevşek modu yoktur")
    ayrist.parse_args()

    # ── VAKUM 1: SENTETİK ÇAPA (depoya bakılmadan)
    kor = vakum_sentetik()
    if kor:
        print("🔴 VAKUM: DEDEKTÖR KÖR — sentetik kaynak beklendiği gibi çözülemedi.")
        for k in kor:
            print(f"   ✕ {k}")
        print("   Depoya BAKILMADI: gören olduğunu kanıtlamayan kapı yeşil yanamaz.")
        return 2

    bulgu, taranan = kodu_tara()
    siteler = sum(len(b) for b in bulgu.values())
    # Çapa sayısı SABİT YAZILMAZ — ekim eklenince rapor sessizce yalan söylerdi.
    print(f"ⓘ taranan .swift: {taranan} · dialog sitesi: {siteler} "
          f"({len(bulgu)} dosya) · sentetik çapa: {len(SENTETIK_BEKLENEN)} ekim geçti")

    # ── VAKUM 2-3
    if taranan < EN_AZ_DOSYA:
        print(f"🔴 VAKUM: yalnız {taranan} .swift tarandı (beklenen ≥{EN_AZ_DOSYA}) "
              f"— yol yanlış: {KAYNAK}")
        return 2
    if siteler == 0:
        print("🔴 VAKUM: HİÇ dialog bulunamadı. Bu depoda dialog VAR; "
              "sıfır bulmak temizlik değil, desenin kaydığının işaretidir.")
        return 2

    beyan = beyani_oku()
    if beyan is None:
        print(f"🔴 VAKUM: beyan okunamadı — {ENVANTER}")
        return 2
    if not beyan:
        print(f"🔴 VAKUM: beyanda `sinif: {SINIF}` kaydı YOK — taban boş sözlük "
              "sayılıp 'her şey yolunda' denemez.")
        return 2

    kirmizi: list[str] = []

    # ── YASA 1: BEYAN = GERÇEK (dosya bazında)
    for yol in sorted(set(beyan) | set(bulgu)):
        gercek = len(bulgu.get(yol, []))
        bildirilen = beyan.get(yol, 0)
        if gercek == bildirilen:
            continue
        if yol not in beyan:
            kirmizi.append(
                f"BİLDİRİLMEMİŞ KARAR YÜZEYİ: {yol} kodda {gercek} dialog taşıyor "
                f"ama `yuzeyler.json`da `sinif: dialog` kaydı YOK. "
                f"Yeni karar yüzeyi haritaya girmeden doğmaz.")
        elif gercek == 0:
            kirmizi.append(
                f"HARİTA BAYAT (hayalet): {yol} için `adet: {bildirilen}` bildirilmiş, "
                f"kodda dialog YOK. Kaydı sil — haritayı 5 araç okuyor.")
        else:
            kirmizi.append(
                f"SAYI AYRIŞTI: {yol} → kod {gercek}, harita {bildirilen}. "
                f"`yuzeyler.json`daki `adet` alanını {gercek} yap "
                f"(semboller: {', '.join('$' + b['sembol'] for b in bulgu[yol])}).")

    # ── YASA 2-3: KARAR YÜKÜ + DİNAMİK BİLDİRİM
    kullanilan_beyan: set[tuple[str, str]] = set()
    olculemez: list[str] = []
    for yol in sorted(bulgu):
        for blok in bulgu[yol]:
            anahtar = (yol, blok["sembol"])
            if blok["dinamik"]:
                olculemez.append(f"{yol} · ${blok['sembol']} "
                                 f"← ForEach({blok['dinamik_kaynak']})")
                if anahtar in DINAMIK_BEYAN:
                    kullanilan_beyan.add(anahtar)
                else:
                    kirmizi.append(
                        f"BİLDİRİLMEMİŞ DİNAMİK BLOK: {yol} · $" + blok["sembol"] +
                        f" butonlarını `{blok['dinamik_kaynak']}` üretiyor — "
                        f"karar yükü STATİK ÖLÇÜLEMEZ. Sessizce 1 sayılmaz: "
                        f"`DINAMIK_BEYAN`a gerekçesiyle yazılmalı.")
            if blok["yuk"] > KARAR_TAVANI:
                kirmizi.append(
                    f"KARAR YÜKÜ AŞILDI: {yol} · ${blok['sembol']} → "
                    f"{blok['yuk']} iptal-dışı seçenek (tavan {KARAR_TAVANI}). "
                    f"Onay kutusu menüye dönüştü; menünün yeri `.sheet`tir.")

    for anahtar in DINAMIK_BEYAN:
        if anahtar not in kullanilan_beyan:
            kirmizi.append(
                f"ÖLÜ BİLDİRİM: `DINAMIK_BEYAN` {anahtar[0]} · ${anahtar[1]} "
                f"kaydını taşıyor ama o blok artık dinamik değil (ya da yok). "
                f"Muafiyet bir KARARDIR; karşılığı kalmayınca SİLİNİR.")

    # ── RAPOR
    for yol in sorted(bulgu):
        for blok in bulgu[yol]:
            yuk = "ÖLÇÜLEMEZ" if blok["dinamik"] else f"{blok['yuk']}/{KARAR_TAVANI}"
            print(f"   · {yol} · ${blok['sembol']} → karar yükü {yuk}")
    if olculemez:
        print(f"   ⓘ statik ölçülemez blok: {len(olculemez)} → {'; '.join(olculemez)}")

    if kirmizi:
        print()
        for k in kirmizi:
            print(f"🔴 {k}")
        return 1

    print(f"✅ KARAR YÜKÜ sağlam: {siteler} dialog, en ağırı "
          f"{max(b['yuk'] for bl in bulgu.values() for b in bl)}/{KARAR_TAVANI}; "
          f"beyan = gerçek")
    return 0


if __name__ == "__main__":
    sys.exit(main())
