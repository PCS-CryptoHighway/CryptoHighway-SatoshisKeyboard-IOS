#!/usr/bin/env python3
"""
SK AJAN GÖREV HEDEFİ NÖBETİ — "Günlük Görevleri aç" düğmesi görev olan ekrana gider
(D-a, 2026-10-08; `DENETIM-KUYRUK-UCLU-2026-10-08.md` §(a))

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Ajan "quest / task / mission" sorusuna "Görevlerin Streak merkezinde" diyor ve
"Görevleri aç" düğmesi `StreakHubView`u açıyordu — orada görev şeridi YOK
(`QuestStripView` 0). Görevler Activity'deki DAILY QUESTS şeridinde (M0: "DAILY
OPS = CH quests + SK görevleri tek liste"). Aynı bağ üç yerde: ajan görev
cevabı, ajan rehber cevabı, çekmece "STREAK & QUESTS" satırı. Düğme çalışıyor,
açılan ekranda aranan şey yok — sessiz kusur sınıfı.

═══ YEDİ YASA ═══════════════════════════════════════════════════════════════
  O1 · HEDEF      — `.gorevler` ve `.rehber` cevaplarının önerisi `.quests`;
                    `SKAjanDurumu.yol(.quests)` = `.dailyQuests`; `.streak`
                    hâlâ `.streakHub` (eksiltme yok).
  O2 · ÇIPA       — `SKYol.dailyQuests.yurut` Activity'yi açar VE çıpayı
                    `SKRayKoku.dailyQuestsCipasi` yapar; `SKRayKoku.ekranlar`
                    ve `secildi` aynı yolu tanır.
  O3 · ŞERİT      — `ActivityView`ın İKİ yerleşiminde de `QuestStripView()`
                    `.id(SKRayKoku.dailyQuestsCipasi)` taşır (sade + tam).
  O4 · ÇEKMECE    — `skFazlasi`nda "STREAK & QUESTS" → StreakHub satırı yok;
                    "STREAK" → `.streakHub` ve "DAILY QUESTS" → `.dailyQuests`
                    satırları var.
  O5 · DÜRÜSTLÜK  — `SKAjanBaglam.gorevlerAcik` var; `false` → `.gorevlerKapali`
                    (önerisiz); düğme yalnız `== true` iken (KARAR 61).
  O6 · AD         — düğme ve cümle şeridin ekrandaki adını taşır (K2): EN
                    `sk.ajan.oneri.quests` "Open Daily Quests" · TR "Günlük
                    Görevleri aç"; `sk.ajan.gorevler` EN "Daily Quests" / TR
                    "Günlük Görevler" anar; `sk.cekmece.daily.quests` TR =
                    `activity.quest.dailyOps` TR (aynı ad aynı söz);
                    StreakHub düğmesi `oneri.streak` (Daily Streak, KARAR 60).
  O7 · ÇEKMECE KAPISI (KARAR 61, 2026-10-08) — görevler kapalıyken çekmece
                    "DAILY QUESTS" satırı boş Activity'ye inmez: `.dailyQuests`
                    yolu `SKCipKapisi.gunlukGorevler`e bağlı, kapı
                    `SKKapiDurumu.olc`ta ajanınkiyle AYNI kaynaktan
                    (`QuestHomeViewModel.shared.home?.available`, okunmamış da
                    kapalı) ölçülür, kaynak yayını dinlenir ve çekmece açılışında
                    tazelenir; çekmece satırı kapıyı okur ve kapalıyken basılmaz
                    (dürüst KAPALI rozeti, VoiceOver "Şu an sunucuda kapalı").

═══ VAKUM ÇAPASI ════════════════════════════════════════════════════════════
Beş kaynak dosya + iki `.strings` okunur; `SKYol` vaka sayısı ASGARİ'nin
altındaysa ya da `sor(` gövdesi bulunamazsa KIRMIZI.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

UYG = KOK / "CryptoHighway"
AJAN = UYG / "SK/Cekirdek/SKAjan.swift"
DURUM = UYG / "SK/Terminal/SKAjanDurumu.swift"
PANEL = UYG / "SK/Terminal/SKAjanPaneli.swift"
YOL = UYG / "SK/Kabuk/SKYol.swift"
RAY = UYG / "SK/Ekranlar/SKRayKoku.swift"
AKTIVITE = UYG / "View/Main/Activity/ActivityView.swift"
CEKMECE = UYG / "SK/Kabuk/SKCekmeceIcerigi.swift"
DUNYA = UYG / "SK/Kabuk/SKDunya.swift"
KAPI = UYG / "SK/Kabuk/SKKapiDurumu.swift"
CEKMECE_VIEW = UYG / "SK/Kabuk/SKCekmece.swift"
EN = UYG / "Localization/en.lproj/Localizable.strings"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
ASGARI_YOL = 89


def oku(p: Path) -> str:
    return yorumsuz(p.read_text(encoding="utf-8"))


def tablo(p: Path) -> dict[str, str]:
    t: dict[str, str] = {}
    for m in re.finditer(r'^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";', p.read_text(encoding="utf-8"), flags=re.M):
        t[m.group(1)] = m.group(2)
    return t


def main() -> int:
    for f in (AJAN, DURUM, PANEL, YOL, RAY, AKTIVITE, CEKMECE, DUNYA, KAPI, CEKMECE_VIEW, EN, TR):
        if not f.exists():
            print(f"🔴 KAYNAK YOK: {f.relative_to(KOK)}")
            return 1
    hata: list[str] = []
    ajan, durum, panel, yol, ray, akt, cek = (oku(p) for p in (AJAN, DURUM, PANEL, YOL, RAY, AKTIVITE, CEKMECE))
    dunya, kapi, cekv = (oku(p) for p in (DUNYA, KAPI, CEKMECE_VIEW))
    en, tr = tablo(EN), tablo(TR)

    # Vakum
    vaka = len(re.findall(r"^\s*case [a-zA-Z]+\s*$", yol.split("func yurut")[0], flags=re.M))
    if vaka < ASGARI_YOL:
        print(f"🔴 VAKUM — `SKYol` {vaka} vaka (≥ {ASGARI_YOL} beklenir); tarama kör.")
        return 1
    if "func komut(" not in ajan or "func sor(" not in durum:
        print("🔴 VAKUM — `SKAjan.komut` ya da `SKAjanDurumu.sor` bulunamadı.")
        return 1

    # O1
    if not re.search(r"\\bquests\?\\b[^\n]*\n(?:[^\n]*\n){0,4}[^\n]*SKAjanCevap\(\.gorevler,\s*oneri:\s*b\.gorevlerAcik == true \? \.quests : nil\)", ajan):
        hata.append("O1 `.gorevler` cevabı `.quests` önermiyor (ya da düğme görev durumuna bağlı değil)")
    if not re.search(r"SKAjanCevap\(\.rehber,\s*oneri:\s*b\.gorevlerAcik == true \? \.quests : nil\)", ajan):
        hata.append("O1 `.rehber` cevabı `.quests` önermiyor")
    if re.search(r"SKAjanCevap\(\.(gorevler|rehber),\s*oneri:\s*\.streak\)", ajan):
        hata.append("O1 görev/rehber önerisi hâlâ `.streak` (StreakHub'da görev yok)")
    if "case .quests: return .dailyQuests" not in durum:
        hata.append("O1 `SKAjanDurumu.yol(.quests)` `.dailyQuests` değil")
    if "case .streak: return .streakHub" not in durum:
        hata.append("O1 `.streak` → `.streakHub` kalkmış (eksiltme)")

    # O2
    m = re.search(r"case \.dailyQuests:\s*\n\s*SKKabukDurumu\.ortak\.activityCipasi = SKRayKoku\.dailyQuestsCipasi\s*\n\s*router\.skPushActivity\(\)", yol)
    if not m:
        hata.append("O2 `SKYol.dailyQuests.yurut` çıpa + Activity değil")
    if not re.search(r"static let dailyQuestsCipasi = \"quests\"", ray):
        hata.append("O2 `SKRayKoku.dailyQuestsCipasi` yok ya da \"quests\" değil")
    if ".dailyQuests:    .activity," not in ray and not re.search(r"\.dailyQuests:\s*\.activity,", ray):
        hata.append("O2 `SKRayKoku.ekranlar` `.dailyQuests → .activity` tanımıyor")
    if not re.search(r"case \.dailyQuests:\s*SKKabukDurumu\.ortak\.activityCipasi = dailyQuestsCipasi", ray):
        hata.append("O2 `SKRayKoku.secildi` `.dailyQuests` çıpasını koymuyor")

    # O3
    n = len(re.findall(r"QuestStripView\(\)\s*\n\s*\.id\(SKRayKoku\.dailyQuestsCipasi\)", akt))
    if n < 2:
        hata.append(f"O3 `ActivityView` QuestStripView çıpası {n}/2 yerleşimde (sade + tam olmalı)")

    # O4
    if re.search(r'ad:\s*"STREAK & QUESTS"', cek):
        hata.append("O4 çekmecede \"STREAK & QUESTS\" satırı duruyor (görev olmayan ekrana gider)")
    if not re.search(r'ad:\s*"STREAK",\s*hedef:\s*\.yol\(\.streakHub\)', cek):
        hata.append("O4 çekmecede STREAK → `.streakHub` satırı yok")
    if not re.search(r'ad:\s*"DAILY QUESTS",\s*hedef:\s*\.yol\(\.dailyQuests\)', cek):
        hata.append("O4 çekmecede DAILY QUESTS → `.dailyQuests` satırı yok")

    # O5
    if "public var gorevlerAcik: Bool? = nil" not in ajan:
        hata.append("O5 `SKAjanBaglam.gorevlerAcik` yok")
    if not re.search(r"if b\.gorevlerAcik == false \{ return SKAjanCevap\(\.gorevlerKapali\) \}", ajan):
        hata.append("O5 görevler kapalıyken `.gorevlerKapali` dönmüyor")
    if re.search(r"SKAjanCevap\(\.gorevlerKapali,\s*oneri", ajan):
        hata.append("O5 `.gorevlerKapali` cevabı düğme taşıyor (kapalı ekrana düğme)")
    if "gorevlerAcik: gorevlerAcik" not in durum or "QuestHomeViewModel.shared" not in durum:
        hata.append("O5 `SKAjanDurumu.sor` görev durumunu bağlama koymuyor")
    if 'case .gorevlerKapali: return t("sk.ajan.gorevlerKapali")' not in durum:
        hata.append("O5 `.gorevlerKapali` metni bağlı değil")

    # O6
    if 'case .dailyQuests: return "quests"' not in panel or 'case .streakHub: return "streak"' not in panel:
        hata.append("O6 öneri düğmesi anahtarı: dailyQuests → quests · streakHub → streak değil")
    bekl = {
        "sk.ajan.oneri.quests": ("Open Daily Quests", "Günlük Görevleri aç"),
        "sk.ajan.oneri.streak": ("Open Daily Streak", "Daily Streak'i aç"),
        "sk.cekmece.daily.quests": ("DAILY QUESTS", "GÜNLÜK GÖREVLER"),
    }
    for k, (e, t) in bekl.items():
        if en.get(k) != e or tr.get(k) != t:
            hata.append(f"O6 `{k}` EN «{en.get(k)}» / TR «{tr.get(k)}» ≠ «{e}» / «{t}»")
    for k, (e, t) in {"sk.ajan.gorevler": ("Daily Quests", "Günlük Görevler"),
                      "sk.ajan.gorevlerKapali": ("Daily Quests", "Günlük Görevler")}.items():
        if e not in en.get(k, "") or t not in tr.get(k, ""):
            hata.append(f"O6 `{k}` şeridin adını anmıyor (EN «{en.get(k)}» · TR «{tr.get(k)}»)")
    if "streak hub" in en.get("sk.ajan.gorevler", "").lower() or "Streak merkez" in tr.get("sk.ajan.gorevler", ""):
        hata.append("O6 `sk.ajan.gorevler` hâlâ StreakHub'ı adres veriyor")
    if tr.get("sk.cekmece.daily.quests") != tr.get("activity.quest.dailyOps"):
        hata.append(f"O6 çekmece DAILY QUESTS TR «{tr.get('sk.cekmece.daily.quests')}» ≠ Activity şeridi TR «{tr.get('activity.quest.dailyOps')}»")

    # O7
    if not re.search(r"^\s*case gunlukGorevler\s*$", dunya, flags=re.M):
        hata.append("O7 `SKCipKapisi.gunlukGorevler` yok")
    if not re.search(r"case \.dailyQuests:\s*return \.gunlukGorevler", dunya):
        hata.append("O7 `SKCipKapisi.kapi(.dailyQuests)` görev kapısına bağlı değil (çekmece satırı kapalıyken boş Activity'ye iner)")
    if not re.search(r"if QuestHomeViewModel\.shared\.home\?\.available != true \{ k\.insert\(\.gunlukGorevler\) \}", kapi):
        hata.append("O7 `SKKapiDurumu.olc` görev kapısını ajanın kaynağından (`home?.available != true`) ölçmüyor")
    if "QuestHomeViewModel.shared.objectWillChange" not in kapi:
        hata.append("O7 `SKKapiDurumu` görev kaynağının yayınını dinlemiyor (kapı bayat kalır)")
    if not re.search(r"func tazele\(\) \{[^}]*QuestHomeViewModel\.shared\.fetchIfStale\(\)", kapi):
        hata.append("O7 `SKKapiDurumu.tazele` görevleri tazelemiyor (çekmece açılışında kapı okunmamış kalır)")
    if "let kapali = kapilar.kapali(satir.hedef)" not in cekv or ".disabled(!acik)" not in cekv:
        hata.append("O7 çekmece satırı sunucu kapısını okumuyor ya da kapalıyken basılabiliyor")

    if hata:
        print("🔴 SK AJAN GÖREV HEDEFİ — düğme görev olmayan ekrana gidiyor ya da adı tutmuyor:")
        for h in hata:
            print(f"  ✕ {h}")
        print("\n  Emsal: SKAjan `.gorevler/.rehber` → `.quests` → `SKYol.dailyQuests` → Activity çıpası"
              " `SKRayKoku.dailyQuestsCipasi` → `QuestStripView().id(...)` (iki yerleşim); çekmece STREAK + DAILY QUESTS.")
        return 1
    print(f"✅ SK AJAN GÖREV HEDEFİ: öneri → Activity › DAILY QUESTS çıpası (2 yerleşim) · çekmece STREAK + DAILY QUESTS ·"
          f" kapalıyken düğmesiz dürüst cümle · çekmece satırı aynı kapıda dürüst KAPALI · ad EN/TR tutuyor · SKYol {vaka} vaka")
    return 0


sys.exit(main())
