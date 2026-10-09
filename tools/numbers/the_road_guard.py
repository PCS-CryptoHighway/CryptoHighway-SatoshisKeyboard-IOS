#!/usr/bin/env python3
"""
THE ROAD NÖBETİ — seremoni ve kırılma SUNUCUDAN gelir, istemci ÇIKARMAZ (F04, 2026-09-10)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Streak kilometre taşı seremonisi `StreakHubView.onChange`de yaşıyordu:
merdiven `StreakTier.milestones`ten okunuyor, "geçildi mi" kararı
`@AppStorage("streak.milestone.celebrated")` ile CİHAZDA veriliyordu.
Üç kusur: ilk fetch'te ateşlenmiyor (sunucu günü ilk istekte artırır),
tekrar-koruması yeniden kurulumda sıfırlanıyor (ikinci kez kutlar / ikinci
hesapta hiç kutlamaz), retro kaskadı (rekoru 40 olan oyuncunun 7+30'u)
"ilk gözlemde zemin" kuralına yutuluyordu. Kırılma ise oyuncuya HİÇ
söylenmiyordu — sayı sessizce 1 oluyordu.

Şimdi: sunucu `/intel/progress` ile `streakBroken/brokenFrom/brokenAt`
(tek atış) + `pendingCeremony` (`ceremonyShownAt IS NULL`) gönderir;
`SignalViewModel.handleRoad` seremoniyi basar ve `POST /intel/streak/
ceremony-ack` ile DB'ye işler. Hub yalnız kırılma gerçeğini basar.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  Y1  Model: `SignalProgress` beş sunucu alanını çözer (`streakBroken` ·
      `brokenFrom` · `brokenAt` · `pendingCeremony` · `sealedMilestoneCount`)
      ve `RoadCeremony` `markAsset` taşır.
  Y2  VM: `handleRoad` `pendingCeremony`den `.achievementUnlocked` basar,
      `assetIcon: <…>.markAsset` ile basamağın KENDİ rozetini kullanır ve
      `ackStreakCeremony(days:` ÇAĞIRIR. Gövdede `StreakTier.milestones` /
      `forStreak(` YOK (istemci merdiveni bilmez).
  Y3  Hub: `lastMilestonePosted` · `milestoneSeeded` · `"streak-milestone-`
      (istemci seremoni kimliği) YOK; `onChange(currentStreak)` gövdesi
      `StreakTier.milestones` okumaz.
  Y4  Kırılma kartı (`roadBreakCard` gövdesi): §6.4 anahtarlarını taşır;
      `Button(` YOK; para/kurtarma/geri sayım kelimesi YOK; dosyada KALICI
      YASAK başlığı (`KALICI YASAK` + `REJECTED-by-design`) durur.
  Y5  Sözlük: her `road.*` anahtarı EN ve TR'de VAR, boş değil, biçim
      jetonları (`%d`/`%@`) birebir; iki ÖLÜ yanlış vaat (`+5% drop rate` ·
      `multiplies tier drop rates`) iki tabloda da YOK.
  Y6  Overlay: `AchievementUnlockPayload.assetIcon` var ve render `Image(asset`
      dalı taşır (rozet SF Symbol değil, asset).
  VAKUM: dosya yoksa / `road.*` anahtarı < 8 / gövde çözülemezse → exit 2.
Yorumlar sökülerek ölçülür ([[feedback_yorum_kodu_taklit_eder]]).
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parents[2]
MODEL = KOK / "CryptoHighway/Model/SignalProgress.swift"
VM = KOK / "CryptoHighway/ViewModel/SignalViewModel.swift"
HUB = KOK / "CryptoHighway/View/Main/Streak/StreakHubView.swift"
OVL = KOK / "CryptoHighway/Components/Animations/AchievementCelebrationOverlay.swift"
TABLOLAR = {
    "en": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}
STRINGS = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
KART_ANAHTAR = ("road.break.title", "road.break.days", "road.break.longest", "road.break.dayOne")
PARA = re.compile(
    r"\b(gold|p1x|restore|freeze|repair|revive|rescue|shield|insurance|countdown|last chance"
    r"|kurtar|dondur|telafi|geri\s*al|son şans|geri sayım)\b", re.I)
OLU_VAAT = ("adds +5% drop rate", "multiplies tier drop rates")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


def govde(kaynak: str, imza: str) -> str:
    """`imza`dan başlayan bloğun küme-parantez gövdesi (yorumsuz kaynakta)."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i)
    if j < 0:
        return ""
    derinlik = 0
    for k in range(j, len(kaynak)):
        if kaynak[k] == "{":
            derinlik += 1
        elif kaynak[k] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[j:k + 1]
    return ""


def tablo(p: Path) -> dict:
    t = {}
    for satir in p.read_text(encoding="utf-8").splitlines():
        m = STRINGS.match(satir)
        if m:
            t[m.group(1)] = m.group(2)
    for k, v in cogul_metinleri(p).items():
        t.setdefault(k, v)
    return t


def main() -> int:
    for p in (MODEL, VM, HUB, OVL, *TABLOLAR.values()):
        if not p.exists():
            print("🔴 VAKUM: dosya yok — %s" % p.name)
            return 2
    ihlal = []

    # ═══ Y1 · MODEL ═══════════════════════════════════════════════════════
    model = yorumsuz(MODEL.read_text(encoding="utf-8"))
    for alan in ("streakBroken", "brokenFrom", "brokenAt", "pendingCeremony", "sealedMilestoneCount"):
        if not re.search(r"\bvar %s\s*:" % alan, model):
            ihlal.append("Y1 `SignalProgress.%s` çözülmüyor — sunucu söylüyor, istemci DUYMUYOR" % alan)
    rc = govde(model, "struct RoadCeremony")
    if not rc or not re.search(r"\blet markAsset\s*:\s*String", rc):
        ihlal.append("Y1 `RoadCeremony.markAsset` yok — seremoni basamağın rozetini taşıyamaz")

    # ═══ Y2 · VM ══════════════════════════════════════════════════════════
    vm = yorumsuz(VM.read_text(encoding="utf-8"))
    hr = govde(vm, "func handleRoad(")
    if not hr:
        print("🔴 VAKUM: `SignalViewModel.handleRoad` gövdesi çözülemedi")
        return 2
    if "pendingCeremony" not in hr:
        ihlal.append("Y2 `handleRoad` `pendingCeremony` okumuyor — seremoni sunucudan gelmiyor")
    if not re.search(r"NotificationCenter\.default\.post\(\s*name:\s*\.achievementUnlocked", hr):
        ihlal.append("Y2 `handleRoad` `.achievementUnlocked` basmıyor — mühür sessiz kalır")
    if not re.search(r"assetIcon:\s*\w+\.markAsset", hr):
        ihlal.append("Y2 seremoni `assetIcon: <…>.markAsset` taşımıyor — basamağın rozeti değil alev çizilir")
    if not re.search(r"\backStreakCeremony\(days:", hr):
        ihlal.append("Y2 `handleRoad` ack ÇAĞIRMIYOR — `ceremonyShownAt` NULL kalır, seremoni her açılışta tekrar oynar")
    if "StreakTier.milestones" in hr or "forStreak(" in hr:
        ihlal.append("Y2 VM merdiveni İSTEMCİDE okuyor — §8.8 ihlali")

    # ═══ Y3 · HUB ═════════════════════════════════════════════════════════
    hub = yorumsuz(HUB.read_text(encoding="utf-8"))
    for kalinti in ("lastMilestonePosted", "milestoneSeeded", '"streak-milestone-'):
        if kalinti in hub:
            ihlal.append("Y3 Hub'da istemci-seremoni kalıntısı `%s` — tekrar koruması cihaza geri döndü" % kalinti)
    oc = hub.find(".onChange(of: signalVM.signalProgress?.currentStreak)")
    if oc < 0:
        ihlal.append("Y3 Hub `onChange(currentStreak)` bulunamadı (nabız kalkmış mı?)")
    else:
        ocg = govde(hub[oc:], ".onChange(of: signalVM.signalProgress?.currentStreak)")
        if "StreakTier.milestones" in ocg or "achievementUnlocked" in ocg:
            ihlal.append("Y3 Hub `onChange(currentStreak)` merdiveni okuyor / seremoni basıyor — istemci çıkarımı geri geldi")

    # ═══ Y4 · KIRILMA KARTI ═══════════════════════════════════════════════
    kart = govde(hub, "func roadBreakCard(")
    if not kart:
        print("🔴 VAKUM: `roadBreakCard` gövdesi çözülemedi")
        return 2
    for k in KART_ANAHTAR:
        if '"%s"' % k not in kart:
            ihlal.append("Y4 kart `%s` basmıyor — §6.4 cümlesi eksik" % k)
    if re.search(r"\bButton\s*[({]", kart):
        ihlal.append("Y4 kartta DÜĞME var — kaybın anı satış/aksiyon anına çevrilemez")
    m = PARA.search(kart)
    if m:
        ihlal.append("Y4 kartta para/kurtarma/geri sayım kelimesi: `%s`" % m.group(0))
    ham_hub = HUB.read_text(encoding="utf-8")
    if "KALICI YASAK" not in ham_hub or "REJECTED-by-design" not in ham_hub:
        ihlal.append("Y4 KALICI YASAK başlığı dosyada yok — yasak koda gömülü kalmalı (DojoReturn emsali)")
    if "roadBreakCard(brk)" not in hub:
        ihlal.append("Y4 kart gövdeye BAĞLI değil — yazıldı ama çizilmiyor")

    # ═══ Y5 · SÖZLÜK ══════════════════════════════════════════════════════
    t = {dil: tablo(p) for dil, p in TABLOLAR.items()}
    road_en = sorted(k for k in t["en"] if k.startswith("road."))
    if len(road_en) < 8:
        print("🔴 VAKUM: EN'de `road.*` anahtarı %d (< 8) — ölçüm yok" % len(road_en))
        return 2
    jeton = re.compile(r"%(?:\d+\$)?[@d]")
    for k in road_en:
        if k not in t["tr"] or not t["tr"][k].strip():
            ihlal.append("Y5 `%s` TR'de yok/boş — lock-step kırık" % k)
            continue
        if sorted(jeton.findall(t["en"][k])) != sorted(jeton.findall(t["tr"][k])):
            ihlal.append("Y5 `%s` biçim jetonları EN≠TR (%s vs %s)" % (k, jeton.findall(t["en"][k]), jeton.findall(t["tr"][k])))
    for k in t["tr"]:
        if k.startswith("road.") and k not in t["en"]:
            ihlal.append("Y5 `%s` EN'de yok — lock-step kırık" % k)
    for dil, p in TABLOLAR.items():
        ham = p.read_text(encoding="utf-8")
        for v in OLU_VAAT:
            if v in ham:
                ihlal.append("Y5 %s tablosunda ÖLÜ yanlış vaat geri geldi: `%s`" % (dil, v))

    # ═══ Y6 · OVERLAY ═════════════════════════════════════════════════════
    ovl = yorumsuz(OVL.read_text(encoding="utf-8"))
    if not re.search(r"\blet assetIcon\s*:\s*String\?", ovl):
        ihlal.append("Y6 `AchievementUnlockPayload.assetIcon` yok")
    if not re.search(r"if let (\w+) = payload\.assetIcon\s*\{[\s\S]{0,120}Image\(\1\)", ovl):
        ihlal.append("Y6 overlay `assetIcon`u `Image(asset)` ile çizmiyor — rozet SF Symbol'e düşer")

    if ihlal:
        print("🔴 THE ROAD: %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✕ %s" % s)
        return 1
    print("✅ THE ROAD — kırılma + seremoni SUNUCUDAN: model 5 alan · VM ack+markAsset · "
          "hub istemci-merdivensiz · kart düğmesiz/parasız · sözlük %d anahtar lock-step · overlay asset"
          % len(road_en))
    return 0


sys.exit(main())
