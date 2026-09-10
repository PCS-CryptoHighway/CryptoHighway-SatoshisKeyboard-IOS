#!/usr/bin/env python3
"""HXP GÜNLÜK KOTASI — CANLI SAYAÇ NÖBETİ (2026-09-10)

═══ NEYİ KORUYOR ═════════════════════════════════════════════════════════
`HighwayPassView.hxpSources` sunucunun `XP_CONFIG` tablosunu ELLE ikinci kez
yazıyordu (100/1 · 20/50 · 30/30 · 40/25 · 25/10) ve o kartta CANLI bir sayaç
yoktu. İki ayrı kusur:

  ① Kural İKİ YERDE — iki kopya iki gerçeğe ayrışır, ayrıştığında hangisinin
    yalan söylediği görünmez (aynı depoda `xpPerTier` DÖRT yerde yaşadı,
    ÜÇÜ ayrışmıştı).
  ② Sunucu günlük tavanı SESSİZCE uyguluyordu (`if (used >= cfg.dailyCap)
    return;`). Oyuncu 50. Omegatsu'dan sonra aynı emeği verip 0 HXP alıyor
    ve bunu ÖĞRENEMİYORDU.

Bu nöbet ikisinin de geri gelmesini engeller.

═══ ⚠ NEDEN YORUMLAR AYIKLANIYOR ════════════════════════════════════════
*Yorum KODU TAKLİT EDER.* Bu işin kendi Swift dosyası, kapatılan kusuru
ANLATMAK için tam olarak o sayıları ve o `if (used >= cfg.dailyCap)` satırını
ALINTILIYOR. Yorumları ayıklamayan naif bir `grep`, kusuru KAPATAN yorumu
kusurun KENDİSİ sanar ve nöbet kendi belgesine kırmızı yanar.

═══ ⚠ VE "GEÇİYOR MU" DİYE SORMUYOR ═════════════════════════════════════
*Varlık sorgusu kördür.* Doğru soru "kaç kez · nerede · hangi rolle".
Bu yüzden G1 bir SAYIYA (0 olmalı) bakar, G2 alanın OKUNDUĞU role bakar.

Yasalar:
  G1  ELLE YAZILI SABİT YOK  — kod içinde `dailyCap:`/`xp:` sayı ataması 0
  G2  SUNUCUDAN OKUNUYOR     — `dailyQuota` + `used`/`dailyCap` rolüyle
  G3  DTO SÖZLEŞMESİ         — SeasonQuotaDTO 5 alanı da taşır
  G4  DOLDU SÖYLENİYOR       — kota dolunca çizilen metin anahtarı duruyor

Çıkış: 0 temiz · 1 ihlal · 9 kapı kendi kurulumunda düştü (KÖR ≠ TEMİZ).
"""
import os
import re
import sys

KOK = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
VIEW = os.path.join(KOK, 'CryptoHighway/View/Main/HighwayPassView.swift')
DTO = os.path.join(KOK, 'CryptoHighway/Service/BackendService/SeasonService.swift')


def yorumsuz(kaynak: str) -> str:
    """Swift yorumlarını ayıkla; metin literalleri KORUNUR.

    `//` bir string literalinin İÇİNDE geçebilir (`"https://..."`), o yüzden
    basit bir `split('//')` yanlış olurdu — durum makinesi gerekir.
    """
    out = []
    i, n = 0, len(kaynak)
    metinde = False
    blok = 0
    while i < n:
        c = kaynak[i]
        iki = kaynak[i:i + 2]
        if blok:
            if iki == '*/':
                blok -= 1
                i += 2
                continue
            if iki == '/*':
                blok += 1
                i += 2
                continue
            i += 1
            continue
        if metinde:
            out.append(c)
            if c == '\\':
                if i + 1 < n:
                    out.append(kaynak[i + 1])
                i += 2
                continue
            if c == '"':
                metinde = False
            i += 1
            continue
        if iki == '//':
            while i < n and kaynak[i] != '\n':
                i += 1
            continue
        if iki == '/*':
            blok = 1
            i += 2
            continue
        if c == '"':
            metinde = True
            out.append(c)
            i += 1
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def oku(yol: str) -> str:
    if not os.path.exists(yol):
        print('KAPI DÜŞTÜ: dosya yok -> %s' % yol)
        sys.exit(9)
    with open(yol, encoding='utf-8') as f:
        s = f.read()
    if len(s) < 500:
        print('KAPI DÜŞTÜ: dosya şüpheli küçük (%d bayt) -> %s' % (len(s), yol))
        sys.exit(9)
    return s


def main() -> int:
    view_ham, dto_ham = oku(VIEW), oku(DTO)
    view, dto = yorumsuz(view_ham), yorumsuz(dto_ham)

    # ÖN KOŞUL — ayıklayıcı gerçekten çalıştı mı? Yorum ayıklamayan bir
    # ayıklayıcı bu nöbeti sessizce köre çevirirdi (kapı kendi kurulumunda
    # düşerse KIRMIZI değil 9 verir: kör ≠ temiz).
    if len(view) >= len(view_ham):
        print('KAPI DÜŞTÜ: yorum ayıklayıcı hiçbir şey ayıklamadı — nöbet KÖR')
        return 9
    if 'hxpGorunum' not in view:
        print('KAPI DÜŞTÜ: `hxpGorunum` yok — kart yeniden yazılmış, nöbet bayat')
        return 9

    ihlal = []

    # ── G1 — ELLE YAZILI SABİT YOK ───────────────────────────────────────
    # Rol: `dailyCap: 50` / `xp: 20` biçimindeki SAYI atamaları. Sunucudan
    # gelen değer hep `source.kota.xp` gibi bir ALAN okumasıdır.
    sabitler = re.findall(r'\b(dailyCap|xp)\s*:\s*(\d+)', view)
    if sabitler:
        ihlal.append('G1 ELLE YAZILI KOTA SABİTİ (%d): %s — kural İKİ YERE '
                     'geri döndü; tablo sunucunun XP_CONFIG\'inden gelmeli'
                     % (len(sabitler), sabitler[:6]))

    # ── G2 — SUNUCUDAN OKUNUYOR (kaç kez · hangi rolle) ──────────────────
    if view.count('dailyQuota') < 1:
        ihlal.append('G2 `dailyQuota` OKUNMUYOR — kart sunucunun sayacına bağlı değil')
    # 🔴 BU KAPI BİR KEZ KÖR DÜŞTÜ VE MUTASYON ONU YAKALADI (2026-09-10).
    #
    # İlk hâli `'kota.used' not in view` idi — yani bir VARLIK sorgusu. Görünen
    # sayacı söken mutasyon (I2) nöbeti YEŞİL bıraktı, çünkü `kota.used` aynı
    # dosyada İKİNCİ kez daha geçiyordu: erişilebilirlik etiketinde. Yani
    # ekranda hiçbir sayaç kalmasa bile jetonu bir başkası ayakta tutuyordu.
    # *Varlık sorgusu kördür; doğru soru "hangi ROLLE".*
    #
    # Şimdi aranan şey ŞEKİL + ROL: GÖRÜNÜR bir `Text`in içinde "used/cap"
    # biçiminde çizilen bir sayaç. Erişilebilirlik etiketi bu kapıyı artık
    # geçiremez (o `String(format:)` argümanıdır, `Text(verbatim:)` değil).
    sayac = re.search(r'Text\(\s*verbatim:\s*"\\\([^"]*\.used\)\s*/\s*\\\([^"]*\.dailyCap\)"',
                      view)
    if not sayac:
        ihlal.append('G2 CANLI SAYAÇ ÇİZİLMİYOR — görünür bir `Text` içinde '
                     '"used/dailyCap" sayacı yok; kart yine yalnız KURAL '
                     'gösteriyor, DURUM değil')

    # ── G3 — DTO SÖZLEŞMESİ ──────────────────────────────────────────────
    if 'struct SeasonQuotaDTO' not in dto:
        ihlal.append('G3 `SeasonQuotaDTO` YOK — sunucu alanı çözümlenemez')
    else:
        govde = dto.split('struct SeasonQuotaDTO', 1)[1].split('\nstruct ', 1)[0]
        for alan in ('metric', 'xp', 'dailyCap', 'used', 'remaining'):
            if not re.search(r'\blet\s+%s\s*:' % alan, govde):
                ihlal.append('G3 SeasonQuotaDTO alanı EKSİK: `%s`' % alan)
    if not re.search(r'\blet\s+dailyQuota\s*:', dto):
        ihlal.append('G3 `SeasonHomeData.dailyQuota` alanı YOK')

    # ── G4 — DOLDU SÖYLENİYOR ────────────────────────────────────────────
    # Sessiz kaybın söze döküldüğü yer. Bu anahtar giderse kota yine
    # sessizleşir — sayaç görünür ama "doldu" hükmü söylenmez.
    if 'highway.earn.capReached' not in view:
        ihlal.append('G4 KOTA DOLDU DİPNOTU YOK (`highway.earn.capReached`) — '
                     'sayaç var ama sessiz kayıp yine SÖYLENMİYOR')

    if ihlal:
        print('🔴 HXP KOTA NÖBETİ — %d İHLAL' % len(ihlal))
        for x in ihlal:
            print('  · %s' % x)
        return 1

    print('✅ HXP kota nöbeti temiz — elle yazılı sabit 0 · canlı sayaç çiziliyor '
          '· DTO tam · doldu dipnotu yerinde')
    return 0


if __name__ == '__main__':
    sys.exit(main())
