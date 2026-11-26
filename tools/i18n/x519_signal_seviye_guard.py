"""
`x519_signal_seviye_guard` — Signal seviye çipinin adı katalogdan, dört seviyenin dördü eşli (sk-orkestra #519 · #525).

Kök (#519): `SignalStreakBar.levelName` «Bronze / Silver / Gold» sabit İngilizce literal taşıyordu; hiçbir katalogda
yoktu. Kök (#525): sunucu `computeLevel` 1…4 üretir (`mission.progress.service.ts` `if (paidTier === 4) return 4;`
= Ultimate), iOS'ta `default` dalı seviye 4'ü «Bronze» + bronz renge düşürüyordu. Çözüm: dört yeni anahtar
`signal.level.name.1…4` (KARAR 121 a emsali: kademe adı özel ad, TR = EN; `arena.league.iron` gibi), para birimi
«Gold» anahtarına bağlanmaz; renk merdiveni `Color.signalSeviyeRengi` (tanım dosyası), 4 = `tierUltimate`.

  S1  Signal klasöründe yorum dışında «Bronze / Silver / Gold / Ultimate» dize literali 0.
  S2  `levelName` tam dört dal: `case N: return AppLocale.t("signal.level.name.N")` (N = 1…4), `default: return nil`;
      para birimi anahtarı (`AppLocale.t("Gold")`, `currency.gold.name`) kullanılmaz.
  S3  Dört anahtar EN + TR `Localizable.strings`te tam bir kez, kesin bayt, TR = EN (özel ad).
  S4  `Color.signalSeviyeRengi` dört dal (4 tierUltimate · 3 brandGold · 2 madalyaGumus · 1 madalyaBronz) ve
      `default: return nil`; `SignalStreakBar.levelColor` nötr role düşer (`?? Color.rdlSoluk`), bronza değil.
  S5  Sessiz düşüş yok: `levelName` / `signalSeviyeRengi` gövdesinde `default` adı ya da metal rengi döndürmez;
      çip adı `if let levelName` ile koşullu (tanınmayan seviye adsız, yalnız «Lv N»).
  S6  Sunucu paritesi: `computeLevel` gövdesinin döndürdüğü seviyeler kümesi = {1, 2, 3, 4} (sunucu kökü
      `tools/ortak/sunucu_kok`; çözülemezse ÖLÇÜLEMEDİ, yeşil sayılmaz).

Mutasyon: `tools/i18n/x519_signal_seviye_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402

KOK = Path(os.environ.get("SK_X519_KOK") or Path(__file__).resolve().parents[2])
SIG = "CryptoHighway/Components/Signal"
SB = f"{SIG}/SignalStreakBar.swift"
CL = "CryptoHighway/Extensions&Enums/Color.swift"
EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
SUNUCU_DOSYA = "src/features/mission/mission.progress.service.ts"

AD = {1: "Bronze", 2: "Silver", 3: "Gold", 4: "Ultimate"}
RENK = {4: "tierUltimate", 3: "brandGold", 2: "madalyaGumus", 1: "madalyaBronz"}
METAL = ("madalyaBronz", "madalyaGumus", "brandGold", "tierUltimate")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"(?m)(?<![:\"])//.*$", "", s)


def govde(metin: str, bas: str) -> str | None:
    i = metin.find(bas)
    if i < 0:
        return None
    j = metin.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j + 1:k]
    return None


def dallar(g: str) -> tuple[dict[int, str], str | None]:
    dal = {int(n): v.strip() for n, v in re.findall(r"case\s+(\d+)\s*:\s*return\s+([^\n]+)", g)}
    m = re.search(r"default\s*:\s*return\s+([^\n]+)", g)
    return dal, (m.group(1).strip() if m else None)


def main() -> int:
    hata: list[str] = []
    try:
        sig = {p.name: yorumsuz(p.read_text(encoding="utf-8")) for p in sorted((KOK / SIG).glob("*.swift"))}
        sb = sig.get("SignalStreakBar.swift")
        cl = yorumsuz((KOK / CL).read_text(encoding="utf-8"))
        en = (KOK / EN).read_text(encoding="utf-8")
        tr = (KOK / TR).read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 x519_signal_seviye_guard — VAKUM: {e}")
        return 1
    if not sig or sb is None:
        print("🔴 x519_signal_seviye_guard — VAKUM: Signal klasörü ya da SignalStreakBar.swift yok")
        return 1

    # S1
    for ad, metin in sig.items():
        for m in re.finditer(r'"(Bronze|Silver|Gold|Ultimate)"', metin):
            hata.append(f"S1 {SIG}/{ad}: dize literali «{m.group(1)}» (katalog anahtarı `signal.level.name.N` olmalı)")

    # S2 · S5 ad
    ln = govde(sb, "private var levelName: String?")
    if ln is None:
        hata.append("S2 `private var levelName: String?` bulunamadı (ad isteğe bağlı olmalı: tanınmayan seviye adsız)")
    else:
        dal, vars_ = dallar(ln)
        bek = {n: f'AppLocale.t("signal.level.name.{n}")' for n in AD}
        if dal != bek:
            hata.append(f"S2 levelName dalları {dal} (beklenen {bek})")
        if vars_ != "nil":
            hata.append(f"S5 levelName `default` → {vars_!r} (beklenen nil — sessiz düşüş yasak)")
        if re.search(r'AppLocale\.t\("(Gold|currency\.gold\.name)"\)', ln):
            hata.append("S2 levelName para birimi «Gold» anahtarına bağlı")
    if not re.search(r"if let levelName \{\s*Text\(levelName\)", sb):
        hata.append("S5 çip adı `if let levelName { Text(levelName) … }` ile koşullu değil")

    # S3
    for dil, metin in (("EN", en), ("TR", tr)):
        for n, v in AD.items():
            satir = f'"signal.level.name.{n}" = "{v}";'
            say = len(re.findall(rf'(?m)^"signal\.level\.name\.{n}"\s*=', metin))
            if say != 1 or metin.count(satir) != 1:
                hata.append(f"S3 {dil} `signal.level.name.{n}`: {say} kez, kesin bayt {satir!r} "
                            f"{'var' if satir in metin else 'yok'}")

    # S4 · S5 renk
    rg = govde(cl, "static func signalSeviyeRengi(_ seviye: Int) -> Color?")
    if rg is None:
        hata.append("S4 `Color.signalSeviyeRengi(_:) -> Color?` bulunamadı")
    else:
        dal, vars_ = dallar(rg)
        if dal != RENK:
            hata.append(f"S4 signalSeviyeRengi dalları {dal} (beklenen {RENK})")
        if vars_ != "nil":
            hata.append(f"S5 signalSeviyeRengi `default` → {vars_!r} (beklenen nil)")
    lc = govde(sb, "private var levelColor: Color")
    if lc is None or lc.strip() != "Color.signalSeviyeRengi(progress.signalLevel) ?? Color.rdlSoluk":
        hata.append(f"S4 levelColor `Color.signalSeviyeRengi(progress.signalLevel) ?? Color.rdlSoluk` değil: "
                    f"{(lc or '').strip()!r}")
    for m in METAL:
        if m in sb:
            hata.append(f"S5 SignalStreakBar metal rengini doğrudan tutuyor: `{m}` (merdiven tek yerde)")

    # S6
    sunucu = ortak_kok("ev") / SUNUCU_DOSYA
    if not sunucu.is_file():
        hata.append(f"S6 ÖLÇÜLEMEDİ: {sunucu} yok — sunucu paritesi bakılamadı")
    else:
        st = sunucu.read_text(encoding="utf-8")
        i = st.find("export const computeLevel")
        k = st.find("=>", i) if i >= 0 else -1
        g = None if k < 0 else govde(st[k:], "=>")
        donen = set() if g is None else {int(x) for x in re.findall(r"return\s+(\d+)\s*;", g)}
        if donen != set(AD):
            hata.append(f"S6 sunucu computeLevel seviyeleri {sorted(donen)} ≠ iOS eşlemesi {sorted(AD)}")

    if hata:
        print("🔴 x519_signal_seviye_guard")
        for h in hata:
            print("   " + h)
        return 1
    print("✅ x519_signal_seviye_guard — S1 Signal madalya literali 0 · S2 levelName 4 dal katalogdan · "
          "S3 4 anahtar EN+TR kesin bayt (TR = EN) · S4 renk merdiveni 4 dal (4 = tierUltimate) · "
          "S5 tanınmayan seviye adsız + nötr, Bronze'a sessiz düşüş 0 · S6 sunucu computeLevel {1,2,3,4}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
