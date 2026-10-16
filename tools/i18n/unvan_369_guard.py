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

═══ RELIC EKİ (onay 70 §D-1 – D-3 · §L L3; orkestra KARARI: KARAR 57 d + 116 c) ═══
  U7 EK — TR tablolarında (`tr.lproj/*.strings` + `*.stringsdict`, bütün yapraklar) İngilizce
     «relic»e kesmeli Türkçe ek 0 (`relic'in` · `relic'i` · `relic'ten` …). Ek Türkçe söze geçer.
  U8 ÇAPA — üç onarılan satır onay 70 §D baytıyla birebir.
  U9 DEFTER — üç satır onay 71 okuyana dek defterde (BEKLENEN_369_L3 / ONAY_369_L3, U6 kuralı).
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
A11Y_DEFTER = Path(__file__).resolve().parent / 'a11y_onaysiz_tr.txt'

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


TR_DIZIN = KOK / 'CryptoHighway/Localization/tr.lproj'
TR_DICT_GORELI = 'CryptoHighway/Localization/tr.lproj/Localizable.stringsdict'
RELIC_EK = re.compile(r"\brelic['\u2019][a-zçğıöşü]", re.I)
CAPA_L3 = {
    (TR_GORELI, 'inventory.summary.empty'): '%@ — ilk relic seni bekliyor',
    (TR_GORELI, 'dojo.worn.empty'): 'Henüz açık bir hâl yok. Aynı hattan üç relic o hattın dünyasını açar. '
                                    'O zamana kadar dünya kuşandığın ekipmanı izler.',
    (TR_DICT_GORELI, 'a11y.relics.owned/r/other'): '%2$d relic içinden %1$d elde',
}
# Onay 71 (DENETIM-TR-ONAY-71-RELIC-2026-10-16 §A, başka göz): 3/3 ONAY → defterlerden silindi, ONAY_369_L3'e geçti.
BEKLENEN_369_L3 = frozenset()
ONAY_369_L3 = frozenset({
    ('CryptoHighway/Localization/tr.lproj/Localizable.strings', 'inventory.summary.empty'),
    ('CryptoHighway/Localization/tr.lproj/Localizable.strings', 'dojo.worn.empty'),
    ('CryptoHighway/Localization/tr.lproj/Localizable.stringsdict', 'a11y.relics.owned/r/other'),
})


def tr_yapraklari() -> dict:
    """(göreli tablo, anahtar ya da stringsdict yolu) → değer; bütün TR tabloları."""
    import plistlib
    out = {}
    for p in sorted(TR_DIZIN.iterdir()) + [KOK / 'ContentPacks/gorunum-slotu/GorunumSlotu.tr.strings']:
        gor = str(p.relative_to(KOK))
        if p.suffix == '.strings':
            for k, v in strings_kayitlari(io.open(p, encoding='utf-8').read()).items():
                out[(gor, k)] = v
        elif p.suffix == '.stringsdict':
            def yuru(x, yol):
                if isinstance(x, dict):
                    for k, v in x.items():
                        yuru(v, yol + [k])
                elif isinstance(x, str):
                    out[(gor, '/'.join(yol))] = x
            yuru(plistlib.loads(p.read_bytes()), [])
    return out


def oku(p: Path) -> dict:
    return strings_kayitlari(io.open(p, encoding='utf-8').read())


def defter_tumu() -> dict:
    out = {}
    if not DEFTER.is_file():
        return out
    for s in DEFTER.read_text(encoding='utf-8').splitlines():
        if not s.strip() or s.startswith('#'):
            continue
        p = s.split('\t')
        if len(p) == 3:
            out[(p[0], p[1])] = p[2]
    return out


def defter_anahtarlari() -> dict:
    return {k: v for (t, k), v in defter_tumu().items() if t == TR_GORELI}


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

    # U7–U9 relic eki
    yaprak = tr_yapraklari()
    if len(yaprak) < 1000:
        print(f'🔴 ÖLÇÜLEMEDİ (U7): TR yaprak sayısı {len(yaprak)} — vakum')
        return 1
    for (t, k), v in sorted(yaprak.items()):
        if RELIC_EK.search(v):
            bulgu.append(f'U7 {t.rsplit("/", 1)[-1]} {k} «{v[:70]}»: İngilizce «relic»e Türkçe ek (KARAR 57 d · 116 c)')
    for (t, k), bek in CAPA_L3.items():
        if yaprak.get((t, k)) != bek:
            bulgu.append(f'U8 {k} «{yaprak.get((t, k))}» ≠ çapa «{bek}» (onay 70 §D)')
    dt = defter_tumu()
    # a11y.* satırının evi iOS-yerli a11y defteri (`a11y_onaysiz_tr.txt`, a11y_sabit_dize A3; yalnız anahtar)
    if A11Y_DEFTER.is_file():
        for x in A11Y_DEFTER.read_text(encoding='utf-8').splitlines():
            x = x.split('#', 1)[0].strip()
            if x:
                dt[(TR_DICT_GORELI, x + '/r/other')] = yaprak.get((TR_DICT_GORELI, x + '/r/other'))
    for anah in sorted(BEKLENEN_369_L3):
        if anah not in dt:
            bulgu.append(f'U9 {anah[1]} onaysız defterde yok (KARAR 81 c; onay 71)')
        elif dt[anah] != yaprak.get(anah):
            bulgu.append(f'U9 {anah[1]} defter «{dt[anah]}» ≠ tablo «{yaprak.get(anah)}»')
    for anah in sorted(ONAY_369_L3 & set(dt)):
        bulgu.append(f'U9 onaylı {anah[1]} deftere döndü — ters kural (KARAR 81 c)')
    for anah in sorted(set(CAPA_L3) - BEKLENEN_369_L3 - ONAY_369_L3):
        bulgu.append(f'U9 {anah[1]} ne BEKLENEN ne ONAY kümesinde')

    if bulgu:
        print(f'🔴 KAHRAMAN UNVANI NÖBETİ (Blok 369): {len(bulgu)} bulgu')
        for b in bulgu:
            print('   🔴 ' + b)
        return 1
    print(f'✅ KAHRAMAN UNVANI TEMİZ (5/5 unvan · İngilizce artık 0 · «·» 0 · EN söze ek 0 · '
          f'çapa 2/2 · kanonik istisna dar · defter {len(BEKLENEN_369)} bekliyor · onaylı {len(ONAY_369)} · '
          f'relic eki 0 / {len(yaprak)} TR yaprak · çapa L3 3/3 · L3 defter {len(BEKLENEN_369_L3)} bekliyor)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
