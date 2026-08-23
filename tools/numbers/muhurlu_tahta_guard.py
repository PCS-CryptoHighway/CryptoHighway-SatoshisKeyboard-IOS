#!/usr/bin/env python3
"""
MÜHÜRLÜ TAHTA NÖBETİ — boş-durum metni SUNUCUYLA aynı şeyi söylemeli (2026-08-23)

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

═══ NE ÖLÇER ════════════════════════════════════════════════════════════════
Sunucudaki stub kümesini (`leaderboard.service.ts` içinde
`getEmptyLeaderboard`e düşen `case` etiketleri) OKUR ve iOS'un boş-durum
metinleriyle karşılaştırır:

  · stub olan başlığın metni MÜHÜR dilinde olmalı (vaat YOK)
  · stub OLMAYAN başlığın metni mühür dilinde OLMAMALI (yoksa çalışan bir
    tahta kapalı görünür)

İki yön de denetlenir — tek yön, ikizin yarısını serbest bırakırdı.
"""
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
EN = IOS_KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings'
TR = IOS_KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'
SUNUCU_ADAYLARI = [
    IOS_KOK.parent / 'CryptoH1' / 'CryptoHighwayServer',
    IOS_KOK.parent / 'CryptoHighwayServer',
]
SERVIS_REL = Path('src/features/leaderboard/leaderboard.service.ts')

# Sunucu slug'ı ↔ iOS anahtar eki. Elle eşleme ŞART: iki taraf farklı
# yazım kullanıyor (`dailychallenge` ↔ `dailyChallenge`).
ESLEME = {
    'dailychallenge': 'rank.empty.reason.dailyChallenge',
    'achievements': 'rank.empty.reason.achievements',
    'wallet': 'rank.empty.reason.wallet',
    'market': 'rank.empty.reason.market',
    'streak': 'rank.empty.reason.streak',
}

# Mühür dili işaretleri — metin bunlardan birini taşıyorsa "kapalı" sayılır.
MUHUR = re.compile(r'\bSealed\b|Mühürlü', re.I)


def sunucu_kok():
    for a in SUNUCU_ADAYLARI:
        if (a / SERVIS_REL).is_file():
            return a
    return None


def stub_slugları(kaynak: str) -> set:
    """`getEmptyLeaderboard`e düşen ardışık `case 'x':` etiketlerini toplar."""
    # Yorumları maskele — bir kuralı ANLATAN satır kod sanılmasın.
    kod = re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), kaynak)
    kod = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), kod, flags=re.S)
    out = set()
    # ardışık case bloğu: case 'a': case 'b': ... return getEmptyLeaderboard
    for m in re.finditer(r"((?:\s*case\s+'[a-zA-Z]+'\s*:)+)\s*return\s+getEmptyLeaderboard", kod):
        out.update(re.findall(r"case\s+'([a-zA-Z]+)'", m.group(1)))
    return out


def metinler(p: Path) -> dict:
    s = p.read_text(encoding='utf-8')
    return {m.group(1): m.group(2)
            for m in re.finditer(r'"(rank\.empty\.reason\.[A-Za-z]+)"\s*=\s*"([^"]*)";', s)}


def main() -> int:
    kok = sunucu_kok()
    if kok is None:
        print('🔴 ÖLÇÜLEMEDİ: sunucu deposu bulunamadı — sözleşme denetlenemedi')
        return 1
    for p in (EN, TR):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1

    kaynak = (kok / SERVIS_REL).read_text(encoding='utf-8')
    stublar = stub_slugları(kaynak)
    # 🔴 VAKUM: hiç stub bulunamazsa desen değişmiştir; "temiz" DENMEZ.
    if not stublar:
        print('🔴 ÖLÇÜLEMEDİ: sunucuda `getEmptyLeaderboard` case bloğu bulunamadı')
        print('   (desen değişmiş olabilir — nöbet güncellenmeli)')
        return 1

    hatalar = []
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

    print(f'✅ MÜHÜRLÜ TAHTA TEMİZ (sunucu stub: {sorted(stublar)} · {len(ESLEME)} başlık × 2 dil)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
