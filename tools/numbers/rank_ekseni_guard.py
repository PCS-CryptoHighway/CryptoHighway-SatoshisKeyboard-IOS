#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SIRALAMA EKSENİ — söz, EKRANDA GÖRÜNENİ adlandırır (indeks:3.6 · PK-doktrin-15).

Anayasa: *"pay-to-win yapısal imkânsız · skor satın alınamaz."* Sıralama
tahtası bu sözün verildiği yerdir ve söz orada CANLI: `lfa.rank.axis.*`.

🔴 ÖLÇÜLEN BOŞLUK: söz *"Eşya, VIP ve abonelik burada hiçbir şeyi
oynatmaz"* diyordu — ama oyuncunun sıralama SATIRINDA gördüğü şeyler
bunlar değil. `RankUserScore.swift` satıra şunları çiziyor: VIP **tacı**
(`crown.fill`), VIP **halkası** (dış çember) ve **isim rengi**, ve Order
**arması** (`shield.lefthalf.filled`). Arma bir "eşya" da değil bir "VIP"
de değil — kodun kendi yorumuyla *"kazanılan zafer onuru"*. Yani satırda
görünen bir işaret, sözün saydığı kümede YOKTU: oyuncu armayı görüp
"bu puana mı katılıyor?" diye sorabilirdi ve cümle ona cevap vermiyordu.

⚠ VE YORUMA ALINMIŞ BİR CÜMLE DİRİLTİLMEDİ. Tabloda
`// "lfa.rank.cosmetics.notice" = "Crowns, crests and titles are worn, not
scored."` duruyordu. Onu geri açmak aynı ekranda İKİ söz yaratırdı ve iki
cümle aynı şeyi söyleyince ikisi de zayıflar. İçeriği CANLI söze katıldı
("worn, not scored" / "kuşanılır — puanlanmaz"), ceset silindi: yoruma
alınmış bir anahtar, kod kılığına girmiş bir TODO'dur.

Beş yasa:
  Y1  `lfa.rank.axis.headline` + `.body` İKİ dilde de VAR ve CANLI
      (kaynakta çağrılıyor) — söz yalnız tabloda duramaz.
  Y2  TAŞIYICI: satırda ÇİZİLEN her kozmetik işaret, sözde ADLANDIRILIR.
      Yeni bir kozmetik satıra eklenip söze eklenmezse KIRMIZI — söz
      yüzeyin gerisinde kalamaz.
  Y3  Söz iki dilde de "kuşanılır ama puanlanmaz" ayrımını taşır.
  Y4  Yoruma alınmış `lfa.rank.*` anahtarı KALMAZ.
  Y5  VAKUM: dosyalar/anahtarlar okunamazsa KIRMIZI.

⚠ SINIR dürüstçe: podyum rozeti (1./2./3. için `crown.fill` · `medal.fill`
· `rosette`) BİLEREK dışarıda — o KAZANILMIŞ SIRANIN kendisidir, kozmetik
değil; onu "puanlanmaz" diye ilan etmek yalan olurdu.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SATIR = KOK / "CryptoHighway/Components/LeaderBoard/RankUserScore.swift"
TAHTA = KOK / "CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
BASLIK = "lfa.rank.axis.headline"
GOVDE = "lfa.rank.axis.body"

# ═══ Y2 · SATIRDA ÇİZİLEN KOZMETİK → SÖZDE ARANAN KELİME ═════════════════
# Sol taraf `RankUserScore.swift`te ARANAN kod işareti; sağ taraf sözün
# HER İKİ DİLDE taşıması gereken kelime. Podyum rozeti listede YOK:
# `rankBadge` kazanılmış sıranın kendisidir (sınır, başlıkta yazılı).
KOZMETIKLER = [
    ('crown.fill" alanında VIP tacı', r'Image\(systemName:\s*"crown\.fill"\)',
     {"en": ["crown"], "tr": ["taç", "tac"]}),
    ('Order arması', r'Image\(systemName:\s*"shield\.lefthalf\.filled"\)',
     {"en": ["crest"], "tr": ["arma"]}),
    ('VIP isim rengi / halkası', r'\bvipAccent\b',
     {"en": ["colour", "color"], "tr": ["renk"]}),
    ('kuşanılan unvan', r'\bdisplayTitle\b',
     {"en": ["title"], "tr": ["unvan"]}),
]
AYRIM = {"en": ["worn", "not scored"], "tr": ["kuşanılır", "puanlanmaz"]}


def _yorum_soy(kaynak: str) -> str:
    """Swift yorumlarını siler, dizeleri KORUR.

    🔴 ZORUNLU: mührün KENDİ gerekçesi `LeaderBoardListView.swift:128`de
    yasaklı biçimi ALINTILIYOR (`// Text("RANK")/("SCORE") …`). Soyulmadan
    ölçen ilk yazımım tam o yorumu ihlal saydı — yorum kodu taklit eder
    ([[feedback_yorum_kodu_taklit_eder]]).
    """
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch == '"':
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _tablo(p: Path) -> dict:
    out = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def main() -> int:
    for p in (SATIR, TAHTA, *TABLOLAR.values()):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p.relative_to(KOK))
            return 2
    satir_kodu = _yorum_soy(SATIR.read_text(encoding="utf-8"))
    tahta_kodu = _yorum_soy(TAHTA.read_text(encoding="utf-8"))
    tablolar = {d: _tablo(p) for d, p in TABLOLAR.items()}
    for d, t in tablolar.items():
        if len(t) < 500:
            print("🔴 VAKUM: %s tablosu %d anahtar — çok az." % (d, len(t)))
            return 2

    ihlal = []

    # ═══ Y1 · söz VAR ve CANLI ═══════════════════════════════════════════
    for anahtar in (BASLIK, GOVDE):
        for d, t in tablolar.items():
            if not t.get(anahtar):
                ihlal.append("`%s` %s tablosunda YOK — söz verilmiyor."
                             % (anahtar, d.upper()))
        # 🔴 SUBSTRING KÖRLÜĞÜ — mutasyon MR4 bu satırdan KAÇTI (2026-09-09).
        # İlk yazımım `if anahtar not in tahta_kodu` idi. Mutasyon anahtarı
        # `lfa.rank.axis.body` → `lfa.rank.axis.bodyy` yaptı, yani çizimi
        # KIRDI — ama uzun ad kısa adı İÇERDİĞİ için sorgu hâlâ "var" dedi.
        # Bir dizenin BULUNMASI onun O ANAHTAR olduğunu göstermez
        # ([[feedback_varlik_sorgusu_kordur]]). Çapa artık KAPANIŞ TIRNAĞINI
        # da içeriyor. (Bu oturumda üçüncü tekrar: aynı kusur `trackKeptX`
        # ve `firstCoreActionDone` sorgularında da kaçmıştı.)
        if ('"%s"' % anahtar) not in tahta_kodu:
            ihlal.append(
                "`%s` hiçbir yerden ÇİZİLMİYOR — tabloda duran bir söz, "
                "verilmemiş bir sözdür." % anahtar)

    govdeler = {d: t.get(GOVDE, "") for d, t in tablolar.items()}

    # ═══ Y2 · TAŞIYICI — çizilen her kozmetik sözde adlandırılır ═════════
    for ad, desen, kelimeler in KOZMETIKLER:
        if not re.search(desen, satir_kodu):
            continue                      # satırda çizilmiyorsa söz borcu yok
        for d, adaylar in kelimeler.items():
            g = govdeler.get(d, "").lower()
            if not any(a.lower() in g for a in adaylar):
                ihlal.append(
                    "Sıralama satırında **%s** ÇİZİLİYOR ama `%s` sözü onu "
                    "%s dilinde ADLANDIRMIYOR (aranan: %s). Oyuncu gördüğü "
                    "işaretin puana katılıp katılmadığını cümleden okuyamaz."
                    % (ad, GOVDE, d.upper(), " / ".join(adaylar)))

    # ═══ Y3 · "kuşanılır ama puanlanmaz" ayrımı ══════════════════════════
    for d, kelimeler in AYRIM.items():
        g = govdeler.get(d, "").lower()
        for kel in kelimeler:
            if kel.lower() not in g:
                ihlal.append(
                    "`%s` %s cümlesi '%s' ayrımını taşımıyor — kozmetiği "
                    "SAYMAK ile TAŞIMAK arasındaki fark söylenmezse söz "
                    "eksiktir." % (GOVDE, d.upper(), kel))

    # ═══ Y6 · MONO EYEBROW MÜHRÜ — TİPE ait, dosyaya değil ═══════════════
    #
    # Sıralama tahtasının mikro etiketleri (RANK · USERNAME · SCORE · YOU)
    # BİLEREK EN-kanoniktir ve `Text(verbatim:)` ile yazılır. Mühür
    # `LeaderBoardListView.swift:128`de gerekçeli: `LocalizedStringKey`e
    # düşünce TR cihazda "SIRA · USERNAME · PUAN" karışımı basıyordu.
    #
    # 🔴 VE MÜHÜR ÜÇ KARDEŞE UYGULANIP DÖRDÜNCÜSÜNÜ KAÇIRMIŞTI: `YOU`
    # BAŞKA DOSYADAYDI (`RankUserScore.swift`) ve `Text("YOU")` olarak
    # duruyordu. Bugün tabloda karşılığı yok, ama `"YOU" = "SEN";` diye TEK
    # bir satır tam o karışık satırı geri getirirdi. Mühür bir DOSYAYA değil
    # bir TİPE aittir ([[feedback_muhur_kapsami_tiptir]] · [[feedback_ikiz_ekran]]).
    #
    # ⚠ KURAL LİSTEDEN DEĞİL DESENDEN TÜRETİLİR: dört adı elle yazmak, beşinci
    # etiket eklendiği gün yine kaçırırdı ([[feedback_hatirlamak_mekanizma_degil]]).
    # Aranan ŞEKİL: enterpolasyonsuz, TAMAMI BÜYÜK HARF bir literal —
    # eyebrow konvansiyonunun kendisi budur. Nesir büyük harfle yazılmaz;
    # `Text("\\(rank)")` enterpolasyonludur, `Text("Play Laser Focus Again")`
    # büyük harf değildir — ikisi de bu yasanın dışında kalır.
    EYEBROW = re.compile(r'Text\(\s*"([A-Z][A-Z0-9 ·/&-]{1,14})"\s*\)')
    for p in (SATIR, TAHTA,
              KOK / "CryptoHighway/Components/LeaderBoard/LeaderBoardListView.swift"):
        if not p.exists():
            print("🔴 VAKUM: mühür dosyası yok — %s" % p.name)
            return 2
        for m in EYEBROW.finditer(_yorum_soy(p.read_text(encoding="utf-8"))):
            ihlal.append(
                "`%s` içinde `Text(\"%s\")` — mono eyebrow etiketi "
                "`verbatim:` DEĞİL. Tabloya tek bir satır eklenmesi TR "
                "cihazda 'SIRA · USERNAME · PUAN' karışımını geri getirir; "
                "mühür dosyaya değil TİPE aittir." % (p.name, m.group(1)))

    # ═══ Y4 · yoruma alınmış anahtar kalmaz ══════════════════════════════
    OLU = re.compile(r'^\s*//\s*"(lfa\.rank\.[^"]+)"\s*=', re.M)
    for d, p in TABLOLAR.items():
        for m in OLU.finditer(p.read_text(encoding="utf-8")):
            ihlal.append(
                "`%s` %s tablosunda YORUMA ALINMIŞ duruyor — yoruma alınmış "
                "bir anahtar, kod kılığına girmiş bir TODO'dur: ne çalışır "
                "ne de eksik görünür." % (m.group(1), d.upper()))

    if ihlal:
        print("🔴 SIRALAMA EKSENİ EKSİK — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    cizilen = sum(1 for _, dsn, _ in KOZMETIKLER
                  if re.search(dsn, satir_kodu))
    print("✅ SIRALAMA EKSENİ TAM — söz iki dilde CANLI · satırda çizilen %d "
          "kozmetiğin %d'i sözde adlandırılmış · 'kuşanılır/puanlanmaz' "
          "ayrımı iki dilde · yoruma alınmış `lfa.rank.*` anahtarı yok"
          % (cizilen, cizilen))
    return 0


sys.exit(main())
