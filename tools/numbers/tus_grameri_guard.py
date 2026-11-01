#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — TUŞ GRAMERİ (üslupsuz buton = başka bir oyunun butonu)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Reader: *"butonlar ... görsel deneyim hâlâ bozuk."*

RDL'nin bir BASIŞ merdiveni vardı (`LFAPressStyle` birincil · `ScaleButtonStyle`
ikincil) ve bir de yeni GÖRÜNÜŞ merdiveni (`RDLTus`, indeks:21.200). Ama
merdivenin VARLIĞI kullanımını garanti etmez. Ölçüldü (2026-09-14):

    483 Button · 314 üsluplu · 169 ÜSLUPSUZ — ve bu 169 sayıldığında
    üç kör nokta düzeltildikten SONRA geriye kalan gerçek kusur:

      ~23 ikon-buton      (glif; görünüş merdiveni gerekmez)
      ~32 satır/kart      (kendi kabı var; eksik olan yalnız BASIŞ)
      ~42 diyalog düğmesi (sistemin çizdiği — doğru davranış)
       7 menü öğesi       (Menu/toolbar/Picker — SİSTEM çizer)
      64 ÇIPLAK METİN     ← ASIL KUSUR
       1 sınıflanamadı

    ⚠ HAM SAYI YANILTIR: ilk okuma "171 üslupsuz buton" diyordu. Üç kör
      nokta kapatılınca gerçek kusur 64 çıktı — %63'ü ya sistemin işiydi
      ya da aracın göremediği bir şeydi.

Üslup verilmemiş buton SESSİZ KALMAZ: iOS'un kendi %50 opaklığa solmasıyla
konuşur. Yani "nötr" değil, BAŞKA BİR OYUNUN butonudur. Parmak aynı oyunda
üç ayrı cevap alır ve göz kandırılabilir ama DOKUNUŞ kandırılamaz.

═══ ARACIN ÜÇ KÖR NOKTASI — İKİSİ DE BURADA YAZILI ════════════════════════
Bu nöbetin ilk üç sürümü YANLIŞ ölçtü ve yanlışlığı SESSİZDİ:

  ① PAREN-DENGE TUZAĞI (bu oturumda DÖRDÜNCÜ tekrar): gövde çıkarıcı
     `Button { eylem } label: { etiket }` yapısında EYLEM bloğunun
     kapanışında duruyordu. Etiket hiç taranmadığı için 422 buton
     "sınıflanamadı" kovasına düştü — araç, sınıflandıramadığını
     "sınıflandırdım" diye raporladı.
     ⇒ Derinlik 0'a dönünce DURMA: ardından `label:` ya da bir zincir
       geliyorsa taramayı SÜRDÜR.

  ③ SİSTEM KABI: `Menu { Button … }` · `.contextMenu` · `.toolbar` ·
     `Picker` içindeki butonları SİSTEM çizer; onlara üslup vermek
     yanlıştır. İlk sürüm `LockedRelicTile`ın üç menü öğesini kusur
     saydı — yanlış alarm nöbeti öğrenilmiş gürültüye çevirir.

  ② BAŞLIK-ÖNCE KURUCU: `Button("Yeniden dene") { ... }` — etiket bir
     `Text(` değil, doğrudan dizgi. 24 buton bu yüzden görünmüyordu.

⚠ "Sınıflanamadı" bir ölçüm DEĞİL, ölçemediğimin adıdır — o yüzden ayrı
  sayılır ve T3 ile TAVANLANIR: kör nokta büyürse nöbet kırmızı yanar.

═══ YASALAR ════════════════════════════════════════════════════════════════
  T1  ÇIPLAK METİN BUTONU ARTMAZ.              (mandal)
  T2  GÖRÜNÜŞ MERDİVENİ AYAKTA.                (sıfır)
      `RDLTus.swift` üç basamağı da tanımlar ve en az bir yerde çağrılır.
  T3  ARACIN KÖR NOKTASI BÜYÜMEZ.              (tavan)
      Sınıflanamayan buton sayısı `KOR_TAVANI`yı aşamaz.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  Toplam buton `BUTON_TABANI`nın altına düşerse tarama DARALMIŞTIR.
  V2  Üsluplu buton `USLUP_TABANI`nın altına düşerse merdiven SÖKÜLÜYORDUR;
      T1'in düşmesi o zaman iyi haber DEĞİLDİR.

═══ KALAN 7 — SINIFLANDIRILDI (2026-09-15, hüküm 21.234) ═══════════════════
🔴 ÖNCEKİ BAŞLIK BAYATTI ve iki yerde YANLIŞTI: "19" sayısı aracın ÜÇ
körlüğüyle şişmişti, "CANLI, SIRADA (4)" diyip ALTI kalem sıralıyordu.

  19 → 13   ÖLÇÜM DÜZELTMESİ — hiçbir buton değişmedi:
            ① `govde()` kuyruk taşması (körlemesine +200 karakter)
            ② ATA ÜSLUBU (kapsayıcının `.buttonStyle`ı miras kalır)
            ③ alt-dize tuzağı (`Label\(` ↔ `.accessibilityLabel(`)
            ⚠ SAF KAZANÇ DEĞİLDİ: kuyruk taşması DÖRT GERÇEK KUSURU DA
              gizliyordu (kardeşin `.background(`i gövdeye sızınca buton
              "kendi kabı var" sayılıyordu).

  13 → 7    GERÇEK ONARIM — altı canlı tuş:
            ucuncul  StreakGuardPrePrompt "Sonra" (32pt → 44pt; canlı izin
                     diyaloğu · his EKLENMEDİ, dosyanın kendi hükmü) ·
                     FightBoutView "kapıya dön"
            ikincil  SignalHistorySection "tekrar dene" — ÜÇÜNCÜ nüsha
            basış    QuantumForge hedef kartı · Wallet açacı ·
                     TerminalCashCardInfo "Set"  (görünüş DOĞRUydu, eksik
                     olan yalnız parmağın altında kımıldamaktı)

  KALAN 7 — HİÇBİRİ AÇIK KUSUR DEĞİL:
     🔒 MineRift ×4      rotası olmayan ölü ekran (21.137). Ölü bir tuşa
                         üslup takmak diriltme değil MAKYAJdır.
     🔒 CustomTextButton çağrısız ölü tip — "ölü tipi tamir etmek kazanç
                         değildir."
     ⚖ PurchaseScreen ×2 şartlar/gizlilik METİN BAĞI. Kapsül yapmak onu bir
                         CTA'ya çevirirdi; düz metin durması YERLEŞİK kural.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
MERDIVEN = KAYNAK / "Extensions&Enums/RDLTus.swift"
TABAN_DOSYA = Path(__file__).with_name("tus_grameri_taban.txt")

BUTON_TABANI = 400
USLUP_TABANI = 280
KOR_TAVANI = 3


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def govde(t, i, tavan=6000):
    """Button'ın TAM gövdesi — eylem + label + arkasına asılı zincir."""
    derinlik = 0
    basladi = False
    j = i
    son = min(len(t), i + tavan)
    while j < son:
        c = t[j]
        if c in "{(":
            derinlik += 1
            basladi = True
        elif c in "})":
            derinlik -= 1
            if basladi and derinlik <= 0:
                k = j + 1
                while k < son and t[k] in " \n\t":
                    k += 1
                # ⚠ TUZAĞIN BEŞİNCİ YÜZÜ (2026-09-14): `Button("Başlık") { … }`
                #   biçiminde BAŞLIK PARANTEZİ kapanınca derinlik 0'a döner
                #   ve yürüyücü orada dururdu — eylem bloğunu ve arkasındaki
                #   `.font/.foregroundStyle/.buttonStyle` zincirini HİÇ görmezdi.
                #   Sonuç: altı butona basış üslubu EKLENDİ ve nöbetin sayısı
                #   HİÇ DEĞİŞMEDİ. Bir aracın düzeltmeyi görmemesi, kusuru
                #   görmemesiyle aynı körlüktür.
                if t[k:k + 6] == "label:" or (k < son and t[k] in ".{"):
                    derinlik = 0
                    basladi = False
                    j = k
                    continue
                # 🔴 KUYRUK TAŞMASI KALDIRILDI (2026-09-15 · hüküm 21.234)
                #   Eski hâl `+ t[j + 1:k + 200]` ile körlemesine 200 karakter
                #   daha alıyordu. Buraya ancak `t[k]` NE `.` NE `{` NE
                #   `label:` ikenm ulaşılır — yani arkada zincir YOKTUR ve o
                #   200 karakter her zaman KARDEŞ İÇERİKTİR.
                #   `MarketingConsentSheet`in `xmark.circle.fill` glif tuşu
                #   tam bu yüzden "çıplak METİN tuşu" sayıldı: 200 karakter
                #   ötedeki `Text(LocalizedStringKey("consent.marketing.body"))`
                #   gövdeye girip tuşu metinli gösterdi.
                return t[i:j + 1]
        j += 1
    return t[i:son]


# ⚠ ÜÇÜNCÜ KÖR NOKTA (2026-09-14): `Menu { Button … }` · `.contextMenu` ·
#   `.toolbar` · `Picker` · `.alert` · `.confirmationDialog` içindeki
#   butonları SİSTEM çizer. Onlara
#   `.buttonStyle` vermek yanlıştır (yok sayılır ya da menüyü bozar).
#   İlk sürüm `LockedRelicTile`ın üç menü öğesini "çıplak metin kusuru"
#   diye saydı — YANLIŞ ALARM. Ve yanlış alarm, nöbeti öğrenilmiş bir
#   gürültüye çevirir: insanlar kırmızıya bakmayı bırakır.
SISTEM_KABI = re.compile(
    r"\bMenu\s*\{|\.contextMenu\s*\{|\.toolbar\s*\{|\bPicker\s*\("
    r"|\.alert\s*\(|\.confirmationDialog\s*\(|\.sheet\s*\(item:"
)


UYE_DESENI = re.compile(
    r'^(\s*)(?:@\w+\s+)*(?:private\s+|fileprivate\s+|internal\s+)?'
    r'(?:static\s+)?(?:var|func)\s+\w+')


def _uye_sonu(satirlar, i):
    """`i` satırını içeren ÜYENİN kapanış satırı (parantez sayarak).

    🔴 SINIRIN KENDİSİ BİR ÖLÇÜMDÜR: ilk denemede üye sonu "başlangıç +
       400 satır" diye TAHMİN edilmişti ve komşu üyeye taştı —
       `PurchaseScreen:320`ın atası diye `vipStatusCard`ın modifier'ı,
       `QuantumForge:977`in atası diye `forgeButton`unki gösterildi.
       Bir modifier BAŞKA BİR ÜYENİN ifadesine ata olamaz.
    """
    bas = 0
    for j in range(i, -1, -1):
        if UYE_DESENI.match(satirlar[j]):
            bas = j
            break
    d, basladi = 0, False
    for j in range(bas, len(satirlar)):
        d += satirlar[j].count("{") - satirlar[j].count("}")
        if "{" in satirlar[j]:
            basladi = True
        if basladi and d <= 0:
            return j
    return len(satirlar) - 1


def ata_uslubu(t, i):
    """Butonu ÇEVRELEYEN bir kaba `.buttonStyle`/`.rdlTus` verilmiş mi?

    SwiftUI'de kapsayıcıya verilen `.buttonStyle` environment üzerinden
    İÇERİDEKİ TÜM butonlara miras kalır — `ActionButton` bunu bilerek
    yapıyor ve kendi yorumunda yazıyor:
        "üç ayrı satır yerine tek doğru yer."
    Doğru olan bu; kusurlu olan ÖLÇÜMDÜ.

    Kural: bir `.modifier` satırı HEMEN ÖNCE KAPANAN ifadeye uygulanır.
    Tuştan ileri yürürken BAĞIL derinlik tutulur; derinlik ilk kez −1'e
    düşünce tuşu çevreleyen kap kapanmıştır ve ardından gelen `.` satırları
    O KABIN modifier'larıdır. Araya KARDEŞ bir eleman girerse o seviyedeki
    modifier ata DEĞİLDİR. Yürüyüş ÜYE SINIRINDA durur.
    """
    satirlar = t.split("\n")
    bas_satir = t[:i].count("\n")
    tavan = max(1, _uye_sonu(satirlar, bas_satir) - bas_satir + 1)
    d = 0
    bekleniyor = False
    for j in range(bas_satir, min(bas_satir + tavan, len(satirlar))):
        s = satirlar[j]
        soyulmus = s.strip()
        if j > bas_satir and bekleniyor:
            if soyulmus.startswith("."):
                if ".buttonStyle(" in s or ".rdlTus(" in s:
                    return True
                continue
            if soyulmus:
                bekleniyor = False        # kardeş eleman — ata değil
        onceki = d
        d += s.count("{") - s.count("}")
        if d < onceki and d < 0:
            bekleniyor = True
        if d <= -8:
            break
    return False


def sistem_bolgeleri(t):
    """Sistemin çizdiği kapların [başlangıç, bitiş) aralıkları.

    ⚠ TUZAĞIN ALTINCI YÜZÜ: `.alert(başlık, isPresented: $x) { Button… }`
      biçiminde PARANTEZ kapanır, sonra ASIL içerik bir kapanış bloğunda
      gelir. Naif yürüyücü parantezin kapanışında durup düğmeleri bölgenin
      DIŞINDA sayıyordu. `govde` bu sürdürme mantığını zaten taşıyor —
      iki yerde iki yürüyücü tutmak, birinin ötekinden habersiz çürümesidir.
    """
    araliklar = []
    for m in SISTEM_KABI.finditer(t):
        g = govde(t, m.start(), tavan=8000)
        araliklar.append((m.start(), m.start() + len(g)))
    return araliklar


def sistemin_mi(araliklar, i):
    return any(a <= i <= b for a, b in araliklar)


def taban_oku():
    if not TABAN_DOSYA.exists():
        return None
    for s in TABAN_DOSYA.read_text(encoding="utf-8").splitlines():
        s = s.strip()
        if s and not s.startswith("#"):
            try:
                return int(s.split()[0])
            except ValueError:
                return None
    return None


def taban_yaz(n, not_=""):
    TABAN_DOSYA.write_text(
        f"# TUŞ GRAMERİ MANDALI — üslupsuz ÇIPLAK METİN butonu\n# {not_}\n{n}\n",
        encoding="utf-8")


def sinifla(t, poz):
    """Bir `Button`ın sınıfı — TEK KAYNAK.

    Döner: "sistem" · "usluplu" · "atlanan" · "ciplak" · "kor"
    ⚠ Bu fonksiyon nöbetin DE onu okuyan araçların DA tek dayanağıdır;
      kuralı kopyalayan ikinci bir tespit yazılmaz.
    """
    g = govde(t, poz)
    if ".buttonStyle(" in g or ".rdlTus(" in g:
        return "usluplu", g
    # ATA ÜSLUBU — kapsayıcıya verilen basış İÇERİDEKİNE miras kalır
    if ata_uslubu(t, poz):
        return "usluplu", g
    if re.search(r"role:\s*\.(cancel|destructive)", g):
        return "atlanan", g              # sistemin çizdiği diyalog düğmesi
    ikon = bool(re.search(r"Image\(systemName:|Image\(\"", g))
    baslik_once = bool(re.match(r"Button\s*\(\s*(?!\s*\{)", g))
    # 🔴 ALT-DİZE TUZAĞI, YENİ YÜZ (2026-09-15 · hüküm 21.234):
    #   `Label\(` deseni `.accessibilityLabel(` İÇİNDE de eşleşiyordu;
    #   her glif tuşu "metinli" sayıldı. `\b` sınırı bunu keser —
    #   `accessibilityLabel(`ta `L`den önce `y` var, sınır YOK.
    metin = baslik_once or bool(
        re.search(r"\bText\(|\bLabel\(|\bLocalizedStringKey", g))
    kap = bool(re.search(r"\.background\(|\.background\s*\{|Capsule\(|RoundedRectangle\(|\.fill\(", g))
    if ikon and not metin:
        return "atlanan", g              # glif butonu — merdiven gerekmez
    if kap:
        return "atlanan", g              # kendi kabı var; eksik olan yalnız basış
    return ("ciplak" if metin else "kor"), g


# Mandal/taban yazımı yalnız `--yaz` ile; `--ilk-olcum` yalnız olmayan tabanı kurar — süit salt-okur (tools/ortak/yazim_kapisi.py, 2026-11-01).
import os as _os, sys as _sys  # noqa: E401,E402
_sys.path.insert(0, _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..", "ortak"))
import yazim_kapisi  # noqa: E402
yazim_kapisi.kur()


def main() -> int:
    toplam = usluplu = ciplak = kor = 0
    yer = {}

    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            t = suz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        ad = str(p.relative_to(KAYNAK))
        sistem = sistem_bolgeleri(t)
        for m in re.finditer(r"\bButton\s*[({]", t):
            toplam += 1
            if sistemin_mi(sistem, m.start()):
                continue          # Menu/toolbar/Picker — sistem çizer
            sinif, _ = sinifla(t, m.start())
            if sinif == "usluplu":
                usluplu += 1
            elif sinif == "ciplak":
                ciplak += 1
                yer[ad] = yer.get(ad, 0) + 1
            elif sinif == "kor":
                kor += 1

    print(f"ⓘ {toplam} Button · {usluplu} üsluplu · {ciplak} çıplak metin · {kor} sınıflanamadı")

    # ── VAKUM ────────────────────────────────────────────────────────────
    if toplam < BUTON_TABANI:
        print(f"🔴 V1 TARAMA DARALDI: {toplam} buton < {BUTON_TABANI}")
        return 1
    if usluplu < USLUP_TABANI:
        print(f"🔴 V2 MERDİVEN SÖKÜLÜYOR: üsluplu {usluplu} < {USLUP_TABANI}")
        print("   Bu durumda çıplak sayısının düşmesi iyi haber DEĞİLDİR.")
        return 1

    hata = 0

    # ── T2 — görünüş merdiveni ayakta ────────────────────────────────────
    if not MERDIVEN.exists():
        print("🔴 T2 GÖRÜNÜŞ MERDİVENİ YOK — RDLTus.swift sökülmüş.")
        hata = 1
    else:
        m = suz(MERDIVEN.read_text(encoding="utf-8"))
        # ⚠ ALT-DİZE EŞLEŞMESİ MUTASYONU KAÇIRDI (21.190'un aynısı, aynı
        #   oturumda ikinci kez): `case ucunculSOKULDU` metni `case ucuncul`
        #   dizesini İÇERİR, yani `not in` sınavı YEŞİL kalıyordu. Bir adın
        #   varlığını alt-dizeyle sınamak, adı hiç sınamamaktır.
        eksik = [b for b in ("birincil", "ikincil", "ucuncul")
                 if not re.search(rf"case\s+{b}\b", m)]
        if eksik:
            print(f"🔴 T2 MERDİVEN BASAMAĞI EKSİK: {', '.join(eksik)}")
            hata = 1
        cagri = 0
        for p in KAYNAK.rglob("*.swift"):
            if p == MERDIVEN:
                continue
            try:
                cagri += len(re.findall(r"\.rdlTus\(", suz(p.read_text(encoding="utf-8"))))
            except (OSError, UnicodeDecodeError):
                continue
        if cagri == 0:
            print("🔴 T2 MERDİVEN ÇAĞRILMIYOR — tanımlı ama ölü (0 çağrı yeri).")
            hata = 1

    # ── T3 — kör nokta tavanı ────────────────────────────────────────────
    if kor > KOR_TAVANI:
        print(f"🔴 T3 ARACIN KÖR NOKTASI BÜYÜDÜ: {kor} > tavan {KOR_TAVANI}")
        print("   'Sınıflanamadı' bir ölçüm değil, ÖLÇEMEDİĞİMİN adıdır.")
        hata = 1

    # ── T1 — mandal ──────────────────────────────────────────────────────
    taban = taban_oku()
    if taban is None:
        # DENETIM-M1B #41 (M1-E · E-0): taban yoksa YEŞİL DÖNMEZ. Dosya kaybolursa
        # nöbet kendi tabanını yazıp "temiz" diyordu — ölçülemeyen şey geçmiş sayılmaz.
        # İlk ölçüm yalnız açık bayrakla yazılır.
        if "--ilk-olcum" not in sys.argv:
            print("🔴 VAKUM: taban dosyası yok — 'taban yok' yeşil sayılmaz. "
                  "İlk ölçüm yalnız açık bayrakla: python3 tools/numbers/tus_grameri_guard.py --ilk-olcum")
            return 1
        taban_yaz(ciplak, "İlk ölçüm 2026-09-14.")
        print(f"ⓘ taban yazıldı: {ciplak} (ilk ölçüm)")
        return hata
    if ciplak > taban:
        print(f"🔴 T1 ÇIPLAK METİN BUTONU ARTTI: {ciplak} > taban {taban}")
        for ad, n in sorted(yer.items(), key=lambda kv: -kv[1])[:8]:
            print(f"   {n:3d}  {ad}")
        print("   Üslupsuz buton nötr değildir; iOS'un gri solmasıyla,")
        print("   yani BAŞKA BİR OYUNUN sesiyle konuşur.")
        hata = 1
    elif not hata and ciplak < taban:
        taban_yaz(ciplak, f"MANDAL: {taban} → {ciplak}")
        print(f"🟢 MANDAL SIKILDI: {taban} → {ciplak}")
    return hata


sys.exit(main())
