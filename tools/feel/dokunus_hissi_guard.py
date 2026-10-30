#!/usr/bin/env python3
"""
DOKUNUŞ HİSSİ CIRCIRI — [203] sırasının ölçülebilir hâli (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Reader'ın kararı: *"başlangıç olarak Forge diyorum ama **hepsine sırayla
gireceğiz**."* Bu bir tek-seferlik kalem değil bir SIRA — ve bir sıra ancak
ölçülebilirse yürür. Aksi hâlde her tur "biraz daha iyileştirdim" denir ve
hiç kimse nerede olduğumuzu bilmez.

Ölçüm (Forge kapatıldıktan SONRA, DÖRT haptik yolu birden aranarak):
    409 dokunulur tetik · 209'u HİSSİZ (%51) · Terminal ailesi dahil

⚠ İlk sayı **243**'tü ve YANLIŞTI: nöbet yalnız iki yol arıyordu. Terminal
ailesi taranınca iki yol daha çıktı ve 34 kalem yanlış pozitif oldu. Taban
o gün düzeltildi — *yanlış bir taban, cırcırı anlamsız kılar: erime
gerçekleşmeden "düştü" der.*

═══ NE SAYAR ════════════════════════════════════════════════════════════════
`Button {` ya da `.onTapGesture` — ve ardından 20 satır içinde hiçbir haptik
çağrısı yoksa HİSSİZ sayılır.

⚠ DÖRT geri bildirim yolu birden aranır (aşağıdaki `HAPTIK` desenine bak).
Kapsam bir günde İKİ KEZ genişletildi ve her seferinde sayı düştü —
yani "kusur" sanılan şeyin bir kısmı hep DOĞRUYDU.

═══ MUAFİYET — gerekçeli, greplenebilir ════════════════════════════════════
Her dokunuşun his taşıması GEREKMEZ: bir `xmark` kapatma, bir nav geri oku,
bir sekme değişimi kendi başına geri bildirim taşır. Böyle bir yeri muaf
tutmak için tetiğin ÜSTÜNDEKİ 3 satıra `his:[YOK]` mührü yazılır —
`[K]` mührüyle aynı sözleşme: tarihli değil ama GEREKÇELİ ve aranabilir.

Mühürsüz hiçbir yer muaf değildir; ve mühür sayıyı düşürdüğü için taban da
düşer — yani muafiyet ucuz değildir, kayda geçer.
"""
import io
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402
from muhur import olu_yuzeyler  # noqa: E402
KAYNAK = KOK / 'CryptoHighway'
TABAN = Path(__file__).resolve().parent / 'dokunus_hissi_taban.txt'

TETIK = re.compile(r'\bButton\s*\{|\.onTapGesture')
# 🔴 DÖRT YOL BİRDEN — nöbetin kendi kusuru iki kez düzeltildi (2026-08-23).
#
# İlk yazım yalnız `hapticFeedback()` arıyordu → Forge'da 2 yanlış pozitif.
# İkinci ölçüm (Terminal ailesi) İKİ YOL DAHA ortaya çıkardı ve tabanın
# YANLIŞ olduğunu gösterdi:
#   · `HapticManager.fire(.tap)`        → haptik VERİR (SelectPairSheet, …)
#   · `SFXManager.shared.playEnhanced(` → SES verir; `haptic:` parametresi
#     varsa haptik de. Ses de bir geri bildirimdir — "sessiz" değildir.
#
# Bu yüzden nöbetin adı HAPTİK değil HİS'tir: aranan şey "hiçbir duyunun
# cevap vermemesi". Üç duyu yasası ışık+ses+haptik der; burada ses ve haptik
# ölçülür (ışık görsel denetimin işi).
#
# ⚠ Ders bir günde DÖRT kez tekrarladı: bir yokluk iddiası, yönteminin
# KAPSAMI kadar geçerlidir ([[feedback-yokluk-iddiasi]]).
# 🔴 `UIImpactFeedbackGenerator` EKLENDİ (2026-08-24) — nöbet 21 kullanımı
# olan bir his çağrısını TANIMIYORDU ve o tetikleri "hissiz" sayıyordu.
# Ölçüldü: `LinearDotsSlider:162` tap'i gerçek his taşıyor
# (`UIImpactFeedbackGenerator(style: .light).impactOccurred()`) ama tabanın
# içinde borç gibi duruyordu. Nöbetin KAPSAMI eksikti — ihlal değil.
# 🔴 BEŞİNCİ KAPSAM DÜZELTMESİ (2026-09-09) — VE BU SEFERKİ EN PAHALISI.
# Desen yalnız `UIImpactFeedbackGenerator` KURUCUSUNU tanıyordu. Ama doğru
# kullanım jeneratörü BİR KEZ kurup saklamak, tetikte yalnız `.impactOccurred()`
# çağırmaktır — `LFAButton.swift:65-66` tam bunu yapıyor (`prepare()` :101'de).
# Kurucu, çağrıdan 140 satır uzakta kaldığı için nöbetin ±penceresine girmiyor
# ve ÜÇ LFA TUŞU "hissiz" sayılıyordu.
#
# ⚠ BEDELİ ÖLÇÜLDÜ: o üçünü "düzeltmek" HER LFA VURUŞUNA İKİNCİ BİR TİTREŞİM
# eklerdi — hem de tap zone'un içine, iki revert geçmişi olan yüzeye. Nöbet,
# 30 APS'te tap başına jeneratör kurmayan DAHA İYİ kodu cezalandırıyordu.
# Depoda bu desende 38 çağrı var.
# ⇒ Aranan şey artık KURUCU değil ÇAĞRI: `.impactOccurred(` ·
#   `.selectionChanged(` · `.notificationOccurred(`.
# Bir yokluk iddiası, yönteminin KAPSAMI kadar geçerlidir
# ([[feedback_yokluk_iddiasi]] — bu ders burada BEŞİNCİ kez).
HAPTIK = re.compile(
    r'hapticFeedback\(|SFXManager\.shared\.haptic\(|sensoryFeedback|'
    r'HapticManager\.fire\(|playEnhanced\(|SFXManager\.shared\.play\(|'
    r'UIImpactFeedbackGenerator|'
    # Blok 535-a: Train karar tuşunun TEK ses noktası (`SKTrainRolSunum.cal` → playEnhanced), adıyla.
    r'SKTrainRolSunum\.cal\(|'
    r'\.impactOccurred\(|\.selectionChanged\(|\.notificationOccurred\('
)
# ALINTI ≠ BİLDİRİM (2026-09-11). `\`his:[YOK]\`` biçiminde, ters tırnak
# içinde geçen işaret mühürden SÖZ EDER; mühür KOYMAZ. Kapı bunu ayırmazsa
# mührü açıklayan her yorum muafiyet cırcırını bir büyütür ve cırcır kendi
# belgesini cezalandırır. Ters tırnaklı kapsamlar önce soyulur.
TERS_TIRNAK = re.compile(r'`[^`\n]*`')
MUAFIYET = re.compile(r'his:\[YOK\]')


def alintisiz(metin: str) -> str:
    """Ters tırnak içindeki kapsamları boşluğa çevirir (alıntı ≠ bildirim)."""
    return TERS_TIRNAK.sub(' ', metin)

# 🔴 ÖLÜ YÜZEY DIŞLAMASI (2026-08-25) — `strings_doctor`ın KANONU buraya taşındı.
#
# İKİZ TUTARSIZLIK ÖLÇÜLDÜ: `i18n:[ÖLÜ]` mührü taşıyan 8 dosya (hepsi
# `Components/MineRift`) 11 hissiz tetik taşıyordu. `strings_doctor` o
# dosyaları dil cırcırlarından DIŞLIYOR — gerekçesi kendi dosyasında yazılı:
# "rotayla ulaşılamayan yüzeyin çevirisi, sürüme giren tabloyu hiç
# okunmayacak satırlarla şişirir ve GERÇEK borcu gizler."
# Aynı gerekçe dokunuş için birebir geçerli: rota YOKSA o dokunuş hiç
# yaşanmaz. Ama bu nöbet onları sayıyordu ⇒ aynı gerçeği iki nöbet farklı
# okuyordu ([[feedback-ikiz-ekran]]).
#
# ⚠ MUAFİYET BEDAVA DEĞİL: mühür ilk 40 satırda, YORUMDA, tarihli ve
#   gerekçeli olmalı (strings_doctor'ın sözleşmesi). Ve mühür yalanlanırsa
#   — o tipe bir rota/çağrı doğarsa — `olu_bilesen_muafiyeti_guard` KIRMIZI
#   verir: dışlama sessiz bir delik olamaz.
#
# 🔴 VE BU DIŞLAMA ÇOK DARDI (ölçüldü 2026-08-25) — bu nöbet YALNIZ
# `i18n:[ÖLÜ]` lehçesini tanıyordu, ama depoda mühür YEDİ lehçede yazılmış.
# Sonuç: `Market.swift` (`🗄 ÖLÜ YÜZEY MÜHÜRÜ`, rota yok) ve altındaki 6
# bileşen + `PassiveHarvestSheet` borç sayılıyordu. Yani "130 hissiz"
# sayısının içinde ULAŞILAMAYAN kod vardı ve bu tur beni tam oraya —
# `ActionButton`ın SHORT/ACTION/LONG tuşlarına — his eklemeye gönderiyordu.
# Oyuncuya hiçbir şey vermeyen, yalnız ölçümü memnun eden bir iş olurdu.
#
# Sözlük artık ELDE yazılmıyor: `tools/ortak/muhur.py` tek kaynak, import
# anında kendini sınıyor. Ve dışlama SESSİZ DEĞİL — sayısı basılır.
OLU_YUZEY = re.compile(r'i18n:\[ÖLÜ\]')  # (geriye dönük; asıl karar muhur.py'de)


#: Tetiğin penceresinde çağrılan yerel fonksiyon adları.
_CAGRI = re.compile(r"\b([a-z]\w{2,40})\s*\(")
#: Dil/SwiftUI gürültüsü — fonksiyon adı sanılmaz.
_GURULTU = {"if", "for", "while", "guard", "switch", "return", "print",
            "Text", "Button", "Image", "withAnimation", "String", "Int"}


def _fonksiyon_govdesi(kod: str, ad: str):
    """AYNI DOSYADAKİ `func <ad>` gövdesi (parantez eşli). Yoksa None."""
    mm = re.search(r"func\s+" + re.escape(ad) + r"\s*\(", kod)
    if not mm:
        return None
    bas = kod.find("{", mm.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def _tetik_kapsami(satirlar, i: int) -> str:
    """Tetiğin AÇTIĞI closure — komşu tetiğe TAŞMAZ.

    🔴 İlk yazımım 20 satırlık sabit pencere kullanıyordu ve MH2 kaçtı:
    `explore` butonunun penceresi bir sonraki `dismiss` butonunu da
    kapsıyordu, yani bir tetik KOMŞUSUNUN hissiyle affediliyordu.
    Muafiyet yanlış fonksiyondan gelemez.

    Tavan 20 satır KORUNUR: closure kapanmıyorsa (ayrıştırma şüpheli)
    eski davranışa düşülür — sessiz genişleme yok.
    """
    metin = "\n".join(satirlar[i:i + 20])
    bas = metin.find("{")
    if bas == -1:
        return metin
    d = 0
    for j in range(bas, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return metin[bas:j + 1]
    return metin


def _dolayli_his(kod_tam: str, pencere: str) -> bool:
    """Tetik, HİSSİ OLAN yerel bir fonksiyonu çağırıyor mu (TEK seviye)."""
    for ad in _CAGRI.findall(pencere):
        if ad in _GURULTU:
            continue
        g = _fonksiyon_govdesi(kod_tam, ad)
        if g and HAPTIK.search(g):
            return True
    return False


def tara():
    hissiz, toplam = [], 0
    # Ölü küme BİR KEZ hesaplanır: yüzey mührü (yedi lehçe) + ölçümle
    # doğrulanmış sıfır çağrı + transitif türev. `bilesenler` DIŞLANMAZ —
    # onların kuralı tetik başına `his:[YOK]` ve o kural borcu görünür tutar.
    yollar = [p for p in KAYNAK.rglob('*.swift') if '/build/' not in str(p)]
    _ham = {p: p.read_text(encoding='utf-8', errors='ignore') for p in yollar}
    _kod = {p: yorumsuz(h) for p, h in _ham.items()}
    olu = olu_yuzeyler(_ham, _kod)
    dislanan = olu.dislanan

    for kok, _, fs in os.walk(KAYNAK):
        if '/build/' in kok:
            continue
        for f in sorted(fs):
            if not f.endswith('.swift'):
                continue
            yol = Path(kok) / f
            if yol in dislanan:
                continue
            try:
                # 🔴 İKİ KAYNAK, İKİ AMAÇ (2026-08-24) — ve bu ayrım bir
                # HATADAN doğdu. Nöbet önce tamamen HAM metinde arıyordu:
                # bir YORUMDA `hapticFeedback(` geçmesi sessiz dokunuşu
                # "hissedilmiş" saydırabilirdi. Düzeltmek için taramayı
                # tümüyle `yorumsuz`a çevirdim ve MUAFİYET MEKANİZMASINI
                # KIRDIM: `his:[YOK]` mührü bir YORUMDUR — onu da ayıklayınca
                # bilerek sessiz bırakılmış 11 tören dokunuşu birden "ihlal"
                # oldu.
                #
                # Doğru ayrım:
                #   · TETİK ve HİS  → KOD'da aranır (yorum kandırmasın)
                #   · MUAFİYET MÜHRÜ → HAM'da aranır (mühür zaten yorumdur)
                #
                # Ders: `yorumsuz` bir çözüm değil bir ARAÇTIR; nereye
                # uygulanacağı ÖLÇÜLÜR. Aynı gün ortak modülün kendi
                # docstring'i de bunu yazıyor (sınır dürüstlüğü).
                ham = io.open(yol, encoding='utf-8', errors='ignore').read()
                ham_s = ham.split('\n')
                # Ölü yüzey: mühür ilk 40 satırda aranır (strings_doctor kanonu).
                if OLU_YUZEY.search('\n'.join(ham_s[:40])):
                    continue
                kod_tam = yorumsuz(ham)
                s = kod_tam.split('\n')
            except Exception:
                continue
            for i, l in enumerate(s):
                if not TETIK.search(l):
                    continue
                toplam += 1
                # 🔴 DOĞRUDAN ARAMA DA KAPSAMA BAĞLANDI (2026-09-08, ikinci
                # tur). `_tetik_kapsami` DOLAYLI his için yazılmıştı ama
                # doğrudan arama 20 SATIRLIK PENCEREDE kalmıştı — yani aynı
                # körlük yarısı kapalı yarısı açık duruyordu ve MUTASYON ONU
                # YAKALADI: `Header.swift`in çekmece tetiğinden hissi
                # SÖKTÜM, sayı DEĞİŞMEDİ. Sebep: 14 satır aşağıdaki avatar
                # tetiğinin hissi pencereye giriyor ve sessiz komşusunu
                # AFFEDİYORDU. Muafiyet yanlış tetikten gelemez.
                #
                # ⚠ BU DÜZELTME SAYIYI YÜKSELTEBİLİR ve yükselmesi DOĞRUDUR:
                # maskelenmiş sessiz dokunuşlar görünür olur. Mandal "sayı
                # düşsün" değil "gerçek görünsün" için var.
                if HAPTIK.search(_tetik_kapsami(s, i)):
                    continue
                # Muafiyet mührü tetiğin ÜSTÜNDEKİ 3 satırda, HAM metinde
                # aranır — mühür bir yorumdur, `yorumsuz` onu siler.
                if MUAFIYET.search(alintisiz('\n'.join(ham_s[max(0, i - 3):i + 1]))):
                    continue
                # 🔴 DOLAYLI HİS (2026-09-08, indeks:12.0) — PENCERE KÖRDÜ.
                #
                # Tetiğin 20 satırlık penceresinde his aramak, hissin çoğu
                # zaman ÇAĞRILAN YEREL FONKSİYONUN gövdesinde yaşadığını
                # ıskalıyordu:
                #
                #     Button { explore(line) } label: { … }   ← pencerede his YOK
                #     private func explore(_ l: IdentitySet) {
                #         hapticFeedback()                    ← his BURADA
                #     }
                #
                # ÖLÇÜLDÜ: 65 "hissiz"in 16'sı böyleydi (dismiss · explore ·
                # next · enterDojo · route · successSequence · dismissNow …).
                # Körü körüne his eklemek o 16 yüzeyde ÇİFT geri bildirim
                # üretirdi — iki ses, iki titreşim. Yani sayı bir BORÇ değil,
                # dörtte biri HAYALET bir borçtu
                # ([[feedback_ham_sayi_yaniltir]]: N'i ÖNCE sınıflandır).
                #
                # ⚠ SINIR AÇIKÇA YAZILIYOR: yalnız TEK seviye ve YALNIZ AYNI
                #   DOSYA çözülür. İki seviye çözmek "his bir yerlerde vardır"
                #   demeye başlar ve kapı değersizleşir.
                if _dolayli_his(kod_tam, _tetik_kapsami(s, i)):
                    continue
                hissiz.append((str(yol.relative_to(KOK)), i + 1))
    return toplam, hissiz, olu


def main() -> int:
    if not KAYNAK.is_dir():
        print(f'🔴 ÖLÇÜLEMEDİ: {KAYNAK} YOK')
        return 1
    toplam, hissiz, olu = tara()
    # 🔴 VAKUM: hiç tetik bulunamazsa desen değişmiştir; "temiz" DENMEZ.
    if toplam < 100:
        print(f'🔴 ÖLÇÜLEMEDİ: yalnız {toplam} dokunulur tetik bulundu — desen şüpheli')
        return 1

    if not TABAN.is_file():
        print(f'🔴 ÖLÇÜLEMEDİ: taban dosyası YOK ({TABAN.name})')
        return 1
    try:
        taban = int(io.open(TABAN, encoding='utf-8').read().strip().split()[0])
    except Exception as e:
        print(f'🔴 ÖLÇÜLEMEDİ: taban okunamadı — {e}')
        return 1

    # ═══ MUAFİYET MANDALI (2026-09-09) ══════════════════════════════════
    #
    # 🔴 Bu dosyanın başlığı "muafiyet ucuz değildir, kayda geçer" diyordu
    # ama HİÇBİR ŞEY onu ÖLÇMÜYORDU — bir yorum, bir mekanizma değil.
    # Bedeli somut: `his:[YOK]` mührü hissiz sayısını DÜŞÜRÜR. Yani cırcırı
    # sıfıra indirmenin iki yolu var: his EKLEMEK ya da mühür YAZMAK.
    # İkincisi bedava kaldığı sürece cırcır bir AKLAMA KANALIDIR — bulgu
    # kapatılmadan kaybolur ([[feedback_hatirlamak_mekanizma_degil]]).
    # ALINTI ≠ BİLDİRİM: ters tırnak içindeki işaret mühürden SÖZ EDER,
    # mühür koymaz. Soyulmazsa mührü AÇIKLAYAN her yorum cırcırı büyütür ve
    # cırcır kendi belgesini cezalandırır (2026-09-11 ölçümü: 75 → 76).
    muafiyet_sayisi = 0
    for yol in KAYNAK.rglob('*.swift'):
        govde = io.open(yol, encoding='utf-8', errors='replace').read()
        muafiyet_sayisi += len(MUAFIYET.findall(alintisiz(govde)))
    MUAF_TABAN_DOSYA = TABAN.with_name('muafiyet_taban.txt')
    if not MUAF_TABAN_DOSYA.is_file():
        print('🔴 ÖLÇÜLEMEDİ: muafiyet tabanı YOK (%s)'
              % MUAF_TABAN_DOSYA.name)
        return 1
    try:
        muaf_taban = int(io.open(MUAF_TABAN_DOSYA,
                                 encoding='utf-8').read().strip().split()[0])
    except Exception as e:
        print('🔴 ÖLÇÜLEMEDİ: muafiyet tabanı okunamadı — %s' % e)
        return 1
    if muafiyet_sayisi > muaf_taban:
        print('🔴 MUAFİYET BÜYÜDÜ: %d mühür > taban %d — bir bulgu HİSLE '
              'DEĞİL MÜHÜRLE kapatılmış olabilir.' % (muafiyet_sayisi,
                                                      muaf_taban))
        print('   Mühür meşru olabilir; ama BEDAVA değildir. '
              '`muafiyet_taban.txt` AYNI COMMIT\'te %d yapılmalı ve '
              'gerekçesi yazılmalı.' % muafiyet_sayisi)
        return 1

    n = len(hissiz)
    if n > taban:
        print(f'🔴 DOKUNUŞ HİSSİ: {n} hissiz > taban {taban} — YENİ SESSİZ DOKUNUŞ EKLENDİ')
        import collections
        for yol, adet in collections.Counter(y for y, _ in hissiz).most_common(8):
            print(f'   {adet:>3}  {yol}')
        print('   ⚠ His gerekmiyorsa tetiğin ÜSTÜNE `his:[YOK]` mührü + gerekçe yaz.')
        return 1

    dus = f' — DÜŞTÜ ({taban}→{n}), tabanı AYNI COMMIT\'te güncelle' if n < taban else ''
    print(f'✅ DOKUNUŞ HİSSİ: {n} hissiz ≤ taban {taban} · {toplam} tetik tarandı{dus}')
    print(f'   · muafiyet: {muafiyet_sayisi} `his:[YOK]` mührü '
          f'(tavan {muaf_taban}) — SIFIR "her dokunuş titriyor" DEMEK '
          f'DEĞİLDİR: mühürlü olanlar BİLEREK sessizdir')
    # 🔴 DIŞLAMA SESSİZ OLAMAZ. Bir cırcırın en tehlikeli hâli, sayıyı
    # kimsenin görmediği bir kuralla düşürmesidir — o zaman "erime" ile
    # "kapsam daralması" aynı şekle sahip olur ([[feedback_vakum_basari]]).
    print(f'   · dışlanan ölü küme: {len(olu.yuzeyler)} mühürlü yüzey + '
          f'{len(olu.turev)} türev (mühürlü bileşen {len(olu.bilesenler)} SAYILIYOR)')
    if olu.bayat:
        print(f'   · ⚠ BAYAT MÜHÜR {len(olu.bayat)} — `muhur_kapsami_guard` hükmü verir')
    return 0


if __name__ == '__main__':
    sys.exit(main())
