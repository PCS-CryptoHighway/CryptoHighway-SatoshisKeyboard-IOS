#!/usr/bin/env python3
"""
MÜHÜRLÜ TAHTA NÖBETİ — boş-durum metni SUNUCUYLA aynı şeyi söylemeli (2026-08-23)
                       + iOS'ta ÖLÜ TAHTA SEÇENEĞİ YOK (İÇ-A3, 2026-09-04)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Leaderboard boş-durum metinleri iki sınıfa ayrılıyordu ve AYIRT EDİLEMİYORDU:

  · `market` / `streak` / `lfa` → pipeline VAR, tahta gerçekten dolar.
    *"Ticaret sıralaması, oyuncular pozisyon kapattıkça güncellenir."* DOĞRU.

  · `dailychallenge` / `achievements` / `wallet` → sunucu `getEmptyLeaderboard()`
    döndürüyor (2026-05-04'ten beri). Ama metin AYNI GRAMERDE vaat veriyordu:
    *"Başarım sıralaması, oyuncular kilometre taşlarını açtıkça birikir."*
    **Oyuncular ne yaparsa yapsın o tahta dolmaz — pipeline YOK.**

Yani cümle bir KARANLIK VAAT'ti: yapısal olarak yerine gelemeyecek bir şeyi
oyuncunun kendi çabasına bağlıyordu. Planın kendi yasağı bunu birebir yazar:
*"Not open yet." → "Sealed." — 'yet' zımni vaattir.*

Ve tehlikesi kalıcı: pipeline BAĞLANDIĞINDA metin geride kalırsa bu kez
TERS yalan doğar — tahta dolar, ekran "mühürlü" der.

═══ İÇ-A3 (2026-09-04) — ölü üçlü iOS'tan SÖKÜLDÜ ═══════════════════════════
"Mühürlü." metni bir yara bandıydı: oyuncu dropdown'da üç seçenek görüyor,
seçiyor, boş tahtayla karşılaşıyordu. Doğrusu seçeneğin HİÇ OLMAMASI.
`LBModule` 7 → 4 (lfa · market · streak · mindLeague); üç `rank.empty.reason.*`
anahtarı ölü. Sunucu case'leri bu turda DURUYOR (sıra: iOS önce, sunucu
sonra — eski build'ler 400 görmesin); o yüzden sunucu stub kümesi bugün boş
DEĞİL ve nöbet iki şeyi birden ölçer:

  · iOS'ta seçilebilen hiçbir slug sunucuda STUB değil (ölü seçenek geri
    gelirse → kırmızı).
  · iOS'ta seçilebilen her slug'ın sunucu switch'inde `case '<slug>'`
    karşılığı VAR (yoksa 400 → Guideline 2.1).

═══ NE ÖLÇER ════════════════════════════════════════════════════════════════
Sunucudaki stub kümesini (`leaderboard.service.ts` içinde
`getEmptyLeaderboard`e düşen `case` etiketleri) OKUR:

  · ESLEME'deki (canlı) başlıkların metni mühür dilinde OLMAMALI (yoksa
    çalışan bir tahta kapalı görünür); stub olan bir başlık ESLEME'de
    kaldıysa metni MÜHÜR dilinde olmalı (vaat YOK).
  · iOS `LBModule.slug` değerleri ↔ sunucu switch (yukarıdaki iki kural).

Vakum ayrımı: `getEmptyLeaderboard` kaynakta HİÇ yoksa stub kümesi meşru
olarak BOŞTUR ("sunucuda stub yok" basılır, denetim sürer). Kaynakta VARSA
ama case bloğu regex'e uymuyorsa desen değişmiştir → ÖLÇÜLEMEDİ (1).
"""
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

EN = IOS_KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings'
TR = IOS_KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'
MODEL = IOS_KOK / 'CryptoHighway/Components/LeaderBoard/LeaderBoardFilterModel.swift'
SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
SERVIS_REL = Path('src/features/leaderboard/leaderboard.service.ts')

# Sunucu slug'ı ↔ iOS boş-durum anahtarı. Yalnız CANLI tahtalar — ölü üçlü
# (dailychallenge / achievements / wallet) 2026-09-04'te iOS'tan söküldü;
# anahtarları da öldü. `lfa` ayrı önekte (`lfa.rank.empty.reason.lfa`),
# bu nöbetin okuyucusu dışında.
ESLEME = {
    'market': 'rank.empty.reason.market',
    'streak': 'rank.empty.reason.streak',
    'mindleague': 'rank.empty.reason.mindLeague',
}

# Mühür dili işaretleri — metin bunlardan birini taşıyorsa "kapalı" sayılır.
MUHUR = re.compile(r'\bSealed\b|Mühürlü', re.I)


def sunucu_kok():
    for a in SUNUCU_ADAYLARI:
        if (a / SERVIS_REL).is_file():
            return a
    return None


def stub_slugları(kod: str):
    """`getEmptyLeaderboard`e düşen ardışık `case 'x':` etiketleri.

    Dönüş: (küme, ölçülebildi mi). Kaynakta `getEmptyLeaderboard` hiç yoksa
    küme meşru olarak boştur; varsa ama blok bulunamıyorsa desen değişmiştir.
    """
    if 'getEmptyLeaderboard' not in kod:
        return set(), True
    out = set()
    # ardışık case bloğu: case 'a': case 'b': ... return getEmptyLeaderboard
    for m in re.finditer(r"((?:\s*case\s+'[a-zA-Z]+'\s*:)+)\s*return\s+getEmptyLeaderboard", kod):
        out.update(re.findall(r"case\s+'([a-zA-Z]+)'", m.group(1)))
    return out, bool(out)


def sunucu_caseleri(kod: str) -> set:
    """`getLeaderboard` switch'indeki TÜM `case '<slug>'` etiketleri."""
    i = kod.find('export const getLeaderboard')
    j = kod.find('default:', i) if i >= 0 else -1
    govde = kod[i:j] if i >= 0 and j > i else ''
    return set(re.findall(r"case\s+'([a-zA-Z]+)'\s*:", govde))


def ios_sluglar(kod: str) -> set:
    """`LBModule.slug` gövdesindeki `case .x: return "<slug>"` değerleri."""
    i = kod.find('var slug: String')
    j = kod.find('\n    }', i) if i >= 0 else -1
    govde = kod[i:j] if i >= 0 and j > i else ''
    return set(re.findall(r'case\s+\.\w+\s*:\s*return\s+"([a-z]+)"', govde))


def metinler(p: Path) -> dict:
    s = p.read_text(encoding='utf-8')
    return {m.group(1): m.group(2)
            for m in re.finditer(r'^"(rank\.empty\.reason\.[A-Za-z]+)"\s*=\s*"([^"]*)";', s, re.M)}


def main() -> int:
    kok = sunucu_kok()
    if kok is None:
        print('🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — sözleşme denetlenemedi')
        return 1
    for p in (EN, TR, MODEL):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    kaynak = yorumsuz((kok / SERVIS_REL).read_text(encoding='utf-8'))
    stublar, olculdu = stub_slugları(kaynak)
    if not olculdu:
        print('🔴 ÖLÇÜLEMEDİ: sunucuda `getEmptyLeaderboard` VAR ama case bloğu bulunamadı')
        print('   (desen değişmiş olabilir — nöbet güncellenmeli)')
        return 1
    caseler = sunucu_caseleri(kaynak)
    if not caseler:
        print('🔴 ÖLÇÜLEMEDİ: sunucu `getLeaderboard` switch\'i okunamadı')
        return 1

    sluglar = ios_sluglar(yorumsuz(MODEL.read_text(encoding='utf-8')))
    # 🔴 VAKUM: iOS slug gövdesi okunamadıysa "ölü seçenek yok" DENMEZ.
    if not sluglar:
        print('🔴 ÖLÇÜLEMEDİ: `LBModule.slug` gövdesi okunamadı (LeaderBoardFilterModel.swift)')
        return 1

    hatalar = []

    # ── 1. iOS'ta seçilebilen hiçbir tahta ölü değil, hepsinin sunucu karşılığı var
    for slug in sorted(sluglar):
        if slug in stublar:
            hatalar.append(
                f'iOS `LBModule` slug `{slug}` sunucuda STUB (`getEmptyLeaderboard`) → '
                'oyuncu ne yaparsa yapsın dolmayan seçenek (İÇ-A3 geri geldi)')
        elif slug not in caseler:
            hatalar.append(
                f'iOS `LBModule` slug `{slug}` sunucu switch\'inde YOK → 400 (Guideline 2.1)')

    # ── 2. Boş-durum metni ↔ sunucu gerçeği (iki yön)
    for dil, yol in (('EN', EN), ('TR', TR)):
        m = metinler(yol)
        if not m:
            print(f'🔴 ÖLÇÜLEMEDİ: {dil} içinde `rank.empty.reason.*` bulunamadı')
            return 1
        for slug, anahtar in ESLEME.items():
            metin = m.get(anahtar)
            if metin is None:
                hatalar.append(f'{dil}: `{anahtar}` metni YOK')
                continue
            muhurlu = bool(MUHUR.search(metin))
            stub = slug in stublar
            if stub and not muhurlu:
                hatalar.append(
                    f'{dil}: `{slug}` SUNUCUDA STUB ama metin vaat veriyor → "{metin[:60]}…" '
                    '(oyuncu ne yaparsa yapsın tahta dolmaz)')
            if not stub and muhurlu:
                hatalar.append(
                    f'{dil}: `{slug}` sunucuda ÇALIŞIYOR ama metin MÜHÜRLÜ diyor → ters yalan')

    if hatalar:
        print(f'🔴 MÜHÜRLÜ TAHTA NÖBETİ: {len(hatalar)} uyuşmazlık')
        for h in hatalar:
            print(f'   🔴 {h}')
        return 1

    stub_ozeti = sorted(stublar) if stublar else 'yok (söküldü)'
    print(f'✅ MÜHÜRLÜ TAHTA TEMİZ (iOS {len(sluglar)} tahta, ölü seçenek yok · '
          f'sunucu stub: {stub_ozeti} · {len(ESLEME)} başlık × 2 dil)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
