#!/usr/bin/env python3
"""
ÖLÜ TAP NÖBETİ — devre dışı bırakılan bir kontrol NEDEN'ini söylemek zorundadır
(2026-08-22, kalem PK-doktrin-30)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Oyuncu bir tuşa basıyor, hiçbir şey olmuyor, ekran susuyor. Kontrol soluk
(`opacity(0.4)`) ve `.disabled(...)`; ama NEDEN kapalı olduğu ve NEREDE
açılacağı hiçbir yerde YAZMIYOR. Bu, "özellik yok"la "özellik var ama sen
hak etmedin"i AYNI ŞEKLE sokar — oyuncu ikisini ayırt edemez, öğrenemez,
denemekten vazgeçer.

═══ 🔴 HAM SAYI ÖNCE SINIFLANDIRILDI ════════════════════════════════════════
Kalem "220 yerde `opacity(0.4)` var" diye açılmıştı. Ölçüm ([[feedback_ham
_sayi_yaniltir]] gereği önce sınıflandırıldı, `CryptoHighway/` altı, yorumlar
SÖKÜLEREK):

  · `opacity(0.4)`  → ham grep 220, KOD satırı 219 (biri yorum). Bağlam
    taraması: 196'sı DEKORATİF (ayraç, gölge, ikincil metin) — bir tuşla
    ilgisi yok. Yani kalem "220 kusur" DEĞİLDİ.
    ⇒ SONUÇ: `opacity(0.4)` bu nöbette TEK BAŞINA TETİKLEYİCİ DEĞİLDİR.
      Tetikleyici olsaydı 196 yanlış pozitif üretir, nöbet ilk turda
      görmezden gelinirdi.
  · `.disabled(`    → ham grep 84, KOD satırı 77 (7'si YORUM). Bu nöbetin
    TARADIĞI küme budur.
  · `.disabled(true)` → grep 6 der, KOD satırı YALNIZ 3 ve ÜÇÜ DE AYNI
    dosyada: `Components/CryptoMarket/TpSlSheet.swift`.

🔴 VE ASIL SÜRPRİZ: o üç sabit site ZATEN SEBEP TAŞIYOR. `TpSlSheet` alanların
ardında *"Order-level TP/SL is sealed — … Set it on the position after the
order fills…"* basıyor. Yani kalemin işaret ettiği yer temizdi; ÖLÇÜLMEMİŞ
küme `.disabled(<koşul>)` taşıyan 74 siteydi (sabitin ~24 katı) ve hiçbiri
sebep-satırına karşı ölçülmemişti.

═══ 🔴 NEDEN AYRI NÖBET — KARDEŞLER BUNU GÖREMEZ ════════════════════════════
[[İKİZ YARATMA]] yasağı gereği `.disabled` geçen ÜÇ araç önce okundu:

  · `tools/storekit/cta_fiyat_bosluk_guard.py` — EKSEN: fiyat basan SATIN-ALMA
    CTA'sında `.disabled(...)` KAPISI VAR MI ve yükleminde fiyat-hazırlık
    terimi geçiyor mu. Sorusu "kapı var mı"dır. Bu nöbetin sorusu ise
    "kapı KONUŞUYOR MU". Bir buton o nöbette yeşil olup burada kırmızı
    olabilir (kapı doğru kurulmuş ama sessiz) — kör noktaları ayrıdır.
  · `tools/numbers/muhur_sozlugu_guard.py` — EKSEN: "SEALED" kelimesinin üç
    anlamının aynı ekranda çakışması. Kelimeyi ölçer, KONTROLÜ değil.
  · `tools/numbers/olu_yuzey_muhur_guard.py` — EKSEN: hiç doğmayan `View`
    struct'ları. Yüzeyin VARLIĞINI ölçer, tuşun cevabını değil.

Yorum sökücü de ÇOĞALTILMADI: `kodu_ayikla` kardeş nöbetten İTHAL edilir.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
Her `.disabled(<yüklem>)` KOD sitesi DÖRT sınıftan birine düşer. Sınıflar
tasarımdan değil ÖLÇÜMDEN doğdu; her biri bir yanlış-alarm dalgasını kesti:

  AKIŞKAN — yüklemin TÜM sembolleri "şu an sürüyor / şu an boş" ailesinden
            (`isLoading`, `isPurchasing`, `isEmpty`, `canSubmit`, `…Ready`)
            ya da TESİSAT (`id`, `count`, `item` — bkz. NOTR). Kontrol
            kendiliğinden geri gelir; sessizlik yalan değildir. Sayılır.
  AÇIK    — yüklem sabit `false`e çözülüyor: `func X(…) -> Bool { false }`
            ya da hiç yazılmayan/hiç geçirilmeyen `var X = false`. Kapı
            KAPANAMAZ; oyuncu onu hiç görmez. Sayılır, zorlanmaz.
  KAPI    — geri kalan. Kontrol, oyuncu BAŞKA bir yerde bir şey yapana
            kadar ölü kalır. Sessizlik burada YALAN.
  SABİT   — yüklem `true`. Sembol YOK; kapı asla çözülmez.

KAPI ve SABİT sitelerin CEVAP VERMESİ ŞARTTIR:

  R1 (KAPI)  — yüklemdeki KAPI sembollerinden en az biri, AYNI DOSYADA,
               konuşan bir yüzeyle birlikte geçer: sembolü test eden
               `if`/`else if`/`guard` bloğu (ya da aynı satır) içinde
               `Text(` / `AppLocale.t(` / `ToastMessageView` / `.alert(` /
               `showToast`.
               ⇒ SEBEP YÜKLEME ÇAPALIDIR, SATIR MESAFESİNE DEĞİL
                 ([[feedback_satir_referansi_curur]]). ±N satır penceresi
                 hem `TpSlSheet`i (sebep 68 satır uzakta) kaçırırdı hem de
                 alakasız komşu metinleri "sebep" sayardı.
               EMSAL (depoda CANLI, kopyalanmadı — ölçüldü):
                 `Components/Market/MarketBottomControls.swift`
                   .disabled(isLoading || !lfaVM.isKeyboardEquipped)
                   if !lfaVM.isKeyboardEquipped { … Text(AppLocale.t("trade.keyboard.equip")) … }
                 Sebep AYNI YÜKLEMLE korunuyor; kapı kalkarsa sebep de kalkar.
  R1-b       — ETİKETİN KENDİSİ sebep olabilir: `listed ? "LISTED ON TERMINAL"
               : "LIST ON TERMINAL"`. Butonun YAZISI kapıya göre değişiyorsa
               oyuncu zaten okuyordur; ayrı açıklama aramak yanlış kırmızıdır.
  R1-c       — TÜRETİLMİŞ kapı için TEK SIÇRAMA: `var X: Bool { … }` gövdesine
               inilip ALTINDAKİ sembol aranır. `TpSlPosition.stopLossDisabled`
               → `!band.slAvailable`; sebep (`tpsl.hint.noRoom`) orada yazılı.

  R2 (SABİT) — çapalanacak sembol YOK. O yüzden mühür KOŞULSUZ söylenir: aynı
               `struct … : View` gövdesinde, konuşan bir yüzeyin metni ya
               CÜMLE olmalı (≥ 8 kelime) ya da kanonik mühür sözcüğünü
               taşımalı (`sealed`/`mühür`, [[glossary_muhur]] B kovası).
               ÖLÇÜLDÜ (eşik uydurulmadı, AYRIMDAN türetildi):
                 TpSlSheet sebebi        → 24 kelime + "is sealed"  ✅
                 `trade.tpsl.simNote`    →  6 kelime, mühür yok     ✗
                 etiketler ("Save"/"Cancel"/"Take Profit") → ≤ 2     ✗
               Eşik YÜKSEKTEN tutuldu: yanlış KIRMIZI insanı okumaya çağırır
               (güvenli), yanlış YEŞİL kusuru saklar (tehlikeli).

Cevap veremeyen site ya sebep alır ya `olu_tap_allow.txt`e GEREKÇEYLE yazılır.
İstisna bedava değildir: gerekçe ≥ 40 karakter, ölü izin kaydı da ihlaldir,
ve izin sayısı TABAN'ı geçemez (ratchet — sayı artamaz).

Kullanım :  python3 tools/numbers/olu_tap_guard.py
Çıkış    :  ihlal / vakum → 1 · temiz → 0
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
# 🔴 YALNIZ kaynak ağacı: `build/` altında ~20.900 TÜRETİLMİŞ .swift kopyası
# var; oraya bakmak sayıyı da hükmü de yalanlar.
KAYNAK = KOK / "CryptoHighway"
ALLOW = Path(__file__).with_name("olu_tap_allow.txt")

sys.path.insert(0, str(Path(__file__).parent))
try:
    from muhur_envanter_guard import kodu_ayikla  # noqa: E402
except Exception as hata:  # pragma: no cover
    # Vakum yasağı: sökücüyü İTHAL EDEMİYORSAK kendi zayıf kopyamızı
    # uydurmayız — 42. kopya "dört farklı gerçek"in ta kendisidir.
    print(f"🔴 VAKUM: kodu_ayikla içe aktarılamadı ({hata}) — ölçüm yapılamaz.")
    sys.exit(1)

# İzin satırında gerekçe uzunluğu — emsal `kutlama_kanit_guard.py` ile AYNI.
ASGARI_GEREKCE = 40
# 🔴 RATCHET TAVANI = BUGÜNKÜ TABAN (6, ölçüldü). Sayı ARTAMAZ: yeni bir
# sessiz kapı doğduğunda ya sebep alır ya bu sayının YÜKSELTİLMESİ gerekir —
# ve o yükseltme bir commit'te GÖRÜNÜR. Sessiz birikme yolu yoktur.
# Bu bir DURUM ÇAPASI DEĞİL BÜTÇEDİR: bir site sebep alırsa kapı yeşil kalır
# (ihlal düşer), yalnız izin satırı ölür ve o zaten ayrıca raporlanır.
IZIN_TAVANI = 6

# ── SÖZLÜKLER ────────────────────────────────────────────────────────────────
# "Şu an sürüyor / şu an boş" ailesi. Bir sembolün SON bileşeni bunlardan
# birine uyuyorsa o sembol AKIŞKAN sayılır. Liste 77 gerçek siteden türetildi,
# hayalden değil.
AKISKAN_DESEN = re.compile(
    r"""(?ix)
    ^(?:
        .*loading                      # isLoading · updateAuthUserLoading · isEquipActionLoading
      # ⚠ SONEK SERBEST (2026-08-27). Liste ELLE yazılmıştı ve `isSending`
      # kabul edilirken `isSendingRequest` REDDEDİLİYORDU — aynı sınıf, aynı
      # anlam, farklı ad. Kapsam elle sayılmaz, DESENDEN türetilir
      # ([[feedback_hatirlamak_mekanizma_degil]]). Fiil kökü aynı kalır;
      # yalnız arkasına ne geldiğine karışılmaz.
      | is(?:Purchasing|Submitting|Working|Resending|Retrying|Saving
          |Claiming|Restoring|Sending|Processing|Creating|Closing)\w*
      | busy
      | claimingCode | cancellingId | purchasingPackKey
      | justBought
      | .*Ready | .*Unready          # founderPriceReady · starterReady · isPriceUnready
      # ⚠ SÖZLÜK İKİ DİLLİ, VE YARISI EKSİKTİ (2026-08-27). `.*gonderiliyor`
      # (TR "sending") listedeydi ama `yukleniyor` (TR "loading") YOKTU —
      # oysa `.*loading` zaten kabul ediliyor. Yani aynı DİLDE, aynı SINIFTA,
      # yalnız adı Türkçe olan bir akışkan bayrak "sessiz kapı" diye
      # suçlanıyordu. Kapsam elle sayılmaz, DESENDEN türetilir
      # ([[feedback_hatirlamak_mekanizma_degil]]): TR akışkan fiil kökleri de
      # `-iyor` sonekiyle yazılır ve İngilizce ikizleri zaten burada.
      | .*gonderiliyor | .*yukleniyor | .*yukleniyorMu
      | .*kaydediliyor | .*isleniyor | .*bekleniyor
      | isEmpty | hasPrefix | trimmed.*
      | isValid | isFormValid | isEmailValid | isButtonDisabled
      | canSubmit | canSend.* | canSave
      | isOldEnough
    )$
    """,
)

# Konuşan yüzeyler — oyuncuya bir şey SÖYLEYEN her şey.
KONUSAN = ("Text(", "AppLocale.t(", "ToastMessageView", ".alert(",
           "showToast", "RealizePop", ".accessibilityHint(", "Label(")

# Kanonik mühür sözcüğü — YENİ SÖZLÜK DEĞİL, [[glossary_muhur]] B kovası.
MUHUR_SOZ = re.compile(r"(?i)\bsealed\b|mühür|muhur")


# ── ÖLÇÜM YARDIMCILARI ───────────────────────────────────────────────────────
def maskele(src: str) -> str:
    """`kodu_ayikla` ile AYNI kararı verir ama SATIR SAYISINI KORUR.

    Kardeş sökücü `/* … */`i tamamen siler ve blok yorumun satırlarını YUTAR;
    rapor satır numarası basacaksa numaralar kayar. Burada yorumun yerine
    BOŞLUK konur. İkinci bir gerçek doğmasın diye `kendini_sina()` iki
    sökücünün ayakta kalan JETONLARININ birebir aynı olduğunu ÖLÇER.
    """
    out = list(src)
    i, n = 0, len(src)
    dizede = False
    while i < n:
        c = src[i]
        if dizede:
            if c == "\\":
                i += 2
                continue
            if c == '"':
                dizede = False
            i += 1
            continue
        if c == '"':
            dizede = True
            i += 1
            continue
        if src.startswith("//", i):
            j = src.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
            continue
        if src.startswith("/*", i):
            j = src.find("*/", i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        i += 1
    return "".join(out)


def yuklem_oku(kod: str, bas: int) -> str | None:
    """`.disabled(` açılışından itibaren DENGELİ parantezle yüklemi çıkarır."""
    derinlik = 1
    parca = []
    i = bas
    while i < len(kod):
        c = kod[i]
        if c == "(":
            derinlik += 1
        elif c == ")":
            derinlik -= 1
            if derinlik == 0:
                return " ".join("".join(parca).split())
        parca.append(c)
        i += 1
    return None


def siteler(kod: str) -> list[tuple[int, str]]:
    """(satır, yüklem) — YALNIZ kod; yorumdaki `.disabled(` sayılmaz.

    🔴 BİR YORUM KODU TAKLİT EDEBİLİR: ham grep 84 der, gerçek 77'dir.
    Yedi isabet yorum satırıdır (`FeatureGate.swift` ×2, `OrdersCard` ×1,
    `SideMenuView` ×1, `CryptoMarket` ×1, `PurchaseScreen` ×2) ve üçü
    doğrudan `.disabled(true)` metnini içerir — maskelenmeseydi bu nöbet
    OLMAYAN kusurları rapor ederdi.
    """
    bulunan = []
    for m in re.finditer(r"\.disabled\s*\(", kod):
        y = yuklem_oku(kod, m.end())
        if y is None:
            continue
        bulunan.append((kod.count("\n", 0, m.start()) + 1, y))
    return bulunan


def semboller(yuklem: str) -> list[str]:
    """Yüklemdeki tanımlayıcıların SON bileşeni.

    `lfaVM.isKeyboardEquipped` → `isKeyboardEquipped`. Taşıyıcı (`lfaVM`,
    `vm`, `store`) kapı DEĞİLDİR; kapıyı adlandıran son bileşendir.
    """
    cikti = []
    for zincir in re.findall(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*",
                             yuklem):
        son = zincir.split(".")[-1]
        if son in ("true", "false", "nil", "self"):
            continue
        cikti.append(son)
    return cikti


# Tesisat sembolleri — TEK BAŞLARINA kapı OLAMAZ. `vm.cancellingId == order.id`
# yükleminde `id` bir kapı değil, karşılaştırmanın öteki ucudur; sayılırsa
# AKIŞKAN bir site (iptal sürerken sönen tuş) KAPI diye raporlanır — ölçüldü,
# `MyOrdersView` tam olarak böyle yanlış kırmızıya düşmüştü.
NOTR = {"id", "key", "code", "count", "rawValue", "index", "value",
        "item", "order", "shared", "first", "last", "self"}


def sinifla(yuklem: str) -> tuple[str, list[str]]:
    """('SABİT'|'KAPI'|'AKIŞKAN', kapı-sembolleri)."""
    if yuklem.strip() == "true":
        return "SABİT", []
    kapi = [s for s in semboller(yuklem)
            if not AKISKAN_DESEN.match(s) and s not in NOTR]
    if not kapi:
        return "AKIŞKAN", []
    return "KAPI", kapi


def _es_parantez(kod: str, acilis: int) -> int:
    """`acilis` konumundaki `{`in eşi (dahil). Bulunamazsa dosya sonu."""
    derinlik = 0
    for i in range(acilis, len(kod)):
        if kod[i] == "{":
            derinlik += 1
        elif kod[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return len(kod) - 1


def kapsam(kod: str, konum: int) -> str:
    """Sembolün geçtiği yerin SEBEP KAPSAMI — mesafe değil, YAPI.

    🔴 İLK SÜRÜM SATIR SAYARAK EŞLEŞTİRİYORDU ve ÜÇ GERÇEK SEBEBİ KAÇIRDI:
      · `} else if packOwned {`  → satırdaki `{` ve `}` sayısı EŞİT olduğu için
        blok "tek satır" sanıldı; iki satır aşağıdaki
        `Text(AppLocale.t("purchase.cta.owned"))` görülmedi.
      · `guard !vm.canForge else { return nil }` → aynı tuzak; `guard`ın
        sebebi zaten `else` bloğunda DEĞİL, KALAN GÖVDEDEDİR.
    Bu yüzden kapsam KARAKTER konumundan brace eşleyerek çıkarılır ve
    `guard` için "buradan çevreleyen bloğun sonuna kadar" alınır — dilin
    anlamı budur: `guard`dan sonra koşul ARTIK GEÇERLİDİR.
    """
    satir_bas = kod.rfind("\n", 0, konum) + 1
    satir_son = kod.find("\n", konum)
    satir_son = len(kod) if satir_son < 0 else satir_son
    satir = kod[satir_bas:satir_son]

    if satir.lstrip().startswith("guard "):
        # Çevreleyen bloğun sonuna kadar: `guard`ın vaadi oraya kadar sürer.
        derinlik = 0
        for i in range(satir_bas, -1, -1):
            if kod[i] == "}":
                derinlik += 1
            elif kod[i] == "{":
                if derinlik == 0:
                    return kod[satir_bas:_es_parantez(kod, i) + 1]
                derinlik -= 1
        return kod[satir_bas:]

    acilis = kod.find("{", konum, satir_son)
    if acilis < 0:
        return satir
    return kod[acilis:_es_parantez(kod, acilis) + 1]


# R1-b — ETİKETİN KENDİSİ SEBEPTİR: `listed ? "LISTED ON TERMINAL" : "LIST …"`.
# Butonun yazısı kapıya göre DEĞİŞİYORSA oyuncu neden basamadığını okuyordur;
# ayrı bir açıklama satırı aramak burada YANLIŞ KIRMIZI üretirdi.
#
# 🔴 İLK SÜRÜM BİR SİMGE ADINI ETİKET SANDI ve GERÇEK bir sessiz kapıyı akladı:
#   Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
# `"checkmark.circle.fill"` bir dizedir ama oyuncu onu OKUMAZ. Vitrinin
# "3 doldu" kapısı bu yüzden YEŞİL görünüyordu. Ayrım ölçülebilir: oyuncuya
# yazılan etiket BOŞLUK taşır ("LISTED ON TERMINAL"), simge adı taşımaz.
def _ucluk_etiket(sem: str, satir: str) -> bool:
    if "systemName:" in satir or "Image(" in satir:
        return False
    m = re.search(r"\b" + re.escape(sem) + r"\b[^?\n]{0,20}\?", satir)
    if not m:
        return False
    kuyruk = satir[m.end():]
    if "AppLocale.t(" in kuyruk:
        return True
    return any(" " in d.strip() and len(d) >= 4
               for d in re.findall(r'"([^"]*)"', kuyruk))


def tanim_govdesi(kod: str, sem: str) -> str | None:
    """Aynı dosyada `var <sem>: Bool { … }` TANIMININ gövdesi — TEK SIÇRAMA.

    `stopLossDisabled` gibi TÜRETİLMİŞ kapılar için şart: sebep satırı
    türetilenin değil, ALTINDAKİ sembolün (`band.slAvailable`) etrafında
    yazılır — `stopLossHint()` tam olarak `if !band.slAvailable` diye sorar.

    🔴 SIÇRAMA İKİ YERDEN KISITLI, çünkü gevşek sıçrama YANLIŞ YEŞİL üretir:
      1. Yalnız ADLANDIRILMIŞ BOOL KAPISI (`var X: Bool {`) sıçratılır.
         Satır-içi `let isFull = showcaseVM.selectedItemIds.count >= 3` gibi
         bağlamalar sıçratılmaz: ölçüldü, sıçratılsaydı `selectedItemIds`
         üzerinden alakasız bir `Text("Empty")` bloğuna varır ve GERÇEK bir
         sessiz kapıyı (vitrin 3 sınırı) aklardı.
      2. Sıçrama TEK. Zincir serbest bırakılırsa kapsam dosyanın tamamına
         şişer ve her şey "sebepli" görünür.
    """
    m = re.search(r"\bvar\s+" + re.escape(sem) + r"\s*:\s*Bool\s*\{", kod)
    if not m:
        return None
    return kapsam(kod, m.start())


def yazilanlar(kod: str) -> set[str]:
    """Bu kaynakta DEĞERİ YAZILAN semboller: atama · toggle · `$binding`.

    🔴 BU KÜME OLMADAN `acik_dogmus` YANLIŞ YEŞİL ÜRETTİ — ölçüldü:
    `ItemStageView.swift` `@State private var listed = false` diye doğuyor ve
    `walletButton` gibi hiçbir çağrı yerinde etiketle geçmiyor; ama satır 155
    `withAnimation { listed = true }` diyor. Kapı GERÇEKTEN kapanıyor.
    "Hiç set edilmiyor" iddiası, YALNIZ etiketlere bakınca kanıtlanmış
    GÖRÜNÜYORDU ([[feedback_var_olmak_anlamli_degil]]: bulmak, doğrulamak
    değildir). Yazma ölçülmeden bir kapının açık doğduğu söylenemez.
    """
    yazan: set[str] = set()
    for m in re.finditer(r"([A-Za-z_]\w*)\s*=(?!=)", kod):
        onc = kod[max(0, m.start() - 5):m.start()]
        if re.search(r"\b(?:var|let)\s+$", onc):
            continue  # bildirim, yazma değil
        yazan.add(m.group(1))
    yazan.update(re.findall(r"([A-Za-z_]\w*)\.toggle\s*\(", kod))
    yazan.update(re.findall(r"\$([A-Za-z_]\w*)", kod))
    return yazan


def acik_dogmus(kod: str, sem: str, etiketler: set[str],
                yazanlar: set[str] | None = None) -> str | None:
    """KAPANMASI İMKÂNSIZ kapı — sabit `false`. Kapı DEĞİLDİR, sayılır ve geçilir.

    🔴 BU SINIF ÖLÇÜMDEN DOĞDU, tasarımdan değil. İki gerçek örnek:
      · `NewComponents/Terminal/TerminalNumpad.swift` → `.disabled(isDisabled(item))`
        ama `private func isDisabled(_:) -> Bool { return false }`. Yorumu da
        söylüyor: *"',' artık .disabled DEĞİL: sessiz ölü tap yerine sebep
        söyleyen tap"*. Kapı ÖNCEKİ bir turda zaten açılmış, çağrı iskeleti
        kalmış ([[feedback_transform_dont_delete]] — silinmez, mühürlenir).
      · `Components/Silkroad/ScoreHeading.swift` → `.disabled(walletButton)` /
        `.disabled(leaderBoardButton)`; ikisi de `var … = false` ve ÖLÇÜLDÜ:
        `walletButton:` / `leaderBoardButton:` argüman etiketi olarak depoda
        HİÇBİR çağrı yerinde geçmiyor. Hiçbir oyuncu bu kapıyı kapalı görmez.

    Bunlara "sebep yaz" demek OLMAYAN bir kusur için metin yazdırmak olurdu.
    Ve izin dosyasına yazmak DAHA KÖTÜ olurdu: `isDisabled` yarın gerçek bir
    koşul döndürdüğünde çağrı metni değişmediği için izin SESSİZCE yaşamaya
    devam eder ve gerçek kapıyı aklardı. Sınıf olarak ölçülünce, kapı gerçeğe
    dönüştüğü an kendiliğinden KAPI'ya düşer ve sebep ister.
    """
    m = re.search(r"\bfunc\s+" + re.escape(sem) + r"\s*\([^)]*\)\s*->\s*Bool\s*\{", kod)
    if m:
        govde = kapsam(kod, m.start())
        donusler = re.findall(r"\breturn\s+([A-Za-z0-9_.!]+)", govde)
        if donusler and set(donusler) == {"false"}:
            return f"func {sem}(…) -> Bool DAİMA false"
    m = re.search(r"\bvar\s+" + re.escape(sem) + r"\s*(?::\s*Bool\s*)?=\s*false\b", kod)
    if m and sem not in etiketler and sem not in (yazanlar or yazilanlar(kod)):
        return (f"var {sem} = false; `{sem}:` çağrı yerinde YOK ve hiçbir yerde "
                f"YAZILMIYOR")
    return None


def r1_cevap(kod: str, kapi_semboller: list[str], sicrama: bool = True) -> str | None:
    """R1 — kapı sembolü, konuşan bir yüzeyle AYNI YAPISAL BLOKTA geçiyor mu?

    🔴 `.disabled(` TAŞIYAN SATIR SEBEP SAYILMAZ: bir kapı kendi kurulumunu
    ölçemez. Yoksa her site kendi kendini aklardı.
    """
    for sem in kapi_semboller:
        for m in re.finditer(r"\b" + re.escape(sem) + r"\b", kod):
            bas = kod.rfind("\n", 0, m.start()) + 1
            son = kod.find("\n", m.start())
            satir = kod[bas:son if son > 0 else len(kod)]
            # Kapının KENDİ kurulumu sebep sayılmaz; ama AYNI satırdaki
            # ETİKET sayılır (`Button(satildi ? "SOLD" : "BUY").disabled(satildi)`
            # tek satırda yazılabilir). O yüzden çağrı metni SÖKÜLÜR, satır atılmaz.
            yalin = re.sub(r"\.disabled\s*\([^)]*\)", "", satir)
            if _ucluk_etiket(sem, yalin):
                return f"{sem} → etiket: {yalin.strip()[:56]}"
            if ".disabled(" in satir:
                continue
            if any(k in kapsam(kod, m.start()) for k in KONUSAN):
                return f"{sem} → {satir.strip()[:56]}"
        if sicrama:
            govde = tanim_govdesi(kod, sem)
            if govde:
                alt = [s for s in semboller(govde)
                       if not AKISKAN_DESEN.match(s) and s != sem]
                bulundu = r1_cevap(kod, alt, sicrama=False)
                if bulundu:
                    return f"{sem} ⇢ {bulundu}"
    return None


def _kelime_sayisi(metin: str) -> int:
    return len([w for w in re.split(r"\s+", metin.strip()) if w])


def r2_cevap(govde: str, katalog: dict[str, str]) -> str | None:
    """R2 — sabit kapı için KOŞULSUZ söylenmiş bir cümle/mühür var mı?"""
    adaylar: list[str] = []
    for m in re.finditer(r'AppLocale\.t\(\s*"([^"]+)"', govde):
        adaylar.append(katalog.get(m.group(1), ""))
    for m in re.finditer(r'Text\(\s*"((?:[^"\\]|\\.)*)"', govde):
        adaylar.append(m.group(1))
    for metin in adaylar:
        if _kelime_sayisi(metin) >= 8 or MUHUR_SOZ.search(metin):
            return metin.strip()[:64]
    return None


def struct_govdesi(kod: str, satir: int) -> str:
    """Siteyi içeren `struct … : View` gövdesi (satır → bir sonraki struct)."""
    satirlar = kod.split("\n")
    bas = 0
    for i, s in enumerate(satirlar):
        if re.match(r"\s*(?:public\s+|private\s+)?struct\s+\w+", s) and i < satir - 1:
            bas = i
    son = len(satirlar)
    for i in range(satir, len(satirlar)):
        if re.match(r"\s*(?:public\s+|private\s+)?struct\s+\w+", satirlar[i]):
            son = i
            break
    return "\n".join(satirlar[bas:son])


def katalog_oku() -> dict[str, str]:
    yol = KAYNAK / "Localization" / "en.lproj" / "Localizable.strings"
    if not yol.is_file():
        return {}
    d = {}
    for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;',
                         yol.read_text(encoding="utf-8", errors="replace"),
                         re.M):
        d[m.group(1)] = m.group(2)
    return d


def allow_oku() -> tuple[list[tuple[str, str, str]], list[str]]:
    """`yol | ÇAPA (.disabled çağrısı) | gerekçe` — SATIR NUMARASI YOK."""
    if not ALLOW.is_file():
        return [], [f"🔴 VAKUM: izin dosyası yok → {ALLOW}"]
    kayitlar, hatalar = [], []
    for ham in ALLOW.read_text(encoding="utf-8").splitlines():
        s = ham.strip()
        if not s or s.startswith("#"):
            continue
        p = [x.strip() for x in s.split("|")]
        if len(p) != 3:
            hatalar.append(f"✕ izin satırı 3 parçalı değil: {s[:70]}")
            continue
        if len(p[2]) < ASGARI_GEREKCE:
            # BOŞ GEREKÇE KABUL EDİLMEZ — istisna bedava değildir.
            hatalar.append(f"✕ izin gerekçesi ETİKET, GEREKÇE değil ({len(p[2])}<"
                           f"{ASGARI_GEREKCE}): {p[0]} | {p[1]}")
            continue
        kayitlar.append((p[0], p[1], p[2]))
    return kayitlar, hatalar


# ── 🔴 VAKUM: DEDEKTÖRÜN ÇALIŞTIĞINI SENTETİK GİRDİYLE KANITLA ───────────────
# Bu kapı GÜNÜN DURUMUNA çapalanmaz. "Bugün 77 site var" gibi bir iddia,
# kusur DÜZELİNCE nöbeti kırar ve düzeltmeyi CEZALANDIRIR. Aşağıdaki girdi
# depodan bağımsızdır: yalnız dedektörün ayırt ettiğini ölçer.
SENTETIK = '''
struct Sahte: View {
    var relikYok: Bool { !store.hasRelic }
    var neden: String? {
        guard !kapiAcik else { return nil }
        return AppLocale.t("gate.why")
    }
    var body: some View {
        // .disabled(true)              ← YORUM: sayılmamalı
        /* .disabled(oyunKapali) */
        Button("A") { }.disabled(isLoading)                 // AKIŞKAN
        Button("B") { }.disabled(!store.hasRelic)           // KAPI · if-sebepli
        if !store.hasRelic {
            Text("Relic missing")
        }
        Button("C") { }.disabled(kapiKapali)                // KAPI · SESSİZ
        Button("D") { }.disabled(true)                      // SABİT · SESSİZ
        Button("E") { }.disabled(relikYok)                  // KAPI · TEK SIÇRAMA
        Button(satildi ? "SOLD OUT" : "BUY") { }.disabled(satildi)   // KAPI · ETİKET
        Button("F") { }.disabled(pasaportYok)               // KAPI · else-if sebepli
        Button("G") { }.disabled(!kapiAcik)                 // KAPI · guard sebepli
        if durumBos {
            Text("nothing")
        } else if pasaportYok {
            Text(AppLocale.t("gate.passport"))
        }
        Button("H") { }.disabled(sessizKapi)                // KAPI · SESSİZ
            .opacity(sessizKapi ? 0.4 : 1)   // sembol YALNIZ stilde: sebep DEĞİL
        Image(systemName: sessizKapi ? "checkmark.circle.fill" : "circle")
        Button("I") { }.disabled(vm.cancellingId == order.id)   // AKIŞKAN (tesisat)
        Button("J") { }.disabled(hicKapanmaz(x))            // AÇIK · daima false
        Button("K") { }.disabled(hicSetlenmez)              // AÇIK · etiket yok
        Button("L") { }.disabled(sonraYazilir)              // KAPI · sonra YAZILIR
    }
    private func hicKapanmaz(_ x: Int) -> Bool { return false }
    var hicSetlenmez = false
    var setlenebilir = false
    @State private var sonraYazilir = false
    func ac() { sonraYazilir = true }
}
'''

SENTETIK_MUHURLU = SENTETIK.replace(
    'Button("D") { }.disabled(true)',
    'Text("This lane is sealed until the season opens")\n'
    '        Button("D") { }.disabled(true)')


def kendini_sina() -> list[str]:
    """🔴 VAKUM — DEDEKTÖRÜN ÇALIŞTIĞINI KANITLAR, GÜNÜN DURUMUNU DEĞİL.

    Hiçbir iddia depodaki sayıya çapalanmaz; kusur düzelince kırılan bir
    kapı düzeltmeyi CEZALANDIRIR. Girdi sentetiktir ve HER İKİ YÖNÜ de
    ölçer: sebepliye YEŞİL, sessize KIRMIZI.
    """
    hata: list[str] = []
    kod = maskele(SENTETIK)

    # (0) İki sökücü AYNI gerçeği söylüyor mu? (satır-koruyan kopya sapmasın)
    if kod.split() != kodu_ayikla(SENTETIK).split():
        hata.append("maskele() ile kodu_ayikla() AYRIŞTI — iki gerçek doğdu.")

    bulunan = siteler(kod)
    yuklemler = [y for _, y in bulunan]
    # (1) Yorumdaki iki `.disabled(` sayılmamalı.
    if len(bulunan) != 13:
        hata.append(f"sentetik girdide 13 kod sitesi bekleniyordu, "
                    f"{len(bulunan)} bulundu → {yuklemler}")
    if any("oyunKapali" in y for y in yuklemler):
        hata.append("BLOK YORUMDAKİ `.disabled(` koda sayıldı.")
    if any(y.strip() == "true" and n < 6 for n, y in bulunan):
        hata.append("SATIR YORUMUNDAKİ `.disabled(true)` koda sayıldı.")

    # (2) Sınıflandırıcı üç kovayı ayırmalı.
    beklenen = {"isLoading": "AKIŞKAN", "!store.hasRelic": "KAPI",
                "kapiKapali": "KAPI", "true": "SABİT", "relikYok": "KAPI",
                "satildi": "KAPI", "pasaportYok": "KAPI", "!kapiAcik": "KAPI",
                "sessizKapi": "KAPI",
                "vm.cancellingId==order.id": "AKIŞKAN",
                "hicKapanmaz(x)": "KAPI", "hicSetlenmez": "KAPI",
                "sonraYazilir": "KAPI"}
    for y in yuklemler:
        b = beklenen.get(y.replace(" ", ""))
        if b is None:
            hata.append(f"sentetik yüklem tanınmadı: `{y}`")
        elif sinifla(y)[0] != b:
            hata.append(f"`{y}` → {sinifla(y)[0]}, beklenen {b}")

    # (3) R1 HER İKİ YÖNÜ de ayırt etmeli. Sol taraf CEVAPLI, sağ taraf SESSİZ.
    for sem, olmali in [("hasRelic", True), ("relikYok", True),
                        ("satildi", True), ("pasaportYok", True),
                        ("kapiAcik", True), ("kapiKapali", False),
                        ("sessizKapi", False)]:
        var = r1_cevap(kod, [sem]) is not None
        if var != olmali:
            yon = "cevap UYDURDU (yanlış yeşil)" if var else \
                  "sebebi GÖREMEDİ (yanlış kırmızı)"
            hata.append(f"R1 `{sem}` için {yon}.")

    # (4) R2 AYIRT ETMELİ: mühür cümlesi eklenince cevap doğmalı, önce yok.
    if r2_cevap(kod, {}) is not None:
        hata.append("R2 mühürsüz gövdede cevap uydurdu.")
    if r2_cevap(maskele(SENTETIK_MUHURLU), {}) is None:
        hata.append("R2 açık mühür cümlesini göremedi.")

    # (5) Kısa etiket/uyarı CÜMLE sayılmamalı (eşik gerçekten ayırıyor mu?).
    if r2_cevap('Text("Save") Text("Simulated — no real trading or money.")',
                {}) is not None:
        hata.append("R2 kısa etiketi/uyarıyı sebep saydı.")
    # (6) Katalog anahtarı da çözülmeli — ham literal ayrıcalıklı DEĞİLDİR.
    if r2_cevap('Text(AppLocale.t("x.y"))',
                {"x.y": "This door is sealed until you finish the set."}) is None:
        hata.append("R2 katalog anahtarındaki mühür cümlesini çözemedi.")

    # (7) AÇIK sınıfı HER İKİ YÖNÜ de ayırmalı — sabit `false` kapı DEĞİLDİR,
    #     ama gerçekten set edilebilen bir bayrak KAPI olarak KALMALIDIR.
    if acik_dogmus(kod, "hicKapanmaz", set()) is None:
        hata.append("AÇIK: daima `false` dönen func kapı sanıldı.")
    if acik_dogmus(kod, "hicSetlenmez", set()) is None:
        hata.append("AÇIK: hiç set edilmeyen `= false` bayrağı kapı sanıldı.")
    if acik_dogmus(kod, "setlenebilir", {"setlenebilir"}) is not None:
        hata.append("AÇIK: SET EDİLEBİLEN bayrak yanlışlıkla açık sayıldı "
                    "(yanlış yeşil — gerçek kapı aklanırdı).")
    if acik_dogmus(kod, "kapiKapali", set()) is not None:
        hata.append("AÇIK: tanımı olmayan sembol açık sayıldı.")
    if acik_dogmus(kod, "sonraYazilir", set()) is not None:
        hata.append("AÇIK: SONRADAN YAZILAN bayrak açık sayıldı — `listed = true` "
                    "deseni tam olarak böyle yanlış yeşile düşmüştü.")
    return hata


def main() -> int:
    # `--strict` KABUL EDİLİR ve YOK SAYILIR: `tools/nobetler.sh` dosyada bu
    # kelimeyi görürse bayrağı geçirir; bu nöbetin gevşek kipi zaten yoktur.
    ihlaller: list[str] = []

    # ADIM 0 — VAKUM ÖNCE. Dedektör çalışmıyorsa "0 ihlal" iyi haber DEĞİLDİR.
    vakum = kendini_sina()
    if vakum:
        print("🔴 VAKUM: nöbetin KENDİ dedektörü sentetik girdide kaldı.")
        for h in vakum:
            print(f"   ✕ {h}")
        return 1

    if not KAYNAK.is_dir():
        print(f"🔴 VAKUM: kaynak kökü yok → {KAYNAK}")
        return 1

    katalog = katalog_oku()
    izinler, izin_hatalari = allow_oku()
    ihlaller.extend(izin_hatalari)

    if len(izinler) > IZIN_TAVANI:
        ihlaller.append(f"✕ RATCHET: {len(izinler)} izin kaydı > taban "
                        f"{IZIN_TAVANI} — istisna sayısı ARTAMAZ.")

    # Depo çapında ARGÜMAN ETİKETLERİ — `acik_dogmus` (b) şıkkı için tek ölçüm.
    # Bir bayrak `= false` doğuyor ve hiçbir çağrı yerinde `<ad>:` diye
    # geçmiyorsa o kapı KAPANAMAZ. Ölçüm tüm ağaçtan yapılır; tek dosyaya
    # bakmak "kimse set etmiyor" iddiasını KANITLAMAZ.
    etiketler: set[str] = set()
    yazanlar: set[str] = set()
    kaynaklar: dict[Path, str] = {}
    for yol in sorted(KAYNAK.rglob("*.swift")):
        ham = yol.read_text(encoding="utf-8", errors="replace")
        kod = maskele(ham)
        etiketler.update(re.findall(r"\b([A-Za-z_]\w*)\s*:", kod))
        yazanlar |= yazilanlar(kod)
        if ".disabled(" in kod:
            kaynaklar[yol] = kod

    sayim = {"SABİT": 0, "KAPI": 0, "AKIŞKAN": 0, "AÇIK": 0}
    sessizler: list[tuple[str, int, str, str]] = []
    kullanilan: set[tuple[str, str]] = set()

    for yol, kod in kaynaklar.items():
        bulunan = siteler(kod)
        if not bulunan:
            continue
        goreli = str(yol.relative_to(KAYNAK))

        for satir, yuklem in bulunan:
            sinif, kapi_sem = sinifla(yuklem)
            if sinif == "KAPI" and all(acik_dogmus(kod, s, etiketler, yazanlar)
                                       for s in kapi_sem):
                # Kapanması imkânsız kapı, kapı DEĞİLDİR — sayılır, geçilir.
                sinif = "AÇIK"
            sayim[sinif] += 1
            if sinif in ("AKIŞKAN", "AÇIK"):
                continue
            if sinif == "KAPI":
                if r1_cevap(kod, kapi_sem):
                    continue
            else:  # SABİT
                if r2_cevap(struct_govdesi(kod, satir), katalog):
                    continue

            capa = f".disabled({yuklem})"
            afli = next((i for i in izinler
                         if i[0] == goreli and i[1] == capa), None)
            if afli:
                kullanilan.add((afli[0], afli[1]))
                continue
            sessizler.append((goreli, satir, sinif, capa))

    toplam = sum(sayim.values())
    print(f"ⓘ taranan `.disabled(` KOD sitesi: {toplam}  "
          f"(SABİT {sayim['SABİT']} · KAPI {sayim['KAPI']} · "
          f"AÇIK {sayim['AÇIK']} · AKIŞKAN {sayim['AKIŞKAN']})")

    # 🔴 VAKUM: hiç site bulunmadıysa "ihlal yok" YALANDIR — yol yanlıştır,
    # maskeleyici her şeyi yutmuştur ya da desen değişmiştir.
    if toplam == 0:
        print("🔴 VAKUM: HİÇ `.disabled(` kod sitesi bulunamadı — "
              "'sıfır ihlal' burada iyi haber DEĞİLDİR.")
        return 1
    if sayim["KAPI"] + sayim["SABİT"] == 0:
        print("🔴 VAKUM: hiç KAPI/SABİT site yok — sınıflandırıcı her şeyi "
              "AKIŞKAN'a düşürmüş olabilir.")
        return 1

    for goreli, satir, sinif, capa in sessizler:
        ihlaller.append(f"✕ SESSİZ {sinif}: {goreli}:{satir} `{capa}` — "
                        f"oyuncuya NEDEN kapalı olduğu söylenmiyor.")

    # Ölü izin kaydı da ihlaldir: susturucu birikmez, çapa bayatlarsa görünür.
    for yol_, capa_, _ in izinler:
        if (yol_, capa_) not in kullanilan:
            ihlaller.append(f"✕ İZİN BAYAT/ÖLÜ: {yol_} | {capa_} — karşılığı "
                            f"olan sessiz site yok (çapa değişmiş ya da sebep eklenmiş).")

    if ihlaller:
        print(f"🔴 {len(ihlaller)} İHLAL:")
        for i in ihlaller:
            print(f"   {i}")
        return 1

    # BORÇ AYRI BASILIR — "0 ihlal" satırı, kapatılacak gerçek kusurları
    # SIFIR sanmaya davet etmemeli. Karar ile borç aynı sayıya karışırsa
    # ratchet gevşer ve borç sessizce kalıcılaşır.
    borc = [i for i in izinler if i[2].lstrip().upper().startswith("BORÇ")]
    print(f"✅ ölü tap yok: {sayim['KAPI'] + sayim['SABİT']} kapı denetlendi, "
          f"{len(izinler)}/{IZIN_TAVANI} gerekçeli istisna "
          f"({len(borc)} BORÇ — kapatılacak)")
    for y, c, _ in borc:
        print(f"   ⚠ BORÇ: {y} | {c}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
