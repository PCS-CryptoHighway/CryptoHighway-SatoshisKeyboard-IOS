#!/usr/bin/env python3
"""
OLMAYAN MEKANİK NÖBETİ — GEREK-0065'in kapısı (2026-08-25)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Anayasa GEREK-0065: *"Kopya dürüstlüğü zorunludur: tutulmayan vaat ve yalan
formül metinden çıkarılır."* Kapı denetiminde bu kural **KRİTİK ve KAPISIZ**
işaretliydi — ve ihlali BUGÜN canlıydı:

`Components/Profile/ProfileItem.swift § friendsSection` boş durumu şunu
yazıyordu:
    EN "Add players you meet to get matchmaking bonuses."
    TR "Tanıştığın oyuncuları ekle, eşleştirme bonusları kazan."

🔴 **Eşleştirme bonusu diye bir mekanik OYUNDA YOK.** Ölçüldü: iki depoda
`matchmaking` sembolü sıfır. Dahası arkadaşlık isteği GÖNDERME yolu da yok —
`FeatureGate.friendsSurfaceEnabled = false` bunu kendi gerekçesiyle yazıyor
(*"istemcide istek gönderen bir yol yok → liste yapısal olarak asla
dolamaz"*). Yani ekran, oyuncudan yapması İMKÂNSIZ bir şey istiyor ve
karşılığında UYDURMA bir ödül vaat ediyordu.

🔴 **VE YALAN ÇEVRİLMİŞTİ.** İlk teşhisim "ham İngilizce literal" idi ve
YANLIŞTI: dize tabloda İKİ VARYANTLA ve İKİ DİLDE duruyordu (ikincisi
üstüne "team up faster" diye ikinci bir olmayan mekanik vaat ediyordu).
Kusur çeviri eksikliği değil — uydurma mekanik özenle Türkçeye de taşınmış.
*Bir yalanın çevrilmiş olması, onu iki kez söylemektir.*

Dürüst ikizi ZATEN yazılıydı: `Friends.swift` aynı boşluğu
`friends.empty.reason` ile doğru anlatıyor (*"Sending friend requests is not
in the app"*). Yalan kopya, kendi doğru karşılığını ATLAYARAK yazılmıştı
([[feedback_ikiz_ekran]]).

═══ NE ÇİVİLER ══════════════════════════════════════════════════════════════
1. Aşağıdaki kütükteki mekanik adları OYUNCUYA GÖRÜNEN metinde geçemez:
   `Localizable.strings` (iki dil) ve Swift **dize literalleri**.
   ⚠ Yorumlar taranmaz — bu dosyanın ve kod içindeki gerekçe yorumlarının
   kendi kusurunu tetiklememesi için (`yorumsuz` ile ayıklanır). Aynı ders
   `dokunus_hissi_guard`ta öğrenildi: `yorumsuz` bir ARAÇTIR, nereye
   uygulanacağı ÖLÇÜLÜR.
2. KÜTÜK BAYATLAMAZ: her kalemin "bu mekanik YOK" iddiası HER KOŞUDA yeniden
   ölçülür. Mekanik bir gün gerçekten inerse (sembolü kodda doğarsa) nöbet
   YİNE kırmızı yanar ve *"bu satırı sil"* der — çünkü o gün kopya artık
   yalan değildir ve yasak, dürüst bir cümleyi engellemeye başlar.
   Emsal: `muhur_envanter_guard`ın BORÇ kütüğü.

⚠ KAPSAM DÜRÜSTLÜĞÜ: bu nöbet YALNIZ kütükteki adları bilir. "Tutulmayan her
vaadi" yakalayamaz — o insan denetimidir. Kütük, YAŞANMIŞ ihlallerin
kaydıdır; yeni bir yalan yakalandığında buraya ölçümüyle eklenir.

Mutasyonla kanıtlandı.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

SRC = KOK / 'CryptoHighway'
STRINGS = [SRC / 'Localization' / f'{d}.lproj' / 'Localizable.strings' for d in ('en', 'tr')]
SUNUCU = ortak_kok("ev") / 'src'

# ── KÜTÜK ───────────────────────────────────────────────────────────────────
# ad → (oyuncuya görünen metinde yasak desenler, mekanik VAR MI diye bakılacak
#       semboller, ölçülmüş gerekçe)
OLMAYAN: dict[str, dict] = {
    'eşleştirme bonusu': {
        # 🔴 KAPSAM DARALTILDI (2026-08-27) — VE BU NÖBETİN ÇAĞRISIYLA.
        #
        # Nöbet kırmızı yandı: *"mekanik artık KODDA — clash.matchmaking.ts"*.
        # Haklıydı: **eşleştirme İNDİ** (`ClashQueue` + `matchmakeOnce`, 16 test
        # / 6 mutasyon). Yani `matchmaking` kelimesi ARTIK BİR YALAN DEĞİL.
        #
        # ⚠ AMA KALEM SİLİNMEDİ, ÇÜNKÜ YALANIN TAMAMI O DEĞİLDİ. Yasaklanan
        # cümle *"Add players you meet to get matchmaking bonuses"* idi:
        # vaat edilen şey eşleştirme değil, **arkadaşlığa bağlı bir BONUS**.
        # Ölçüldü (2026-08-27): iki depoda da böyle bir ödül YOK — eşleşme
        # arkadaşlıktan değil `ClashRank.points`ten türüyor.
        # ⇒ Yasak, hâlâ YALAN olana daraltıldı; dürüst kelime serbest bırakıldı.
        # Nöbet yanlış suçladığında GEVŞETİLMEZ, DAHA DOĞRU yapılır.
        'yasak': [r'matchmaking bonus', r'eşleştirme bonus', r'eslestirme bonus'],
        # 🔴 SONDAKİ `\b` YOK — VE BU BİR MUTASYONDAN ÖĞRENİLDİ (M4, 2026-08-25).
        # İlk yazım `\bmatchmaking\b` idi; `matchmakingEnabled` sembolünü EKLEYİP
        # nöbeti sınadım ve YEŞİL kaldı: kelime sınırı, ardından gelen `E`
        # yüzünden tutmuyordu. Yani mekanik gerçekten inse kütük sessizce
        # bayatlayacak ve yasak dürüst bir cümleyi engellemeye devam edecekti.
        # Bir mekanik `xEnabled`/`xService`/`xViewModel` olarak doğar — kök
        # aranır, tam kelime değil.
        # ⚠ VARLIK SORGUSU DA DARALDI: artık "eşleştirme var mı" değil,
        # "eşleştirme BONUSU var mı" sorulur. Eskisi bugün YEŞİL döner ve
        # kalemi sahte bir şekilde bayat gösterirdi.
        'varlik': [r'(?i)\bmatchmakingBonus', r'(?i)\beslestirmeBonus',
                   r'(?i)\bmatchmaking_bonus'],
        'neden': (
            'Ölçüldü 2026-08-25: iki depoda da eşleştirme mekaniği YOKTU ve '
            'arkadaşlık isteği GÖNDERME yolu da yoktu. '
            '2026-08-27 GÜNCELLEMESİ: eşleştirme İNDİ (`clash.matchmaking.ts` '
            '— kuyruk + puan penceresi + atomik sahiplenme). Ama vaat edilen '
            'şey eşleştirme değil ARKADAŞLIĞA BAĞLI BİR BONUSTU ve o hâlâ '
            'YOK: eşleşme `ClashRank.points`ten türüyor, arkadaşlıktan değil. '
            'Yasak o yüzden dar tutuldu, silinmedi.'
        ),
    },
    'takım kurma': {
        'yasak': [r'team up', r'ekip kur', r'takım kur', r'takim kur'],
        # Aynı ders: kök aranır. `party` TEK BAŞINA aranmaz — sunucuda 8 masum
        # isabeti var (`thirdParty` ailesi); kütük, ölçülmüş dar desenle yazılır.
        'varlik': [r'(?i)\bteamUp', r'(?i)\bparty(Invite|Member|Slot)',
                   r'(?i)\bguild', r'(?i)\bclanS?(ystem|ervice|Member)'],
        'neden': (
            'Ölçüldü 2026-08-25: `teamUp`/`guild`/`clan` iki depoda da SIFIR. '
            'Silinen ikinci varyant ("…and team up faster.") bunu vaat '
            'ediyordu — birinci yalanın yanında ikinci bir yalan.'
        ),
    },
}


def strings_metinleri() -> list[tuple[str, int, str]]:
    """(dosya, satır, DEĞER) — anahtar değil DEĞER taranır.

    Anahtarın kendisi bir kimliktir; oyuncu onu görmez. Yasak, oyuncunun
    GÖRDÜĞÜ tarafa uygulanır — aksi hâlde `friends.matchmaking.note` gibi
    masum bir anahtar adı kırmızı yakardı.
    """
    kayit = re.compile(r'^\s*"(?:[^"\\]|\\.)*"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
    out = []
    for p in STRINGS:
        if not p.is_file():
            continue
        for i, l in enumerate(p.read_text(encoding='utf-8', errors='ignore').split('\n')):
            m = kayit.match(l)
            if m:
                out.append((p.name + '/' + p.parent.name, i + 1, m.group(1)))
    return out


def swift_literalleri() -> list[tuple[str, int, str]]:
    """Swift kaynağındaki dize literalleri — YORUMLAR AYIKLANMIŞ."""
    lit = re.compile(r'"((?:[^"\\]|\\.)*)"')
    out = []
    for p in sorted(SRC.rglob('*.swift')):
        kod = yorumsuz(p.read_text(encoding='utf-8', errors='ignore'))
        for i, l in enumerate(kod.split('\n')):
            for m in lit.finditer(l):
                if len(m.group(1)) >= 4:
                    out.append((str(p.relative_to(SRC)), i + 1, m.group(1)))
    return out


def mekanik_var_mi(desenler: list[str]) -> list[str]:
    """Mekanik KODDA doğmuş mu — kütüğün bayatlığını ölçer."""
    bulgu = []
    for kok, uzanti in ((SRC, '*.swift'), (SUNUCU, '*.ts')):
        if not kok.is_dir():
            continue
        for p in kok.rglob(uzanti):
            if 'node_modules' in str(p):
                continue
            kod = yorumsuz(p.read_text(encoding='utf-8', errors='ignore')) \
                if uzanti == '*.swift' else p.read_text(encoding='utf-8', errors='ignore')
            for d in desenler:
                if re.search(d, kod):
                    bulgu.append(f'{p.name}:{d}')
                    break
    return bulgu


def main() -> int:
    metinler = strings_metinleri()
    literaller = swift_literalleri()

    # ── VAKUM: okuma başarısız olursa "ihlal yok" DEMEK DEĞİLDİR.
    if len(metinler) < 800:
        print(f'🔴 VAKUM: yalnız {len(metinler)} strings kaydı okundu (≥800 beklenir) — '
              'nöbet KOŞMADI sayılır.')
        return 1
    if len(literaller) < 500:
        print(f'🔴 VAKUM: yalnız {len(literaller)} Swift literali okundu (≥500 beklenir).')
        return 1
    if not OLMAYAN:
        print('🔴 VAKUM: kütük BOŞ — `all([])` daima True; nöbet hiçbir şey koruyamaz.')
        return 1

    ihlal: list[str] = []
    for ad, k in OLMAYAN.items():
        desen = re.compile('|'.join(k['yasak']), re.I)

        for kaynak, kume in (('strings', metinler), ('swift', literaller)):
            for dosya, satir, deger in kume:
                if desen.search(deger):
                    ihlal.append(
                        f'`{ad}` OYUNCUYA GÖRÜNEN metinde: {dosya}:{satir}\n'
                        f'       → "{deger[:90]}"\n'
                        f'       {k["neden"]}\n'
                        '       ⇒ Tutulmayan vaat metinden ÇIKAR (GEREK-0065). '
                        'Dürüst karşılığı varsa ONA devret, yeni dize yazma.'
                    )

        # KÜTÜK BAYATLAMAZ — mekanik gerçekten indiyse yasak zarar verir.
        dogdu = mekanik_var_mi(k['varlik'])
        if dogdu:
            ihlal.append(
                f'`{ad}` KÜTÜĞÜ BAYAT: mekanik artık KODDA — {", ".join(dogdu[:4])}\n'
                '       Yasak bugün dürüst bir cümleyi engelliyor olabilir.\n'
                '       ⇒ Bu kalemi kütükten SİL; muafiyet sessizce ölümsüzleşemez.'
            )

    if ihlal:
        print(f'🔴 OLMAYAN MEKANİK VAAT EDİLİYOR: {len(ihlal)}')
        for x in ihlal:
            print(f'   ✕ {x}')
        return 1

    print(f'✅ OLMAYAN MEKANİK TEMİZ ({len(OLMAYAN)} kayıtlı yalan · '
          f'{len(metinler)} strings değeri + {len(literaller)} Swift literali tarandı)')
    for ad in OLMAYAN:
        print(f'   · yasak DURUYOR: {ad} (mekanik hâlâ yok — ölçüldü)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
