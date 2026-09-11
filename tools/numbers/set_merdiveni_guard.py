#!/usr/bin/env python3
"""
SET MERDİVENİ NÖBETİ — merdiven bir ANAHTAR'a geri çökmesin (2026-09-10 · 21.6)

═══ NE KORUYOR ═══════════════════════════════════════════════════════════════
Kimlik seti bugüne kadar TEK kilitti: 5/5 töreni. Merdiven onu üç basamağa
böldü (2/5 · 3/5 · 5/5) ve her basamağı KENDİ kilidiyle açtı. Bu tasarımın
tamamı BİR AVUÇ KURALA dayanıyor ve o kuralların hepsi sessizce kırılabilir:
bir satır renk değişir, bir `EmptyView()` eklenir, bir dize "SON ŞANS" der,
bir `withAnimation` ölçülmemiş maliyeti içeri sokar. Hiçbiri derlemeyi
bozmaz. Hepsi merdiveni geri anahtara çevirir.

Bu nöbet ON ÜÇ yasayı çiviler:

  Y1 · KANALSIZ İÇERİK YOK     — merdiven kazanım kanalının ADINI taşır ve
                                  o kanal sunucuda CANLIDIR.
  Y2 · KAZANILAN ≠ SATIN ALINAN — brandGold YALNIZ 5/5; alt basamaklar hat
                                  accent'i; kilitli basamak NÖTR.
  Y3 · MERDİVEN GÖRÜNÜR         — kilitli basamak ÇİZİLİR ve ŞARTINI yazar.
  Y4 · İKİNCİ LİSTE YOK         — son eşik `codes.count`ten TÜRETİLİR;
                                  parça kodları merdivende ELLE YAZILMAZ.
  Y5 · SAHTE ACİLİYET YOK       — geri sayım / "son şans" / süre dili YASAK.
  Y6 · SATILMAZ, GÜÇ VERMEZ     — merdiven satın alma yüzeyine dokunmaz,
                                  dizelerinde fiyat ve güç SÖZCÜĞÜ geçmez.
  Y7 · ÖLÇÜLMEMİŞ HAREKET GİRMEZ— ölçüm borcu açıkken dosyada animasyon YOK;
                                  ve ham `withAnimation(.easeInOut…)` ASLA.
  Y8 · MÜHÜR SAĞLAM             — 5/5 mührüne (SetCompletionHost) dokunulmadı;
                                  merdiven kuşanma/slot eksenine girmez —
                                  görünüm slotundan yalnız EŞİĞİ okur.
  Y9 · OKUMA, KAPI DEĞİL        — şeritte dokunma hedefi YOK; VoiceOver TEK
                                  cümle okur. Tap eklenirse nöbet kırmızıya
                                  döner ve 44pt + DÜĞME rolü zorunlu olur.
  Y10 · VAAT = MEKANİZMA (2/5)  — "hat cevap verir": odada hattın ADI
                                  `cevap` açıkken kendi rengini alır.
  Y11 · VAAT = MEKANİZMA (3/5)  — "hat ayakta durur": oda `durus` açıkken
                                  hattın [K] cümlesini ÇİZER.
  Y12 · TEK EŞİK                — 3/5 eşiği `IdentityAppearanceSlot.acikEsik`
                                  ten TÜRETİLİR; iki literal aynı ekranda
                                  yaşayamaz.
  Y13 · 44pt                    — odanın dokunma hedefleri (`envanterKoprusu`
                                  · nötr oda tuşu) HIG asgarisini taşır.

═══ NİYE BU NÖBET, "dikkat ederiz" DEĞİL ═════════════════════════════════════
Çünkü bu depoda kayıtlı ders şu: [[feedback_hatirlamak_mekanizma_degil]] —
kusur ikinci kez olduysa ilk çözüm YORUMDU. Merdivenin kuralları bugün
`IdentityLadderRail.swift`in başlığında yazılı; yalnız orada yaşarlarsa
yarınki tur onları bir üslup tercihi sanır.

Ve Y2'nin özel bir geçmişi var: brandGold bu oyunda "KAZANILDI" demektir.
2/5'e de altın vermek görsel bir tercih gibi görünür ama kanıt rozetinin
DİLİNİ sulandırır — o zaman altın artık hiçbir şey söylemez. Bu, sözlü bir
inceliğe bırakılamayacak kadar ucuz bir kayıptır.

Y10/Y11'in geçmişi de kayıtlı: ilk tur (TestFlight 347/362) basamakların
metnini sevk etti, MEKANİZMASINI değil — "oda hattın cümlesini tutar" derken
oda yalnız KUŞANILAN hattın cümlesini tutuyordu ([[feedback_canlida_kurulu_
calisti_degil]]: kod canlıda ≠ canlıda çalıştı). Vaat metinle değil koşulla
ölçülür.

═══ VAKUM KORUMASI ═══════════════════════════════════════════════════════════
[[feedback_vakum_basari]]: aracın BAŞARISIZLIĞI başarısıyla aynı şekle sahip
olamaz. Yedi çapa (şerit · oda · mühür · görünüm slotu · EN · TR · sunucu
düşüş yolu) ÖNCE aranır; biri yoksa çıkış 2. Ayrıca merdiven dizelerinin
SAYISI ölçülür: sıfır dize bulunmuşsa "ihlal yok" demek `all([])` tuzağıdır —
çıkış 2. Ölçülen her gövde (`body` · `sesliCumle` · `rozetRengi` · `esik` ·
`hatlarSeridi` · `envanterKoprusu` · `nötrOda`) ayrıştırılamazsa çıkış 2.

⚠ Her metin ölçümü YORUM SÖKÜLMÜŞ kaynak üzerinde yapılır
([[feedback_yorum_kodu_taklit_eder]]): bu dosyanın ve şeridin gerekçe
yorumları yasak sözcükleri BİZZAT ALINTILIYOR.

═══ KOPYA AĞAÇ (mutasyon sınavı canlı ağaca YAZMAZ) ══════════════════════════
`SET_MERDIVENI_KOK=<dizin>` verilirse iOS dosyaları o kökten okunur. Mutasyon
sınavı (`set_merdiveni_mutasyon.py`) dosyaları geçici bir ağaca kopyalar,
orada bozar ve bu nöbeti oraya bakarak koşturur — canlı `Localizable.strings`
bir saniye bile bozuk kalmaz (2026-09-10 ölçümü: paralel hat aynı tabloyu
okurken mutasyon 0 anahtar okutmuştu). Sunucu düşüş yolu her zaman canlıdır.

Kullanım:  python3 tools/numbers/set_merdiveni_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

from __future__ import annotations

import os
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402

_VARSAYILAN_KOK = pathlib.Path(__file__).resolve().parents[2]
IOS_KOK = pathlib.Path(os.environ.get("SET_MERDIVENI_KOK") or _VARSAYILAN_KOK)
SRV_KOK = pathlib.Path(
    "/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0"
)

SERIT = IOS_KOK / "CryptoHighway/Components/Identity/IdentityLadderRail.swift"
ODA = IOS_KOK / "CryptoHighway/View/Main/Identity/DojoHomeView.swift"
MUHUR = IOS_KOK / "CryptoHighway/Components/Identity/SetCompletionHost.swift"
SLOT = IOS_KOK / "CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift"
EN = IOS_KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = IOS_KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
DUSUS = SRV_KOK / "src/features/lfa/lfa.drop.ts"

ONEK = "identity.ladder."
KANAL_ANAHTARI = "identity.ladder.channel"

# ── Y1 · kanalın CANLI olduğunu söyleyen sunucu çapaları ─────────────────────
# "Kanal var" iddiası bir dosya adıyla kapanmaz: havuzun kimlik parçalarını
# İÇERDİĞİNİ ve düşen satırın KAZANIM izini taşıdığını da ölçeriz.
KANAL_CAPALARI = (
    ("resolveTieredDrop", "tiered düşüş çözücüsü"),
    ("consumable: false", "havuz süzgeci — kimlik parçaları bu süzgeçten geçer"),
    ("EARNED_DROP", "kazanım izi — rozet hakkını SAHİCİ yapan damga"),
)

# ── Y5 · sahte aciliyet sözlüğü (EN + TR) ────────────────────────────────────
ACELE = (
    "last chance", "son şans", "hurry", "acele", "expires", "süresi dolu",
    "süresi doluyor", "ends in", "bitiyor", "countdown", "geri sayım",
    "limited time", "sınırlı süre", "only today", "sadece bugün",
    "before it's gone", "kaçırma", "tükeniyor", "son gün",
)

# ── Y6 · fiyat deseni + güç sözcükleri ───────────────────────────────────────
# ⚠ Sözcük avı DEĞİL desen avı: "satın alınmaz" ve "never bought" birer
#   İNKÂRDIR ve yasaklanamaz. Yasaklanan şey bir FİYATIN dizede belirmesidir.
FIYAT = re.compile(r"(\d[\d.,]*\s*(?:gold|usd|p1x|₺|\$))|(\$\s*\d)", re.I)
# ⚠ FORMAT BELİRTECİ BİR FİYAT DEĞİLDİR — ve bu satır bir ölçümün ürünü:
#   nöbetin ilk koşusunda `%1$d` deseni FİYAT sanıldı (`1` + `$`) ve DÖRT
#   sahte ihlal üretti. Yani nöbet, koruduğu şeyi değil kendi gürültüsünü
#   ölçüyordu. Belirteçler fiyat sınavından ÖNCE sökülür.
BELIRTEC = re.compile(r"%(?:\d+\$)?[@dDiuUxXoOfFeEgGcCsSpaA%]")
# 🔴 SÖZCÜK SINIRI — nöbetin İKİNCİ gürültüsü (2026-09-10, 2. tur): "stat"
#   alt-dize olarak aranıyordu ve "state" (`Its state can be worn`) GÜÇ vaadi
#   sayıldı. "state" bu ekranda komşu şeridin kanonik sözcüğü ("WEAR YOUR
#   STATE"); onu yasaklamak nöbeti değil sözlüğü bozardı. EN kökleri artık
#   TAM SÖZCÜK (çoğul/çekim ekiyle), TR kökleri sözcük BAŞINDA (Türkçe ek alır:
#   "çarpanı", "hasarı"). Mutasyon M13 (" +5 stats") kırmızı, kontrol K3
#   ("in this state") yeşil kalır — ikisi birden sınanır.
GUC_KOKLERI = (
    re.compile(r"\bmultipliers?\b", re.I),
    re.compile(r"\bdamage\b", re.I),
    re.compile(r"\bbonus(?:es)?\b", re.I),
    re.compile(r"\bbuffs?\b", re.I),
    re.compile(r"\baps\b", re.I),
    re.compile(r"\bboost(?:s|ed|er)?\b", re.I),
    re.compile(r"\bstats?\b", re.I),
    re.compile(r"\byields?\b", re.I),
    re.compile(r"\bdps\b", re.I),
    re.compile(r"\b(?:çarpan|carpan|hasar)\w*", re.I),
    re.compile(r"\bgüç bonusu", re.I),
)
# Merdiven KODUNUN dokunmaması gereken satın alma yüzeyleri.
SATIS_SEMBOLLERI = (
    "priceGold", "StoreKit", "productId", "skuId", "PurchaseViewModel",
    "BuyItemSheet", "CosmeticService", "offerRail", "paywall",
)

# ── Y7 · hareket sembolleri + ölçüm borcu çapası ─────────────────────────────
BORC_CAPASI = "ÖLÇÜM BORCU"
HAREKET_SEMBOLLERI = ("withAnimation", ".animation(", "repeatForever",
                      "RDLMotion", "Animation.")
HAM_KACAK = re.compile(r"withAnimation\(\s*\.(?:easeInOut|easeOut|easeIn|linear)\s*\(")

# ── Y8 · mühür çapaları (SetCompletionHost — DEĞİŞTİRİLMEZ) ──────────────────
MUHUR_CAPALARI = ("REJECTED-BY-DESIGN", "codes.allSatisfy", "quantity > 0")
# Merdiven KUŞANMA eksenine girmez: 3/5'i açan seçim slotun işidir, şeridin değil.
KUSANMA_EKSENI = re.compile(r"\b(?:un)?equip|\bworn\b|\bactiveLine\b|equippedSlot", re.I)
# Görünüm slotundan yalnız EŞİK okunur; başka her üye (secim · sec( · kalibiTazele
# · otomatikYaz · anahtarlar) şeridi slotun yazarı/okuyucusu yapar.
SLOT_YAZAR = re.compile(r"IdentityAppearanceSlot\.(?!acikEsik\b)\w+")

# ── Y9 · dokunma / erişilebilirlik ───────────────────────────────────────────
TAP_SEMBOLLERI = ("onTapGesture", ".gesture(", "Button {", "Button(")
ERISIM_CAPALARI = ("accessibilityElement", "accessibilityLabel")

# ── Y10/Y11 · odadaki mekanizma ──────────────────────────────────────────────
CEVAP_RENK = re.compile(
    r"foregroundStyle\(\s*\(?\s*(?:aktif\s*\|\|\s*cevap|cevap\s*\|\|\s*aktif)\s*\)?\s*\?\s*set\.accent"
)

# ── Y12 · tek eşik ───────────────────────────────────────────────────────────
DURUS_TURETIM = re.compile(r"case\s+\.durus\s*:\s*return\s+IdentityAppearanceSlot\.acikEsik\b")
SLOT_ESIK_BILDIRIMI = re.compile(r"static\s+let\s+acikEsik\s*=\s*\d+")

# ── Y13 · 44pt ───────────────────────────────────────────────────────────────
HEDEF_44 = re.compile(r"minHeight:\s*44\b")
CONTENT_SHAPE = "contentShape(Rectangle())"


def _govde(kod: str, desen: re.Pattern) -> str | None:
    """Bir bildirimin süslü parantez gövdesini döndürür (denk parantez sayımı)."""
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def _yer_tutucular(kalip: str) -> set:
    """`%1$d` gibi konumlu yer tutucuların (konum, tür) kümesi."""
    return {(int(k), t) for k, t in re.findall(r"%(\d+)\$([@dDiuUfF])", kalip)}


def main() -> int:
    # ═══ VAKUM KAPISI ════════════════════════════════════════════════════════
    for ad, p in (("merdiven şeridi", SERIT), ("Dōjō odası", ODA),
                  ("5/5 mührü", MUHUR), ("görünüm slotu", SLOT),
                  ("EN tablosu", EN), ("TR tablosu", TR),
                  ("sunucu düşüş yolu", DUSUS)):
        if not p.exists():
            print(f"🔴 VAKUM: {ad} yok — {p}")
            print("   'Kural ihlali yok' ile 'dosyayı bulamadım' AYRI şeylerdir.")
            return 2

    serit_ham = SERIT.read_text(encoding="utf-8")
    serit = yorumsuz(serit_ham)
    oda = yorumsuz(ODA.read_text(encoding="utf-8"))
    muhur_ham = MUHUR.read_text(encoding="utf-8")
    slot = yorumsuz(SLOT.read_text(encoding="utf-8"))
    en = strings_kayitlari(EN.read_text(encoding="utf-8"))
    tr = strings_kayitlari(TR.read_text(encoding="utf-8"))
    dusus = DUSUS.read_text(encoding="utf-8")

    en_merdiven = {k: v for k, v in en.items() if k.startswith(ONEK)}
    tr_merdiven = {k: v for k, v in tr.items() if k.startswith(ONEK)}
    if not en_merdiven:
        print(f"🔴 VAKUM: EN tablosunda `{ONEK}*` ile başlayan HİÇ kayıt yok.")
        print("   Boş kümede her iddia doğrudur; bu bir ölçüm değildir.")
        return 2

    basamaklar = _govde(serit, re.compile(r"enum\s+KimlikBasamagi\s*:"))
    if basamaklar is None:
        print("🔴 VAKUM: `enum KimlikBasamagi` gövdesi ayrıştırılamadı.")
        return 2
    kademe_sayisi = len(re.findall(r"^\s*case\s+\w+", basamaklar, re.M))
    if kademe_sayisi < 3:
        print(f"🔴 VAKUM: merdivende {kademe_sayisi} basamak ayrıştırıldı (<3).")
        print("   Tek basamaklı bir 'merdiven' zaten bir ANAHTAR'dır; ölçüm anlamsız.")
        return 2

    hatlar_govdesi = _govde(oda, re.compile(r"var\s+hatlarSeridi\s*:\s*some\s+View\s*\{"))
    kopru_govdesi = _govde(oda, re.compile(r"func\s+envanterKoprusu\s*\("))
    notr_govdesi = _govde(oda, re.compile(r"var\s+nötrOda\s*:\s*some\s+View\s*\{"))
    if hatlar_govdesi is None or kopru_govdesi is None or notr_govdesi is None:
        print("🔴 VAKUM: odanın `hatlarSeridi` / `envanterKoprusu` / `nötrOda` "
              "gövdesi ayrıştırılamadı — basamak mekanizması ve 44pt ölçülemez.")
        return 2
    if not SLOT_ESIK_BILDIRIMI.search(slot):
        print("🔴 VAKUM: görünüm slotunda `static let acikEsik = <sayı>` bildirimi yok — "
              "tek eşik yasası (Y12) ölçülecek kaynağı bulamadı.")
        return 2

    ihlal: list[str] = []

    # ═══ Y1 · KANALSIZ İÇERİK YOK ════════════════════════════════════════════
    # 🔴 BU YASA MUTASYONDA GÜÇLENDİRİLDİ (2026-09-10, M2 yeşil kaldı).
    # İlk hâli *"anahtar dosyada geçiyor mu"* diye soruyordu — yani tam olarak
    # [[feedback_varlik_sorgusu_kordur]]'ün tarif ettiği SÜS nöbeti. Mutasyon
    # çizilen cümleyi sildi, nöbet YEŞİL kaldı: çünkü anahtar VoiceOver
    # etiketinde de geçiyordu ve tek isabet yasayı doyuruyordu. Yani kanal
    # cümlesi GÖREN oyuncudan kaldırılabilirdi ve hiçbir şey kırmızıya dönmezdi.
    # Doğru soru "geçiyor mu" değil, **hangi yolda geçiyor**: kanal hem ÇİZİLİR
    # hem OKUNUR — iki yüzey ayrı ayrı ölçülür.
    body_govdesi = _govde(serit, re.compile(r"var\s+body\s*:\s*some\s+View\s*\{"))
    sesli_govdesi = _govde(serit, re.compile(r"var\s+sesliCumle\s*:\s*String\s*\{"))
    if body_govdesi is None or sesli_govdesi is None:
        print("🔴 VAKUM: şeridin `body` / `sesliCumle` gövdesi ayrıştırılamadı.")
        print("   Kanalın hangi yolda geçtiği ölçülemeden Y1 hüküm veremez.")
        return 2
    if KANAL_ANAHTARI not in body_govdesi:
        ihlal.append(
            f"Y1 · şerit `{KANAL_ANAHTARI}` cümlesini ÇİZMİYOR (gövdede yok) — "
            "merdiveni gösterip nasıl tırmanılacağını söylememek bir tuzaktır.")
    if KANAL_ANAHTARI not in sesli_govdesi:
        ihlal.append(
            f"Y1 · `{KANAL_ANAHTARI}` VoiceOver cümlesinde YOK — gören oyuncu "
            "kanalı öğrenir, görmeyen öğrenmez.")
    for tablo_adi, tablo in (("EN", en), ("TR", tr)):
        if not tablo.get(KANAL_ANAHTARI):
            ihlal.append(
                f"Y1 · `{KANAL_ANAHTARI}` {tablo_adi} tablosunda GEÇERLİ bir "
                "kayıt olarak yok (anahtar bozuk bir satırın içinde olabilir).")
    for sembol, ne in KANAL_CAPALARI:
        if sembol not in dusus:
            ihlal.append(
                f"Y1 · sunucu düşüş yolunda `{sembol}` YOK ({ne}). Kanal ölmüşse "
                "merdiven kazanılamaz bir içeriktir — ve kanalsız içerik ÜRETİLMEZ.")

    # ═══ Y2 · KAZANILAN ≠ SATIN ALINAN ═══════════════════════════════════════
    altin_sayisi = serit.count("brandGold")
    renk_govdesi = _govde(serit, re.compile(r"static\s+func\s+rozetRengi\s*\("))
    if renk_govdesi is None:
        print("🔴 VAKUM: `rozetRengi` gövdesi ayrıştırılamadı — renk yasası ölçülemez.")
        return 2
    if altin_sayisi != 1:
        ihlal.append(
            f"Y2 · `brandGold` şeritte {altin_sayisi} kez geçiyor, TAM 1 olmalı. "
            "Kanıt rozetinin TEK kapısı `rozetRengi`dir; ikinci bir altın "
            "kullanımı kapıyı atlar.")
    elif "brandGold" not in renk_govdesi:
        ihlal.append(
            "Y2 · tek `brandGold` kullanımı `rozetRengi` gövdesinin DIŞINDA — "
            "renk kararı kapıdan kaçmış.")
    else:
        ad_dali = re.search(r"case\s+\.ad\s*:\s*return\s+Color\.brandGold", renk_govdesi)
        alt_dal = re.search(r"case\s+\.cevap,\s*\.durus\s*:\s*return\s+hat\.accent",
                            renk_govdesi)
        if not ad_dali:
            ihlal.append(
                "Y2 · `brandGold` 5/5 (`\\.ad`) dalında DEĞİL. brandGold bu oyunda "
                "'kazanıldı' demektir; alt basamağa verilmesi kanıt rozetinin "
                "dilini sulandırır.")
        if not alt_dal:
            ihlal.append(
                "Y2 · alt basamaklar (`\\.cevap, \\.durus`) hat accent'ini "
                "döndürmüyor — kazanılanla satın alınabilir olanın görsel dili "
                "ayrışmıyor.")
    if "guard acik else" not in renk_govdesi:
        ihlal.append(
            "Y2 · kilitli basamağın NÖTR dalı (`guard acik else`) yok — kilitli "
            "bir basamak hat rengiyle çizilirse kazanılmamış olan kazanılmış "
            "görünür.")

    # ═══ Y3 · MERDİVEN GÖRÜNÜR ═══════════════════════════════════════════════
    if "KimlikBasamagi.allCases" not in serit:
        ihlal.append(
            "Y3 · şerit `KimlikBasamagi.allCases` üzerinde dönmüyor — basamakların "
            "bir kısmı çizim dışı kalabilir.")
    if "EmptyView()" in serit:
        ihlal.append(
            "Y3 · şeritte `EmptyView()` var. Kilitli basamak GİZLENMEZ: merdivenin "
            "bütün tezi, bir sonraki kilidin ŞARTIYLA BİRLİKTE görünür durmasıdır.")
    for anahtar in ("identity.ladder.remain.one", "identity.ladder.remain.many"):
        if anahtar not in serit:
            ihlal.append(f"Y3 · şart cümlesi anahtarı `{anahtar}` şeritte yok — "
                         "kilit gösterilip şartı yazılmıyor.")
        for tablo_adi, tablo in (("EN", en), ("TR", tr)):
            if not tablo.get(anahtar):
                ihlal.append(f"Y3 · `{anahtar}` {tablo_adi} tablosunda yok.")

    # ═══ Y4 · İKİNCİ LİSTE YOK ═══════════════════════════════════════════════
    for onek in ("BUSHIDO_", "TEMPEST_", "TETSU_"):
        if onek in serit:
            ihlal.append(
                f"Y4 · şeritte `{onek}` parça kodu ELLE yazılmış. Eşikler ve üyelik "
                "`IdentitySet.codes`ten TÜRETİLİR; elle yazılan ikinci bir liste "
                "ilk yeni parçada sessizce ayrışır.")
    esik_govdesi = _govde(basamaklar, re.compile(r"func\s+esik\s*\("))
    if esik_govdesi is None:
        print("🔴 VAKUM: `esik(toplam:)` gövdesi ayrıştırılamadı.")
        return 2
    if not re.search(r"case\s+\.ad\s*:\s*return\s+toplam", esik_govdesi):
        ihlal.append(
            "Y4 · son basamağın eşiği `toplam`dan TÜRETİLMİYOR (sabit yazılmış). "
            "Bir hatta altıncı parça eklendiği gün son basamak ASLA açılmaz.")
    if "hat.codes" not in serit:
        ihlal.append(
            "Y4 · sahiplik sayımı `hat.codes` üzerinden türetilmiyor — merdiven "
            "kendi üyelik listesini uydurmuş olur.")

    # ═══ Y5 · SAHTE ACİLİYET YOK ═════════════════════════════════════════════
    for tablo_adi, tablo in (("EN", en_merdiven), ("TR", tr_merdiven)):
        for anahtar, deger in tablo.items():
            dusuk = deger.lower()
            for kelime in ACELE:
                if kelime in dusuk:
                    ihlal.append(
                        f"Y5 · {tablo_adi} `{anahtar}` sahte aciliyet taşıyor "
                        f"(`{kelime}`). Kıtlık ancak kurallar şeffafsa STATÜDÜR; "
                        "geri sayım ve 'son şans' dili YASAK.")

    # ═══ Y6 · SATILMAZ, GÜÇ VERMEZ ═══════════════════════════════════════════
    for sembol in SATIS_SEMBOLLERI:
        if sembol in serit:
            ihlal.append(
                f"Y6 · şerit satın alma yüzeyine dokunuyor (`{sembol}`). Merdivenin "
                "hiçbir basamağı bir SKU'ya, pakete ya da hızlandırıcıya bağlanamaz: "
                "parça yalnız düşüşten gelir.")
    for tablo_adi, tablo in (("EN", en_merdiven), ("TR", tr_merdiven)):
        for anahtar, deger in tablo.items():
            if FIYAT.search(BELIRTEC.sub(" ", deger)):
                ihlal.append(
                    f"Y6 · {tablo_adi} `{anahtar}` bir FİYAT taşıyor. Merdiven bir "
                    "raf değildir.")
            for kok in GUC_KOKLERI:
                m = kok.search(deger)
                if m:
                    ihlal.append(
                        f"Y6 · {tablo_adi} `{anahtar}` GÜÇ vaat ediyor (`{m.group(0)}`). "
                        "Merdiven GÖRÜNÜRLÜK açar, güç AÇMAZ — pay-to-win yapısal "
                        "imkânsızlığı buna bağlı.")

    # ═══ Y7 · ÖLÇÜLMEMİŞ HAREKET GİRMEZ ══════════════════════════════════════
    if BORC_CAPASI not in serit_ham:
        ihlal.append(
            f"Y7 · şerit `{BORC_CAPASI}` kaydını taşımıyor. Hareketin neden YOK "
            "olduğu dosyada yazılı değilse, yokluk bir karar değil bir unutkanlık "
            "gibi okunur ve ilk turda 'eksik' diye doldurulur.")
    else:
        for sembol in HAREKET_SEMBOLLERI:
            if sembol in serit:
                ihlal.append(
                    f"Y7 · ölçüm borcu AÇIKKEN şeride hareket girmiş (`{sembol}`). "
                    "Ölçemediğin bir maliyeti 'muhtemelen ucuz' diye eklemek bu "
                    "deponun yasak listesindedir. Önce kare bütçesini ölç, sonra "
                    "borcu kapat, sonra bu yasayı güncelle.")
    if HAM_KACAK.search(serit):
        ihlal.append(
            "Y7 · ham `withAnimation(.easeInOut…)` kaçağı — Reduce Motion kapısını "
            "ATLAR. Hareket daima `RDLMotion.honest/akici` üzerinden geçer.")
    # Odaya eklenen basamak mekanizması da ölçülmemiş hareket TAŞIMAZ: `if durus`
    # bloğu düz metindir. (Odanın geri kalanı bu nöbetin kapsamı dışında.)
    durus_blogu = _govde(hatlar_govdesi, re.compile(r"if\s+durus\s*\{"))
    if durus_blogu and any(s in durus_blogu for s in HAREKET_SEMBOLLERI):
        ihlal.append(
            "Y7 · odadaki 3/5 cümle bloğuna hareket girmiş — basamak mekanizması "
            "ölçüm borcu açıkken düz metin kalır.")

    # ═══ Y8 · MÜHÜR SAĞLAM ═══════════════════════════════════════════════════
    for capa in MUHUR_CAPALARI:
        if capa not in muhur_ham:
            ihlal.append(
                f"Y8 · 5/5 mührü zedelenmiş: `{capa}` `SetCompletionHost.swift`te "
                "yok. Merdiven mührün ETRAFINA kuruldu, İÇİNE değil.")
    if re.search(r"func\s+isComplete\s*\(", serit):
        ihlal.append(
            "Y8 · şerit kendi `isComplete` tanımını açmış — 5/5 gerçeğinin İKİNCİ "
            "bir kaynağı doğdu. Tamlık tek yerden okunur.")
    kusanma = KUSANMA_EKSENI.search(serit)
    if kusanma:
        ihlal.append(
            f"Y8 · şerit KUŞANMA/SLOT eksenine girmiş (`{kusanma.group(0)}`). "
            "Hâli seçmek görünüm slotunun işidir; merdiven onu OKUR, yazmaz.")
    yazar = SLOT_YAZAR.search(serit)
    if yazar:
        ihlal.append(
            f"Y8 · şerit görünüm slotunun eşik dışı bir üyesine dokunuyor "
            f"(`{yazar.group(0)}`). Slottan yalnız `acikEsik` okunur — seçim, "
            "anahtar ve tazeleme şeridin işi değildir.")

    # ═══ Y9 · OKUMA, KAPI DEĞİL ══════════════════════════════════════════════
    for sembol in TAP_SEMBOLLERI:
        if sembol in serit:
            ihlal.append(
                f"Y9 · şeride dokunma hedefi eklenmiş (`{sembol}`). Bu şerit bir "
                "OKUMADIR. Gerçekten kapı olacaksa: ≥44pt hedef + VoiceOver'a "
                "DÜĞME rolü + bu yasanın gerekçeli güncellenmesi ŞARTTIR.")
    for capa in ERISIM_CAPALARI:
        if capa not in serit:
            ihlal.append(
                f"Y9 · şeritte `{capa}` yok — VoiceOver merdiveni üç sessiz nokta "
                "olarak okur; nerede durduğun, ne açıldığı ve ne kaldığı kaybolur.")

    # ═══ Y10 · VAAT = MEKANİZMA (2/5 — hat cevap verir) ══════════════════════
    # Şerit "rengi bu odada senin" diyor. Bu cümle, odada hattın ADININ `cevap`
    # açıkken accent'e dönmesiyle DOĞRU olur — başka hiçbir şeyle değil.
    if "IdentityLadder.acik(.cevap" not in hatlar_govdesi:
        ihlal.append(
            "Y10 · oda 2/5 basamağını (`IdentityLadder.acik(.cevap`) HESAPLAMIYOR — "
            "'hat cevap verir' bir metin olarak sevk edilir, bir mekanizma olarak değil.")
    if not CEVAP_RENK.search(hatlar_govdesi):
        ihlal.append(
            "Y10 · odada hattın adı `cevap` açıkken kendi rengini ALMIYOR "
            "(`foregroundStyle((aktif || cevap) ? set.accent : …)` yok). 2/5'in "
            "odadaki karşılığı bu satırdır; yoksa basamak bir vaattir.")

    # ═══ Y11 · VAAT = MEKANİZMA (3/5 — hat ayakta durur) ═════════════════════
    # "Oda hattın kendi cümlesini tutar, sen yokken de." Ölçüsü: `if durus {`
    # bloğunun içinde `doctrineLine` ÇİZİLİYOR — kuşanma şartına değil, sahiplik
    # basamağına bağlı. Blok `if aktif`e kayarsa vaat yine yalan olur.
    if "IdentityLadder.acik(.durus" not in hatlar_govdesi:
        ihlal.append(
            "Y11 · oda 3/5 basamağını (`IdentityLadder.acik(.durus`) HESAPLAMIYOR.")
    if durus_blogu is None:
        ihlal.append(
            "Y11 · odada `if durus { … }` bloğu yok — 3/5'te hattın cümlesi "
            "tutulmuyor; şerit 'oda cümleyi tutar' derken oda tutmuyor.")
    elif "doctrineLine" not in durus_blogu:
        ihlal.append(
            "Y11 · `if durus` bloğu hattın cümlesini (`doctrineLine`) ÇİZMİYOR — "
            "blok var, vaat yine boş.")

    # ═══ Y12 · TEK EŞİK ══════════════════════════════════════════════════════
    if not DURUS_TURETIM.search(esik_govdesi):
        ihlal.append(
            "Y12 · 3/5 eşiği `IdentityAppearanceSlot.acikEsik`ten TÜRETİLMİYOR "
            "(literal yazılmış). Aynı ekranda iki eşik yaşarsa biri bir gün yalan "
            "söyler: şerit 'bir parça kaldı' derken hâl açılmaz — ya da tersi.")

    # ═══ Y13 · 44pt ══════════════════════════════════════════════════════════
    for ad, govde in (("envanterKoprusu", kopru_govdesi), ("nötrOda tuşu", notr_govdesi)):
        if not HEDEF_44.search(govde):
            ihlal.append(
                f"Y13 · odanın dokunma hedefi `{ad}` `minHeight: 44` taşımıyor — "
                "HIG asgari hedef alanı 44pt; 9pt metin + chevron ~12pt'lik bir "
                "hedeftir ve Dōjō'nun tek envanter yoludur.")
        if CONTENT_SHAPE not in govde:
            ihlal.append(
                f"Y13 · `{ad}` `{CONTENT_SHAPE}` taşımıyor — 44pt çerçevenin boş "
                "kısmı dokunuş almaz; yükseklik büyür, hedef büyümez.")

    # ═══ EN ↔ TR PARİTESİ + YER TUTUCU DİZİLİMİ ══════════════════════════════
    for anahtar, deger in sorted(en_merdiven.items()):
        if anahtar not in tr_merdiven:
            ihlal.append(f"PARİTE · `{anahtar}` TR tablosunda yok.")
            continue
        if _yer_tutucular(deger) != _yer_tutucular(tr_merdiven[anahtar]):
            ihlal.append(
                f"PARİTE · `{anahtar}` yer tutucu dizilimi EN ile TR arasında "
                "AYRIŞMIŞ. Bu depoda o ayrışma canlı cihazda SIGSEGV üretti.")

    if ihlal:
        print(f"🔴 SET MERDİVENİ KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   Merdiven bir ANAHTAR'a geri çökerse ilk dört parça yeniden")
        print("   anlamsızlaşır — ve o parçalar ~265 Omegatsu'luk emeğin karşılığı.")
        return 1

    print(
        f"✅ Set merdiveni sağlam: {kademe_sayisi} basamak · "
        f"{len(en_merdiven)} dize (EN↔TR parite, yer tutucu hizalı) · "
        f"kanal CANLI ({len(KANAL_CAPALARI)} sunucu çapası) · "
        f"brandGold TAM 1 kez, yalnız 5/5 dalında · kilitli basamak şartını yazar · "
        f"eşikler türetiliyor (5/5←codes.count · 3/5←acikEsik) · aciliyet/fiyat/güç dili yok · "
        f"ölçüm borcu kayıtlı, hareket YOK · 5/5 mührü el değmemiş · slot salt-okur · "
        f"tap yok, VoiceOver tek cümle · oda: 2/5 renk + 3/5 cümle MEKANİZMA · 44pt ×2"
    )
    return 0


sys.exit(main())
