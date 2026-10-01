#!/usr/bin/env python3
"""
iOS SÖZLEŞME NÖBETİ — sunucu istemciye uyar, tersi değil (2026-08-25)

═══ ÇİVİLENEN YÖN KURALI ════════════════════════════════════════════════════
The Reader: *"Swift UI ve iOS'ta olan şeyler olacak, ona göre sunucu ve
server'ı işleyip geliştireceksin. Ben bu içeriği GÖRSEL OLARAK ÜRETTİM, sonra
server, sunucu ve backend üretildi. Sen UI/UX Swift'i EKSİLTME, GELİŞTİR."*

⇒ iOS **gerçeğin kaynağıdır**; backend onun hizmetkârıdır. Bir alan ayrışması
görüldüğünde varsayılan suçlu **sunucudur** ([[feedback_ios_once_gelir]]).

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`HarvestProfitsPreviewData` iOS'ta şu dört alanı ZORUNLU istiyordu —
`harvested` · `totalProfitUsd` · `fee.GOLD` · `fee.PCS` — ve sunucu ikisini
GÖNDERMİYORDU. Swift `JSONDecoder` eksik bir anahtarda **tüm yanıtı** reddeder
(`keyNotFound`), yani **bir alan eksikliği tek alanı değil BÜTÜN EKRANI
boşaltır**. Kusur aylarca sessiz kaldı çünkü hiçbir şey iki tarafı yan yana
koymuyordu: iki depo, iki dil, sıfır köprü.

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
iOS'ta `Decodable`/`Codable` bir tipin **opsiyonel olmayan** her alanı için:
o alan adı sunucu deposunda (src/**.ts + schema.prisma) **hiç geçmiyorsa**
KIRMIZI. Geçmiyorsa sunucu onu üretemiyor demektir; ve alan opsiyonel
olmadığı için decode tamamen düşer.

⚠ ÜÇ KÖR NOKTA ÖLÇÜLDÜ VE ELE ALINDI — ilk tarama **9 isabet** verdi,
hepsi yanlış pozitifti ([[feedback_ham_sayi_yaniltir]], bugün yedinci kez):

  1. **AYRIŞTIRICI KUSURU (6 isabet).** İlk yazım bir sonraki `struct`ta
     durumu SIFIRLAMIYORDU; `HistoryDetailParams` (yerel `Hashable`
     navigasyon tipi) alanları komşusu `TradeHistoryData`ya (Decodable)
     yazıldı. Artık her tip bildiriminde durum sıfırlanır ve YALNIZ
     bildiriminde `Decodable`/`Codable` geçen tipler izlenir.
  2. **ÖZEL `CodingKeys` (1 isabet).** `SubscriptionData.grantReported` bir
     TEL ALANI DEĞİL: `init(from:)` içinde `c.contains(.grant)` ile
     TÜRETİLİYOR ve `CodingKeys`te yok. Kendi sözleşmesini yazan tip bu
     nöbetin dışındadır.
  3. **OPSİYONEL EBEVEYN (2 isabet).** `LFATrigger.conditionType` zorunlu ama
     ebeveyni `triggers: [LFATrigger]?` opsiyonel — sunucu diziyi hiç
     göndermezse decode DÜŞMEZ. Bunlar KIRMIZI değil UYARI: gizli değil, ama
     bugün ekran boşaltmıyor.

  4. **PAKET İÇİ KAYNAK (2026-09-22, M1-B3).** Her `Decodable` bir TEL
     TİPİ değildir. `SKBilgiKatalog`ın çözdüğü JSON sunucudan GELMEZ:
     uygulamanın kendi paketinde durur (`SK/Bilgi/icerik`, Reader kararı
     K1=A) ve ⓘ sayfaları ağsız açılsın diye oradadır. Böyle bir tipin
     alanını sunucu deposunda aramak, yanlış soruyu sormaktır — ve
     "sunucuya alan ekle" tavsiyesi o soruya verilmiş yanlış cevap olurdu.
     Bu tipler tip bildiriminin ÜSTÜNDEKİ yorum bloğuna `SÖZLEŞME:
     PAKET-İÇİ` mührü yazarak kapsam dışına çıkar. Mühür BEDAVA DEĞİLDİR:
     bir yorumdur, `git diff`te görünür, gerekçesi yanındadır — ve yanlış
     yere konursa gerçek bir tel tipini kör eder. Tel tipi ile paket tipini
     ayıran soru tektir: *bu JSON bir ağ yanıtı mı?*

     🔴 MÜHÜR MANDALLIDIR (2026-09-22, bulgu #36). İlk yazımda mühür
     SAYISIZ ve TABANSIZDI: herkes kendi tipine yorum yazıp kendine muafiyet
     verebiliyordu ve nöbet bunu hiç söylemiyordu — yani "sunucuda yok"
     kırmızısını susturmanın bedava yolu açıktı. Artık nöbet her koşuda
     mühürlü tipleri SAYAR ve ADLARIYLA basar; sayı `paket_ici_muhur_taban.txt`
     tabanını aşarsa KIRMIZI. Taban yalnız GEREKÇE SATIRIYLA artar; sayı
     düşerse nöbet "TABAN SIKILABİLİR" der. Taban dosyası YOKSA nöbet onu
     kendisi yazıp yeşil DÖNMEZ — "VAKUM: taban yok" KIRMIZISI verir
     ([[feedback_vakum_basari]]).

⚠ KAPSAM SINIRI (yazılı): ad araması VARLIK ölçer, ANLAM değil. Sunucuda aynı
adı taşıyan alakasız bir değişken de "geçiyor" sayılır ⇒ bu nöbet bir TAVAN
verir. Gerçek kanıt, uçtan uca decode testidir (emsal:
`tests/leverage/harvest-preview-ios-sozlesmesi.test.ts`).

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import os
import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS = KOK / 'CryptoHighway'
SRV = ortak_kok("ev")
MUHUR_TABAN = Path(__file__).with_name('paket_ici_muhur_taban.txt')

TIP_BASI = re.compile(
    r'^\s*(?:public\s+|internal\s+|private\s+|fileprivate\s+)?(?:final\s+)?'
    r'(struct|class|enum|extension)\s+(\w+)\s*(:[^{]*)?'
)
ALAN = re.compile(r'^\s*let\s+(\w+)\s*:\s*([A-Za-z0-9_\[\]\.]+)(\??)')
DECODABLE = re.compile(r'\b(Decodable|Codable)\b')
OZEL_ANAHTAR = re.compile(r'\benum\s+CodingKeys\b|\binit\s*\(\s*from\s+decoder')
# Ebeveyn opsiyonelliği: `let x: [Tip]?` ya da `let x: Tip?`
OPSIYONEL_KULLANIM = re.compile(r'let\s+\w+\s*:\s*\[?(\w+)\]?\?')


_TS_BLOK = re.compile(r'/\*[\s\S]*?\*/')
_TS_SATIR = re.compile(r'(?m)^\s*//.*$|(?<=[;,)\s])//[^\n]*$')


def sunucu_metni() -> str:
    """Sunucu kaynağı — YORUMLAR AYIKLANMIŞ.

    🔴 M2 MUTASYONU BURADAN KAÇTI (2026-08-25): sunucudan `totalProfitUsd`
    alanını SÖKTÜM ve nöbet YEŞİL kaldı — çünkü alanın adı hemen üstündeki
    GEREKÇE YORUMUNDA geçmeye devam ediyordu. Yani bir alanı silip yerine
    "bu alanı neden sildik" diye yazmak, nöbeti kör ediyordu.
    Bu deponun en sık tekrarlayan kusuru ([[feedback_vakum_basari]] ailesi):
    **yorum kod sanıldı.** Aynı ders `tools/ortak/kaynak.py`nin doğuş sebebi.
    """
    parcalar = []
    for kok, desen in _tarama_kokleri():
        for p in kok.rglob(desen):
            if 'node_modules' in str(p):
                continue
            try:
                ham = p.read_text(encoding='utf-8', errors='ignore')
            except OSError:
                continue
            parcalar.append(_TS_SATIR.sub('', _TS_BLOK.sub('', ham)))
    return '\n'.join(parcalar)


def _tarama_kokleri() -> list:
    """Sunucu kaynağının TARANACAK KÖKLERİ — ana checkout **ve** worktree'ler.

    🔴 KAPSAM KUSURU, 2026-08-31'de ölçülerek bulundu: bu nöbet yalnız ana
    checkout'un ÇALIŞMA AĞACINA bakıyordu. Ama sunucu işi bir **git
    worktree**'de yürüyor (`.claude/worktrees/*`) ve oradan `main`e itiliyor;
    ana checkout `git pull` edilene kadar **bayat** kalıyor.

    Sonuç: sunucuda ZATEN VAR OLAN ve `main`e İNMİŞ bir alan için nöbet
    *"iOS SÖZLEŞMESİ KIRIK"* dedi ve doğru bir push'u reddetti. Yani nöbet
    ölçtüğü şeye değil, **başka bir klasörün tazeliğine** tepki veriyordu
    ([[feedback_vakum_basari]]: *"nöbet ölçtüğü şeyden başkasına tepki
    veriyordu"* — aynı aile, bu kez ters yönde: sahte KIRMIZI).

    ⚠ VE BU BİR GEVŞETME DEĞİL: worktree'ler aynı deponun aynı `main`ine
    iten çalışma kopyalarıdır; oradaki bir alan yarın canlıya iner. Nöbetin
    sorusu *"sunucu bu alanı sağlıyor mu"* — cevabı hâlâ kaynaktan okunuyor,
    yalnız kaynağın TAMAMINDAN.
    """
    kokler = []
    for taban in (SRV, *sorted((SRV / '.claude' / 'worktrees').glob('*')), *_kopru_worktree()):
        for alt, desen in (('src', '*.ts'), ('prisma', '*.prisma')):
            kok = taban / alt
            if kok.is_dir():
                kokler.append((kok, desen))
    return kokler


def _kopru_worktree() -> list:
    """Paralel sunucu dalının worktree'si — köprünün `--yol` kipi (2026-09-25).

    Yukarıdaki worktree gerekçesinin aynısı, tek farkla: bir iOS dalı sunucu
    dalıyla PARALEL yürüdüğünde (ör. `sk-kaynak` ↔ `../Server-kaynak`) o
    worktree `.claude/worktrees` altında değil, deponun KARDEŞİDİR. Yeri
    `SK_SUNUCU_WORKTREE=<kardeş klasör>` ile verilir ve yalnız
    `tools/ortak/sunucu_koprusu.sh --yol` çözer (tek kural, tek yer). Değişken
    yoksa liste boştur: nöbet bugünkü gibi yalnız ana checkout'a bakar.
    Değişken var ama köprü çözemiyorsa `None` döner ve nöbet ÖLÇÜLEMEDİ der
    — yanlış yazılmış bir ad sessizce "ana checkout yeter"e dönüşmez.
    """
    if not os.environ.get('SK_SUNUCU_WORKTREE'):
        return []
    r = subprocess.run(['bash', str(KOK / 'tools' / 'ortak' / 'sunucu_koprusu.sh'), '--yol'],
                       capture_output=True, text=True)
    yol = Path(r.stdout.strip()) if r.returncode == 0 else None
    if yol is None or not (yol / 'src').is_dir():
        raise SystemExit(f'🔴 ÖLÇÜLEMEDİ: SK_SUNUCU_WORKTREE çözülemedi — '
                         f'{(r.stderr or r.stdout).strip() or "src yok"}')
    return [yol]


def muhur_tabani():
    """`paket_ici_muhur_taban.txt`in ilk yorumsuz satırındaki sayı.

    Dosya yoksa ya da sayı okunamıyorsa None — çağıran bunu KIRMIZI sayar;
    tabanı kendisi YAZMAZ (kendi kendine yazıp yeşil dönen nöbet vakumdur).
    """
    if not MUHUR_TABAN.is_file():
        return None
    for l in MUHUR_TABAN.read_text(encoding='utf-8').splitlines():
        l = l.strip()
        if not l or l.startswith('#'):
            continue
        try:
            return int(l.split()[0])
        except ValueError:
            return None
    return None


def main() -> int:
    if not (SRV / 'src').is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: sunucu deposu yok ({SRV}) — '
              '"bakamadım" ile "temiz" aynı değildir.')
        return 1

    hepsi = sunucu_metni()
    if len(hepsi) < 500_000:
        print(f'🔴 VAKUM: sunucu metni yalnız {len(hepsi)} karakter (≥500k beklenir) — '
              'tarama yolu bozulmuş olabilir.')
        return 1

    swift = sorted(IOS.rglob('*.swift'))
    if len(swift) < 400:
        print(f'🔴 VAKUM: {len(swift)} Swift dosyası (≥400 beklenir).')
        return 1

    # Opsiyonel olarak KULLANILAN tipler: onların alanları decode'u düşürmez.
    opsiyonel_tipler: set = set()
    kodlar = {}
    for p in swift:
        k = yorumsuz(p.read_text(encoding='utf-8', errors='ignore'))
        kodlar[p] = k
        opsiyonel_tipler.update(OPSIYONEL_KULLANIM.findall(k))

    kirmizi: list = []
    uyari: list = []
    bakilan = 0

    # ── MÜHÜRLÜ KLASÖRLER — ölçülerek bulunur, elle yazılmaz ────────────
    # Bir klasörde `MÜHÜRLÜ — ULAŞILAMAZ YÜZEY` mührü taşıyan dosya varsa VE
    # o klasörün hiçbir tipi dışarıdan çağrılmıyorsa, klasördeki DTO'lar
    # bugün hiçbir yanıtı çözmez. İkinci şart olmadan mühür bir PROMİSTİR;
    # ikisiyle birlikte bir ÖLÇÜMDÜR.
    #
    # ⚠ MÜHÜR HAM METİNDEN OKUNUR. `kodlar` yorumları SÖKÜLMÜŞ hâlidir ve
    #   mühür bir YORUMDUR — sökülmüş metinde aranırsa hiçbir zaman bulunmaz
    #   ve muafiyet sessizce hiç çalışmaz (ilk yazımda tam bu oldu).
    # ── PAKET İÇİ KAYNAK MÜHRÜ (kör nokta 4) ────────────────────────────
    # ⚠ HAM METİNDEN OKUNUR. `kodlar` yorumları sökülmüş hâldir ve mühür bir
    #   YORUMDUR — sökülmüş metinde aranırsa muafiyet sessizce hiç çalışmaz.
    #   Bu dosyanın hemen aşağıdaki mühür okuyucusu aynı hatayı bir kez
    #   yapmış ve başlığına yazmıştı; ikinci kez yapılmıyor.
    PAKET_MUHRU = 'SÖZLEŞME: PAKET-İÇİ'
    paket_ici: dict[Path, set] = {}
    for q in kodlar:
        ham_q = q.read_text(encoding='utf-8', errors='ignore')
        if PAKET_MUHRU not in ham_q:
            continue
        ls_q = ham_q.split('\n')
        muhurlu = set()
        for i, l in enumerate(ls_q):
            mm = re.match(
                r'\s*(?:private\s+|fileprivate\s+|internal\s+|public\s+)?'
                r'(?:struct|class)\s+(\w+)\b', l)
            if not mm:
                continue
            # Bildirimin ÜSTÜNDEKİ ardışık yorum bloğu — mühür oraya yazılır,
            # yani tipin kendi künyesine. Dosyanın herhangi bir yerindeki bir
            # mühür komşu tipleri kapatamaz.
            j, blok = i - 1, []
            while j >= 0 and ls_q[j].strip().startswith('//'):
                blok.append(ls_q[j])
                j -= 1
            if PAKET_MUHRU in '\n'.join(blok):
                muhurlu.add(mm.group(1))
        if muhurlu:
            paket_ici[q] = muhurlu

    # ── MÜHÜR MANDALI (bulgu #36) — mühür sayılır, adıyla basılır ─────────
    muhur_listesi = sorted(
        f'{q.relative_to(IOS)} · {t}'
        for q, tipler in paket_ici.items() for t in tipler
    )
    muhur_sayisi = len(muhur_listesi)
    muhur_taban = muhur_tabani()
    muhur_kirmizi: list = []
    muhur_notu = ''
    if muhur_taban is None:
        muhur_kirmizi.append(
            f'VAKUM: taban yok — {MUHUR_TABAN.name} bulunamadı ya da sayı '
            'okunamadı. Nöbet tabanı kendisi YAZMAZ; mühür sayısı '
            f'({muhur_sayisi}) gerekçesiyle elle işlenir.')
    elif muhur_sayisi > muhur_taban:
        muhur_kirmizi.append(
            f'PAKET-İÇİ MÜHRÜ ARTTI: {muhur_sayisi} > taban {muhur_taban}. '
            'Mühür bir muafiyettir; yeni tip gerçekten paket içiyse '
            f'{MUHUR_TABAN.name}ye GEREKÇE SATIRIYLA işlenir.')
    elif muhur_sayisi < muhur_taban:
        muhur_notu = (f'🟢 PAKET-İÇİ TABAN SIKILABİLİR: {muhur_sayisi} < taban '
                      f'{muhur_taban} — {MUHUR_TABAN.name}yi düşür')

    MUHUR = 'MÜHÜRLÜ — ULAŞILAMAZ YÜZEY'
    muhurlu_klasorler = {
        q.parent for q in kodlar
        if MUHUR in q.read_text(encoding='utf-8', errors='ignore')
    }
    kapali_klasorler = set()
    for klasor in muhurlu_klasorler:
        icerideki_tipler = set()
        for q, k in kodlar.items():
            if q.parent != klasor:
                continue
            for mm in TIP_BASI.finditer(k):
                if mm.group(1) in ('struct', 'class', 'enum'):
                    icerideki_tipler.add(mm.group(2))
        disarida = False
        for q, k in kodlar.items():
            if q.parent == klasor:
                continue
            for t in icerideki_tipler:
                if re.search(rf'\b{re.escape(t)}\s*\(', k):
                    disarida = True
                    break
            if disarida:
                break
        if not disarida:
            kapali_klasorler.add(klasor)

    for p, kod in kodlar.items():
        satirlar = kod.split('\n')
        cur = None
        cur_gövde: list = []
        for i, l in enumerate(satirlar):
            m = TIP_BASI.match(l)
            if m:
                cur = (m.group(2)
                       if m.group(1) in ('struct', 'class')
                       and DECODABLE.search(m.group(3) or '')
                       else None)
                # Tipin gövdesi: bir sonraki tip bildirimine kadar.
                # 🔴 GÖVDE PENCERESİ İÇ İÇE `enum`da DURMAZ — M3 mutasyonu
                # tam burada kaçtı: `private enum CodingKeys` bir TİP
                # BİLDİRİMİDİR ve pencere onu görünce kapanıyordu, yani
                # tipin KENDİ sözleşmesini yazdığı satırı okumadan önce
                # duruyordu. Muafiyetin kendisi, muafiyetin kanıtını kesiyordu.
                # Pencere yalnız KARDEŞ tipte (struct/class/extension) kapanır.
                cur_gövde = []
                if cur:
                    for j in range(i + 1, min(len(satirlar), i + 160)):
                        mj = TIP_BASI.match(satirlar[j])
                        if mj and mj.group(1) in ('struct', 'class', 'extension'):
                            break
                        cur_gövde.append(satirlar[j])
                continue
            if cur is None:
                continue
            a = ALAN.match(l)
            if not a:
                continue
            ad, tip, opt = a.group(1), a.group(2), a.group(3)
            if opt == '?' or '=' in l:
                continue
            bakilan += 1
            # Paket içi kaynak: bu JSON bir ağ yanıtı değil (kör nokta 4).
            if cur in paket_ici.get(p, ()):
                continue
            # Kendi sözleşmesini yazan tip bu nöbetin dışındadır.
            if OZEL_ANAHTAR.search('\n'.join(cur_gövde)):
                continue
            if re.search(rf'\b{re.escape(ad)}\b', hepsi):
                continue
            kayit = (f'{p.relative_to(IOS)} · `{cur}.{ad}: {tip}`')
            if p.parent in kapali_klasorler:
                uyari.append(
                    kayit + '  (MÜHÜRLÜ+ULAŞILAMAZ klasör, dış çağrı 0 — bugün '
                    'hiçbir yanıtı çözmüyor; kasa inince SUNUCUYA eklenir)')
            elif cur in opsiyonel_tipler:
                uyari.append(kayit + '  (ebeveyni OPSİYONEL — bugün düşürmez)')
            else:
                kirmizi.append(
                    f'{kayit}\n'
                    '       iOS bu alanı ZORUNLU istiyor, sunucuda HİÇ geçmiyor.\n'
                    '       Swift `JSONDecoder` eksik anahtarda TÜM yanıtı reddeder —\n'
                    '       bir alan eksikliği BÜTÜN EKRANI boşaltır.\n'
                    '       ⇒ Yön kuralı: alan SUNUCUYA eklenir; iOS modeli kısılmaz.'
                )

    def muhur_bas():
        taban_yazi = '—' if muhur_taban is None else str(muhur_taban)
        print(f'   · PAKET-İÇİ MÜHÜR: {muhur_sayisi} tip (taban {taban_yazi})')
        for x in muhur_listesi:
            print(f'       - {x}')
        if muhur_notu:
            print(f'   {muhur_notu}')

    if kirmizi or muhur_kirmizi:
        print(f'🔴 iOS SÖZLEŞMESİ KIRIK: {len(kirmizi) + len(muhur_kirmizi)}')
        for x in muhur_kirmizi:
            print(f'   ✕ {x}')
        for x in kirmizi:
            print(f'   ✕ {x}')
        for x in uyari:
            print(f'   ⚠ {x}')
        muhur_bas()
        return 1

    print(f'✅ iOS SÖZLEŞMESİ TEMİZ — {bakilan} zorunlu alan sunucuya karşı ölçüldü')
    muhur_bas()
    for x in uyari:
        print(f'   · ⚠ LATENT (ebeveyn opsiyonel, bugün ekran boşaltmıyor): {x}')
    print('   · ⚠ SINIR: ad araması VARLIK ölçer, ANLAM değil — gerçek kanıt '
          'uçtan uca decode testidir.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
