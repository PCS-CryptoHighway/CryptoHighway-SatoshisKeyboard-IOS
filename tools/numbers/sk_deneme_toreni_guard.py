#!/usr/bin/env python3
"""
SK DENEME TÖRENİ NÖBETİ — iki sinema + Equip (Blok 269 · T5)
══════════════════════════════════════════════════════════════════════════════

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Sunucu denemesinin iki anı (10./20. dakika açılımı · replay; 30. dakika
bitişi) web `w-trial-221` `TrialUnlockCinematic` / `TrialEndCinematic` ile
aynı sinemayla gösterilir; yuva `SK/Rehber/SKDenemeToreni.swift`
(`SKKokKatmani`). IOS-RN-TRIAL-MIMARI-NOTU.md §4 (Equip satırı) · §6.6 ·
§9 T5. Gösterimi T3'ün dedektörü (`SKIlerlemeServisi.denemeGosterimi`)
üretir; ilk cevapta gösterim yok kuralı T3 nöbetinde (G1) kalır.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  C1 BAŞKA TÖRENLE AYNI ANDA AÇILMAZ — mekanizma 1 (`CelebrationExclusion`
     doktrini): tören yalnız `SKDenemeTorenKapisi.ac()` ile açılır; kapı
     `quietForAutoPresent`i okur, sessizse `trialCeremonyActive`i İLAN eder;
     bayrak `quietForAutoPresent`in içindedir (öteki törenler bekler);
     kapanış (`kapat()`) hem bitirişte hem `onDisappear`da. Fikstür: yedi
     bayrağın her biri açıkken tören açılmaz; açılınca ortam sessiz değil.
  C2 EQUIP → TEK `POST /sk/keyboard/equip` — fikstür: bir basış tek istek,
     gövde yalnız `{keyboardId}` (Server zod şemasıyla aynı alan), istek
     giderken ikinci basış yok; tören `SKKlavyeKusanma.kus(id:` tek yerde
     çağırır, başarıda `SKIlerlemeServisi.ortak.yenile()`; yerel kuşanma
     yazımı (UserDefaults · @AppStorage · `equipped =`) yok.
  C3 404 → SATIR — fikstür: 404 (slot bayrağı `SK_TERMINAL_KLAVYE_ENABLED`
     kapalı) kapalı sonuç, tek istek, düğme çizilmez, satır yazılır; tören
     düğmeyi `SKKlavyeKusanma.dugmeVar(` ile, satırı `SKKlavyeKusanma.satir(`
     ile çizer; kapalı satırı `sk.deneme.kusan.kapali`.
  C4 SÖZ = WEB — EN değerler web `fx:trialUnlock.*` / `fx:trialEnd.*` (kapsam
     içindekiler), `forge:tier.look.*`, `terminalScreen:server.closed` ile
     aynı (yer tutucu `{{x}}` ↔ `%d`/`%@`; web kökü önce `origin/w-beat-247`
     — web Blok 293 üç "Forge" satırını Quantum Reforge'a çekti, `AD_YASASI`
     istisnası Blok 294'te kalktı); TR satırı var; tören
     her anahtarı okur. Defter (KARAR 81 · onay 27): `ONAYLI_TR`deki 21 satır
     başka gözle onaylı — TR değeri burada çivili (değişirse 🔴) ve
     `tools/i18n/deneme269_onaysiz_tr.txt` defterinde GÖRÜNMEZ (görünürse 🔴);
     onay 28 ile `sk.deneme.acilim.aria` da onaylı → 22 satırın 22'si, defter 0.
     `ONAYLI_TR` dışında kalacak yeni bir satır defterde olmalı (KARAR 81).

⚠ ÖLÇMEDİĞİ: canlı sunucu denemesinin sinemayı açtığını (`SK_TRIAL_ENABLED`
  dev'de kapalı, Reader 0α) ve bitiş sinemasının QUESTS · DAILY STREAK ·
  NOTIFICATIONS satırlarını (ayrı dilim — sahte satır yazılmaz).
⚠ VAKUM: dosya, sunucu, web deposu ya da swiftc yoksa 1.
"""
from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
TOREN = KAYNAK / "SK/Rehber/SKDenemeToreni.swift"
KAPI = KAYNAK / "SK/Rehber/SKDenemeTorenKapisi.swift"
KUSANMA = KAYNAK / "SK/Rehber/SKKlavyeKusanma.swift"
KUSANMA_AG = KAYNAK / "SK/Rehber/SKKlavyeKusanmaAgi.swift"
DISLAMA = KAYNAK / "Utils/CelebrationExclusion.swift"
EN = KAYNAK / "Localization/en.lproj/Localizable.strings"
TR = KAYNAK / "Localization/tr.lproj/Localizable.strings"
PROBE = Path(__file__).resolve().parent / "sk_deneme_toreni_probe.swift"
DEFTER = KOK / "tools/i18n/deneme269_onaysiz_tr.txt"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
YASALAR = ("C1", "C2", "C3", "C4")

KADEMELER = ("standard", "paragon", "ancient", "legendary", "ancient-legendary", "primal", "pal")
# iOS anahtarı → (web dosyası, web anahtarı)
SOZ = {
    "sk.deneme.acilim.aria": ("fx", "trialUnlock.aria"),
    "sk.deneme.acilim.replay": ("fx", "trialUnlock.replay"),
    "sk.deneme.acilim.dakika": ("fx", "trialUnlock.minute"),
    "sk.deneme.acilim.kalan": ("fx", "trialUnlock.timeLeft"),
    "sk.deneme.acilim.kusan": ("fx", "trialUnlock.equip"),
    "sk.deneme.acilim.sonra": ("fx", "trialUnlock.later"),
    "sk.deneme.bitis.baslik": ("fx", "trialEnd.title"),
    "sk.deneme.bitis.besdakika": ("fx", "trialEnd.fiveMinutesUp"),
    "sk.deneme.bitis.dakika30": ("fx", "trialEnd.minute30"),
    "sk.deneme.bitis.aiarti": ("fx", "trialEnd.aiPlus"),
    "sk.deneme.bitis.aisifir": ("fx", "trialEnd.aiZero"),
    "sk.deneme.bitis.orsagit": ("fx", "trialEnd.goToForge"),
    "sk.deneme.bitis.devam": ("fx", "trialEnd.keepPlaying"),
    "sk.deneme.bitis.kendin": ("fx", "trialEnd.ownStay"),
    "sk.deneme.kusan.kapali": ("terminalScreen", "server.closed"),
}
SOZ.update({f"sk.deneme.gorunum.{k}": ("forge", f"tier.look.{k}") for k in KADEMELER})
# Onay 27 (DENETIM-TR-ONAY-27-2026-10-15.md §A, başka göz, KARAR 81 c): 21 ONAY satırı. TR değeri
# çivili; değişen satır yeni bir okumaya döner (buradan çıkar, deftere yazılır). Onay 28
# (DENETIM-TR-ONAY-28-2026-10-15.md): onay 27'nin DÜZELT satırı `aria` ONAY → 22.
WEB_ESKI_KAPALI = "The game server has the terminal closed right now."
ONAY231_EN_KAPALI = "The terminal is closed right now."
ONAYLI_TR = {
    "sk.deneme.acilim.aria": "%@ deneme klavyesi açıldı",
    "sk.deneme.acilim.replay": "DENEME TEKRARI · BEŞ DAKİKA",
    "sk.deneme.acilim.dakika": "%d. DAKİKA · DENEME KLAVYESİ AÇILDI",
    "sk.deneme.acilim.kalan": "Yalnız Fun modülleri · %@ kaldı",
    "sk.deneme.acilim.kusan": "Kuşan",
    "sk.deneme.acilim.sonra": "Sonra",
    "sk.deneme.bitis.baslik": "Deneme biter",
    "sk.deneme.bitis.besdakika": "BEŞ DAKİKA DOLDU",
    "sk.deneme.bitis.dakika30": "30. DAKİKA",
    "sk.deneme.bitis.aiarti": "Geri mi istiyorsun? Reforge et. Standard'ın şimdiden +%d.",
    "sk.deneme.bitis.aisifir": "Geri mi istiyorsun? Reforge et. Standard'ın +0'da bekliyor.",
    "sk.deneme.bitis.orsagit": "Quantum Reforge'a git",
    "sk.deneme.bitis.devam": "Oynamaya devam et",
    "sk.deneme.bitis.kendin": "Kendi klavyelerin olduğu gibi kalır.",
    # KARAR 167 · Onay 231 (DENETIM-TR-ONAY-231.md satır 7, yeni okuma, KARAR 81 c): «sunucu» sözü çıktı.
    "sk.deneme.kusan.kapali": "Terminal şu an kapalı.",
    "sk.deneme.gorunum.standard": "Solmuş plastik, ışık yok.",
    "sk.deneme.gorunum.paragon": "Metal bir kenar ve tuşların arasında soluk bir amber ışıltı.",
    "sk.deneme.gorunum.ancient": "Yıpranmış koyu metal, sabit bir ışık.",
    "sk.deneme.gorunum.legendary": "Metale kazınmış kod satırları; ışık satırların içinden okunur.",
    "sk.deneme.gorunum.ancient-legendary": "Aynı satırlar koyu metale işlenmiş; oyuklardan sabit, güçlü bir ışık gelir.",
    "sk.deneme.gorunum.primal": "Çatlaklardan kalp atışı gibi atan bir ışık.",
    "sk.deneme.gorunum.pal": "İçindekini zor tutuyor; her ek yerinden kor sızıyor.",
}


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str, kapanis: str = "\n    }\n") -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find(kapanis, i)
    return t[i:j if j > 0 else len(t)]


def strings(p: Path) -> dict[str, str]:
    return dict(re.findall(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M))


def yer_tutucusuz(s: str) -> str:
    return re.sub(r"\{\{\s*\w+\s*\}\}|%(?:\d+\$)?[@dlfs]", "{}", s)


def web_json(dosya: str) -> dict | None:
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    # Web 293 (w-beat-247) önce; o dal silinince main (247 inmişse yeni söz) — eski 221 en son.
    for ref in ("origin/w-beat-247", "origin/main", "origin/w-trial-221"):
        r = subprocess.run(["git", "-C", str(KOK.parent / "CryptoHighwayApp"), "show", f"{ref}:src/i18n/en/{dosya}.json"],
                           capture_output=True, text=True, env=env)
        if r.returncode == 0:
            d = json.loads(r.stdout)
            if all(w in d for f, w in SOZ.values() if f == dosya):
                return d
    return None


def zod_govde_alanlari(rt: str) -> list[str] | None:
    """`body: z.object({ … })` içinin ÜST DÜZEY alan adları (parantez dengeli)."""
    m = re.search(r"body:\s*z\.object\(\{", rt)
    if not m:
        return None
    derinlik, i, ic = 1, m.end(), []
    while i < len(rt) and derinlik:
        c = rt[i]
        derinlik += {"{": 1, "(": 1, "[": 1, "}": -1, ")": -1, "]": -1}.get(c, 0)
        ic.append(c if derinlik == 1 else " ")
        i += 1
    return re.findall(r"(\w+)\s*:", "".join(ic))


def sunucu_kok() -> Path | None:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"], capture_output=True, text=True)
    return Path(r.stdout.strip()) if r.returncode == 0 and r.stdout.strip() else None


def fikstur(yasa: dict[str, list[str]]) -> str:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    with tempfile.TemporaryDirectory(prefix="sk-toren-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(DISLAMA), str(KAPI), str(KUSANMA),
                                str(PROBE), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=300)
        if derle.returncode != 0:
            son = (derle.stderr.strip().splitlines() or ["?"])[-1]
            for y in ("C1", "C2", "C3"):
                yasa[y].append(f"fikstür derlenmedi: {son[:160]}")
            return "derlenmedi"
        kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
    m = re.search(r"IDDIA (\d+) DUSEN (\d+)", kos.stdout)
    if kos.returncode != 0 or not m:
        for y in ("C1", "C2", "C3"):
            yasa[y].append(f"probe çöktü (çıkış {kos.returncode})")
        return "çöktü"
    for l in kos.stdout.splitlines():
        mm = re.match(r"✕ (C\d)\b", l.strip())
        if mm and mm.group(1) in yasa:
            yasa[mm.group(1)].append("fikstür: " + l.strip()[2:])
    for y in ("C1", "C2", "C3"):
        if not re.search(r"^✓ " + y + r"\b", kos.stdout, flags=re.M) and not yasa[y]:
            yasa[y].append("fikstürde iddia yok")
    return f"{m.group(1)} iddia, {m.group(2)} düşen"


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    for p in (TOREN, KAPI, KUSANMA, KUSANMA_AG, DISLAMA, EN, TR, PROBE, DEFTER):
        if not p.is_file():
            print(f"🔴 DENEME TÖRENİ: VAKUM — {p.relative_to(KOK)} yok; bakılamayan temiz sayılmaz.")
            for y in YASALAR:
                print(f"   ✕ {y} VAKUM: {p.name} yok")
            return 1
    toren = yorumsuz(TOREN.read_text(encoding="utf-8"))
    kapi = yorumsuz(KAPI.read_text(encoding="utf-8"))
    kusanma = yorumsuz(KUSANMA.read_text(encoding="utf-8"))
    ag = yorumsuz(KUSANMA_AG.read_text(encoding="utf-8"))
    dislama = yorumsuz(DISLAMA.read_text(encoding="utf-8"))

    for ad, metin in (("SKDenemeTorenKapisi.swift", kapi), ("SKKlavyeKusanma.swift", kusanma)):
        if re.search(r"^\s*import\s+(?!Foundation\b)\w+", metin, flags=re.M):
            yasa["C1" if "Kapi" in ad else "C2"].append(f"`{ad}` Foundation dışı modül içe aktarıyor (saf kalmalı)")

    fikstur_ozet = fikstur(yasa)

    # ── C1 · mekanizma 1 ─────────────────────────────────────────────────
    if not re.search(r"static var trialCeremonyActive\s*=\s*false", dislama):
        yasa["C1"].append("`CelebrationExclusion.trialCeremonyActive` yok")
    sessiz = govde(dislama, "static var quietForAutoPresent: Bool {")
    if sessiz is None or "!trialCeremonyActive" not in sessiz:
        yasa["C1"].append("`quietForAutoPresent` `trialCeremonyActive`i saymıyor (öteki törenler beklemez)")
    ac = govde(kapi, "static func ac() -> Bool {")
    if ac is None or not re.search(r"guard CelebrationExclusion\.quietForAutoPresent else \{ return false \}"
                                   r"\s*CelebrationExclusion\.trialCeremonyActive = true", ac):
        yasa["C1"].append("kapı `quietForAutoPresent` sormadan bayrak yakıyor")
    if not re.search(r"static func kapat\(\) \{\s*CelebrationExclusion\.trialCeremonyActive = false\s*\}", kapi):
        yasa["C1"].append("kapı `kapat()` bayrağı indirmiyor")
    if toren.count("SKDenemeTorenKapisi.ac()") != 1:
        yasa["C1"].append(f"tören `SKDenemeTorenKapisi.ac()`yi tek yerde sormuyor ({toren.count('SKDenemeTorenKapisi.ac()')})")
    if toren.count("SKDenemeTorenKapisi.kapat()") < 2 or ".onDisappear" not in toren:
        yasa["C1"].append("tören bitirişte ve `onDisappear`da `kapat()` çağırmıyor (bayrak sızar)")
    if re.search(r"CelebrationExclusion\.trialCeremonyActive\s*=", toren):
        yasa["C1"].append("tören bayrağı kapıyı atlayıp doğrudan yazıyor")
    if "SKIlerlemeServisi.ortak.denemeGosterimi" not in toren:
        yasa["C1"].append("tören gösterimi `SKIlerlemeServisi.ortak.denemeGosterimi`den okumuyor")
    if "denemeGosteriminiKapat()" not in toren:
        yasa["C1"].append("tören kapanışta `denemeGosteriminiKapat()` çağırmıyor")

    # ── C2 · tek istek ───────────────────────────────────────────────────
    if not re.search(r'static let yol = "/sk/keyboard/equip"', kusanma):
        yasa["C2"].append("`SKKlavyeKusanma.yol` /sk/keyboard/equip değil")
    if toren.count("SKKlavyeKusanma.kus(id:") != 1:
        yasa["C2"].append(f"tören `SKKlavyeKusanma.kus(id:` tek yerde çağırmıyor ({toren.count('SKKlavyeKusanma.kus(id:')})")
    if "SKKlavyeKusanma.basilabilir(" not in toren:
        yasa["C2"].append("Equip basışı `SKKlavyeKusanma.basilabilir(` sormuyor (çift basış iki istek)")
    if not re.search(r"case \.kusandi:[^\n]*\n(?:[^\n]*\n){0,6}?[^\n]*SKIlerlemeServisi\.ortak\.yenile\(\)", toren):
        yasa["C2"].append("başarıdan sonra `SKIlerlemeServisi.ortak.yenile()` yok")
    if "SKM3Istemci.gonder(" not in ag or "SKKlavyeKusanma.kus(id: id, gonder:" not in ag:
        yasa["C2"].append("ağ ucu `SKM3Istemci.gonder` + saf `kus(id:gonder:)` değil")
    for ad, metin in (("tören", toren), ("kuşanma", kusanma), ("ağ", ag)):
        if re.search(r"UserDefaults|@AppStorage|\bequipped\s*=", metin):
            yasa["C2"].append(f"{ad} dosyasında yerel kuşanma yazımı")
    sk = sunucu_kok()
    rota = sk / "src/features/sk-klavye/kusanma.route.ts" if sk else None
    if not rota or not rota.is_file():
        yasa["C2"].append(f"ÖLÇÜLEMEDİ: Server `kusanma.route.ts` okunamadı ({sk})")
    else:
        rt = rota.read_text(encoding="utf-8")
        sunucu_alan = zod_govde_alanlari(rt)
        g = re.search(r"struct SKKusanmaGovdesi\b[^{]*\{(.*?)\}", kusanma, flags=re.S)
        ios_alan = re.findall(r"let (\w+)\s*:", g.group(1)) if g else None
        if not sunucu_alan or ios_alan != sunucu_alan:
            yasa["C2"].append(f"gövde {ios_alan} ≠ Server zod {sunucu_alan}")
        if "router.post(\n  '/equip'" not in rt and "router.post('/equip'" not in rt:
            yasa["C2"].append("Server'da `POST /equip` bulunamadı")

    # ── C3 · 404 → satır ─────────────────────────────────────────────────
    if "SKKlavyeKusanma.dugmeVar(" not in toren or "SKKlavyeKusanma.satir(" not in toren:
        yasa["C3"].append("tören düğmeyi `dugmeVar` / satırı `satir` ile çizmiyor")
    if '"sk.deneme.kusan.kapali"' not in toren:
        yasa["C3"].append("kapalı satırı `sk.deneme.kusan.kapali` okunmuyor")
    if not re.search(r"404", ag) and "status" not in ag:
        yasa["C3"].append("ağ ucu HTTP durumunu taşımıyor")

    # ── C4 · söz ─────────────────────────────────────────────────────────
    en, tr = strings(EN), strings(TR)
    defter = {x.split("#", 1)[0].strip() for x in DEFTER.read_text(encoding="utf-8").splitlines()} - {""}
    webler: dict[str, dict | None] = {f: web_json(f) for f in {f for f, _ in SOZ.values()}}
    for f, d in webler.items():
        if d is None:
            yasa["C4"].append(f"ÖLÇÜLEMEDİ: web `{f}.json` okunamadı")
    for anahtar, (f, w) in SOZ.items():
        d = webler.get(f)
        # Dar, kendiliğinden kapanan istisna (KARAR 167 · #231): web `server.closed` eski cümlede kaldığı sürece iOS'un
        # Onay 231 EN baytı geçer; web aynası (KARAR 167 «RN / web ayna») gelince web == iOS olur ve istisna ölü kalır.
        # Web başka bir şeye dönerse eşitlik yine sınanır (🔴).
        if (anahtar, d and d.get(w), en.get(anahtar)) == ("sk.deneme.kusan.kapali", WEB_ESKI_KAPALI, ONAY231_EN_KAPALI):
            print(f"  ⓘ C4 `{anahtar}` web aynası bekliyor (KARAR 167 · #231): iOS «{ONAY231_EN_KAPALI}» · web eski cümle")
            d = None
        if d is not None and yer_tutucusuz(en.get(anahtar, "")) != yer_tutucusuz(d[w]):
            yasa["C4"].append(f"EN `{anahtar}` {en.get(anahtar)!r} ≠ web `{f}:{w}` {d[w]!r}")
        if not tr.get(anahtar):
            yasa["C4"].append(f"TR `{anahtar}` yok")
        if anahtar in ONAYLI_TR:
            if anahtar in defter:
                yasa["C4"].append(f"TR `{anahtar}` onaylı (onay 27/28) — onaysız defterde görünmemeli")
            if tr.get(anahtar) and tr[anahtar] != ONAYLI_TR[anahtar]:
                yasa["C4"].append(f"TR `{anahtar}` {tr[anahtar]!r} ≠ onaylı {ONAYLI_TR[anahtar]!r} (yeni söz yeni okumaya)")
        elif anahtar not in defter:
            yasa["C4"].append(f"TR `{anahtar}` onaysız defterde değil (KARAR 81)")
    if set(ONAYLI_TR) - set(SOZ) or len(ONAYLI_TR) != 22:
        yasa["C4"].append("ONAYLI_TR onay 27 + 28'in 22 satırı değil")
        if not anahtar.startswith("sk.deneme.gorunum.") and f'"{anahtar}"' not in toren:
            yasa["C4"].append(f"tören `{anahtar}` okumuyor")
    if '"sk.deneme.gorunum."' not in toren:
        yasa["C4"].append("tören kademe görünüm satırını (`sk.deneme.gorunum.`) okumuyor")

    kirmizi = [(y, l) for y, l in yasa.items() if l]
    print(f"ⓘ DENEME TÖRENİ: fikstür {fikstur_ozet} · Server kökü {sk}")
    if kirmizi:
        print(f"🔴 DENEME TÖRENİ: {len(kirmizi)} yasa kırık")
        for y, l in kirmizi:
            print(f"   ✕ {y} " + " · ".join(l[:4]))
        return 1
    print(f"✅ DENEME TÖRENİ: C1 tek tören (quietForAutoPresent + trialCeremonyActive) · C2 Equip tek POST "
          f"/sk/keyboard/equip · C3 404 satır · C4 söz web ile aynı · fikstür {fikstur_ozet}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
