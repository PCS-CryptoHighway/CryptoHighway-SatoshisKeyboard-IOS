"""
ÖLÜ DOKUNMA ALANI NÖBETİ (2026-09-25, M1-C · orkestra: rol kuralı)

Bulgu (ölçüldü, simülatörde dokunuş): Ayarlar'ın `SettingsSectionRow`u
yalnız YAZIYA dokununca açılıyordu; satırın ortası (Spacer) ölüydü.
SwiftUI'da `Spacer` ve saydam boşluk isabet almaz; özel/sade düğme stilinde
etiket yalnız çizdiği piksellerde dokunulur. Düzeltme görünümü değiştirmez:
etiketin şekli `.contentShape(Rectangle())` ile tam çerçeve yapılır.

Kalıp (kesin tanım, iki aile):
  K1 · `Button` / `NavigationLink` ETİKETİ içinde `Spacer(` var ve ne
       etikette ne düğmenin zincirinde `contentShape` var.
  K2 · `.onTapGesture` alan ifade (HStack/VStack… + zinciri) içinde
       `Spacer(` var ve `contentShape` yok.
Etiketin/alıcının DIŞ ifadesinde DOLGULU `.background` (ya da `.cardStyle`)
varsa boşluk dolguya düşer ve isabet alır → ölü DEĞİL, sayılmaz. Düğmenin
DIŞINDAKİ arka plan sayılmaz: isabet yine etikete gitmez.
İlk tarama (2026-09-25): 53 aday → 31 dolgulu (ölü değil) → 8 ölü düğme
düzeltildi (Settings 2 · AccountInfo · Inventory · Wallet · CharacterHero ·
TerminalCashCardInfo · LFASelectionCard) + 2 tam ekran jest izinli.

⚠ KAPSAM: statik okuma. `List`/`Form` satırındaki varsayılan düğme tam satır
  dokunulur; öyle bir yer çıkarsa İZİN listesine gerekçesiyle yazılır.
  Kalıp geri gelirse nöbet KIRMIZI yanar. `--liste` bütün isabetleri basar.
⚠ ÖLÇÜLMEYEN: etiketi AYRI bir View yapısı olan düğme (`label: { Satir() }`,
  `Spacer` o yapının gövdesinde) ve `.frame(maxWidth: .infinity)` ile
  genişleyen saydam etiket bu nöbetin kalıbı DEĞİL — bakılmadı.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

KAYNAK = KOK / "CryptoHighway"
ADAY = 0

# dosya#satırdaki-ilk-imza → gerekçe. Boş doğar; eklenen her satır gerekçeli.
IZIN: dict[str, str] = {
    # Klavye kapatma jesti tam ekran ZStack'te; çocuk `ThresholdBackdrop`un
    # tam ekran `Color.colorTabBar` katmanı DOKUNULABİLİR (CreateAccount'taki
    # sözleşme yorumu, `zincir_atmosferi_guard`) — boşluk ölü değil.
    "CryptoHighway/View/Auth/CreateAccount/CreateAccount.swift#ZStack {":
        "tam ekran renk katmanı çocukta",
    "CryptoHighway/View/Auth/ForgotPassword/ResetPassword.swift#ZStack(alignment: .top) {":
        "tam ekran renk katmanı çocukta",
}

ACAN = {"(": ")", "{": "}", "[": "]"}
KAPAYAN = {v: k for k, v in ACAN.items()}


def dize_maskele(kod: str) -> str:
    """Dize içeriğini boşlukla değiştir (uzunluk + satır korunur)."""
    out, dize, kacis = [], False, False
    for c in kod:
        if dize:
            if kacis:
                kacis = False
                out.append(" " if c != "\n" else c)
            elif c == "\\":
                kacis = True
                out.append(" ")
            elif c == '"':
                dize = False
                out.append(c)
            else:
                out.append(" " if c != "\n" else c)
        else:
            if c == '"':
                dize = True
            out.append(c)
    return "".join(out)


def esini_bul(kod: str, i: int) -> int:
    """`kod[i]` açan parantezse eşinin indeksini döndür (yoksa -1)."""
    derin = []
    for j in range(i, len(kod)):
        c = kod[j]
        if c in ACAN:
            derin.append(ACAN[c])
        elif c in KAPAYAN:
            if not derin or derin.pop() != c:
                return -1
            if not derin:
                return j
    return -1


def geri_esini_bul(kod: str, j: int) -> int:
    derin = []
    for i in range(j, -1, -1):
        c = kod[i]
        if c in KAPAYAN:
            derin.append(KAPAYAN[c])
        elif c in ACAN:
            if not derin or derin.pop() != c:
                return -1
            if not derin:
                return i
    return -1


def bosluk_atla(kod: str, i: int) -> int:
    while i < len(kod) and kod[i] in " \t\n\r":
        i += 1
    return i


def zincir(kod: str, i: int) -> tuple[str, int]:
    """`i`den başlayan `.mod(...)` / `.mod { }` zincirini oku."""
    bas = i
    while True:
        k = bosluk_atla(kod, i)
        m = re.match(r"\.[A-Za-z_][A-Za-z0-9_]*", kod[k:])
        if not m:
            return kod[bas:i], i
        k += m.end()
        if kod[k:k + 1] == "(":
            e = esini_bul(kod, k)
            if e < 0:
                return kod[bas:i], i
            k = e + 1
        k2 = bosluk_atla(kod, k)
        if kod[k2:k2 + 1] == "{" and "\n" not in kod[k:k2]:
            e = esini_bul(kod, k2)
            if e < 0:
                return kod[bas:i], i
            k = e + 1
        i = k


ETIKET_RE = re.compile(r"(?<![A-Za-z0-9_.])(Button|NavigationLink)\s*(\(|\{)")


def dugme_etiketleri(kod: str):
    """(başlangıç, etiket metni, zincir metni) üret."""
    for m in ETIKET_RE.finditer(kod):
        ad = m.group(1)
        p = m.end() - 1
        args = ""
        if kod[p] == "(":
            e = esini_bul(kod, p)
            if e < 0:
                continue
            args = kod[p:e + 1]
            son = e + 1
            k = bosluk_atla(kod, son)
            ilk = None
            if kod[k:k + 1] == "{":
                ek = esini_bul(kod, k)
                if ek < 0:
                    continue
                ilk = (k, ek)
                son = ek + 1
        else:
            ek = esini_bul(kod, p)
            if ek < 0:
                continue
            ilk = (p, ek)
            son = ek + 1
        # `label:` ikinci kapanış?
        k = bosluk_atla(kod, son)
        etiket = None
        lm = re.match(r"label\s*:\s*\{", kod[k:])
        if lm:
            lk = k + lm.end() - 1
            le = esini_bul(kod, lk)
            if le < 0:
                continue
            etiket = kod[lk:le + 1]
            son = le + 1
        elif "label:" in args:
            li = args.index("label:")
            lk = args.find("{", li)
            if lk >= 0:
                le = esini_bul(args, lk)
                etiket = args[lk:le + 1] if le > 0 else None
        elif ilk is not None:
            # Button(action:) { etiket } · NavigationLink(destination:/value:) { etiket }
            if (ad == "Button" and "action:" in args) or (ad == "NavigationLink" and args):
                etiket = kod[ilk[0]:ilk[1] + 1]
        if etiket is None:
            continue
        zm, _ = zincir(kod, son)
        yield m.start(), etiket, zm


def dokunus_alicilari(kod: str):
    """`.onTapGesture` alan ifade + sonraki zincir."""
    for m in re.finditer(r"\.onTapGesture\b", kod):
        i = m.start() - 1
        while True:
            while i >= 0 and kod[i] in " \t\n\r":
                i -= 1
            while i >= 0 and kod[i] in ")}]":
                a = geri_esini_bul(kod, i)
                if a < 0:
                    i = -1
                    break
                i = a - 1
                while i >= 0 and kod[i] in " \t\n\r":
                    i -= 1
            j = i
            while j >= 0 and (kod[j].isalnum() or kod[j] == "_"):
                j -= 1
            if j == i:
                break
            k = j
            while k >= 0 and kod[k] in " \t\n\r":
                k -= 1
            if k >= 0 and kod[k] == ".":
                i = k - 1
                continue
            i = j
            break
        bas = i + 1
        alici = kod[bas:m.start()]
        # onTapGesture'ın kendi argümanları + sonrası
        zm, _ = zincir(kod, m.start())
        yield bas, alici, zm


def ust_zincir(govde: str) -> str:
    """Gövdenin (etiket `{…}` ya da alıcı ifade) DIŞ ifadesinin zinciri."""
    ic = govde[1:-1] if govde.startswith("{") and govde.endswith("}") else govde
    i = bosluk_atla(ic, 0)
    m = re.match(r"[A-Za-z_][A-Za-z0-9_.]*", ic[i:])
    if not m:
        return ""
    i += m.end()
    while True:
        k = bosluk_atla(ic, i)
        if ic[k:k + 1] in ("(", "{") and (ic[k] == "(" or "\n" not in ic[i:k]):
            e = esini_bul(ic, k)
            if e < 0:
                return ""
            i = e + 1
            continue
        break
    return zincir(ic, i)[0]


def dolgu_kaplar(zm: str) -> bool:
    """Dış zincirde DOLGULU bir `.background` var mı (saydam alan isabet alır)?
    Yalnız çizgi (`stroke`) ya da `.clear` dolgu sayılmaz; `.cardStyle(`
    (Color.swift: `RoundedRectangle.fill(kartZemini)`) dolgudur. Karar
    DOLGUNUN kendisinden okunur: çizgi renginde `.clear` dolguyu bozmaz,
    `seçiliyse renk : .clear` dolgusu bozar (seçili değilken ölü)."""
    if re.search(r"\.cardStyle\s*\(", zm):
        return True
    saydam = re.compile(r"\.clear\b|\.opacity\(\s*0\s*\)")
    for m in re.finditer(r"\.background\s*(\(|\{)", zm):
        e = esini_bul(zm, m.end() - 1)
        arg = zm[m.end() - 1:e + 1] if e > 0 else ""
        dolgular = []
        for f in re.finditer(r"\.fill\s*\(", arg):
            fe = esini_bul(arg, f.end() - 1)
            dolgular.append(arg[f.end():fe] if fe > 0 else "")
        if dolgular:
            if not any(saydam.search(d) for d in dolgular):
                return True
            continue
        if re.search(r"\.stroke(Border)?\(", arg):
            continue
        if saydam.search(arg):
            continue
        return True
    return False


# VAKUM ALT SINIRI: 2026-09-25'te Spacer taşıyan 79 aday (contentShape'liler dahil)
# ölçüldü. Aday sayısı bunun çok altına düşerse tarayıcı ya da ağaç kırılmıştır
# — "temiz" demek yerine ÖLÇÜLEMEDİ der.
ADAY_ALT_SINIR = 30


def tara():
    global ADAY
    ADAY = 0
    isabet = []
    for yol in sorted(KAYNAK.rglob("*.swift")):
        ham = yol.read_text(encoding="utf-8")
        kod = dize_maskele(yorumsuz(ham))
        rel = yol.relative_to(KOK).as_posix()
        for aile, gen in (("K1", dugme_etiketleri(kod)), ("K2", dokunus_alicilari(kod))):
            for bas, govde, zm in gen:
                if "Spacer(" not in govde:
                    continue
                ADAY += 1
                if "contentShape" in govde or "contentShape" in zm:
                    continue
                if dolgu_kaplar(ust_zincir(govde)):
                    continue
                satir = kod.count("\n", 0, bas) + 1
                imza = kod[bas:bas + 60].split("\n")[0].strip()
                isabet.append((aile, rel, satir, imza))
    return isabet


def main() -> int:
    liste = "--liste" in sys.argv
    isabet = tara()
    if ADAY < ADAY_ALT_SINIR:
        print(f"🔴 ÖLÜ DOKUNMA ALANI ÖLÇÜLEMEDİ: Spacer taşıyan aday {ADAY} < {ADAY_ALT_SINIR} "
              "(ağaç ya da tarayıcı kırık — 'temiz' denemez)")
        return 1
    kalan = [h for h in isabet if f"{h[1]}#{h[3]}" not in IZIN]
    if liste:
        for aile, rel, satir, imza in isabet:
            print(f"{aile}  {rel}:{satir}  {imza}")
        print(f"— {len(isabet)} isabet ({sum(1 for h in isabet if h[0]=='K1')} düğme · "
              f"{sum(1 for h in isabet if h[0]=='K2')} onTapGesture)")
    if kalan:
        print(f"🔴 ÖLÜ DOKUNMA ALANI: {len(kalan)} yer — etikette Spacer var, contentShape yok "
              "(satırın boş kısmı dokunuş almaz):")
        for aile, rel, satir, imza in kalan[:25]:
            print(f"   ✕ {aile} {rel}:{satir}  {imza}")
        print("   Düzeltme: etiketin dış kabına `.contentShape(Rectangle())` (görünüm 0).")
        return 1
    print(f"✅ ÖLÜ DOKUNMA ALANI: Spacer taşıyan her düğme etiketi ve onTapGesture alıcısı "
          f"tam çerçeve dokunulur ({ADAY} aday · izinli {len(IZIN)})")
    return 0


sys.exit(main())
