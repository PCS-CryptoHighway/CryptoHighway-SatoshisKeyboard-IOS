#!/usr/bin/env python3
"""
NÖBET KOŞUCUSU MUTASYONU — koşucunun kendi sayımları GERÇEKTEN ısırıyor mu?
(2026-09-22 · orkestra denetimi #28 + #31)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`tools/nobetler.sh` iki yerde kendini doğruluyordu:
  #28  NOBET_TABANI 307'de bayat kalmıştı, filo 340 koşuyordu — 33 nöbet
       sessizce düşse kapı susardı.
  #31  KOSAN keşif döngüsünde koşulsuz artıyordu; "keşfedilen = koşan"
       eşitliği tanım gereği doğruydu. Kendini doğrulayan kapı kapı değildir.
Koşucu düzeltildi. Bu betik düzeltmenin ısırdığını MUTASYONLA kanıtlar:
kodu okumak ölçüm değildir.

═══ MUTASYONLAR ════════════════════════════════════════════════════════════
  K   kontrol          — değişmemiş kopya; aşağıdaki işaretlerin HİÇBİRİ
                          basılmamalı (işaret sahte-pozitif değil)
  A1  taban = koşan+1  — "liste sessizce küçülmüş" KIRMIZI
  A2  taban = koşan−1  — "TABAN BAYAT" KIRMIZI (eşitlik mandalı)
  B   bir nöbetin `.kod` dosyası yazılmaz — "ÇIKIŞ KODU YOK — koşmadı" VE
                          "N keşfedildi ama N−1 koştu" KIRMIZI (#31'in özü:
                          eski kodda KOSAN yine N olurdu)
  C   keşif bir nöbeti düşürür — "KEŞİF ≠ BAĞIMSIZ SAYIM" KIRMIZI, suit
                          koşulmadan

═══ GÜVENLİK ═══════════════════════════════════════════════════════════════
Mutasyon GERÇEK `tools/nobetler.sh` üzerinde DEĞİL, onun `tools/` altındaki
geçici KOPYASI üzerinde yapılır (kopya `cd "$(dirname "$0")/.."` ile aynı
depo köküne çözülsün diye `tools/` altında durur; `.sh` olduğu için keşif onu
nöbet saymaz). Kopya her çıkışta silinir (try/finally) ve gerçek dosyanın
baytları başta ve sonda karşılaştırılır.

⚠ SÜRE: dört tam suit koşusu (K, A1, A2, B) + bir erken duruş (C).

Elle koşum:  python3 tools/nobetler_mutasyon.py
"""
from __future__ import annotations

import re
import subprocess
import sys
import time
from pathlib import Path

KOK = Path(__file__).resolve().parents[1]
GERCEK = KOK / 'tools' / 'nobetler.sh'
KOPYA = KOK / 'tools' / '.nobetler-mutasyon-kopya.sh'

# B ve C'nin hedefi: koşucunun başlığında ADIYLA anılan nöbet.
HEDEF_NOBET = 'tools/feel/three_senses.py'

ISARET_KUCULDU = 'liste sessizce küçülmüş'
ISARET_BAYAT = 'TABAN BAYAT'
ISARET_KOSMADI = 'ÇIKIŞ KODU YOK — koşmadı'
ISARET_ESITSIZ = 'keşfedildi ama'
ISARET_KESIF = 'KEŞİF ≠ BAĞIMSIZ SAYIM'
TUM_ISARETLER = [ISARET_KUCULDU, ISARET_BAYAT, ISARET_KOSMADI, ISARET_ESITSIZ, ISARET_KESIF]


def degistir(metin: str, eski: str, yeni: str) -> str:
    # Çapa TEK olmalı: iki yerde geçen bir çapa yanlış satırı değiştirir.
    n = metin.count(eski)
    if n != 1:
        raise SystemExit(f'🔴 MUTASYON ÇAPASI {n} kez bulundu (1 bekleniyordu): {eski[:60]!r}')
    return metin.replace(eski, yeni)


def kos(metin: str) -> tuple[int, str, float]:
    KOPYA.write_text(metin, encoding='utf-8')
    t0 = time.time()
    p = subprocess.run(['bash', str(KOPYA)], cwd=KOK, capture_output=True, timeout=900)
    cikti = (p.stdout + p.stderr).decode('utf-8', errors='replace')
    return p.returncode, cikti, time.time() - t0


def son_satir(cikti: str) -> str:
    satirlar = [s for s in cikti.splitlines() if s.strip()]
    return satirlar[-1][:160] if satirlar else '(çıktı yok)'


def satirlari(cikti: str, isaretler: list[str]) -> list[str]:
    return [s.strip()[:160] for s in cikti.splitlines() if any(i in s for i in isaretler)][:3]


def main() -> int:
    orijinal = GERCEK.read_bytes()
    temel = orijinal.decode('utf-8')
    sonuc: list[bool] = []
    try:
        if not (KOK / HEDEF_NOBET).is_file():
            print(f'🔴 VAKUM: hedef nöbet yok ({HEDEF_NOBET}) — B ve C koşulamaz')
            return 1

        # ── K · kontrol ────────────────────────────────────────────────
        kod, cikti, sn = kos(temel)
        m = re.search(r'(?:✅ (\d+) NÖBET, KIRMIZI YOK|🔴 (\d+) nöbetten)', cikti)
        yanlis = [i for i in TUM_ISARETLER if i in cikti]
        print(f'K   kontrol (değişmemiş kopya)  exit={kod}  {sn:.0f}s')
        print(f'     son satır: {son_satir(cikti)}')
        if not m or yanlis:
            print(f'   🔴 kontrol kirli — koşan sayısı okunamadı ya da işaret basıldı: {yanlis}')
            return 1
        kosan = int(m.group(1) or m.group(2))
        if kod != 0:
            print('   ⚠ kontrol kırmızı: öteki nöbetlerin kırmızısı (ortam) — işaretlerin'
                  ' HİÇBİRİ basılmadı, mutasyonlar işaretle ölçülür.')
        print(f'   ✅ işaretlerin hiçbiri basılmadı · koşan = {kosan}')

        taban_satiri = re.search(r'^NOBET_TABANI=\d+$', temel, re.M).group(0)
        durumlar = [
            ('A1  taban = koşan+1', degistir(temel, taban_satiri, f'NOBET_TABANI={kosan + 1}'),
             [ISARET_KUCULDU]),
            ('A2  taban = koşan-1', degistir(temel, taban_satiri, f'NOBET_TABANI={kosan - 1}'),
             [ISARET_BAYAT]),
            ('B   .kod yazılmaz',
             degistir(temel, 'echo $k > "$GECICI/$ad_dosya.kod"\n',
                      f'case "$g" in {HEDEF_NOBET}) : ;; *) echo $k > "$GECICI/$ad_dosya.kod" ;; esac\n'),
             [ISARET_KOSMADI, ISARET_ESITSIZ]),
            ('C   keşif bir nöbeti düşürür',
             degistir(temel, '    KESFEDILEN+=("$g")\n  else\n',
                      f'    case "$g" in {HEDEF_NOBET}) YARDIMCI+=("$g") ;; *) KESFEDILEN+=("$g") ;; esac\n  else\n'),
             [ISARET_KESIF]),
        ]
        for ad, metin, bekle in durumlar:
            kod, cikti, sn = kos(metin)
            eksik = [i for i in bekle if i not in cikti]
            tamam = kod != 0 and not eksik
            sonuc.append(tamam)
            print(f'{ad:<32} exit={kod}  {sn:.0f}s  → {"✅ KIRMIZI yandı" if tamam else "🔴 ISIRMADI"}')
            for s in satirlari(cikti, bekle):
                print(f'     {s}')
            if eksik:
                print(f'     ✕ beklenen işaret basılmadı: {eksik}')
    finally:
        if KOPYA.exists():
            KOPYA.unlink()
    ayni = GERCEK.read_bytes() == orijinal
    print(f'\nGERİ ALINDI → kopya silindi: {not KOPYA.exists()} · tools/nobetler.sh bire bir: {ayni}')
    if not ayni or KOPYA.exists():
        return 1
    return 0 if sonuc and all(sonuc) else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik koşucunun KOPYASINI
#   yazar ve dört tam suit koşturur; nöbet sanılırsa suit kendini çağırır.
#   `tools/nobetler.sh` onu "nöbet DEĞİL, koşulmadı" satırında SAYAR.
#   Emsal kuyruk: `tools/numbers/odul_seridi_mutasyon.py`.
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
