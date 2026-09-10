#!/usr/bin/env python3
"""
ÖDÜL ŞERİDİ TAHTAYA AİTTİR — sıralama ekranı OLMAYAN ödülü vaat etmesin
(26.6, 2026-09-10)

═══ NEDEN VAR — ÖLÇÜLMÜŞ YANLIŞ VAAT ════════════════════════════════════════
Sıralama ekranında bir ÖDÜL ŞERİDİ var (2026-08-31, canlı şikâyetle:
*"ne ödül alacaklarını bile bilmiyorlar"*). Şerit doğru doğdu ama bir
kapısı eksik kaldı:

  · `LeaderBoard.swift` → `loadRewardPreview(...)` YALNIZ `.onAppear`de.
  · `LeaderBoardFilterBar` → `onChanged: { applyFilters() }`.
  · `LeaderBoardViewModel.setFilters` → `me = nil` · `gecilme = nil`,
    ama `rewardPreview`e DOKUNMUYORDU.

Yani oyuncu tahtayı ya da dönemi değiştirince liste ve "üstündeki insan"
şeridi yenileniyor, ÖDÜL ŞERİDİ önceki tahtanın kademelerini çizmeye devam
ediyordu. VM aynı disiplini `me` için zaten uyguluyordu; şerit o disiplinin
DIŞINDA bırakılmıştı ([[feedback_ikiz_ekran]]: tek yerde kapatılan kusur
ikizinde yaşar).

Yanlış vaadin BÜYÜKLÜĞÜ ölçüldü (`src/seed/leaderboard-rewards.seed.json`,
15 konfigürasyon · iOS'ta seçilebilen 4 tahta × 3 dönem = 12 ikili):

  · **6 ikili** (streak ×3 · mindLeague ×3): sunucuda ödül konfigürasyonu
    HİÇ YOK → `active:false`. Ekran yine de "1 → APS_MASTER · 2-3 → 300
    Gold · 4-10 → 100 Gold" vaat ediyordu. **Var olmayan ödül.**
  · **4 ikili** (lfa/market × WEEKLY, MONTHLY): kademe rakamları YANLIŞ
    (haftalık 1000/400 yerine günlük 300/100 basılıyordu).
  · 2 ikili tesadüfen doğru görünüyordu (lfa DAILY = yüklenen; market DAILY
    = lfa DAILY ile aynı sayılar). **Tesadüf bir kapı değildir.**

Ağırlık merdiveninde bu bir **İDDİA DOĞRULUĞU** kalemidir: ekranın kendi
cümlesi gerçekle uyuşmuyordu.

═══ NE ÖLÇER — DÖRT YASA ════════════════════════════════════════════════════
Hepsi YORUMSUZ kaynak üzerinde ölçülür (`tools/ortak/kaynak.yorumsuz`) —
bu dosyanın kendi açıklamaları kod sanılmasın ([[feedback_yorum_kodu_taklit_eder]]).

  Y1 · SETFILTERS ŞERİDİ DÜŞÜRÜR — `setFilters` GÖVDESİ içinde `me` ve
       `gecilme` ile birlikte `rewardPreview` ve `rewardKey` de nil'lenir.
       (Gövde ayrıştırılır; dosyanın başka yerindeki bir `rewardPreview = nil`
       bu yasayı GEÇEMEZ.)

  Y2 · FİLTRE ŞERİDİ TAZELER — `applyFilters()` GÖVDESİ içinde hem
       `setFilters(` hem `loadRewardPreview(` çağrılır ve SIRA doğrudur
       (`setFilters` önce: anahtarı düşüren o; ters sırada yeni cevap yutulur).

  Y3 · GEÇ CEVAP YUTULUR — `loadRewardPreview` gövdesinde `rewardPreview`
       ataması, kendisinden ÖNCE gelen bir `rewardKey == anahtar` kapısıyla
       korunur. (Konum ölçülür, varlık değil: kapı atamadan SONRA gelirse
       hiçbir şey korumaz.)

  Y4 · HATA ANAHTARI DÜŞÜRÜR — hata dalında `rewardKey` nil'lenir; aksi
       hâlde bir kez düşen istek ekran boyunca BİR DAHA sorulamazdı ve
       "sorulmadı" ile "soruldu ve düştü" aynı şekle sahip olurdu
       ([[feedback_vakum_basari]]). ⚠ Aynı dalda `rewardPreview`e ATAMA
       YASAK: uydurma bir `active:false` yazmak, "ödül yok" ile "soruyu
       soramadım"ı aynı şeye çevirirdi.

═══ VAKUM AYRIMI ════════════════════════════════════════════════════════════
Çıpaların (fonksiyon adları) HİÇBİRİ bulunamazsa nöbet YEŞİL DÖNMEZ:
"ÖLÇÜLEMEDİ" basıp 1 ile çıkar. Aracın başarısızlığı başarısıyla aynı
şekle sahip olamaz — `exit 0` yalan söyleyebilir ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(IOS_KOK / 'tools' / 'ortak'))
from kaynak import yorumsuz  # noqa: E402

VM = IOS_KOK / 'CryptoHighway/ViewModel/LeaderBoardViewModel.swift'
EKRAN = IOS_KOK / 'CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift'


def govde(kaynak: str, imza: str):
    """`imza`nın ilk `{`sinden eşleşen `}`sine kadarki GÖVDEyi döndür.

    Küme parantezi sayarak yürür — kapanış `}`si satır girintisinden
    TAHMİN EDİLMEZ. Bulunamazsa `None` (çağıran vakum dalını ayrı yazar).
    """
    i = kaynak.find(imza)
    if i < 0:
        return None
    j = kaynak.find('{', i)
    if j < 0:
        return None
    derinlik = 0
    for k in range(j, len(kaynak)):
        c = kaynak[k]
        if c == '{':
            derinlik += 1
        elif c == '}':
            derinlik -= 1
            if derinlik == 0:
                return kaynak[j + 1:k]
    return None


def main() -> int:
    hata = []
    olculemedi = []

    for yol in (VM, EKRAN):
        if not yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: kaynak yok — {yol}")
            return 1

    vm = yorumsuz(VM.read_text(encoding='utf-8'))
    ekran = yorumsuz(EKRAN.read_text(encoding='utf-8'))

    # VAKUM — gerçekten gövde okuduk mu?
    if len(vm) < 1500 or len(ekran) < 1500:
        print("🔴 VAKUM: yorumsuz kaynak şüpheli biçimde küçük — tarama kör olabilir")
        return 1

    # ── Y1 · setFilters ŞERİDİ DÜŞÜRÜR ───────────────────────────────────
    g_set = govde(vm, 'func setFilters(')
    if g_set is None:
        olculemedi.append('`setFilters(` gövdesi ayrıştırılamadı (imza değişmiş olabilir)')
    else:
        # Rol ölçümü: SIFIRLAMA atamaları. `me = nil` zaten canlı yasadır;
        # yenileri onun YANINDA olmalı — dosyanın başka yerinde değil.
        for alan in ('rewardPreview', 'rewardKey'):
            if not re.search(r'\b%s\s*=\s*nil\b' % alan, g_set):
                hata.append(
                    f"Y1 — `setFilters` gövdesinde `{alan} = nil` YOK: tahta/dönem "
                    f"değişince ÖNCEKİ tahtanın ödül kademeleri ekranda kalır "
                    f"(6 ikilide sunucu `active:false` derken ekran ödül vaat eder)"
                )
        # Kardeş disiplin hâlâ ayakta mı — biri sökülürse ikisi de çürür.
        for alan in ('me', 'gecilme'):
            if not re.search(r'\b%s\s*=\s*nil\b' % alan, g_set):
                hata.append(f"Y1 — `setFilters` gövdesinde `{alan} = nil` YOK (kardeş disiplin söküldü)")

    # ── Y2 · applyFilters ŞERİDİ TAZELER (ve SIRA doğru) ─────────────────
    g_apply = govde(ekran, 'private func applyFilters()')
    if g_apply is None:
        olculemedi.append('`applyFilters()` gövdesi ayrıştırılamadı')
    else:
        i_set = g_apply.find('setFilters(')
        i_load = g_apply.find('loadRewardPreview(')
        if i_load < 0:
            hata.append(
                "Y2 — `applyFilters()` `loadRewardPreview(` ÇAĞIRMIYOR: filtre "
                "değişimi ödül şeridini tazelemez, şerit yabancı tahtayı çizer"
            )
        elif i_set < 0:
            hata.append("Y2 — `applyFilters()` `setFilters(` ÇAĞIRMIYOR (filtre hiç uygulanmıyor)")
        elif i_load < i_set:
            hata.append(
                "Y2 — SIRA TERS: `loadRewardPreview` `setFilters`ten ÖNCE. `setFilters` "
                "anahtarı düşürdüğü için gelen cevap YUTULUR ve şerit hiç çizilmez"
            )

    # ── Y3 · GEÇ CEVAP YUTULUR ───────────────────────────────────────────
    g_load = govde(vm, 'func loadRewardPreview(')
    if g_load is None:
        olculemedi.append('`loadRewardPreview(` gövdesi ayrıştırılamadı')
    else:
        # 🔴 MS3 DERSİ (2026-09-10) — BU KURAL BİR KEZ YANLIŞ BLOĞU ÖLÇTÜ.
        # İlk yazımında kapı `loadRewardPreview`in TÜM gövdesinde aranıyordu.
        # Gövdede iki `rewardKey == …` var: biri HATA dalında (`.sink`
        # completion), öteki `receiveValue`da. Hata dalınınki metinde DAHA
        # ÖNCE geçtiği için "atamadan önce bir kapı var" testi YEŞİL geçti —
        # ve `receiveValue`daki gerçek kapıyı SİLEN mutasyon (MS3) nöbeti
        # kırmadı. Koruyan kapı ile koruma iddiası AYRI bloklardaydı
        # ([[feedback_mutasyon_yesil_kalirsa]]: iddia YANLIŞ BLOĞU eşleştirir).
        # ⇒ Kural `receiveValue` kapanışının İÇİNE daraltıldı.
        g_cevap = govde(g_load, 'receiveValue:')
        if g_cevap is None:
            olculemedi.append('`receiveValue:` kapanışı ayrıştırılamadı')
            g_cevap = ''
        m_atama = re.search(r'\.?\brewardPreview\s*=\s*response\.data', g_cevap)
        if not m_atama:
            hata.append("Y3 — `receiveValue` cevabı `rewardPreview`e HİÇ yazmıyor (şerit ölü)")
        else:
            # Kapı ATAMADAN ÖNCE gelmeli. `feedback_varlik_sorgusu_kordur`:
            # "geçiyor mu" sorusu kördür — KONUM ölçülür.
            kapilar = [m.start() for m in re.finditer(r'rewardKey\s*==\s*\w+', g_cevap)]
            oncekiler = [p for p in kapilar if p < m_atama.start()]
            if not oncekiler:
                hata.append(
                    "Y3 — `rewardPreview = response.data` bir `rewardKey == …` kapısıyla "
                    "KORUNMUYOR: geç gelen cevap yabancı tahtanın kademelerini basar"
                )
            # 🔴 BU KONTROL BİR TUR BOYUNCA VAKUMDU (2026-09-10, çürütme turu).
            # Eski hâli TÜM gövdede `rewardKey\s*=\s*(?!=)` arıyordu ve
            # yorumu "bilerek tüm gövdeye bakar" diyordu. Ama Y4 hata dalında
            # `rewardKey = nil` ZORUNLU kılıyor — o satır bu deseni HER ZAMAN
            # tatmin ediyordu. Sonuç: `rewardKey = anahtar` kurulumu SİLİNSE de
            # (MX1) nöbet yeşil kalıyor, `guard rewardKey == anahtar` nil'le
            # karşılaştırıp her zaman düşüyor, ÖDÜL ŞERİDİ HİÇBİR TAHTADA
            # ÇİZİLMİYOR. Tam özellik ölümü, nöbet yeşil.
            # Bir assertion'ı memnun eden şey, sınadığını sandığı şey olmayabilir
            # ([[feedback_mutasyon_yesil_kalirsa]] — kural İKİ yerde).
            # ⇒ Kurulum İSTEĞİ AÇMADAN ÖNCE olur: `.sink` zincirinden ÖNCEKİ
            #   blokta ve nil OLMAYAN bir değere. Y4'ün nil'i artık buraya
            #   ulaşamaz.
            sink_i = g_load.find('.sink')
            on_blok = g_load[:sink_i] if sink_i >= 0 else g_load
            if not re.search(r'\brewardKey\s*=\s*(?!nil\b)(?!=)\w', on_blok):
                hata.append("Y3 — `loadRewardPreview` isteği açmadan ÖNCE `rewardKey`i "
                            "KURMUYOR (kapı nil'le karşılaştırır, şerit hiç çizilmez)")

        # ── Y4 · HATA ANAHTARI DÜŞÜRÜR, ŞERİDİ UYDURMAZ ──────────────────
        g_hata = govde(g_load, 'if case .failure')
        if g_hata is None:
            hata.append(
                "Y4 — hata dalı YOK: bir kez düşen istek ekran boyunca bir daha "
                "sorulamaz ('sorulmadı' ile 'soruldu ve düştü' aynı şekle sahip olur)"
            )
        else:
            if not re.search(r'\brewardKey\s*=\s*nil\b', g_hata):
                hata.append("Y4 — hata dalında `rewardKey = nil` YOK: istek kalıcı olarak körleşir")
            if re.search(r'\brewardPreview\s*=', g_hata):
                hata.append(
                    "Y4 — hata dalı `rewardPreview`e ATIYOR: 'ödül yok' ile 'soruyu "
                    "soramadım' aynı şeye dönüşür (sunucuda kaçınılan kusurun istemci ikizi)"
                )

    # ── VAKUM DALI: ölçemediysek YEŞİL DÖNME ─────────────────────────────
    if olculemedi:
        print("🔴 ÖLÇÜLEMEDİ — %d çıpa bulunamadı (desen değişmiş):" % len(olculemedi))
        for o in olculemedi:
            print(f"   · {o}")
        print("   Nöbetin sessizce yeşil dönmesi, kusurun yokluğu DEĞİL körlüğüdür.")
        return 1

    if hata:
        print("🔴 ÖDÜL ŞERİDİ TAHTAYA AİT DEĞİL — %d KUSUR" % len(hata))
        for h in hata:
            print(f"   · {h}")
        print("\n   Ekran, oyuncuya OLMAYAN bir ödül vaat ediyor (İDDİA DOĞRULUĞU).")
        print("   Ödül KAZANILIR: kademeler yalnız oynayarak alınır, satılmaz.")
        return 1

    print("✅ ödül şeridi tahtaya ait: setFilters düşürür (4 alan) · applyFilters "
          "sırayla tazeler · geç cevap yutulur · hata anahtarı düşürür")
    return 0


if __name__ == "__main__":
    sys.exit(main())
