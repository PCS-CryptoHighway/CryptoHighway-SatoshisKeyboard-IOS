#!/usr/bin/env python3
"""
KAHRAMAN UNVANI NÖBETİ — iOS Blok 369 (onay 66 §D-1; KARAR-NOTU-369-UNVAN-2026-10-16, KARAR 116 taslağı)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Activity kahraman kartının unvan ailesi (`hero.epithet.*`, `CharacterHeroCard.strandEpithet`)
TR'de iki satırda yarım kalmıştı: «KEEPER · ALEV» · «KEEPER · RELIC» (EN "KEEPER OF THE FLAME" ·
"KEEPER OF RELICS"). Kardeşleri TR tamlamaydı (ZİNCİRİN USTASI · QUANTUM REFORGE ELİ · KASANIN
EFENDİSİ). Kök: `kanonik_ad_guard` doktrin karakteri KEEPER'ını ([66]) unvandaki cins isim
"keeper of" ile karıştırıyordu; TR'den KEEPER düşünce kırmızı yaktığı için söz geri kondu.

Karar (KARAR 57 · 59 g · 116 taslağı): unvan ailesi TR'de tek dil, tek biçim; keeper = koruyucu,
unvanda hep nesnesiyle. İngilizce kalan terim (QUANTUM REFORGE · RELIC) eksiz durur.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  U0 VAKUM — EN ve TR'de unvan ailesi aynı 5 anahtar; değilse ÖLÇÜLEMEDİ.
  U1 İNGİLİZCE ARTIK — TR unvanda EN unvanların sözü (KEEPER · OF · THE · MASTER · LORD · HAND …)
     0; yalnız İngilizce kalması kararlı terimler (KALAN) muaf.
  U2 BİÇİM — TR unvanda «·» ayırıcı 0 (aile tamlamadır, iki etiket değil).
  U3 EK — İngilizce kalan söze TR ek 0 (KARAR 57 d): «RELIC'LERİN» gibi kesmeli ek yok,
     KALAN terimden hemen sonra Türkçe harf yok.
  U4 ÇAPA — iki onarılan satır karar notundaki baytla birebir (İ = U+0130; RELIC ASCII).
  U5 KANONİK İSTİSNA DAR — `kanonik_ad_guard.UNVAN_DESENI` yalnız "KEEPER OF" ad tamlamasını
     tutar; çıplak KEEPER (doktrin karakteri) ve öteki kanonik adlar onu geçemez.
  U6 DEFTER — onarılan satırlar onay okunana dek `karar110_onaysiz_tr.txt`te (KARAR 81 c);
     onaylanan satır BEKLENEN_369'dan aynı commit'te çıkar ve ONAY_369'a girer (ters kural).
"""
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'ortak'))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from kaynak import strings_kayitlari  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
EN = KOK / 'CryptoHighway/Localization/en.lproj/Localizable.strings'
TR = KOK / 'CryptoHighway/Localization/tr.lproj/Localizable.strings'
TR_GORELI = 'CryptoHighway/Localization/tr.lproj/Localizable.strings'
DEFTER = Path(__file__).resolve().parent / 'karar110_onaysiz_tr.txt'

ONEK = 'hero.epithet.'
AILE = {'combat', 'streak', 'forge', 'wealth', 'collector'}

# İngilizce kalması kararlı terimler (KARAR 57 f QUANTUM REFORGE · KARAR 116 c RELIC).
KALAN = {'QUANTUM', 'REFORGE', 'RELIC'}

CAPA = {
    'hero.epithet.streak': 'ALEVİN KORUYUCUSU',
    'hero.epithet.collector': 'RELIC KORUYUCUSU',
}

# Onay bekleyen (KARAR 81 c). Onay okuyan oturum satırı defterden silerken buradan da çıkarır
# ve ONAY_369'a ekler — aynı commit.
# Onay 70 (DENETIM-TR-ONAY-70-UNVAN-2026-10-16 §A, başka göz): 2/2 ONAY → defterden silindi, ONAY_369'a geçti.
BEKLENEN_369 = frozenset()
ONAY_369 = frozenset({'hero.epithet.streak', 'hero.epithet.collector'})

TR_HARF = 'A-Za-zÇĞİÖŞÜçğıöşü'


def oku(p: Path) -> dict:
    return strings_kayitlari(io.open(p, encoding='utf-8').read())


def defter_anahtarlari() -> dict:
    out = {}
    if not DEFTER.is_file():
        return out
    for s in DEFTER.read_text(encoding='utf-8').splitlines():
        if not s.strip() or s.startswith('#'):
            continue
        p = s.split('\t')
        if len(p) == 3 and p[0] == TR_GORELI:
            out[p[1]] = p[2]
    return out


def main() -> int:
    for p in (EN, TR):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.name} YOK')
            return 1
    en = {k: v for k, v in oku(EN).items() if k.startswith(ONEK)}
    tr = {k: v for k, v in oku(TR).items() if k.startswith(ONEK)}
    bulgu = []

    beklenen = {ONEK + a for a in AILE}
    if set(en) != beklenen or set(tr) != beklenen:
        print(f'🔴 ÖLÇÜLEMEDİ (U0): unvan ailesi EN {sorted(en)} · TR {sorted(tr)} ≠ {sorted(beklenen)}')
        return 1

    en_sozler = set()
    for v in en.values():
        en_sozler.update(re.findall(r'[A-Z]+', v))
    artik = en_sozler - KALAN
    if len(artik) < 5:
        print(f'🔴 ÖLÇÜLEMEDİ (U1): EN unvan sözleri {sorted(artik)} — vakum')
        return 1

    for k, v in sorted(tr.items()):
        for soz in re.findall(rf'[{TR_HARF}]+', v):
            if soz.upper() in artik and soz.upper() not in KALAN:
                bulgu.append(f'U1 {k} «{v}»: İngilizce artık «{soz}» (EN unvan sözü; KARAR 57 · 116)')
        if '·' in v:
            bulgu.append(f'U2 {k} «{v}»: «·» ayırıcı — aile tamlamadır (ZİNCİRİN USTASI biçimi)')
        for terim in KALAN:
            if re.search(rf"\b{terim}(?:['\u2019]|[{TR_HARF}])", v):
                bulgu.append(f'U3 {k} «{v}»: İngilizce «{terim}» Türkçe ek almış (KARAR 57 d)')

    for k, bek in CAPA.items():
        if tr.get(k) != bek:
            bulgu.append(f'U4 {k} «{tr.get(k)}» ≠ çapa «{bek}» (KARAR-NOTU-369 §5)')

    # U5 — kanonik istisna dar mı (modülü içe aktararak, kendi desenini sınar)
    try:
        import kanonik_ad_guard as kg  # noqa: E402
        desen = getattr(kg, 'UNVAN_DESENI', None)
        if desen is None:
            bulgu.append('U5 kanonik_ad_guard.UNVAN_DESENI yok — "KEEPER OF" unvanı kanonik ihlal sayılır')
        else:
            for ornek in ('KEEPER OF THE FLAME', 'KEEPER OF RELICS'):
                if not desen.search(ornek):
                    bulgu.append(f'U5 UNVAN_DESENI «{ornek}»i tutmuyor')
            for ornek in ('KEEPER', 'KEEPER · RUSHER · BREAKER', 'The KEEPER rises', 'RUSHER OF THE ROAD',
                          'MASTER OF THE CHAIN', 'Forge OF steel'):
                if desen.search(ornek):
                    bulgu.append(f'U5 UNVAN_DESENI «{ornek}»i de tutuyor — istisna geniş (yalnız "KEEPER OF")')
            if 'KEEPER' not in kg.KANONIK:
                bulgu.append('U5 KEEPER kanonik listeden çıkmış — doktrin karakter adı korunur ([66]; KARAR 116 d)')
    except Exception as e:  # noqa: BLE001
        print(f'🔴 ÖLÇÜLEMEDİ (U5): kanonik_ad_guard içe aktarılamadı — {e}')
        return 1

    # U6 — defter
    defter = defter_anahtarlari()
    for k in sorted(BEKLENEN_369):
        if k not in defter:
            bulgu.append(f'U6 {k} onaysız defterde yok (KARAR 81 c: onay başka göz)')
        elif defter[k] != tr.get(k):
            bulgu.append(f'U6 {k} defter «{defter[k]}» ≠ tablo «{tr.get(k)}»')
    for k in sorted(ONAY_369 & set(defter)):
        bulgu.append(f'U6 onaylı {k} deftere döndü — ters kural (KARAR 81 c)')
    if BEKLENEN_369 & ONAY_369:
        bulgu.append('U6 aynı anahtar hem BEKLENEN hem ONAY kümesinde')
    for k in sorted(set(CAPA) - BEKLENEN_369 - ONAY_369):
        bulgu.append(f'U6 {k} ne BEKLENEN ne ONAY kümesinde')

    if bulgu:
        print(f'🔴 KAHRAMAN UNVANI NÖBETİ (Blok 369): {len(bulgu)} bulgu')
        for b in bulgu:
            print('   🔴 ' + b)
        return 1
    print(f'✅ KAHRAMAN UNVANI TEMİZ (5/5 unvan · İngilizce artık 0 · «·» 0 · EN söze ek 0 · '
          f'çapa 2/2 · kanonik istisna dar · defter {len(BEKLENEN_369)} bekliyor · onaylı {len(ONAY_369)})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
