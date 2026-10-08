#!/usr/bin/env python3
"""
ANAYASA KAPI KAYDI NÖBETİ — kaydın kendisi bayatlayamaz (2026-08-25)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`piksel/anayasa.json` 3.691 kural taşıyor ve her kuralda `mevcutKapi` alanı
var: *"bu kuralı denetleyen bir kapı VAR mı"*. O alan, kural ÇIKARILDIĞI GÜN
yazıldı — ve o günden beri elle güncellenmedi.

Ölçüldü (2026-08-25): nöbet/test dosyalarında **41 benzersiz GEREK id'si**
adıyla anılıyor. Bunların **25'i** anayasada hâlâ `mevcutKapi: "YOK"` diyor.
Yani kayıt, kendi deposunun yazdığı kapıları görmüyor:

    GEREK-0028/0029/0035  → `submission_plist_guard.py`   (üçü de "YOK" yazılı)
    GEREK-0272            → `restore_dallari_guard.py`
    GEREK-0159/0285       → `compliance_metin_guard.py`
    GEREK-0069/0247       → `gizlilik_ugc_guard.py`
    GEREK-0075           → `yas-esigi-tek-kapi.test.ts`
    … ve 16 tane daha

🔴 **VE BU YANLIŞ YÖNE ÇALIŞAN BİR HATADIR.** Bayat kayıt, bir sonraki turu
ZATEN YAPILMIŞ işe gönderir. Bu turda tam olarak o oldu: denetim
"compliance sınıfında 12 kanıtlı kapısız kural" dedi; ölçüm 12'sinin
12'sinin de kapısı olduğunu buldu. *Bayat bir denetim dosyası,
denetimsizlikten pahalıdır* — çünkü denetimsizlik en azından yalan söylemez.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. Bir GEREK id'si bir KAPI DOSYASINDA anılıyorsa, anayasadaki kaydı
   `mevcutKapi: "YOK"` diyemez. Der ise KIRMIZI: *"kaydı güncelle"*.
2. KAPI DOSYASI = `tools/**` · `tests/**` · `scripts/**`.
   🔴 `src/**` SAYILMAZ ve bu ayrım bilinçli: bir kuralın UYGULAMADA anılması
   niyettir, kapı değil. `GEREK-1194` hem `subscription-purchase.service.ts`
   hem `subscription-purchase.test.ts` içinde geçiyor — kapı olan ikincisi.
   *Uygulama ≠ kapı; bir kural kendi kendini denetleyemez.*
3. KAPSAM SESSİZ KALMAZ: kaç kuralın kapıda anıldığı HER KOŞUDA basılır.
   41/3.691 küçük bir sayıdır ve küçük olduğu görünmelidir — "anayasa
   uygulanıyor" cümlesi ancak bu sayı büyüdükçe doğrulanır.

⚠ SINIR DÜRÜSTLÜĞÜ: bu nöbet "kapı VAR" der, "kapı DOĞRU" demez. Anmak
çivilemek değildir — `anayasa-kapi-olcumu`nun kendi dersi bunu yazıyor:
`GEREK-0272` sembol eşleşmesiyle KAPILI sayılmıştı, mutasyonda 90 nöbetin
hiçbiri kırmızı yanmamıştı. Tek geçerli kanıt MUTASYONDUR. Bu nöbet yalnız
KAYDIN bayatlamasını engeller.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import json
import io
import re
import tokenize
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = Path(__file__).resolve().parents[2]
SRV = ortak_kok("ev")
ANAYASA = Path.home() / '.claude' / 'plans' / 'piksel' / 'anayasa.json'

GEREK = re.compile(r'GEREK-(\d{4})')
# Kapı dosyaları — `src/` BİLEREK YOK (bkz. sözleşme madde 2).
KAPI_DESENLERI = [
    (IOS, ['tools/**/*.py', 'scripts/**/*.sh', 'scripts/**/*.ts']),
    (SRV, ['tests/**/*.ts', 'tools/**/*.py', 'scripts/**/*.ts']),
]
# Uygulama dosyaları — anılma KAYDEDİLİR ama kapı SAYILMAZ.
UYGULAMA_DESENLERI = [(SRV, ['src/**/*.ts']), (IOS, ['CryptoHighway/**/*.swift'])]

KAPISIZ_ONEK = 'YOK'


# ─────────────────────────────────────────────────────────────────────────────
# KAYIT ESASTIR — anmanın NESİR olduğu, kaydın BİLEREK "YOK" dediği id'ler.
#
# Reader hükmü (2026-09-21): "anayasa kaydı esastır, eski ajanın 2026-09-08
# düzeltmesi geçerlidir. Nöbeti kayda hizala."
#
# GEREK-0697 (LFA mekanikleri DONUK'tur: combo, drop oranları, tier eşikleri,
# quantum, faz süresi, cap, şelale) `kapi_iddiasi_kapisi.py`de geçiyor — ama
# KODDA değil, o dosyanın DOCSTRING'inde ve üstelik 2026-09-08 düzeltmesinin
# ÖRNEĞİ olarak: "kendi kendini çürüten kayıt YASAK: GEREK-0697 bugün
# 'VAR — feedback_lfa_locked doktrini (otomatik kapı YOK)' diyor. Bir 'VAR'ın
# içinde 'kapı YOK' yazamaz; o kayıt YOK kovasına aittir."
#
# Yani anayasadaki "YOK" bu nöbetin avladığı BAYAT alan değil: tarihi olan,
# bilerek verilmiş bir hüküm. Bu dosyanın kendi sınırı da aynını söyler:
# "anmak çivilemek değildir". LFA koduna dokunulmadı ve dokunulmayacak.
#
# 🔴 KALICI DEĞİL — KENDİ KOŞULUYLA ÖLÜR. Muafiyet yalnız anma NESİRDE kaldığı
# sürece yaşar. Biri GEREK-0697'yi gerçek bir kapının KODUNA yazdığı gün
# (yorum/docstring dışında) muafiyet düşer ve nöbet yine kırmızı yanar.
# Ölçüsü `_kodda_mi()`: Python'da tokenize ile yorum ve docstring atılır,
# TS/JS/Swift'te // ve /* */ silinir. Mutasyonla kanıtlandı (2026-09-21).
#
# ⚠ ALTI ID, TEK SINIF (2026-09-21 ölçümü): bu nöbetin "kapı VAR" dediği
# anmaların hepsi NESİRDE. Önce beşinin anayasa kaydını "düzelttim" ve
# `kapi_tanimi_kapisi` onu anında yakaladı: iki defter arasındaki çelişki
# 92 → 96'ya çıktı, çünkü `kapi-dogrulama.json` aynı kalemler için KISMEN /
# KAPI-YOK diyor. Kayıt bayat değildi; ÖLÇÜM yanlıştı. Anayasa yedekten geri
# alındı (çelişki 92'ye döndü) ve hüküm burada, nöbetin içinde yazıldı.
# 1.3'ün defterleri ARŞİVDİR — 2.0 onları yeniden yazmaz, doğru okur.
# 🔴 SAYI MANDALI (2026-09-23 · denetim M1-B #30, Reader kararı).
#   Denetim bulgusu: muafiyet Reader'ın onayladığı TEK kimlikten altıya
#   sessizce genişlemişti — beşi Reader'a sorulmadan eklenmişti. Reader
#   2026-09-23'te altısını da ONAYLADI (gerekçe: anmalar nesirde, anayasanın
#   "YOK" demesi doğru; istisnayı kaldırmak anayasaya yalan bir "VAR"
#   yazdırırdı). Eksik süreçteydi, o yüzden kapanış bir MANDALDIR:
#   · KAYIT_ESAS en çok KAYIT_ESAS_TABAN kimlik taşır; yedinci KIRMIZI.
#   · her kaydın gerekçesi "Reader" onayını ADIYLA taşır; taşımayan KIRMIZI.
#   Taban yalnız düşer (bir kimlik kodda anılıp muafiyetten çıkınca); artması
#   ancak Reader onayı ve aynı commit'te gerekçeyle olur.
#   Mutasyonla kanıtlı: tools/numbers/anayasa_kapi_kaydi_mutasyon.py.
KAYIT_ESAS_TABAN = 6
KAYIT_ESAS = {
    'GEREK-0697': "LFA donukluğu · anma kapi_iddiasi_kapisi.py DOCSTRING'inde "
                  "(2026-09-08 düzeltmesinin örneği) · Reader hükmü 2026-09-21",
    'GEREK-0030': "anma hukuki-sayfa-kapisi.test.ts'te NESİRDE · kapi-dogrulama KISMEN diyor · Reader onayı 2026-09-23",
    'GEREK-0123': "anma hukuki-sayfa-kapisi.test.ts'te NESİRDE · kapi-dogrulama KISMEN diyor · Reader onayı 2026-09-23",
    'GEREK-1378': "anma kapi_iddiasi_kapisi.py DOCSTRING'inde · kapi-dogrulama KISMEN diyor · Reader onayı 2026-09-23",
    'GEREK-2932': "anma kapi_iddiasi_kapisi.py DOCSTRING'inde · kapi-dogrulama KAPI-YOK diyor · Reader onayı 2026-09-23",
    'GEREK-3691': "anma kapi_iddiasi_kapisi.py DOCSTRING'inde · kapi-dogrulama'da kayıt YOK · Reader onayı 2026-09-23",
}


def _kod_metni(p: Path, m: str) -> str:
    """Dosyanın yorum ve docstring'i ATILMIŞ hâli — 'kodda geçiyor mu' için."""
    if p.suffix == '.py':
        try:
            parcalar = []
            for tk in tokenize.generate_tokens(io.StringIO(m).readline):
                if tk.type == tokenize.COMMENT:
                    continue
                if tk.type == tokenize.STRING and tk.string[:3] in ('"""', "'''"):
                    continue
                parcalar.append(tk.string)
            return '\n'.join(parcalar)
        except Exception:
            return re.sub(r'#.*', '', m)
    if p.suffix in ('.ts', '.tsx', '.js', '.swift'):
        m = re.sub(r'/\*.*?\*/', '', m, flags=re.S)
        return re.sub(r'//.*', '', m)
    return m


def _kodda_mi(gid: str, dosyalar: set) -> bool:
    """`gid` bu dosyaların KODUNDA (nesir dışında) geçiyor mu."""
    for kok, globs in KAPI_DESENLERI:
        if not kok.is_dir():
            continue
        for g in globs:
            for p in kok.glob(g):
                if p.name not in dosyalar or not p.is_file():
                    continue
                try:
                    m = p.read_text(encoding='utf-8', errors='ignore')
                except OSError:
                    continue
                if gid in _kod_metni(p, m):
                    return True
    return False


def tara(desenler: list) -> dict:
    """GEREK id → o id'yi anan dosya adları."""
    bulunan: dict = {}
    for kok, globs in desenler:
        if not kok.is_dir():
            continue
        for g in globs:
            for p in kok.glob(g):
                if 'node_modules' in str(p) or '__pycache__' in str(p):
                    continue
                # 🔴 KENDİNİ SAYMAZ — ve bu M0'da yakalandı: bu dosyanın
                # docstring'i örnek olarak GEREK-0028/0069 anıyor ve nöbet
                # onları "kapılı" saydı. Bir nöbetin KENDİ BELGESİ bir kapı
                # değildir; sayarsa, hakkında yazdığı her kuralı kapatmış
                # gibi görünür. (Emsal: `muhur_envanter_guard`ın kendi damga
                # yorumunu "kullanım" sayması.)
                if p.resolve() == Path(__file__).resolve():
                    continue
                try:
                    metin = p.read_text(encoding='utf-8', errors='ignore')
                except OSError:
                    continue
                for n in set(GEREK.findall(metin)):
                    bulunan.setdefault(f'GEREK-{n}', set()).add(p.name)
    return bulunan


def main() -> int:
    # Mandal, ağaca bakmadan ÖNCE: muafiyet listesinin kendisi denetlenir.
    if len(KAYIT_ESAS) > KAYIT_ESAS_TABAN:
        print(f'🔴 KAYIT_ESAS GENİŞLEDİ: {len(KAYIT_ESAS)} kimlik > taban '
              f'{KAYIT_ESAS_TABAN} — onaysız muafiyet. Reader onayı olmadan '
              'kimlik eklenmez (denetim M1-B #30).')
        return 1
    onaysiz = sorted(g for g, n in KAYIT_ESAS.items() if 'Reader' not in n)
    if onaysiz:
        print(f'🔴 KAYIT_ESAS ONAYSIZ KİMLİK: {", ".join(onaysiz)} — gerekçe '
              'Reader onayını adıyla taşımıyor.')
        return 1
    if not ANAYASA.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: {ANAYASA} yok — "bakamadım" ile "temiz" aynı değildir.')
        return 1
    try:
        kurallar = json.loads(ANAYASA.read_text(encoding='utf-8'))['kurallar']
    except Exception as e:  # noqa: BLE001
        print(f'🔴 ANAYASA OKUNAMADI: {e}')
        return 1

    idx = {k['id']: k for k in kurallar}

    # ── VAKUM KAPILARI: aracın başarısızlığı başarısıyla aynı şekle sahip olamaz.
    if len(idx) < 3000:
        print(f'🔴 VAKUM: anayasada yalnız {len(idx)} kural okundu (≥3000 beklenir).')
        return 1
    # 🔴 VAKUM — ÖLÇÜLEN AĞAÇ BOŞSA BU NÖBET ÖLÇMÜYOR (2026-09-21).
    # Kapı dosyaları İKİ depodan toplanıyor (IOS + SUNUCU). Boş bir iOS
    # ağacında sunucu tarafı tek başına eşiği doldurduğu için nöbet "temiz"
    # diyebiliyordu: vakum sınavında KÖR göründü. Bir nöbet, hakkında hüküm
    # verdiği ağaç yokken yeşil yanamaz ([[feedback-vakum-basari]]).
    _ios_kapi = tara([(IOS, KAPI_DESENLERI[0][1])])
    if not _ios_kapi:
        print('🔴 VAKUM: ölçülen ağaçta (iOS) tek bir kapı dosyası bile GEREK anmıyor — '
              'bu nöbet ÖLÇMÜYOR. Sunucu tarafı tek başına hüküm veremez.')
        return 1
    # 🔴 VAKUM — HÜKÜM iOS UYGULAMA AĞACINA BAĞLI (2026-09-28 · vakum tabanı 6 → 5).
    # Yukarıdaki kapı `tools/`a bakıyordu; vakum sınavı `tools/`u KOPYALADIĞI
    # için boş ağaçta da doluydu ve nöbet KÖR kaldı. Bu nöbetin iOS'taki
    # AYRIMI (sözleşme madde 2: uygulama ≠ kapı) `CryptoHighway/**/*.swift`i
    # okur; o ağaçta tek bir GEREK anması yoksa ayrım yapılamaz — "yalnız
    # uygulamada anılan" satırı sessizce 0 basar. Bugün 28 Swift dosyası anıyor.
    _ios_uygulama = tara([(IOS, UYGULAMA_DESENLERI[1][1])])
    if not _ios_uygulama:
        print('🔴 VAKUM: iOS uygulama ağacında (CryptoHighway/**/*.swift) tek bir '
              'GEREK anması yok — uygulama ≠ kapı ayrımı ÖLÇÜLEMEDİ.')
        return 1

    kapida = tara(KAPI_DESENLERI)
    if len(kapida) < 20:
        print(f'🔴 VAKUM: kapı dosyalarında yalnız {len(kapida)} GEREK anıldı '
              '(≥20 beklenir) — tarama yolu bozulmuş olabilir.')
        return 1
    if not SRV.is_dir():
        print(f'🔴 VAKUM: sunucu deposu bulunamadı ({SRV}) — kapıların yarısı taranmadı.')
        return 1

    bayat = []
    esas_gecenler: list = []
    for gid, dosyalar in sorted(kapida.items()):
        k = idx.get(gid)
        if k is None:
            bayat.append(
                f'{gid} bir kapıda anılıyor ({", ".join(sorted(dosyalar)[:3])}) ama '
                'ANAYASADA YOK — ya id yanlış yazıldı ya kural silindi.'
            )
            continue
        if str(k.get('mevcutKapi', '')).strip().upper().startswith(KAPISIZ_ONEK):
            # KAYIT ESASTIR (Reader 2026-09-21) — ama yalnız anma NESİRDE kaldığı
            # sürece. Kodda geçtiği an muafiyet DÜŞER: kendi koşuluyla ölür.
            if gid in KAYIT_ESAS and not _kodda_mi(gid, dosyalar):
                esas_gecenler.append(f'{gid} — {KAYIT_ESAS[gid]}')
                continue
            bayat.append(
                f'{gid} KAYIT BAYAT: anayasa `mevcutKapi: "YOK"` diyor ama kapı VAR — '
                f'{", ".join(sorted(dosyalar)[:3])}\n'
                f'       kural: {str(k.get("kural"))[:96]}\n'
                '       ⇒ `anayasa.json` kaydını güncelle. Bayat kayıt, bir sonraki turu\n'
                '         ZATEN YAPILMIŞ işe gönderir — denetimsizlikten pahalıdır.'
            )

    if esas_gecenler:
        # 🔴 SESSİZ MUAFİYET YOKTUR: geçen her id, gerekçesiyle HER KOŞUDA basılır.
        # Görünmeyen bir istisna, bir süre sonra kuralın kendisi sanılır.
        print(f'ⓘ KAYIT ESAS ({len(esas_gecenler)}) — kayıt bilerek "YOK" diyor, anma nesirde:')
        for x in esas_gecenler:
            print(f'   · {x}')
    if bayat:
        print(f'🔴 ANAYASA KAPI KAYDI BAYAT: {len(bayat)}')
        for x in bayat:
            print(f'   ✕ {x}')
        return 1

    uygulamada = tara(UYGULAMA_DESENLERI)
    yalniz_uygulama = sorted(set(uygulamada) - set(kapida))
    print(f'✅ ANAYASA KAPI KAYDI GÜNCEL ({len(kapida)} kural bir KAPIDA anılıyor)')
    print(f'   · kapsam: {len(kapida)}/{len(idx)} kural — '
          f'%{100 * len(kapida) / len(idx):.1f}. Küçük olduğu GÖRÜNSÜN diye basılır.')
    if yalniz_uygulama:
        # Kapı değil ama kayıt: bir kural yalnız uygulamada anılıyorsa, o bir
        # NİYET beyanıdır ve kapısı hâlâ yazılmamıştır.
        print(f'   · ⚠ yalnız UYGULAMADA anılan (kapı DEĞİL): {len(yalniz_uygulama)} → '
              f'{", ".join(yalniz_uygulama[:6])}')
    print('   · ⚠ SINIR: "anılıyor" ≠ "çivilenmiş". Tek geçerli kanıt MUTASYONDUR.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
