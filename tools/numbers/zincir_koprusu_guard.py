#!/usr/bin/env python3
"""
ZİNCİR KÖPRÜSÜ NÖBETİ — her tören bir sonraki halkayı adlandırır (2026-08-24)

═══ NEYİ KORUR ═══════════════════════════════════════════════════════════════
The Reader'ın direktifi (2026-08-03, TALEP-34):

    "(LFA(ItemTerminal(CryptoMarket))) authenticity is True Power. ATTAACK!"

Zincirin hâli şu olmalı — her halka bir SONRAKİNİ tetikler:

    LFA (kazan) → ENVANTER (gördün) → FORGE (güçlendir)
         ↑                                    ↓
    ACTIVITY (topla) ←──── EQUIPMENT (kuşan) ─┘

Bu köprüler tek tek ölçülerek indi ve her biri **somut bir kopukluğu**
kapattı. Skill hükmü (`referans/24 §3.1`) bunu şart koşuyor: *"her zihinsel
adımın bir tetikleyicisi olmalı… sonraki adımı tetikleyen somut öğe ne?
Adlandıramıyorsan o adım gerçekleşmez."*

Kopmanın şekli SESSİZDİR: kimse hata almaz, hiçbir test kırılmaz — yalnız
oyuncu bir sonraki adımı bulamaz ve zincir orada durur.

═══ NE ÇİVİLER ═══════════════════════════════════════════════════════════════
Dört köprünün de (a) anahtarı EN+TR'de YAŞAMALI, (b) kodda bir ROTAYA
bağlı olmalı.

  drop.owned.bridge        drop töreni → envanter        (B1)
  forge.success.wear       forge töreni → equipment      (B3)
  equip.empty.cta          equipment → LFA               (B4)
  equip.collection.bridge  LFA equipment → envanter      (B6, 2026-08-24)

⚠ ANAHTAR VAR ≠ KÖPRÜ VAR. Bir anahtar `Localizable.strings`te durup kodda
hiç okunmuyorsa köprü ÖLÜDÜR — `olu_bag_guard`ın `earned:` kusuruyla aynı
sınıf ([[feedback-var-olmak-anlamli-degil]]). Bu yüzden nöbet ikisini de
ayrı ayrı arar.

⚠ KÖPRÜ DİLİ de çivilenir: `<durum> · <sonraki eylem>` — yani metin bir
ORTA NOKTA (`·`) taşımalı. Bu, köprüyü bir CTA butonundan ayıran şey;
kanon `drop.owned.bridge`te doğdu ve emsal olarak üç kez uygulandı.

⚠ KAPSAM DÜRÜSTLÜĞÜ: zincirin B5 halkası (Activity ↔ envanter/forge) HÂLÂ
AÇIK ve bu nöbet onu denetlemez — çünkü henüz inmedi. İndiği turda buraya
eklenir. Nöbet bilmediği bir köprüyü "var" saymaz.

⚠ VE BU NÖBET ZİNCİRİN KENDİSİNİ ÇÖZMEZ: plan §KATMAN 1.A-2'nin yazdığı
gibi köprüler zinciri DAVET ediyor, mimari onu DAYATMIYOR (üç halka hâlâ
yan yana sekmelerde). O yapısal borç F6 sonrasına konumlu ve burada
kapanmış sayılmaz.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz, strings_kayitlari  # noqa: E402

SRC = KOK / 'CryptoHighway'
DILLER = {
    'en': SRC / 'Localization' / 'en.lproj' / 'Localizable.strings',
    'tr': SRC / 'Localization' / 'tr.lproj' / 'Localizable.strings',
}

# anahtar → (insan adı, varış deseni, sınıf)
#
# 🔴 SINIF AYRIMI BİR M0 KIRMIZISINDAN DOĞDU (2026-08-24). Nöbetin ilk
# yazımı dördünü de "köprü" sayıyordu ve DOĞRU kodu suçladı:
#
#  · `equip.empty.cta` bir KÖPRÜ DEĞİL, bir CTA BUTONU (`Button { … }`
#    içinde, fiil cümlesi: "Open Laser Focus Again"). Köprü grameri
#    (`<durum> · <sonraki eylem>`) ona uygulanmaz — o gramer köprüyü
#    butondan AYIRMAK için var; butona dayatmak ayrımı yok eder.
#
#  · `forge.success.wear` bir OVERLAY içinde ve rotayı doğrudan çağırmıyor;
#    `onEquip()` CALLBACK'ini çağırıyor. Bu deponun kanonu: overlay'e
#    router ENJEKTE EDİLMEZ (kök reaktif kaynak yasağının kardeşi) —
#    rotayı host verir. Nöbet yalnız `push…` arayınca doğru mimariyi
#    "kopuk" sandı.
#
# Ders (üçüncü kez): yanlış suçlayan nöbet GEVŞETİLEREK değil, DOĞRU
# SINIFLANDIRILARAK onarılır.
KOPRULER = {
    'drop.owned.bridge':       ('drop töreni → envanter',
                                r'openInventory\(\)|pushInventory\(', 'KOPRU'),
    # ⚠ ÇAĞRI aranır, TANIM değil — `onEquip` bir parametre adı olarak da
    #   geçer (`var onEquip: () -> Void`). Nöbetin ilk yazımı çıplak adı
    #   arıyordu ve M6 mutasyonu (çağrıyı sil, tanımı bırak) KAÇTI.
    #   Bugünün ÜÇÜNCÜ 'tanım ≠ çağrı' tuzağı.
    'forge.success.wear':      ('forge → equipment',
                                r'onEquip\(\)|pushItemStage\(', 'KOPRU'),
    'equip.empty.cta':         ('equipment → LFA',
                                r'pushLFA\w*\(', 'CTA'),
    'equip.collection.bridge': ('LFA equipment → envanter',
                                r'pushInventory\(', 'KOPRU'),
}


def main() -> int:
    ihlal: list = []

    # ── Swift gövdelerini bir kez oku (yorumlar ayıklanmış)
    kodlar: dict = {}
    for p in SRC.rglob('*.swift'):
        try:
            kodlar[p] = yorumsuz(p.read_text(encoding='utf-8'))
        except (OSError, UnicodeDecodeError):
            continue

    # ── VAKUM KORUMASI
    if len(kodlar) < 50:
        print(f'🔴 VAKUM: yalnız {len(kodlar)} Swift dosyası okundu (≥50 beklenir).\n'
              f'   Kök yolu değişmiş olabilir: {SRC} — nöbet KOŞMADI.')
        return 1

    sozlukler = {}
    for lp, p in DILLER.items():
        if not p.exists():
            ihlal.append(f'{lp}.lproj/Localizable.strings YOK — lock-step ölçülemez.')
            continue
        sozlukler[lp] = strings_kayitlari(p.read_text(encoding='utf-8'))

    for anahtar, (ad, rota, sinif) in KOPRULER.items():
        # (a) EN+TR lock-step
        eksik_dil = [lp for lp, s in sozlukler.items() if anahtar not in s]
        if eksik_dil:
            ihlal.append(
                f'`{anahtar}` ({ad}) şu dillerde YOK: {", ".join(eksik_dil)}.\n'
                '       Köprü metni tek dilde kalırsa öbür dildeki oyuncu\n'
                '       zincirin o halkasını hiç görmez.'
            )

        # (b) Köprü DİLİ — yalnız KOPRU sınıfına uygulanır.
        #     CTA'lar fiil cümlesidir ("Open Laser Focus Again"); orta nokta
        #     grameri köprüyü BUTONDAN ayırmak için var, butona dayatılmaz.
        for lp, s in (sozlukler.items() if sinif == 'KOPRU' else []):
            if anahtar in s and '·' not in s[anahtar]:
                ihlal.append(
                    f'`{anahtar}` [{lp}] köprü grameri dışında: orta nokta (·) YOK.\n'
                    f'       Değer: "{s[anahtar][:60]}"\n'
                    '       Kanon `<durum> · <sonraki eylem>` — köprüyü bir CTA\n'
                    '       butonundan ayıran şey tam olarak bu.'
                )

        # (c) Kodda okunuyor ve bir ROTAYA bağlı mı
        okuyanlar = [p for p, k in kodlar.items() if anahtar in k]
        if not okuyanlar:
            ihlal.append(
                f'`{anahtar}` ({ad}) KODDA OKUNMUYOR — köprü ÖLÜ.\n'
                '       Anahtar sözlükte durur, oyuncu hiçbir şey görmez\n'
                '       (`olu_bag_guard`ın `earned:` kusuruyla aynı sınıf).'
            )
            continue
        bagli = any(re.search(rota, kodlar[p]) for p in okuyanlar)
        if not bagli:
            ihlal.append(
                f'`{anahtar}` ({ad}) bir VARIŞA bağlı değil '
                f'(aranan: {rota}).\n'
                '       Metin görünür ama dokunuş hiçbir yere gitmez —\n'
                '       "sonraki adımı tetikleyen somut öğe" YOK.'
            )

    if ihlal:
        print('🔴 ZİNCİR KÖPRÜSÜ KIRIK:')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    kopru = sum(1 for v in KOPRULER.values() if v[2] == 'KOPRU')
    print(f'✅ ZİNCİR KÖPRÜLERİ TEMİZ ({kopru} köprü + '
          f'{len(KOPRULER) - kopru} CTA · EN+TR · varışa bağlı · köprü grameri)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
