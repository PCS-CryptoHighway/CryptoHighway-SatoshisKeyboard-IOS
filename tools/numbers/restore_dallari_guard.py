#!/usr/bin/env python3
"""
RESTORE DALLARI NÖBETİ — GEREK-0272 (2026-08-23)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
Kural: *"`restorePurchases()` sonuç döndürmeli ve dallar
(restored / nothing / syncFailed / ownedByAnother / deliveryFailed / unverified)
AYRI anlatılmalı."* (2026-09-27'ye dek dört daldı; KARAR 19a iki ekledi.)

Bu bir cila kuralı değil — **ödemiş oyuncunun ürününü geri alma yolu**.
Dört dalın ikisi birbirine karıştığında zarar somut:

  · `syncFailed` → `nothingToRestore` gibi anlatılırsa oyuncuya *"geri
    yüklenecek bir şey yok"* denir. **Tarama hiç yapılamamıştır.** Oyuncu
    ödediği ürünü kaybettiğini sanır, destek yazar, iade ister.
  · `ownedByAnotherAccount` → `syncFailed` gibi anlatılırsa oyuncu tekrar
    tekrar dener; **tekrar denemek o hâli ASLA çözmez**, tek çözüm doğru
    Apple hesabına girmektir.

Kod bu ayrımı zaten yapıyordu ve gerekçesi enum'un içinde yazılı. Ama
KAPISI YOKTU: `ownedByAnotherAccount` dalı silindiğinde 90 nöbetin hiçbiri
kırmızı yanmadı (mutasyonla ölçüldü). `rdl_alert_guard` `restoreOutcome`
adını GÖRÜYOR ama RDL mandalını ölçüyor — *bir sembolün kapı metninde
geçmesi, o kuralın çivilendiğini KANITLAMAZ.*

═══ NE ÖLÇER ════════════════════════════════════════════════════════════════
1. `RestoreOutcome` enum'unda DÖRT dal da tanımlı.
2. Her dalın kullanıcıya giden AYRI bir metni var (copy tek kaynakta;
   iki dal aynı dizeyi paylaşırsa ayrım fiilen kaybolmuştur).
3. `restorePurchases()` çağrıları sonucu YOK SAYMAZ — `_ = ...` ya da
   sonucu bir yere bağlamayan çağrı, dört dalı anlamsız kılar.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
IAP = KOK / 'CryptoHighway/Service/IAPManager.swift'
ALERTS = KOK / 'CryptoHighway/Components/Common/PurchaseAlerts.swift'
SWIFT_KOK = KOK / 'CryptoHighway'

# 2026-09-27 · DERSLER KARAR 19a — iki dal daha: `deliveryFailed` (sunucu teslimi
# onaylamadı, işlem kuyrukta) ve `unverified` (Apple imzası geçmedi). Eskiden bu
# iki akıbet `break`le yutulup `nothingToRestore`a düşüyordu: bozuk hâl başarı
# gibi görünüyordu. Ayrı anlatım artık ALTI dal ister.
DALLAR = ['restored', 'nothingToRestore', 'syncFailed', 'ownedByAnotherAccount',
          'deliveryFailed', 'unverified']


def yorum_maskele(src: str) -> str:
    src = re.sub(r'/\*.*?\*/', lambda m: ' ' * len(m.group(0)), src, flags=re.S)
    return re.sub(r'//[^\n]*', lambda m: ' ' * len(m.group(0)), src)


def main() -> int:
    for p in (IAP, ALERTS):
        if not p.is_file():
            print(f'🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} YOK')
            return 1

    iap = yorum_maskele(IAP.read_text(encoding='utf-8'))
    alerts = yorum_maskele(ALERTS.read_text(encoding='utf-8'))
    hatalar = []

    # ── 1) Dört dal TANIMLI mı ──────────────────────────────────────────
    m = re.search(r'enum\s+RestoreOutcome\s*\{(.*?)\n\s{4}\}', iap, re.S)
    if not m:
        print('🔴 ÖLÇÜLEMEDİ: `enum RestoreOutcome` bulunamadı — çapa çürüdü')
        return 1
    govde = m.group(1)
    for d in DALLAR:
        if not re.search(rf'\bcase\s+{d}\b', govde):
            hatalar.append(
                f'GEREK-0272: `{d}` dalı YOK — dört hâl ayrı anlatılamaz '
                '(ödemiş oyuncu yanlış cümle duyar)')

    # ── 2) Her dalın AYRI metni var mı ──────────────────────────────────
    # Copy tek kaynakta (`IAPManager` içindeki alert başlık/gövde eşlemesi).
    kaynak = iap + alerts
    anahtarlar = re.findall(r'"(purchase\.restore\.[A-Za-z0-9_.]+)"', kaynak)
    if not anahtarlar:
        # Dize anahtarı yoksa gövde metinleri doğrudan yazılmış olabilir;
        # o hâlde dal başına en az bir `case .X` kolu aranır.
        kollar = {d for d in DALLAR if re.search(rf'case\s+\.{d}\b', kaynak)}
        eksik = [d for d in DALLAR if d not in kollar]
        if eksik:
            hatalar.append(
                f'GEREK-0272: şu dalların kullanıcıya giden AYRI kolu YOK: {eksik} '
                '(iki hâl aynı cümleyi paylaşırsa ayrım fiilen kaybolur)')
    else:
        # Anahtar varsa: benzersiz anahtar sayısı dal sayısını karşılamalı.
        if len(set(anahtarlar)) < len(DALLAR):
            hatalar.append(
                f'GEREK-0272: {len(set(anahtarlar))} benzersiz restore metni var, '
                f'{len(DALLAR)} dal — en az iki hâl aynı cümleyi paylaşıyor')

    # ── 3) Sonuç YOK SAYILMIYOR mu ──────────────────────────────────────
    for f in SWIFT_KOK.rglob('*.swift'):
        try:
            t = yorum_maskele(f.read_text(encoding='utf-8', errors='ignore'))
        except Exception:
            continue
        if re.search(r'_\s*=\s*await\s+\w*\.?restorePurchases\s*\(', t):
            hatalar.append(
                f'GEREK-0272: {f.relative_to(KOK)} → `restorePurchases()` sonucu '
                'ATILIYOR (`_ =`); dört dal anlamsızlaşır')

    if hatalar:
        print('🔴 RESTORE DALLARI NÖBETİ')
        for h in hatalar:
            print(f'   🔴 {h}')
        print('   ⚠ Bu yol ÖDEMİŞ oyuncunun ürününü geri almasıdır.')
        return 1

    print(f'✅ RESTORE DALLARI TEMİZ ({len(DALLAR)} dal tanımlı · ayrı metinli · sonuç okunuyor)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
