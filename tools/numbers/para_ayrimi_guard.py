#!/usr/bin/env python3
"""
PARA AYRIMI NÖBETİ — Gold ile $ karıştırılamaz (2026-08-23, GEREK-0870)

═══ ÇİVİLENEN YASA ══════════════════════════════════════════════════════════
`glossary_naming.md` → "## Para Birimleri":

    Gold = GOLD item (envanterdeki item quantity)
    $    = p1xBalance (Core/MemoryCore'daki ana bakiye)

İki AYRI ray. İhlali sessizdir ve şu şekilde görünür: *"Oyuncunun bakiyesi
yanlış para biriminden düşülür; para kaybolur veya çoğalır."*

═══ NEDEN BU NÖBET (kapı ölçüldü, YOKTU) ════════════════════════════════════
Diskteki 73 nöbetin hiçbiri `goldItem` / `p1xBalance` / `usdBalance` / `WalletCoin`
kelimesini ARAMIYORDU. En yakını `fact_balance.py` ama o BAŞKA bir şey ölçer:
"bakiye KISALTILMASIN". Bir bakiyenin kısaltılmamış olması, DOĞRU PARADAN
okunduğunu göstermez. Yasa beş yüzeyde yazılıydı, sıfır yerde ölçülüydü.

═══ 🔴 SUNUCU TARAFI BURADA ÖLÇÜLMEZ (ikiz nöbet yazılmadı) ═════════════════
Harcama/kredi tarafının kapısı ZATEN VAR ve sunucudadır:
  · `tests/faz0/economy.test.ts` — `deltaGold` GOLD `UserItem`ine düşer,
    `deltaP1x` `depositFunds/withDrawFunds`a (p1xBalance) gider.
  · `tests/user/identity-claim.test.ts` — isim bedeli `consumeUserItemByCode`
    ile GOLD'dan düşer, Gold sayacı 150→50 olarak ÖLÇÜLÜR.
Bu nöbet yalnız İSTEMCİ OKUMASINI alır: ekranda hangi etiketin altında hangi
kaynağın sayısı basılıyor. İkisi ayrı sorudur ve ayrı yerde durur
([[feedback-ikiz-ekran]]).

═══ ÜÇ SÖZLEŞME ═════════════════════════════════════════════════════════════
1. 🔴 ÇİFT YÖNLÜ ÇİP BAĞLAMASI. Depoda para okuması iki yapıcıdan geçer:
   `WalletCoin(coinName:coinValue:)` ve `HeaderCoin(label:value:)`.
     · etiket GOLD  ⟺ değer ifadesi `goldItem` okur
     · etiket P1X/$ ⟺ değer ifadesi `p1xBalance` / `usdBalance` okur
   ÇİFT YÖN şart: tek yön olsaydı etiketi `"GOLDD"` yapan bir mutasyon
   çipi kapsam dışına kaçırır ve nöbet YEŞİL kalırdı.
   Para etiketi taşıyıp İKİ kaynaktan da okumayan çip de ihlaldir: dolaylı
   bir değişken hangi paranın basıldığını gizler.
   ⚠ Para OLMAYAN etiket (`uPNL`) yargılanmaz ama SAYILIR ve basılır —
   sessizce atlanan hiçbir çip kalmasın.

2. 🔴 TAKMA AD KAPANI. `UserWallet.usdBalance` bir ALIAS'tır
   (`var usdBalance: String { p1xBalance }`) ve depoda 16 çağrı yeri "$"
   anlamında onu okuyor. Gövdesi bir gün başka bir alana bağlanırsa 16
   yüzey aynı anda ve sessizce para birimi değiştirir. Gövde `p1xBalance`
   OLMAK ZORUNDA.

3. 🔴 CÜZDANDA GOLD YOKTUR. Gold envanterdedir (`UserItem.availableQuantity`),
   cüzdanda değil. `UserWallet.swift` içinde adında "gold" geçen bir alan
   doğarsa iki ray birleşmeye başlamış demektir — kaynak tekilliği orada
   ölür, karışma ondan sonra kaçınılmazdır.

⚠ KAPSAM (aşırı iddia edilmez): bu kapı ETİKET↔KAYNAK bağlamasını ölçer.
Sayının DOĞRU olduğunu söylemez — onu sunucu testleri söyler.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
CUZDAN = KAYNAK / "Model" / "UserWallet.swift"

# Para çipi yapıcıları: (tip adı, etiket argümanı, değer argümanı)
CIPLER = (
    ("WalletCoin", "coinName", "coinValue"),
    ("HeaderCoin", "label", "value"),
)

GOLD_ETIKET = {"GOLD", "Gold"}
P1X_ETIKET = {"P1X", "$", "USD", "Balance"}

# K3 (2026-10-02): Gold TEK kaynaktan okunur — `goldBakiyesi`/`goldMetni`
# (`UserViewModel`, nöbet `gold_bakiye_bicimi_guard`); `goldItem` eski ad.
GOLD_KAYNAK = ("goldItem", "goldBakiyesi", "goldMetni")
P1X_KAYNAK = ("p1xBalance", "usdBalance")


def kodu_ayikla(src: str) -> str:
    """Yorumları söker; DİZELERE DOKUNMAZ.

    Bu nöbet etiketleri dize literalinden okuduğu için dizeler boşaltılamaz.
    Karşılığında yön çift tutuldu (sözleşme 1): bir mutasyon kaynağı dizeye
    saklasa bile ters yön onu yakalar.
    """
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def dengeli_cagri(kod: str, i: int) -> str | None:
    """`i` konumundaki `(`den dengeli kapanışına kadarki metin (parantezler dahil)."""
    if i >= len(kod) or kod[i] != "(":
        return None
    derinlik = 0
    dize = False
    kacis = False
    for j in range(i, len(kod)):
        c = kod[j]
        if dize:
            if kacis:
                kacis = False
            elif c == "\\":
                kacis = True
            elif c == '"':
                dize = False
            continue
        if c == '"':
            dize = True
        elif c in "([{":
            derinlik += 1
        elif c in ")]}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i : j + 1]
    return None


def dengeli_blok(kod: str, acilis: int) -> str | None:
    """`acilis` indisindeki `{`den süslü parantez dengesiyle blok okur.

    `dengeli_cagri`nın süslü-parantez kardeşi. Ayrı fonksiyon çünkü Swift'te
    closure gövdesi `{}`, yapıcı çağrısı `()` — ikisini tek fonksiyona
    sıkıştırmak, dize atlama mantığını iki ayrı bağlamda paylaştırırdı.
    Dize literalleri ATLANIR (`"}"` bir kapanış değildir).
    """
    if acilis < 0 or acilis >= len(kod) or kod[acilis] != "{":
        return None
    d = 0
    i, n = acilis, len(kod)
    while i < n:
        c = kod[i]
        if c == '"':
            i += 1
            while i < n and kod[i] != '"':
                i += 2 if kod[i] == "\\" else 1
        elif c == "{":
            d += 1
        elif c == "}":
            d -= 1
            if d == 0:
                return kod[acilis : i + 1]
        i += 1
    return None


def argumanlar(cagri: str) -> list[str]:
    """Dış parantezi soyup 0. derinlikteki virgüllerden böler."""
    ic = cagri[1:-1]
    parcalar: list[str] = []
    derinlik = 0
    dize = False
    kacis = False
    son = 0
    for j, c in enumerate(ic):
        if dize:
            if kacis:
                kacis = False
            elif c == "\\":
                kacis = True
            elif c == '"':
                dize = False
            continue
        if c == '"':
            dize = True
        elif c in "([{":
            derinlik += 1
        elif c in ")]}":
            derinlik -= 1
        elif c == "," and derinlik == 0:
            parcalar.append(ic[son:j])
            son = j + 1
    parcalar.append(ic[son:])
    return [p.strip() for p in parcalar if p.strip()]


def etiketli(args: list[str], ad: str) -> str | None:
    for a in args:
        m = re.match(rf"^{re.escape(ad)}\s*:\s*(.+)$", a, re.S)
        if m:
            return m.group(1).strip()
    return None


def dize_literali(ifade: str) -> str | None:
    """`"GOLD"` → GOLD. İnterpolasyon/dinamik ifade → None.
    dalga-8 (2026-10-03, h.34): `P1XSymbol.isaret` sabiti `"$"`tır (tek
    yerde tanımlı, `P1XSymbol.swift`); etiket olarak `"$"` okunur."""
    if ifade.strip() == "P1XSymbol.isaret":
        return "$"
    m = re.fullmatch(r'"([^"\\]*)"', ifade.strip())
    return m.group(1) if m else None


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def okur(ifade: str, kaynaklar: tuple[str, ...]) -> bool:
    return any(k in ifade for k in kaynaklar)


def main() -> int:
    # ══ VAKUM 0 — ARAÇLAR GERÇEKTEN ÇALIŞIYOR MU ═══════════════════════════
    # Bir nöbetin İLK testi kendi körlüğüdür.
    if kodu_ayikla('// WalletCoin(coinName: "GOLD", coinValue: x)').strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    if kodu_ayikla('let a = "// değil"').strip() != 'let a = "// değil"':
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı dize içindeki `//`yi kesti.")
        return 1
    ornek = 'X(a: f(1, 2), b: "s,t")'
    c = dengeli_cagri(ornek, ornek.index("("))
    if c != '(a: f(1, 2), b: "s,t")':
        print(f"🔴 DEDEKTÖR KÖR: dengeli çağrı bulucu bozuk → {c!r}")
        return 1
    if argumanlar(c) != ["a: f(1, 2)", 'b: "s,t"']:
        print("🔴 DEDEKTÖR KÖR: argüman ayırıcı iç virgülleri ayıramıyor.")
        return 1
    if dize_literali('"GOLD"') != "GOLD" or dize_literali('"\\(x)"') is not None:
        print("🔴 DEDEKTÖR KÖR: dize literali okuyucu bozuk.")
        return 1

    if not KAYNAK.is_dir():
        print(f"🔴 ÖLÇÜLEMEDİ: {KAYNAK} yok.")
        return 1

    dosyalar = swift_dosyalari()
    if len(dosyalar) < 50:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası tarandı — kök yanlış.")
        return 1

    ihlaller: list[str] = []
    bulunan: dict[str, int] = {tip: 0 for tip, _, _ in CIPLER}
    yargilanan: list[tuple[str, str, str]] = []  # (dosya, etiket, taraf)
    kapsam_disi: list[tuple[str, str]] = []

    for yol in dosyalar:
        kod = kodu_ayikla(yol.read_text(encoding="utf-8"))
        rel = str(yol.relative_to(IOS_KOK))
        for tip, etiket_adi, deger_adi in CIPLER:
            # Yapıcı çağrısı: `Tip(` — TANIMI (`struct Tip {`) eşleşmez.
            for m in re.finditer(rf"\b{tip}\s*\(", kod):
                acilis = kod.index("(", m.start())
                cagri = dengeli_cagri(kod, acilis)
                if cagri is None:
                    ihlaller.append(f"{rel} · `{tip}(` dengeli kapanmıyor — kaynak bozuk.")
                    continue
                bulunan[tip] += 1
                args = argumanlar(cagri)
                ham_etiket = etiketli(args, etiket_adi)
                deger = etiketli(args, deger_adi)
                if ham_etiket is None or deger is None:
                    ihlaller.append(
                        f"{rel} · `{tip}` çağrısında `{etiket_adi}:`/`{deger_adi}:` yok — "
                        "yapıcı imzası değişmiş; nöbet güncellenmeden bu çip ÖLÇÜLEMEZ."
                    )
                    continue

                etiket = dize_literali(ham_etiket)
                gold_okur = okur(deger, GOLD_KAYNAK)
                p1x_okur = okur(deger, P1X_KAYNAK)

                if etiket is None:
                    # Dinamik etiket + para kaynağı = ölçülemez para okuması.
                    if gold_okur or p1x_okur:
                        ihlaller.append(
                            f"{rel} · `{tip}` etiketi DİZE LİTERALİ DEĞİL ({ham_etiket[:40]}…) "
                            "ama değer bir para kaynağı okuyor. Hangi paranın basıldığı "
                            "çalışma anına bırakılamaz."
                        )
                    else:
                        kapsam_disi.append((rel, ham_etiket[:24]))
                    continue

                gold_etiket = etiket in GOLD_ETIKET
                p1x_etiket = etiket in P1X_ETIKET

                # ── İLERİ YÖN: etiket para diyorsa kaynak doğru olmalı.
                if gold_etiket:
                    yargilanan.append((rel, etiket, "GOLD"))
                    if p1x_okur:
                        ihlaller.append(
                            f"{rel} · `{tip}(\"{etiket}\")` çipi P1X kaynağı okuyor "
                            f"({deger[:60]}). GOLD envanterdedir; bu çip yanlış paranın "
                            "sayısını GOLD etiketiyle basıyor."
                        )
                    elif not gold_okur:
                        ihlaller.append(
                            f"{rel} · `{tip}(\"{etiket}\")` çipi `goldItem` OKUMUYOR "
                            f"({deger[:60]}). Dolaylı bir değişken hangi paranın "
                            "basıldığını gizler."
                        )
                elif p1x_etiket:
                    yargilanan.append((rel, etiket, "P1X"))
                    if gold_okur:
                        ihlaller.append(
                            f"{rel} · `{tip}(\"{etiket}\")` çipi `goldItem` okuyor "
                            f"({deger[:60]}). $ = p1xBalance; envanter sayısı $ "
                            "etiketiyle basılamaz."
                        )
                    elif not p1x_okur:
                        ihlaller.append(
                            f"{rel} · `{tip}(\"{etiket}\")` çipi `p1xBalance`/`usdBalance` "
                            f"OKUMUYOR ({deger[:60]})."
                        )
                else:
                    # ── TERS YÖN: etiket para demiyor ama kaynak para OKUYOR.
                    # Bu dal olmasaydı etiketi `"GOLDD"` yapan bir mutasyon
                    # çipi kapsam dışına kaçırır ve nöbet yeşil kalırdı.
                    if gold_okur:
                        ihlaller.append(
                            f'{rel} · `{tip}("{etiket}")` etiketi GOLD DEĞİL ama `goldItem` '
                            "okuyor. Gold sayısı Gold etiketiyle basılır."
                        )
                    elif p1x_okur:
                        ihlaller.append(
                            f'{rel} · `{tip}("{etiket}")` etiketi P1X/$ DEĞİL ama '
                            "`p1xBalance`/`usdBalance` okuyor."
                        )
                    else:
                        kapsam_disi.append((rel, etiket))

    # ══ SÖZLEŞME 4 — DÜZ `Text` PARA YÜZEYLERİ ═════════════════════════════
    #
    # 🔴 SAHTE YEŞİL KAPATILDI (hasım doğrulama, 2026-08-23). Bu nöbetin
    # docstring'i *"depoda para okuması İKİ yapıcıdan geçer"* diye bir TEKEL
    # ilan ediyordu. YANLIŞTI: `Components/Profile/ProfileItem.swift`
    # `walletSection` ÜÇÜNCÜ bir para yüzeyi ve iki parayı da düz `Text` ile
    # basıyor. Doğrulayıcı iki kaynağı takas etti — kapının çivilediği ihlalin
    # ta kendisi — ve nöbet YEŞİL kaldı. *Kapının tüm sözleşmesi var olmayan
    # bir tekelin üstüne kurulmuştu.*
    #
    # YÖNTEM: bir para ETİKETİ (`Text("GOLD")` / `Text("Balance")` / `Text("P1X")`)
    # bulunduğunda, ondan SONRAKİ İLK para kaynağı okuması eşleştirilir. Dar
    # pencere bilinçli: `walletSection` gibi iki parayı ALT ALTA basan
    # yüzeylerde "aynı dosyada ikisi de var" testi hiçbir şey ölçmezdi.
    DUZ_ETIKET = {
        "GOLD": "GOLD",
        "Balance": "P1X",   # Cüzdan başlığı — `p1xBalance` okumalı
        "P1X": "P1X",
    }
    duz_yargilanan = 0
    for yol in dosyalar:
        kod = kodu_ayikla(yol.read_text(encoding="utf-8"))
        rel = str(yol.relative_to(IOS_KOK))
        for m in re.finditer(r'\bText\(\s*"([^"\\]+)"\s*\)', kod):
            etiket = m.group(1)
            if etiket not in DUZ_ETIKET:
                continue
            beklenen = DUZ_ETIKET[etiket]
            pencere = kod[m.end() : m.end() + 700]
            g = re.search("|".join(re.escape(k) for k in GOLD_KAYNAK), pencere)
            p = re.search("|".join(re.escape(k) for k in P1X_KAYNAK), pencere)
            if g is None and p is None:
                continue                       # para okuması yok — etiket başka iş
            # SONRAKİ İLK okuma hangisi?
            ilk = "GOLD" if (g and (p is None or g.start() < p.start())) else "P1X"
            duz_yargilanan += 1
            if ilk != beklenen:
                ihlaller.append(
                    f'{rel} · düz `Text("{etiket}")` etiketinin altındaki İLK para '
                    f"okuması {ilk} kaynağı — beklenen {beklenen}. Etiket bir parayı "
                    "söylüyor, sayı başkasını basıyor."
                )

    # ══ SÖZLEŞME 5 — BAKİYE OKUMASI SATIN-ALMA BUTONU OLAMAZ (GEREK-0872) ══
    #
    # `anayasa.json` GEREK-0872: *"Bakiye okuması satın-alma butonuna
    # dönüşemez; GOLD çipine dokunmak `pushPurchase` değil `showCurrencyPrimer`
    # açmalı."* İhlali: *"Oyuncu bakiyesine bakmak isterken mağazaya atılır;
    # satış baskısı olarak okur."*
    #
    # Kusur ASIL yerinde (`ScoreHeading`) 2026-08-13'te kapatılmıştı, ama
    # `HeaderGoldCoin` 2026-08-22'de ölü koddan canlandırılırken tap'i
    # `pushPurchase` olarak bırakıldı — kapatılan kusur İKİZİNDE geri doğdu
    # ([[feedback-ikiz-ekran]]). 2026-08-23'te düzeltildi; bu sözleşme onu
    # çiviler.
    #
    # ⚠ Kapı mağazayı YASAKLAMAZ: primer'in kendisi Gold'a giden birincil kapıyı
    # taşır. Yasaklanan şey, bakiyeye dokunmanın DOĞRUDAN mağaza açması.
    # ⚠ ÇAPA STRUCT GÖVDESİDİR, "tap'ten önceki N karakter" DEĞİL.
    # İlk yazımda pencere geriye bakıyordu ve mutasyon KAÇTI: `HeaderGoldCoin`de
    # para okuması (`goldItem`) tap'ten SONRA, `onAppear` içinde geçiyor. Geriye
    # bakan bir pencere onu göremez. Kapsam yapısal olmalı — bir yüzeyin "para
    # çipi olması" o yüzeyin GÖVDESİNDEN okunur, tap'in komşuluğundan değil.
    PARA_CIP_ISARETI = ("goldItem", "goldBakiyesi", "goldMetni", "p1xBalance", "usdBalance")
    for yol in dosyalar:
        kod = kodu_ayikla(yol.read_text(encoding="utf-8"))
        rel = str(yol.relative_to(IOS_KOK))
        for sm in re.finditer(r"\bstruct\s+(\w+)\s*:\s*View\s*\{", kod):
            gov = dengeli_blok(kod, kod.index("{", sm.end() - 1))
            if gov is None:
                continue
            if not any(s in gov for s in PARA_CIP_ISARETI):
                continue                       # para yüzeyi değil
            for m in re.finditer(r"\.onTapGesture\s*\{", gov):
                tap = dengeli_blok(gov, gov.index("{", m.start()))
                if tap is None or "pushPurchase" not in tap:
                    continue
                satir = kod[: sm.start()].count("\n") + 1 + gov[: m.start()].count("\n")
                ihlaller.append(
                    f"{rel}:~{satir} · `{sm.group(1)}` bir PARA yüzeyi ve "
                    "`onTapGesture`ı doğrudan `pushPurchase` çağırıyor — bakiye "
                    "okuması satın-alma butonuna dönüşmüş (GEREK-0872). "
                    "Emsal: `ScoreHeading` → `showCurrencyPrimer` + `CurrencyPrimerSheet`."
                )

    # ══ VAKUM 4 — DÜZ `Text` TARAMASI YOLA ÇIKTI MI ════════════════════════
    # `ProfileItem.walletSection` bilinen tanıktır: iki para etiketi de düz
    # `Text` ile basılıyor. Sıfır yargılama, deseni kaybettiğimiz anlamına
    # gelir ve tam da bu turda kapatılan sahte-yeşile geri döneriz.
    if duz_yargilanan < 2:
        print(f"🔴 VAKUM: düz `Text` para etiketi taraması yalnız {duz_yargilanan} kez")
        print("   yargıladı (beklenen ≥2 — `ProfileItem.walletSection` bilinen tanık).")
        print("   Desen kaybolduysa bu sözleşme hiçbir şey ölçmüyor.")
        return 1

    # ══ VAKUM 5 — SÜSLÜ PARANTEZ OKUYUCU ÇALIŞIYOR MU ══════════════════════
    _t = 'a { b { "}" } c }'
    if dengeli_blok(_t, _t.index("{")) != '{ b { "}" } c }':
        print("🔴 DEDEKTÖR KÖR: süslü parantez okuyucu dize içindeki `}`yi kapanış saydı.")
        return 1

    # ══ VAKUM 1 — HER İKİ YAPICI DA BULUNMALI ══════════════════════════════
    # Biri yeniden adlandırılırsa tarama sessizce yarıya iner.
    for tip in bulunan:
        if bulunan[tip] == 0:
            print(f"🔴 VAKUM: `{tip}(` çağrısı HİÇ bulunamadı — yapıcı yeniden")
            print("   adlandırıldıysa bu kapı artık hiçbir şey ölçmüyor.")
            return 1

    # ══ VAKUM 2 — HER İKİ PARA DA YARGILANMALI ═════════════════════════════
    taraflar = {t for _, _, t in yargilanan}
    if taraflar != {"GOLD", "P1X"}:
        print(f"🔴 VAKUM: yargılanan taraflar {sorted(taraflar) or '[]'} — iki paranın")
        print("   ikisi de çipte görünmüyor. Tarama yola çıkmamış olabilir.")
        return 1

    # ══ VAKUM 3 — TAKMA AD KAPANI ÖLÇÜLEBİLİR Mİ ═══════════════════════════
    if not CUZDAN.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {CUZDAN} yok.")
        return 1
    cuzdan_kod = kodu_ayikla(CUZDAN.read_text(encoding="utf-8"))
    alias = re.findall(r"var\s+usdBalance\s*:\s*String\s*\{([^}]*)\}", cuzdan_kod)
    if not alias:
        print("🔴 VAKUM: `usdBalance` alias'ı UserWallet.swift'te bulunamadı —")
        print("   sözleşme 2 konusuz kaldı (kaldırıldıysa nöbet güncellenmeli).")
        return 1
    for i, govde in enumerate(alias):
        if govde.strip() != "p1xBalance":
            ihlaller.append(
                f"UserWallet.swift · `usdBalance` alias #{i + 1} gövdesi `p1xBalance` "
                f"DEĞİL (`{govde.strip()[:40]}`). Depoda 16 yüzey bu alias'ı \"$\" "
                "anlamında okuyor; gövde kayarsa hepsi aynı anda para değiştirir."
            )

    # ══ SÖZLEŞME 3 — CÜZDANDA GOLD ALANI YOK ═══════════════════════════════
    for m in re.finditer(r"(?:let|var)\s+(\w*[Gg]old\w*)\s*:", cuzdan_kod):
        ihlaller.append(
            f"UserWallet.swift · `{m.group(1)}` alanı doğmuş. Gold ENVANTERDEDİR "
            "(`UserItem.availableQuantity`), cüzdanda değil — iki ray birleşiyor."
        )

    if ihlaller:
        print(f"🔴 PARA AYRIMI İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ PARA AYRIMI TEMİZ")
    for rel, etiket, taraf in sorted(yargilanan):
        print(f"   · {taraf:<4} \"{etiket}\" → {rel}")
    print(f"   · çip yapıcıları: " + " · ".join(f"{t}×{n}" for t, n in bulunan.items()))
    if kapsam_disi:
        print(f"   ⓘ para ETİKETİ olmayan çip (yargılanmadı): {len(kapsam_disi)} → "
              + ", ".join(f"{e}" for _, e in kapsam_disi))
    print(f"   · `usdBalance` alias'ı ×{len(alias)} — gövdesi `p1xBalance`")
    print("   ⚠ KAPSAM: ETİKET↔KAYNAK bağlaması. Sayının DOĞRU olduğunu söylemez;")
    print("     harcama/kredi ayrımı sunucudadır (tests/faz0/economy.test.ts).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
