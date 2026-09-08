#!/usr/bin/env python3
"""
HIZ VE SKOR SATILMAZ — vaat sözlüğü nöbeti (3.12, 2026-09-07)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Anayasanın iki yapısal yasağı var:
  · **pay-to-win yapısal imkânsız** — para ilerlemeyi HIZLANDIRMAZ
  · **skor satın alınamaz** — sıralama ÇİĞ APS'tir; item çarpanı YOKTUR
    (sunucu gerçeği: `project_lfacore_score_truth`)

⚠ ÖLÇÜLDÜ (2026-09-07): dize sözlüğünde ÜÇ vaat duruyordu —
    "Speed up your progress with a subscription. Tap to view plans."
    "Speed up your progression"      → "İlerlemeni hızlandır"
    "Boost your score"               → "Skorunu yükselt"
Üçü de **ÖLÜYDÜ** (hiçbir Swift dosyasından çağrılmıyordu) ⇒ oyuncu bunları
HİÇ görmedi, yani yaşanmış bir ihlal DEĞİL. Ama sözlükte duran bir vaat, bir
gün bir görünüme bağlanmayı bekleyen bir tuzaktır: birinin `AppLocale.t(...)`
yazması yeter ve o an oyun, yapısal olarak yapamadığı şeyi SATMIŞ olur.
Dizeler silindi; bu nöbet geri gelmelerini engeller.

⚠ DÜRÜST SINIR — BU NÖBET BİR SÖZLÜKTÜR, BİR ANLAM ÇÖZÜCÜ DEĞİL.
Yakaladığı şey listelediği KALIPLARDIR; yeni bir dille yazılmış aynı vaat
(ör. "ilerlemeni katla") buradan geçer. Bir taramanın bulguları tarayıcının
sözlüğü kadar geniştir ve bu satır bilerek yazılıdır ki nöbet "her ihlali
yakalar" sanılmasın. Yeni kalıp görülünce LİSTEYE EKLENİR.

⚠ NE YASAK DEĞİL: oyunun İÇİNDE kazanılan hızlanma/çarpan (combo, streak,
Omegatsu) serbesttir ve satılmaz — yasak olan PARAYLA hız/skor VAADİDİR.
Bu yüzden kalıplar satın-alma dilini (`subscription`, `abonelik`, `satın`)
ya da doğrudan emir kipini hedefler, oyun içi mekanik anlatımını değil.

⚠ VE BU NÖBET İLK KOŞUSUNDA BİR YANLIŞ ALARM VERDİ (kayda geçer): LFA
ÖĞRETİCİSİNDEKİ "Boost your score" başlığını ihlal saydı. O oyun İÇİNDE
kazanılan skoru anlatıyor, satış vaadi değil. Kapsam anahtar UZAYINA
daraltıldı (`PARA_ONEKLERI`) — yanlış alarm veren bir nöbet bir hafta içinde
kapatılır ve geriye SIFIR koruma kalır.

MUTASYON KANITI:
  MP1 EN vaadi geri konur   → 🔴
  MP2 TR vaadi geri konur   → 🔴
  MP3 skor vaadi geri konur → 🔴
  MP4 dedektör körleştirilir (liste boşaltılır) → 🔴 (vakum kapısı)
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

# Kalıplar SAHADAN ölçüldü (silinen üç dize) + en yakın ikizleri.
# Her biri PARAYLA hız/skor vaadini hedefler.
YASAK_KALIPLAR = [
    (r"speed up your (progress|progression)", "parayla ilerleme hızlandırma vaadi (EN)"),
    (r"ilerlemeni\s+hızlandır", "parayla ilerleme hızlandırma vaadi (TR)"),
    (r"boost your score", "skor satın alma vaadi (EN)"),
    (r"skorunu\s+(yükselt|artır)", "skor satın alma vaadi (TR)"),
    (r"(buy|satın al).{0,24}(rank|sıralama)", "sıralama satın alma vaadi"),
]

# ═══ BİLEREK YASAKLANMAYANLAR — ve NİYE (2026-09-08) ════════════════════════
#
# Bir plan kalemi (PK-ekonomi-10) `carousel.tempo.body`deki "hızlandırır"
# kelimesinin yasaklanmasını istedi: "satın alınanın hız taşıyamayacağı
# kuralıyla doğrudan çelişiyor." O KURAL YOKTUR — kayıtlı olan bunun TERSİDİR.
#
#   memory `project_lfacore_score_truth` (Reader'ın KENDİ düzeltmesi):
#     "sıralama SATILAMAZ (kanun) · P1X kazanma hızı ve forge SATIN ALINABİLİR"
#     ve: "sıralama çiğ aps'ye bağlı, itemli de olsa itemsiz de olsa rekor
#          kırabilir; itemler APS'yi arttırmaz."
#
# ⚠ VE AYNI HATA BİR KEZ YAPILDI: "Bu yanlış öncüle dayanarak VIP'in DOĞRU olan
#   cümlesi zayıflatıldı, sonra geri alındı (iOS 7a12b61). The Reader itiraz
#   etti ve haklıydı." Yani bu kalemi uygulamak, geri alınmış bir hatayı
#   tekrarlamak olurdu ([[feedback_karar_kaydi_once]]: plan bir HİPOTEZ, karar
#   kaydı bir HÜKÜMDÜR).
#
# AYRIM BU DOSYANIN KENDİ SINIRIYLA AYNI: yasak olan PARAYLA hız/skor VAADİDİR
# (emir kipi, ikinci tekil: "İlerlemeni hızlandır"). `carousel.tempo.body` ise
# bir OLGU CÜMLESİDİR ve hemen kayıtlanıyor:
#   "Abonelik tırmanışı hızlandırır — envanter ve LFA buff seviyeleri ilk
#    günden. İsteğe bağlı, daima. Antrenman sonsuza dek ücretsiz."
# Abonelik gerçekten aylık Gold + scroll + teçhizat veriyor; "hızlandırır"
# YALAN DEĞİL. Onu silmek copy'yi daha dürüst DEĞİL, daha BULANIK yapardı.
#
# ⇒ `hızlandır` KALIP LİSTESİNE EKLENMEZ. Bu bir unutma değil bir KARAR;
#   burada yazılıdır ki bir dahaki tur yeniden denemesin.
BILEREK_YASAKLANMAYAN = {
    "hızlandır (olgu kipi)": (
        "PK-ekonomi-10 istedi; REDDEDİLDİ. Kayıtlı karar: sıralama satılamaz "
        "AMA P1X kazanma hızı satın alınabilir. Emir kipi (`ilerlemeni "
        "hızlandır`) ZATEN yasak; olgu kipi (`abonelik tırmanışı hızlandırır`) "
        "doğrudur ve kayıtlanmıştır. "
        "🔴 AYNI CÜMLE İKİNCİ BİR KALEM KİMLİĞİYLE DE GELDİ: PK-doktrin-06 "
        "(2026-09-08) — bu kez farklı bir gerekçeyle: 'oyunun İLK EKRANI "
        "hızlanma satıyor; bir önceki kart It won't get easier diyor'. "
        "AYRI ARGÜMAN, AYRI CEVAP: iki kart AYNI NESNEDEN söz etmiyor. Kart 2 "
        "ANTRENMANI anlatıyor (`carousel.heart.body`: 'Bu şans değil antrenman. "
        "Kolaylaşmayacak — sen keskinleşeceksin'), kart 3 EKONOMİ TIRMANIŞINI. "
        "Ve uzlaşma kart 3'ün KENDİ son cümlesinde yazılı: 'Antrenman sonsuza "
        "dek ücretsiz.' Yani satılan şey tam olarak kart 2'nin konusu DEĞİLDİR. "
        "Kalem cümleyi fiilde bırakıp üçüncü cümleyi okumuyor."
    ),
}

# VAKUM: dedektörün gerçekten ısırdığını kanıtlayan bilinen-kötü örnek.
# (Dosyada YOK; yalnız bellekte sınanır. Liste boşaltılırsa burası kırmızı yanar.)
KANIT_ORNEGI = '"x" = "Speed up your progression";'


# 🔴 KAPSAM: YALNIZ PARA YÜZEYLERİ.
#
# ⚠ İLK KOŞUDA BİR YANLIŞ ALARM VERDİ ve düzeltmesi buradadır: nöbet
# `lfa.tut.moves.sub` = "Boost your score" satırını ihlal saydı. O bir LFA
# ÖĞRETİCİ başlığıdır ve oyun İÇİNDE kazanılan skoru anlatır — satın alma
# vaadi DEĞİL. Anayasa oyun içi kazanımı yasaklamaz; yasakladığı PARAYLA
# hız/skor VAADİDİR. Kural o yüzden anahtar UZAYINA bağlandı: bir vaat ancak
# bir PARA yüzeyinde satış vaadi olur.
#
# (Kapsamı daraltmak nöbeti zayıflatmaz, DOĞRULTUR: yanlış alarm veren bir
# nöbet bir hafta içinde kapatılır ve o zaman sıfır koruma kalır.)
PARA_ONEKLERI = (
    "subs.", "purchase.", "store.", "shop.", "pass.", "vip.",
    "offer.", "founder.", "genesis.", "iap.", "topup.", "paywall.",
)


def satirlar(yol: Path):
    """Para yüzeylerindeki dize satırlarını döndürür (anahtar + değer)."""
    for i, l in enumerate(yol.read_text(encoding="utf-8").split("\n"), 1):
        s = l.strip()
        if s.startswith("//") or "=" not in s:
            continue
        anahtar = s.split("=", 1)[0].strip().strip('"')
        if not anahtar.startswith(PARA_ONEKLERI):
            continue
        yield i, s


def ihlaller(metin: str):
    for desen, aciklama in YASAK_KALIPLAR:
        if re.search(desen, metin, re.IGNORECASE):
            yield aciklama


def main() -> int:
    # 0 · VAKUM — dedektör kör mü? Bilinen-kötü örnek yakalanmıyorsa
    # aşağıdaki "ihlal yok" sonucu bir CEVAP DEĞİL bir ARIZADIR.
    if not list(ihlaller(KANIT_ORNEGI)):
        print("🔴 VAKUM: dedektör bilinen-kötü örneği YAKALAYAMADI — tarama kör")
        return 1

    bulgular = []
    okunan = 0
    for yol in DIZELER:
        if not yol.exists():
            print(f"🔴 DİZE DOSYASI YOK: {yol.name}")
            return 1
        for no, s in satirlar(yol):
            okunan += 1
            for aciklama in ihlaller(s):
                bulgular.append(f"{yol.parent.name}:{no} — {aciklama}\n      {s[:96]}")

    # VAKUM 2 — para yüzeyinde gerçekten bir sözlük okuduk mu? (0 satır →
    # önek listesi bozulmuş ya da anahtar şeması değişmiş demektir; "ihlal yok"
    # o hâlde bir CEVAP DEĞİL bir ARIZADIR.)
    if okunan < 100:
        print(f"🔴 VAKUM: para yüzeyinde yalnız {okunan} dize okundu — önek şeması bozulmuş olabilir")
        return 1

    if bulgular:
        print("🔴 HIZ/SKOR SATIŞ VAADİ — %d BULGU" % len(bulgular))
        for b in bulgular:
            print(f"   · {b}")
        print("\n   Anayasa: pay-to-win yapısal imkânsız · skor satın alınamaz.")
        print("   Oyun İÇİNDE kazanılan hızlanma serbesttir; PARAYLA vaat edilmesi değil.")
        return 1

    print(f"✅ hız/skor satış vaadi yok — {okunan} PARA yüzeyi dizesi, {len(YASAK_KALIPLAR)} kalıp")
    # Muafiyet SESSİZ kalamaz: neyin BİLEREK yasaklanmadığı her koşuda basılır
    # ([[feedback_muhur_kapsami_tiptir]] — kimsenin vermediği af olmasın diye).
    for ad, neden in BILEREK_YASAKLANMAYAN.items():
        print(f"   ⓘ BİLEREK yasaklanmadı — {ad}: {neden[:96]}…")
    return 0


if __name__ == "__main__":
    sys.exit(main())
