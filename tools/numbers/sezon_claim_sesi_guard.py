#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SEZON CLAIM SESİ NÖBETİ — ödenmiş şeritte SESSİZ dal yok, ÇİFT sting yok
(2026-08-23, envanter kalemleri ios-para-yüzeyi [8] ve [9])

═══ NEDEN VAR — İKİ KUSUR, TEK YÜZEY ════════════════════════════════════════
`ViewModel/HighwayPassViewModel.swift` para yüzeyidir: Highway Pass premium
şeridi SATIN ALINIR, ödülü oradan toplanır. O dosyada iki karşıt kusur vardı.

🔴 (A) SESSİZ 200 — HATA DEĞİL, "DURUM" DİYE DÖNEN BOŞ SONUÇ.
Ağ hatası kolu (`.failure` → `postClaimGuardToast`) zaten kapalıydı. Ama
sunucu boş sonucu HATA OLARAK DÖNDÜRMÜYOR. `season.service.claimReward`
kendi yorumunda yazıyor: *"Hiçbir adayda alınmamış kopya kalmadıysa bu bir
HATA değil, bir DURUMDUR … çağıran taraf 409 görmez"* → `{claimed: false,
alreadyClaimed: true}` + HTTP 200. `claimAll` ise daha da sessiz: döngüsü
her kalemi `try/catch` içinde çağırır, `catch`te yalnız `logger.warn` yazar
ve sonunda `{granted: []}` döner — yani **TAM BAŞARISIZLIK, TAM BAŞARIYLA
AYNI ŞEKLE SAHİP** (200 + boş liste; [[feedback_vakum_basari]] birebir).
İstemcide o dalların gövdesi YOKTU: spinner durur, kutlama yok, toast yok,
ardından gelen `fetch` düğümü claimable→claimed'e çevirir. Parlayan düğüm
sessizce griye döner — ödenmiş şeritte "ödülüm gitti" diye okunan tam o an.

🔴 (B) ÇİFT STING — TEK OLAYDA ÜÇ (milestone'da DÖRT) SES.
`celebrate(...)` hem lokal `playEnhanced(.win, haptic: .successPop)` çalıyor
hem de `.achievementUnlocked` post ediyordu. Host (`AchievementCelebration
Overlay.present`) zaten `worn.sting`/`.rare` + haptik çalar; `isMilestone`
dalında ayrıca `.screenShake` + 0.35 sn sonra İKİNCİ bir `.win`. Üstüne
`BalanceDeltaWatcher` "+N GOLD" `.reward` çanını atar. Deponun kendi yazılı
kuralı bunu iki yerde uyguluyordu — `StreakHubView` (*"Ses/haptik AUTHORITY
seremonidedir; local sting/haptic ÇİFTLENMEZ"*) ve `VIPViewModel` (*"Sesi tek
kaynağa bırak … ÜÇÜNCÜ katmandı → üst üste binme"*) — ama kural bir YORUMDU;
onu ÖLÇEN yoktu. Bu nöbet kuralı yorumdan alıp yasaya çevirir.

═══ NE ÖLÇER ════════════════════════════════════════════════════════════════
KAPI A — SESSİZ DAL YOK (`HighwayPassViewModel`)
  A1 `claim` ve `claimAll`ın `.failure` kolu `postClaimGuardToast`a varır.
  A2 Sonuç dalı (`response.data.claimed` · `granted.isEmpty`) bir `else`
     TAŞIR ve o `else` `postClaimGuardToast`a varır. Yani 200 dönen HİÇBİR
     yol sessiz bitmez.
  A3 `postClaimGuardToast` gerçekten `.showInAppToast` post eder VE o kanalın
     diskte en az bir GÖZLEMCİSİ vardır — sahipsiz kanala atılan mesaj
     "kapatıldı" SANILIR ama hiçbir yere çıkmaz.
  A4 Adı geçen `pass.*` anahtarları EN **ve** TR tablolarında VARDIR
     (lock-step; tek tarafta olan anahtar cihazın yarısında boş toast'tır).

KAPI B — ÇİFT STING YOK (tüm depo)
  Bir `.achievementUnlocked` post'u ile bir `SFXManager.`/`HapticManager.`
  çağrısı AYNI KAPSAMDA (aynı `{}` gövdesinin DOĞRUDAN metninde) duramaz.
  Ses otoritesi seremonidedir.

  ⚠ KAPSAM, SATIR DEĞİL — bu ayrım nöbetin kendisidir. `StreakHubView`
  seremoni yolunun OLMADIĞI `else` dalında bilerek lokal ses çalar; o ses
  post'la AYNI kapsamda değildir ve MEŞRUDUR. Satır-pencereli bir tarayıcı
  onu yanlışlıkla suçlardı ([[feedback_satir_referansi_curur]]).

═══ NASIL OKUR ══════════════════════════════════════════════════════════════
Kaynak önce MASKELENİR: yorum gövdeleri ve dize gövdeleri boşluğa çevrilir
(satır sayısı korunur). 🔴 BİR YORUM KODU TAKLİT EDEBİLİR — bu dosyanın
düzelttiği kusurları ANLATAN yorumlar `playEnhanced(.win …)` metnini birebir
taşıyor; ham gövdede arayan bir dedektör kendi düzeltmesini ihlal SANIRDI.

Çıpalar SEMBOLDÜR (`postClaimGuardToast` · `celebrate` · `claimed` ·
`granted` · `.achievementUnlocked` · `.showInAppToast` · `pass.none.*`),
satır numarası DEĞİL.

═══ KÖRLÜK ÖLÇÜMÜ (vakum koruması) ══════════════════════════════════════════
Nöbet ÖNCE KENDİ körlüğünü ölçer, sonra depoyu:
  · SENTETİK ÖZ-SINAV — uydurma iki Swift parçası üzerinde çalışır: biri
    sessiz dal + çift sting TAŞIR (yakalanmalı), biri TAŞIMAZ (temiz
    geçmeli). Dedektör sentetik girdide yanılırsa depo hakkındaki "ihlal
    yok" hükmü ÖLÇÜM DEĞİL KÖRLÜKTÜR → exit 1.
    ⚠ Çapa SENTETİKTİR, bugünün dosyasına değil: düzeltme geliştiğinde
    öz-sınav kırılmaz — yani bu kapı DÜZELTMEYİ CEZALANDIRMAZ.
  · TABANLAR EŞİTLİK DEĞİL, ZEMİNDİR (`>=`): post sayısı / taranan dosya /
    ayrıştırılan dal / okunan anahtar sayısı zeminin ALTINA düşerse keşif
    kırıktır ve "ihlal yok" bir yalandır.

Kullanım:  python3 tools/numbers/sezon_claim_sesi_guard.py [--liste]
Çıkış   :  ihlal ya da körlük varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SRC = IOS_KOK / "CryptoHighway"
VM = SRC / "ViewModel" / "HighwayPassViewModel.swift"
EN = SRC / "Localization" / "en.lproj" / "Localizable.strings"
TR = SRC / "Localization" / "tr.lproj" / "Localizable.strings"

# ── ZEMİNLER (eşitlik DEĞİL, alt sınır) ──────────────────────────────────────
# Bugün ölçülen: 9 post · 8 dosya. Zemin altına düşerse tarayıcı kördür.
POST_ZEMINI = 6
DOSYA_ZEMINI = 400
ANAHTAR_ZEMINI = 1500

SES_CAGRISI = re.compile(r"\b(?:SFXManager|HapticManager)\s*\.")
POST_ACHIEVEMENT = re.compile(r"name:\s*\.achievementUnlocked\b")
POST_TOAST = re.compile(r"name:\s*\.showInAppToast\b")
GOZLEMCI_TOAST = re.compile(r"(?:publisher\(for:|forName:)\s*\.showInAppToast\b")
GUARD_TOAST = re.compile(r"\bpostClaimGuardToast\s*\(")
KUTLAMA = re.compile(r"\bcelebrate\s*\(")
ANAHTAR_SATIRI = re.compile(r'^\s*"([^"]+)"\s*=')
# Toast metni olarak GEÇEN anahtarlar — `AppLocale.t("…")` içinden okunur.
T_CAGRISI = re.compile(r'AppLocale\.t\(\s*"([^"]+)"')


# ═════════════════════════════════════════════════════════════════════════════
# MASKELEME + KAPSAM ÇÖZÜMÜ
# ═════════════════════════════════════════════════════════════════════════════
def maskele(src: str) -> str:
    """Yorum ve dize GÖVDELERİNİ boşluğa çevirir; uzunluk ve satır korunur.

    Dize gövdeleri de maskelenir: `"{"` içeren bir literal süslü parantez
    dengesini kaydırır ve kapsam ağacını sessizce çürütür.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            j = src.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
            continue
        if c == "/" and i + 1 < n and src[i + 1] == "*":
            j = src.find("*/", i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        if c == '"':
            if src.startswith('"""', i):
                j = src.find('"""', i + 3)
                j = n if j < 0 else j + 3
                for k in range(i, j):
                    if out[k] != "\n":
                        out[k] = " "
                i = j
                continue
            out[i] = " "
            i += 1
            while i < n:
                if src[i] == "\\":
                    out[i] = " "
                    if i + 1 < n and src[i + 1] != "\n":
                        out[i + 1] = " "
                    i += 2
                    continue
                if src[i] == '"':
                    out[i] = " "
                    i += 1
                    break
                if src[i] != "\n":
                    out[i] = " "
                i += 1
            continue
        i += 1
    return "".join(out)


def yorum_maskele(src: str) -> str:
    """YALNIZ yorumları boşluğa çevirir; dize gövdeleri YERİNDE kalır.

    `maskele` dize gövdelerini de siler — kapsam ağacı için doğru, ama
    `AppLocale.t("pass.none.title")` içindeki ANAHTARI da yok eder. Anahtar
    okumak için bu ikinci maske gerekir. Yorumlar yine silinir: bu dosyanın
    yorumları `AppLocale.t("pass.err.title")` metnini birebir taşıyor ve ham
    gövdede arayan bir okuyucu YORUMDAKİ anahtarı KULLANILIYOR sanırdı.
    """
    out = list(src)
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            j = src.find("\n", i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = " "
            i = j
            continue
        if c == "/" and i + 1 < n and src[i + 1] == "*":
            j = src.find("*/", i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != "\n":
                    out[k] = " "
            i = j
            continue
        if c == '"':
            # Dizeyi ATLA (silme) — içindeki `//` yorum sanılmasın.
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == '"':
                    i += 1
                    break
                i += 1
            continue
        i += 1
    return "".join(out)


def esles(mask: str, acilis: int) -> int | None:
    """`acilis` konumundaki `{`in eşleşen `}` konumu."""
    derinlik = 0
    for i in range(acilis, len(mask)):
        if mask[i] == "{":
            derinlik += 1
        elif mask[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return None


def en_icteki_kapsam(mask: str, konum: int) -> tuple[int, int] | None:
    """Konumu saran EN İÇTEKİ `{…}` aralığı."""
    yigin: list[int] = []
    icten: tuple[int, int] | None = None
    for i, c in enumerate(mask):
        if c == "{":
            yigin.append(i)
        elif c == "}":
            if not yigin:
                continue
            bas = yigin.pop()
            if bas < konum < i and (icten is None or bas > icten[0]):
                icten = (bas, i)
    return icten


def dogrudan_metin(mask: str, bas: int, son: int) -> str:
    """Kapsamın DOĞRUDAN metni — iç içe `{…}` gövdeleri çıkarılmış.

    Bu fonksiyon KAPI B'nin kalbidir: `StreakHubView`in `else` dalındaki
    MEŞRU lokal sesi, post'un kapsamından bir SEVİYE aşağıdadır ve buradan
    çıkarılır. Satır penceresiyle çalışan bir sürüm onu suçlardı.
    """
    parcalar: list[str] = []
    i = bas + 1
    derinlik = 0
    kalem = i
    while i < son:
        c = mask[i]
        if c == "{":
            if derinlik == 0:
                parcalar.append(mask[kalem:i])
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                kalem = i + 1
        i += 1
    if derinlik == 0:
        parcalar.append(mask[kalem:son])
    return "\n".join(parcalar)


def fonksiyon_govdesi(mask: str, ad: str) -> tuple[int, int] | None:
    """`func <ad>(` gövdesinin (baş `{`, son `}`) aralığı — SEMBOLE çapalı."""
    m = re.search(r"\bfunc\s+" + re.escape(ad) + r"\s*\(", mask)
    if not m:
        return None
    i = m.end()
    paren = 1
    n = len(mask)
    while i < n and paren > 0:
        if mask[i] == "(":
            paren += 1
        elif mask[i] == ")":
            paren -= 1
        i += 1
    acilis = mask.find("{", i)
    if acilis < 0:
        return None
    son = esles(mask, acilis)
    return None if son is None else (acilis, son)


def if_govdesi(mask: str, if_konumu: int) -> tuple[str, int, int] | None:
    """`if` anahtarından (koşul, gövde_baş, gövde_son).

    Gövde açan `{`, paren/köşeli derinliği SIFIRKEN aranır — koşul içindeki
    kapanış closure'ları (`filter { … }`) gövdeyle karıştırılmaz.
    """
    i = if_konumu + 2
    n = len(mask)
    paren = 0
    while i < n:
        c = mask[i]
        if c in "([":
            paren += 1
        elif c in ")]":
            paren -= 1
        elif c == "{":
            son = esles(mask, i)
            if son is None:
                return None
            if paren == 0:
                return mask[if_konumu:i], i, son
            i = son
        i += 1
    return None


def else_govdesi(mask: str, if_govde_sonu: int) -> tuple[int, int] | None:
    """`if` gövdesinin `}`ından sonraki `else { … }` gövdesi (varsa)."""
    i = if_govde_sonu + 1
    n = len(mask)
    while i < n and mask[i] in " \t\r\n":
        i += 1
    if not mask.startswith("else", i):
        return None
    i += 4
    while i < n and mask[i] in " \t\r\n":
        i += 1
    if mask.startswith("if", i):
        parca = if_govdesi(mask, i)
        return None if parca is None else (parca[1], parca[2])
    if i < n and mask[i] == "{":
        son = esles(mask, i)
        return None if son is None else (i, son)
    return None


# ═════════════════════════════════════════════════════════════════════════════
# KAPI A — SESSİZ DAL YOK
# ═════════════════════════════════════════════════════════════════════════════
def kapi_a(mask: str) -> tuple[list[str], int]:
    """(ihlaller, ayrıştırılan_dal_sayısı)."""
    ihlaller: list[str] = []
    dal = 0

    for fn, sonuc_capasi in (("claim", "claimed"), ("claimAll", "granted")):
        aralik = fonksiyon_govdesi(mask, fn)
        if aralik is None:
            ihlaller.append(f"{fn}(): fonksiyon gövdesi ÇÖZÜLEMEDİ — çapa çürümüş.")
            continue
        govde = mask[aralik[0] : aralik[1] + 1]
        if not govde.strip("{} \n\t"):
            ihlaller.append(f"{fn}(): gövde BOŞ ayrıştırıldı — ölçüm değil körlük.")
            continue

        # A1 — `.failure` kolu konuşur mu.
        hata_kolu = re.search(r"if\s+case\s+\.failure", govde)
        if hata_kolu is None:
            ihlaller.append(f"{fn}(): `.failure` kolu YOK — ağ düşüşü sessiz.")
        else:
            parca = if_govdesi(govde, hata_kolu.start())
            if parca is None:
                ihlaller.append(f"{fn}(): `.failure` gövdesi çözülemedi.")
            else:
                dal += 1
                if not GUARD_TOAST.search(govde[parca[1] : parca[2] + 1]):
                    ihlaller.append(
                        f"{fn}(): `.failure` dalı `postClaimGuardToast`a VARMIYOR — "
                        "ağ düşüşünde oyuncu sıfır geri bildirim görür."
                    )

        # A2 — 200 dönen sonuç dalının `else`i konuşur mu.
        bulundu = False
        for m in re.finditer(r"\bif\b", govde):
            parca = if_govdesi(govde, m.start())
            if parca is None:
                continue
            kosul, g_bas, g_son = parca
            if sonuc_capasi not in kosul or "case" in kosul:
                continue
            if not KUTLAMA.search(govde[g_bas : g_son + 1]):
                continue  # sonuç dalı = kutlayan dal; başka `if`ler konumuz değil
            bulundu = True
            dal += 1
            e = else_govdesi(govde, g_son)
            if e is None:
                ihlaller.append(
                    f"{fn}(): `{sonuc_capasi}` dalının `else`i YOK — sunucu 200 + boş "
                    "sonuç döndüğünde (alreadyClaimed / tüm kalemler düştü) yüzey SESSİZ."
                )
            elif not GUARD_TOAST.search(govde[e[0] : e[1] + 1]):
                ihlaller.append(
                    f"{fn}(): `{sonuc_capasi}` dalının `else`i `postClaimGuardToast`a "
                    "VARMIYOR — boş 200 hâlâ sessiz."
                )
        if not bulundu:
            ihlaller.append(
                f"{fn}(): `{sonuc_capasi}` + `celebrate(` taşıyan sonuç dalı BULUNAMADI "
                "— ayrıştırıcı kör ya da akış değişmiş."
            )

    return ihlaller, dal


def kapi_a3(mask: str) -> list[str]:
    """`postClaimGuardToast` gerçekten bir KANALA çıkıyor mu, kanalın sahibi var mı."""
    ihlaller: list[str] = []
    aralik = fonksiyon_govdesi(mask, "postClaimGuardToast")
    if aralik is None:
        return ["postClaimGuardToast(): fonksiyon YOK — toast yolu tamamen kopmuş."]
    govde = mask[aralik[0] : aralik[1] + 1]
    if not POST_TOAST.search(govde):
        ihlaller.append(
            "postClaimGuardToast(): `.showInAppToast` post ETMİYOR — çağrı VAR ama "
            "mesaj hiçbir yere gitmiyor (var olmak anlamlı olmak değildir)."
        )
    gozlemci = 0
    for yol in sorted(SRC.rglob("*.swift")):
        s = yol.read_text(encoding="utf-8", errors="replace")
        if ".showInAppToast" not in s:
            continue
        if GOZLEMCI_TOAST.search(maskele(s)):
            gozlemci += 1
    if gozlemci == 0:
        ihlaller.append(
            "`.showInAppToast` kanalının GÖZLEMCİSİ YOK — post edilen toast hiçbir "
            "ekranda çizilmez; 'kapatıldı' sanılan dal hâlâ sessizdir."
        )
    return ihlaller


def kapi_a4(yorumsuz: str) -> tuple[list[str], int]:
    """Toast'ın adlandırdığı anahtarlar EN **ve** TR'de var mı (lock-step).

    Girdi `yorum_maskele` çıktısıdır: dizeler DURUR (anahtar orada), yorumlar
    GİTMİŞTİR (yorumdaki anahtar kullanım SAYILMAZ).
    """
    ihlaller: list[str] = []
    anahtarlar: dict[str, set[str]] = {}
    toplam = 0
    for etiket, yol in (("EN", EN), ("TR", TR)):
        if not yol.is_file():
            return [f"{etiket} tablosu YOK ({yol}) — parite ölçülemez."], 0
        kume = set()
        for satir in yol.read_text(encoding="utf-8", errors="replace").splitlines():
            m = ANAHTAR_SATIRI.match(satir)
            if m:
                kume.add(m.group(1))
        anahtarlar[etiket] = kume
        toplam += len(kume)

    # Dosyanın KENDİ kullandığı `pass.*` anahtarları — elle liste YOK.
    kullanilan = {k for k in T_CAGRISI.findall(yorumsuz) if k.startswith("pass.")}
    if not kullanilan:
        return ["VM hiç `pass.*` anahtarı kullanmıyor — okuma kırık."], toplam
    for k in sorted(kullanilan):
        eksik = [e for e in ("EN", "TR") if k not in anahtarlar[e]]
        if eksik:
            ihlaller.append(f'anahtar "{k}" {"/".join(eksik)} tablosunda YOK — lock-step kırık.')
    return ihlaller, toplam


# ═════════════════════════════════════════════════════════════════════════════
# KAPI B — ÇİFT STING YOK
# ═════════════════════════════════════════════════════════════════════════════
def kapi_b_bir_dosya(src: str, rel: str) -> tuple[list[str], int]:
    """(ihlaller, post_sayısı) — tek dosya."""
    ihlaller: list[str] = []
    mask = maskele(src)
    sayi = 0
    for mo in POST_ACHIEVEMENT.finditer(mask):
        sayi += 1
        kapsam = en_icteki_kapsam(mask, mo.start())
        satir = src.count("\n", 0, mo.start()) + 1
        if kapsam is None:
            ihlaller.append(f"{rel} (satır {satir}): post'u saran kapsam ÇÖZÜLEMEDİ.")
            continue
        d = dogrudan_metin(mask, kapsam[0], kapsam[1])
        m = SES_CAGRISI.search(d)
        if m:
            ihlaller.append(
                f"{rel} (satır {satir}): `.achievementUnlocked` post'u ile "
                f"`{m.group(0)}…` AYNI KAPSAMDA — ses otoritesi seremonidedir, çiftlenmez."
            )
    return ihlaller, sayi


def kapi_b() -> tuple[list[str], int, int]:
    """(ihlaller, post_sayısı, taranan_dosya)."""
    ihlaller: list[str] = []
    post = 0
    dosya = 0
    for yol in sorted(SRC.rglob("*.swift")):
        p = str(yol)
        if "/build/" in p or "/.build/" in p or "/DerivedData/" in p:
            continue
        dosya += 1
        src = yol.read_text(encoding="utf-8", errors="replace")
        if ".achievementUnlocked" not in src:
            continue
        i, s = kapi_b_bir_dosya(src, str(yol.relative_to(IOS_KOK)))
        ihlaller += i
        post += s
    return ihlaller, post, dosya


# ═════════════════════════════════════════════════════════════════════════════
# SENTETİK ÖZ-SINAV — kapı ÖNCE kendi körlüğünü ölçer
# ═════════════════════════════════════════════════════════════════════════════
KIRLI = """
final class Sahte {
    private static func postClaimGuardToast(title: String, message: String) {
        NotificationCenter.default.post(name: .showInAppToast, object: nil)
    }
    func claim(tier: Int) {
        yayin.sink { completion in
            if case .failure = completion {
                self.claimingKey = nil
            }
        } receiveValue: { response in
            if response.data.claimed {
                self.celebrate(title: "x")
            }
            self.fetch()
        }
    }
    func claimAll() {
        yayin.sink { completion in
            if case .failure = completion {
                Self.postClaimGuardToast(title: AppLocale.t("pass.err.title"), message: "m")
            }
        } receiveValue: { response in
            let granted = response.data.granted.filter { $0.claimed }
            if !granted.isEmpty {
                self.celebrate(title: "y")
            }
            self.fetch()
        }
    }
    private func celebrate(title: String) {
        SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)
        NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
    }
}
"""

TEMIZ = """
final class Sahte {
    private static func postClaimGuardToast(title: String, message: String) {
        NotificationCenter.default.post(name: .showInAppToast, object: nil)
    }
    func claim(tier: Int) {
        yayin.sink { completion in
            if case .failure = completion {
                Self.postClaimGuardToast(title: AppLocale.t("pass.err.title"), message: "m")
            }
        } receiveValue: { response in
            if response.data.claimed {
                self.celebrate(title: "x")
            } else {
                Self.postClaimGuardToast(title: AppLocale.t("pass.none.title"), message: "m")
            }
            self.fetch()
        }
    }
    func claimAll() {
        yayin.sink { completion in
            if case .failure = completion {
                Self.postClaimGuardToast(title: AppLocale.t("pass.err.title"), message: "m")
            }
        } receiveValue: { response in
            let granted = response.data.granted.filter { $0.claimed }
            if !granted.isEmpty {
                self.celebrate(title: "y")
            } else {
                Self.postClaimGuardToast(title: AppLocale.t("pass.none.title"), message: "m")
            }
            self.fetch()
        }
    }
    private func celebrate(title: String) {
        // Bu YORUM kodu taklit eder: SFXManager.shared.playEnhanced(ActionSound.win)
        NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
    }
}
"""


def oz_sinav() -> list[str]:
    """Dedektör SENTETİK girdide doğru davranmazsa depo hükmü geçersizdir.

    ⚠ Çapa sentetiktir — bugünün `HighwayPassViewModel`ine bağlı DEĞİL.
    Gerçek dosya ileride daha da iyileşse öz-sınav kırılmaz.
    """
    hatalar: list[str] = []

    k = maskele(KIRLI)
    a_ihlal, a_dal = kapi_a(k)
    b_ihlal, b_post = kapi_b_bir_dosya(KIRLI, "<sentetik-kirli>")
    if not any("claim():" in x and "else" in x for x in a_ihlal):
        hatalar.append("ÖZ-SINAV: kirli `claim` sessiz `else`i YAKALANMADI.")
    if not any("claimAll():" in x and "else" in x for x in a_ihlal):
        hatalar.append("ÖZ-SINAV: kirli `claimAll` sessiz `else`i YAKALANMADI.")
    if not any("`.failure`" in x for x in a_ihlal):
        hatalar.append("ÖZ-SINAV: kirli `.failure` sessizliği YAKALANMADI.")
    if a_dal < 3:
        hatalar.append(f"ÖZ-SINAV: kirli örnekte yalnız {a_dal} dal ayrıştırıldı (≥3 beklenir).")
    if not b_ihlal:
        hatalar.append("ÖZ-SINAV: kirli çift-sting YAKALANMADI — KAPI B kör.")
    if b_post != 1:
        hatalar.append(f"ÖZ-SINAV: kirli örnekte {b_post} post sayıldı (1 beklenir).")

    t = maskele(TEMIZ)
    a_ihlal2, a_dal2 = kapi_a(t)
    b_ihlal2, b_post2 = kapi_b_bir_dosya(TEMIZ, "<sentetik-temiz>")
    if a_ihlal2:
        hatalar.append(f"ÖZ-SINAV: temiz örnek KAPI A'da suçlandı → {a_ihlal2[0]}")
    if b_ihlal2:
        hatalar.append(f"ÖZ-SINAV: temiz örnek KAPI B'de suçlandı → {b_ihlal2[0]}")
    if b_post2 != 1:
        hatalar.append(f"ÖZ-SINAV: temiz örnekte {b_post2} post sayıldı (1 beklenir).")
    if a_dal2 < 4:
        hatalar.append(f"ÖZ-SINAV: temiz örnekte yalnız {a_dal2} dal ayrıştırıldı (≥4 beklenir).")

    # Yorumun kodu TAKLİT etmesi: temiz örnekteki yorum satırı `SFXManager…`
    # taşıyor. Maskeleme çalışmıyorsa yukarıdaki `b_ihlal2` dolu gelirdi —
    # ama maskeleme HİÇ çalışmasa bile bunu ayrıca doğrula.
    if "SFXManager" in maskele("// SFXManager.shared.play()"):
        hatalar.append("ÖZ-SINAV: maskeleme YORUMU temizlemiyor — yorum kodu taklit eder.")
    if "{" in maskele('let s = "{"'):
        hatalar.append("ÖZ-SINAV: maskeleme DİZE gövdesini temizlemiyor — kapsam ağacı çürür.")

    # İKİNCİ MASKE (anahtar okuma): dize DURUR, yorum GİDER.
    ym = yorum_maskele('AppLocale.t("pass.gercek") // AppLocale.t("pass.yorumda")')
    if "pass.gercek" not in ym:
        hatalar.append("ÖZ-SINAV: yorum_maskele DİZEYİ siliyor — anahtar okunamaz.")
    if "pass.yorumda" in ym:
        hatalar.append("ÖZ-SINAV: yorum_maskele YORUMU bırakıyor — yorumdaki anahtar kullanım SANILIR.")
    if "pass.icinde//" not in yorum_maskele('let u = "pass.icinde//degil"'):
        hatalar.append("ÖZ-SINAV: yorum_maskele dize içindeki `//`yi yorum sanıyor.")
    return hatalar


# ═════════════════════════════════════════════════════════════════════════════
def main() -> int:
    liste = "--liste" in sys.argv

    # ── VAKUM 0: kapı önce KENDİ körlüğünü ölçer (sentetik girdi).
    kor = oz_sinav()
    if kor:
        print("🔴 VAKUM: dedektör SENTETİK öz-sınavı geçemedi — 'ihlal yok' bir YALAN olurdu.")
        for h in kor:
            print(f"   ✕ {h}")
        return 1

    if not SRC.is_dir():
        print(f"🔴 VAKUM: kaynak ağacı yok — {SRC}")
        return 1
    if not VM.is_file():
        print(f"🔴 VAKUM: HighwayPassViewModel bulunamadı — {VM}")
        return 1
    ham = VM.read_text(encoding="utf-8", errors="replace")
    if len(ham.strip()) < 500:
        print("🔴 VAKUM: HighwayPassViewModel boş/kırpık okundu — ölçüm geçersiz.")
        return 1
    mask = maskele(ham)

    ihlaller: list[str] = []
    a_ihlal, a_dal = kapi_a(mask)
    ihlaller += a_ihlal
    ihlaller += kapi_a3(mask)
    a4_ihlal, anahtar_sayisi = kapi_a4(yorum_maskele(ham))
    ihlaller += a4_ihlal
    b_ihlal, post, dosya = kapi_b()
    ihlaller += b_ihlal

    # ── VAKUM 1..3: keşif gerçekten dolaştı mı (ZEMİN, eşitlik değil).
    if dosya < DOSYA_ZEMINI:
        print(f"🔴 VAKUM: yalnız {dosya} .swift tarandı (zemin {DOSYA_ZEMINI}).")
        return 1
    if post < POST_ZEMINI:
        print(f"🔴 VAKUM: yalnız {post} `.achievementUnlocked` post'u bulundu (zemin {POST_ZEMINI}).")
        print("   ✕ Az aday = az ihlal; bu temizlik DEĞİL, ölçüm kaybıdır.")
        return 1
    if a_dal < 4:
        print(f"🔴 VAKUM: yalnız {a_dal} claim dalı ayrıştırıldı (4 beklenir: 2 fn × [.failure + sonuç]).")
        return 1
    if anahtar_sayisi < ANAHTAR_ZEMINI:
        print(f"🔴 VAKUM: EN+TR toplam {anahtar_sayisi} anahtar okundu (zemin {ANAHTAR_ZEMINI}).")
        return 1

    if liste:
        print(f"── TARANAN: {dosya} .swift · {post} seremoni post'u · {a_dal} claim dalı · {anahtar_sayisi} anahtar")

    if ihlaller:
        print(f"🔴 SEZON CLAIM SESİ — {len(ihlaller)} İHLAL")
        for x in ihlaller:
            print(f"   ✕ {x}")
        return 1

    print(f"✅ SEZON CLAIM SESİ TEMİZ ({post} seremoni post'u · {a_dal} claim dalı · sessiz dal 0 · çift sting 0)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
