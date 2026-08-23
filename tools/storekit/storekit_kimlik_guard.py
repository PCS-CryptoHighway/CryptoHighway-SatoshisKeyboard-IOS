#!/usr/bin/env python3
"""
STOREKIT KİMLİK NÖBETİ — `.storekit` içinde ÇAKIŞAN `internalID` (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Sezon 3 ürünü `.storekit` dosyalarına eklenirken S2'nin kaydı kopyalandı ve
`internalID` **birebir taşındı**: iki farklı `productID`, aynı kimlik.

    6758096901 → ['…pack.hpremium.s2', '…pack.hpremium.s3']

`catalog_parity` bunu göremez — o *"katalogda var, .storekit'te yok"* diye
VARLIK sorar; kimliklerin benzersizliğini kimse sormuyordu. Ve StoreKit test
oturumunda çakışan kimlik, satın almanın **yanlış ürüne** bağlanması demektir:
oyuncu Sezon 3 pass'ini alır, oturum S2'yi teslim eder. Simülatörde sessizce
"çalışır" görünür.

Bu, kopyala-yapıştır tohumlamanın imzasıdır: ürün *doğru görünür* çünkü tüm
görünür alanlar (ad, fiyat, tip, yerelleştirme) düzeltilmiştir — düzeltilmeyen
tek alan görünmeyendir.

⚠ KAPSAM: yalnız repo kökündeki `.storekit` dosyaları. `build/` altındaki
kopyalar üretilmiş artefakttır ve kaynağı düzelince kendiliğinden düzelir;
onları taramak aynı kusuru iki kez saydırırdı.
"""
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
HEDEFLER = sorted((KOK / 'CryptoHighway').glob('*.storekit'))


def urunleri_topla(dugum, out):
    """Ağacın her yerindeki ürün kayıtlarını toplar (şema derinliği sabit değil)."""
    if isinstance(dugum, dict):
        pid = dugum.get('productID')
        iid = dugum.get('internalID')
        if pid and iid is not None:
            out.append((str(pid), str(iid)))
        for v in dugum.values():
            urunleri_topla(v, out)
    elif isinstance(dugum, list):
        for x in dugum:
            urunleri_topla(x, out)


def main() -> int:
    # 🔴 VAKUM: hedef dosya yoksa "temiz" DENMEZ — ölçüm yapılamamıştır.
    if not HEDEFLER:
        print('🔴 ÖLÇÜLEMEDİ: CryptoHighway/*.storekit bulunamadı')
        return 1

    toplam_urun = 0
    kirmizi = 0

    for f in HEDEFLER:
        try:
            d = json.loads(f.read_text(encoding='utf-8'))
        except Exception as e:
            print(f'🔴 ÖLÇÜLEMEDİ: {f.name} okunamadı — {e}')
            return 1

        urunler = []
        urunleri_topla(d, urunler)
        if not urunler:
            print(f'🔴 ÖLÇÜLEMEDİ: {f.name} içinde ürün kaydı YOK (şema değişmiş olabilir)')
            return 1
        toplam_urun += len(urunler)

        # 1) internalID benzersiz mi
        sayac = Counter(iid for _, iid in urunler)
        sahipler = defaultdict(list)
        for pid, iid in urunler:
            sahipler[iid].append(pid)
        for iid, n in sayac.items():
            if n > 1:
                kirmizi += 1
                print(f'  🔴 {f.name}: internalID {iid} ÇAKIŞIYOR → {sahipler[iid]}')

        # 2) productID benzersiz mi (aynı sınıfın ikizi)
        psayac = Counter(pid for pid, _ in urunler)
        for pid, n in psayac.items():
            if n > 1:
                kirmizi += 1
                print(f'  🔴 {f.name}: productID {pid} {n} KEZ tanımlı')

    if kirmizi:
        print(f'🔴 STOREKIT KİMLİK NÖBETİ: {kirmizi} çakışma')
        print('   Kopyalanan bir ürün kaydında görünmeyen alan da düzeltilmelidir.')
        return 1

    # ⚠ Başarı satırı `✅` TAŞIMAK ZORUNDA: `tools/nobetler.sh` özeti
    # `grep -m1 '✅'` ile çeker. İşareti unutan nöbet, listede BOŞ bir satır
    # olarak görünür — yani "koştu ve temiz" ile "hiçbir şey söylemedi" aynı
    # şekle düşer. İlk yazımda tam bu oldu.
    print(f'✅ STOREKIT KİMLİK TEMİZ ({len(HEDEFLER)} dosya · {toplam_urun} ürün kaydı)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
