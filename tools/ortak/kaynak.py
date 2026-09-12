#!/usr/bin/env python3
"""
ORTAK KAYNAK OKUYUCU — nöbetler kendi yorumlarını KOD sanmasın (2026-08-24)

═══ NEDEN VAR ════════════════════════════════════════════════════════════════
Bir nöbet (`otoban_imlec_guard`) mutasyon testinde KAÇIRDI: gerçek
`.padding(normalize(-3))` çağrısı silinmişti, ama gövdedeki AÇIKLAMA
YORUMUNDA `.padding(-3)` yazıyordu ve regex onu buldu. Nöbet, korumakla
görevli olduğu şeyin öldüğünü göremedi — çünkü kendi belgelemesini kod
sandı.

Kusur tek nöbete ait değil, YAPISAL. Ölçüldü (2026-08-24, 108 nöbet):

  · Ortak sökücü modülü **YOKTU**. Her nöbet kendi kopyasını tanımlıyordu:
    `kodu_ayikla` **51 ayrı tanım**, ayrıca `yorum_maskele` · `yorumsuz` ·
    `maskele` · `satir_yorumlarini_sok` · `_yorum_soy` · `yorum_soy` ·
    `yorumlari_ayikla` · `tam_satir_yorumlarini_sok` · `suz` — **9 ayrı ad**.
  · **14 nöbet riskli**: ya sökücüsü yok, ya var ama BAZI okuma yollarında
    atlanıyor (otoban'ın kusuru tam olarak bu ikinci şekildi).
  · **2'sinde CANLI isabet**: `kanonik_ad_guard` ve `compliance_metin_guard`
    `.strings` dosyasını ÇIPASIZ desenle okuyordu ⇒ her dilde **8 yorumlanmış
    (ölü) kayıt** parite sözlüğüne giriyordu — ve aynı sayı o nöbetin kendi
    vakum kapısını (`ortak >= 100`) da şişiriyordu.

Yani kusur "sökücü yok" değil, **51 kopyanın birbirinden ayrışması**.
51 kopya varsa bazısının atlanması kaçınılmazdır — bu yüzden çözüm bir
düzeltme değil, TEK KAYNAK ([[feedback-hatirlamak-mekanizma-degil]]:
kusur ikinci kez olduysa ilk çözüm yorumdu; kapsamı elle yazma, desenden
türet).

═══ AYNI AİLENİN KAYITLI EMSALLERİ ═══════════════════════════════════════════
· `repeatForever` sayımı: **149 ham isabet → yalnız 10'u kod**; gerisi
  yasağı ANLATAN yorumlardı ([[feedback-ham-sayi-yaniltir]]).
· Yokluk iddiasının "yorumun kodu taklidi" şekli ([[feedback-yokluk-iddiasi]]).

═══ KULLANIM ═════════════════════════════════════════════════════════════════
    import sys, pathlib
    sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'ortak'))
    from kaynak import yorumsuz, strings_kayitlari

⚠ Bu modül import edilirken KENDİ SINAVINI koşar. Sınav düşerse import
  patlar — sessizce yanlış sökmektense gürültülü ölmek yeğdir
  ([[feedback-vakum-basari]]: aracın başarısızlığı başarısıyla aynı şekle
  sahip olmamalı).
"""

from __future__ import annotations

import hashlib
import os
import re
from pathlib import Path


_ONBELLEK = Path(__file__).resolve().parents[1] / "numbers" / ".kaynak-onbellek"


def _onbellekten(anahtar: str):
    """Diskteki çıktıyı getir; yoksa/bozuksa `None` (ıska = yeniden hesap)."""
    try:
        return (_ONBELLEK / anahtar).read_text(encoding="utf-8")
    except OSError:
        return None


def _onbellege(anahtar: str, deger: str) -> None:
    """ATOMİK yaz: 16 süreç aynı anda yazabilir, yarım dosya okunamaz."""
    try:
        _ONBELLEK.mkdir(parents=True, exist_ok=True)
        gecici = _ONBELLEK / f"{anahtar}.{os.getpid()}.tmp"
        gecici.write_text(deger, encoding="utf-8")
        os.replace(gecici, _ONBELLEK / anahtar)
    except OSError:
        pass  # önbellek bir HIZ aracıdır; yazılamaması bir hata değildir


def yorumsuz(kaynak: str) -> str:
    """Swift/TS kaynağından `//` ve `/* */` yorumlarını sök.

    ⚡ İÇERİK ANAHTARLI DİSK ÖNBELLEĞİ (2026-09-13). Ölçüldü: 714 dosyalık
       ağaçta bu fonksiyon tek geçişte 0,96 sn sürüyor ve 297 nöbetin çoğu
       AYNI geçişi tekrar yapıyordu — kapının CPU'sunun büyük kısmı buydu.
       Anahtar girdinin SHA-1'idir: aynı metin aynı çıktıyı verir, yani
       önbellek YANLIŞ CEVAP VEREMEZ. Kaynak değişirse hash değişir ve
       hesap yeniden yapılır.

    ⚠ STRING LİTERALİ FARKINDA: `let s = "http://x"` içindeki `//`
    yorum DEĞİLDİR ve sökülmez. Bu yüzden basit `re.sub(r'//.*$')`
    YETMEZ — durum makinesi gerekir.

    Uzunluk korunmaz (yorumlar silinir, boşlukla değiştirilmez); satır
    sayısı korunur, yani `.split('\\n')` ile satır hizası bozulmaz.
    """
    _anahtar = hashlib.sha1(kaynak.encode("utf-8", "ignore")).hexdigest()
    _hazir = _onbellekten(_anahtar)
    if _hazir is not None:
        return _hazir

    cikti: list = []
    i, n = 0, len(kaynak)
    dize = False        # "..." içinde miyiz
    kacis = False       # önceki karakter ters bölü müydü
    blok = False        # /* ... */ içinde miyiz
    satir_yorum = False

    while i < n:
        c = kaynak[i]
        ikili = kaynak[i:i + 2]

        if satir_yorum:
            if c == '\n':
                satir_yorum = False
                cikti.append(c)
            i += 1
            continue

        if blok:
            if ikili == '*/':
                blok = False
                i += 2
                continue
            # Blok yorumu içindeki satır sonları KORUNUR (satır hizası).
            if c == '\n':
                cikti.append(c)
            i += 1
            continue

        if dize:
            cikti.append(c)
            if kacis:
                kacis = False
            elif c == '\\':
                kacis = True
            elif c == '"':
                dize = False
            i += 1
            continue

        # Dize dışı, yorum dışı
        if ikili == '//':
            satir_yorum = True
            i += 2
            continue
        if ikili == '/*':
            blok = True
            i += 2
            continue
        if c == '"':
            dize = True
        cikti.append(c)
        i += 1

    _sonuc = ''.join(cikti)
    _onbellege(_anahtar, _sonuc)
    return _sonuc


# `.strings` kaydı — satır başına ÇIPALI. Yorumlanmış bir kayıt
# (`// "a" = "b";`) bu desene UYMAZ; çıpasız desen ona uyar ve ölü
# anahtarı canlı sayar.
#
# ⚠ TEK İSTİSNA: kaydın ÖNÜNDEKİ blok yorumu (`/* [K] */ "a" = "b";`).
#   Bu bir yorumlanmış kayıt DEĞİLDİR — `plutil -lint` geçer ve NSBundle
#   onu CANLI okur; üstelik [K] doktrin damgasının kanonik yazımı budur
#   (`kayit_salonu_icerik_guard` mührü tam bu biçimde arar). İlk yazımda
#   desen onu da ölü sayıyordu ve iki nöbet birbirini çürütüyordu:
#   biri mührü AYNI SATIRDA şart koşuyor, öteki aynı satırı ölü ilan
#   ediyordu. Blok yorumu satırın başındaysa ATLANIR, kayıt CANLIDIR.
_STRINGS = re.compile(
    r'^[ \t]*(?:/\*[^\n]*?\*/[ \t]*)?'
    r'"((?:[^"\\]|\\.)*)"[ \t]*=[ \t]*"((?:[^"\\]|\\.)*)"[ \t]*;',
    re.M)


def strings_kayitlari(metin: str) -> dict:
    """`.strings` içeriğinden CANLI kayıtları çıkar (anahtar → değer).

    ⚠ ÇIPALI: satır başında (yalnız boşluk/tab önde) olmayan kayıt
    alınmaz. `// "key" = "val";` bir YORUMDUR ve bu depoda gerçekten
    var: 2026-08-24 ölçümünde EN ve TR'de **8'er** yorumlanmış kayıt
    sayıldı. Çıpasız desen onları canlı sayıyordu.
    """
    return {a: d for a, d in _STRINGS.findall(metin)}


_MUHURLU = re.compile(
    r'^[ \t]*/\*[^\n]*?\[K\][^\n]*?\*/[ \t]*'
    r'"((?:[^"\\]|\\.)*)"[ \t]*=[ \t]*"(?:[^"\\]|\\.)*"[ \t]*;',
    re.M)


def muhurlu_anahtarlar(metin: str) -> set:
    """`[K]` DOKTRİN DAMGASI taşıyan anahtarlar.

    ⚠ MÜHÜR SATIRIN KENDİSİNDE DURUR, ayrı bir muafiyet listesinde değil.
    İki yerde tutulan bir muafiyet bir gün ayrışır ve o gün hangisinin geçerli
    olduğunu kimse bilemez ([[feedback_muhur_kapsami_tiptir]]).

    `[K]` şu demektir: bu değer KANONİK ADDIR ve ÇEVRİLMEZ — TR tablosunda EN
    ile BİREBİR aynı olması bir kusur değil, mührün TA KENDİSİDİR. Kopya-çeviri
    arayan nöbetler bu kümeyi dışlamak zorundadır, yoksa doğru yazılmış her
    damgayı ihlal sayarlar.
    """
    return set(_MUHURLU.findall(metin))


def _kendini_sina() -> None:
    """İki yönlü sınav: sökmesi gerekeni sök, sökmemesi gerekeni BIRAK.

    Tek yönlü sınav yeterli değildir — "her şeyi silen" bir sökücü de
    "yorumu sildi" testini geçer. Emsal: `storekit/iap_contract_guard`
    sökücüsünü tam bu iki yönle sınıyor.
    """
    # A) Sökülmeli
    assert yorumsuz('let a = 1 // .padding(-3)').strip() == 'let a = 1', \
        'satır yorumu sökülmedi'
    assert '.padding' not in yorumsuz('// .padding(normalize(-3))'), \
        'tam-satır yorumu sökülmedi'
    assert 'gizli' not in yorumsuz('kod /* gizli */ devam'), \
        'blok yorumu sökülmedi'

    # B) SÖKÜLMEMELİ (aşırı sökme de bir kusurdur)
    assert '//x' in yorumsuz('let u = "http://x"'), \
        'string literali içindeki // yanlışlıkla söküldü'
    assert yorumsuz('let s = "// yorum değil"').count('//') == 1, \
        'dize içindeki // korunmadı'

    # C) Satır hizası korunur (pencere tabanlı nöbetler buna güvenir)
    assert yorumsuz('a\n// y\nb').count('\n') == 2, 'satır sayısı değişti'

    # D) `.strings` çıpası
    ornek = '"canli" = "A";\n// "olu" = "B";\n  "girintili" = "C";\n'
    k = strings_kayitlari(ornek)
    assert 'canli' in k and 'girintili' in k, 'canlı kayıt kaçtı'
    assert 'olu' not in k, 'YORUMLANMIŞ kayıt canlı sayıldı — bu, düzeltilen kusurun ta kendisi'


_kendini_sina()


if __name__ == '__main__':
    print('✅ ORTAK KAYNAK OKUYUCU — 4 grup sınav geçti '
          '(sök · aşırı-sökme yok · satır hizası · .strings çıpası)')
