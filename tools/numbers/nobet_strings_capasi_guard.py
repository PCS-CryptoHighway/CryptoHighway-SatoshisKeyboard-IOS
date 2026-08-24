#!/usr/bin/env python3
"""
NÖBETİN NÖBETİ — `.strings` ayrıştırması ÇIPALI olmalı (2026-08-24)

═══ KAPATILAN KUSUR ══════════════════════════════════════════════════════════
Bir nöbet `.strings` kaydını çıpasız bir desenle okursa
(`"([^"]+)"\\s*=\\s*"([^"]*)";`), YORUMLANMIŞ (ölü) kayıtları da canlı sayar:

    // "lfa.dojo.ritual.title" = "◇  THE DŌJŌ  ◇";     ← ölü, ama eşleşir

ÖLÇÜLDÜ (2026-08-24): `Localizable.strings`te EN **8**, TR **8** yorumlanmış
kayıt var. `kanonik_ad_guard` bunları sözlüğüne alıyordu — üstelik kendi
VAKUM KAPISINI (`ortak >= 100`) da onlarla şişiriyordu. Yani nöbet "temiz"
derken **yanlış kümeyi** ölçüyordu; hem ölü anahtar üzerinden ihlal
arayabilir, hem "yeterince veri var" güvencesini sahte üretebilirdi.

Bu, aynı gün bulunan daha geniş bir ailenin parçası: 108 nöbetin **14'ü**
kendi yorumunu kod sayma riskine açık, çünkü depoda ortak sökücü YOKTU —
`kodu_ayikla` **51 ayrı tanım**, toplam **9 farklı ad**. Tek kaynak
(`tools/ortak/kaynak.py`) o turda yazıldı.

═══ YÖNTEM — DESEN TAHMİNİ DEĞİL, DAVRANIŞ ══════════════════════════════════
"Regex'te `^` var mı" diye bakmak yanıltır ([[feedback-ham-sayi-yaniltir]]:
ham sayıyı önce SINIFLANDIR). Bunun yerine nöbet dosyalarındaki regex
literalleri ÇIKARILIR ve **gerçekten çalıştırılır**: yorumlanmış bir kayda
uyuyorsa desen çıpasızdır. İddia değil ölçüm.

⚠ Bu nöbet yalnız `.strings` ailesini kapsar. Swift/TS gövdesinde yorum
körlüğü ayrı ve daha geniş bir sınıftır (14 riskli nöbetin geri kalanı) —
o borç plana YAZILI, burada sessizce kapatılmış sayılmaz.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
ARAC = KOK / 'tools'

# Bir `.strings` kaydının ölü (yorumlanmış) hâli. Çıpalı bir desen bunu
# EŞLEŞTİRMEZ; çıpasız desen eşleştirir.
OLU_KAYIT = '// "olu.anahtar" = "ölü değer";'
CANLI_KAYIT = '"canli.anahtar" = "canlı değer";'

# Nöbet kaynağındaki regex literalleri — ÇAĞRI KİPİYLE BİRLİKTE.
#
# 🔴 KİP ÖNEMLİ, VE BU BİR YANLIŞ POZİTİFTEN ÖĞRENİLDİ (2026-08-24):
# nöbetin ilk yazımı her deseni `search` ile sınıyordu ve
# `hukuk_unvan_paritesi_guard`ı kırmızı verdi. Kod okununca desen
# `re.match(r'\s*"([^"]+)"\s*=', satir)` çıktı — `re.match` metnin
# BAŞINDAN eşleşir, yani `// "x" = ...` satırında `\s*` bir `/` göremez
# ve eşleşme OLMAZ. Desen zaten çıpalıydı; sınav yanlıştı.
#
# Ders: bir deseni "çıpasız" ilan etmek, onun NASIL ÇAĞRILDIĞINI bilmeyi
# gerektirir. Aksi hâlde nöbet doğru kodu suçlar — ve yanlış suçlayan bir
# nöbet, gevşetilerek değil DOĞRULAŞTIRILARAK onarılır.
REGEX_LITERAL = re.compile(
    r"""re\.(compile|finditer|findall|search|match|fullmatch)\(\s*r(['"])(.+?)\2""",
    re.S)

# `re.match`/`re.fullmatch` metnin başına çivilidir → yorumlanmış satırı
# zaten eşleştiremez.
CAPALI_KIPLER = {'match', 'fullmatch'}


def strings_okuyor_mu(kaynak: str) -> bool:
    """Dosya bir `.strings` dosyasına dokunuyor mu."""
    return '.strings' in kaynak or 'Localizable' in kaynak


def capasiz_desenler(kaynak: str) -> list:
    """Yorumlanmış kayda UYAN (yani çıpasız) desenleri döndür — ÇALIŞTIRARAK.

    Sınav kipi, desenin gerçek çağrı kipiyle eşleşir: `re.match` ile
    kullanılan desen `match` ile sınanır, ötekiler `search` ile.
    """
    bulunan = []
    for kip, _, desen in REGEX_LITERAL.findall(kaynak):
        # Yalnız `"..." = "..."` biçimli kayıt desenleriyle ilgileniyoruz.
        if '=' not in desen or desen.count('"') < 2:
            continue
        sina = 're_' + ('match' if kip in CAPALI_KIPLER else 'search')
        for bayrak in (0, re.M):
            try:
                d = re.compile(desen, bayrak)
            except re.error:
                continue
            f = d.match if sina == 're_match' else d.search
            # DAVRANIŞ TESTİ: ölüye uyuyor VE canlıya da uyuyorsa → çıpasız.
            # (Canlıya hiç uymayan desen zaten `.strings` kaydı okumuyordur.)
            if f(OLU_KAYIT) and f(CANLI_KAYIT):
                bulunan.append(f'{desen[:56]}  [re.{kip}]')
                break
    return bulunan


def main() -> int:
    ihlal: list = []
    bakilan = 0

    for p in sorted(ARAC.rglob('*.py')):
        if p.name == Path(__file__).name:
            continue
        try:
            s = p.read_text(encoding='utf-8')
        except (OSError, UnicodeDecodeError):
            continue
        if not strings_okuyor_mu(s):
            continue
        bakilan += 1
        # 🔴 MUAFİYET YOK — ve bu bir mutasyon kaçışından öğrenildi (2026-08-24).
        # İlk yazım `if 'strings_kayitlari' in s: continue` diyordu: ortak
        # modülü içe aktaran dosya güvenli sayılıyordu. M1 mutasyonu tam
        # oradan KAÇTI — `oku()` gövdesi çıpasız desene geri döndürüldü ama
        # `import` satırı yerinde kaldığı için nöbet dosyayı hiç incelemedi.
        # Bir sembolün İÇE AKTARILMASI, onun KULLANILDIĞININ kanıtı değildir
        # ([[feedback-var-olmak-anlamli-degil]]). Her dosya taranır.
        kacak = capasiz_desenler(s)
        if kacak:
            ihlal.append((p.relative_to(KOK), kacak))

    # ── VAKUM KORUMASI: hiç dosya bakılmadıysa nöbet KOŞMAMIŞ demektir.
    #    (Yol değişir, rglob boş döner, nöbet sessizce yeşil verir —
    #    [[feedback-vakum-basari]]: `all([])` her zaman True'dur.)
    if bakilan < 5:
        print(f'🔴 VAKUM: yalnız {bakilan} nöbet dosyası tarandı (≥5 beklenir).\n'
              f'   Kök yolu değişmiş olabilir: {ARAC}\n'
              '   Nöbet KOŞMADI — yeşil sayılmaz.')
        return 1

    if ihlal:
        print('🔴 ÇIPASIZ `.strings` AYRIŞTIRMASI:')
        for yol, desenler in ihlal:
            print(f'   ✕ {yol}')
            for d in desenler:
                print(f'       desen: {d}')
            print('       → YORUMLANMIŞ kayıtları canlı sayar. Ölçüldü: EN 8 · TR 8\n'
                  '         ölü anahtar. Çözüm: `tools/ortak/kaynak.py`ten\n'
                  '         `strings_kayitlari` içe aktar (tek kaynak).')
        return 1

    print(f'✅ .STRINGS ÇIPASI TEMİZ ({bakilan} nöbet dosyası tarandı · '
          'çıpasız ayrıştırma yok)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
