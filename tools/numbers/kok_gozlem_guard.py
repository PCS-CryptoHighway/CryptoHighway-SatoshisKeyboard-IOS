#!/usr/bin/env python3
"""
KÖK GÖZLEM NÖBETİ — "gözlenen ama OKUNMAYAN bağ" yasağı (2026-08-22, PK-teknik-02)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
`MainTabView` uygulamanın KÖKÜDÜR: 1690 satır ve altında ~20 kutlama/overlay
host'u. SwiftUI'da bir `@EnvironmentObject` bildirmek "bu nesneyi kullanacağım"
demek DEĞİLDİR — "bu nesnenin HER yayınında gövdemi yeniden değerlendir"
demektir. Bedel yayın başına ödenir, kazanç ise yalnız gerçekten OKUNAN
property varsa doğar.

Kökte BEŞ `@EnvironmentObject` vardı ve ÜÇÜ hiçbir şey okumuyordu — üçünün de
tüm kullanımı METOT çağrısıydı:

  · `userVM` (UserViewModel, 16 @Published) → yalnız
    `getUnreadNotificationCount()` (2 çağrı yeri). Yani her `wallet`
    yenilemesi, her unread güncellemesi kökü ve tüm host'ları geçersiz
    kılıyordu; ekranda karşılığı SIFIRDI.
  · `notificationsVM` (3 @Published) → yalnız `requestPermissionAndRegister(…)`.
  · `coachmark` (TutorialCoordinator, 3 @Published) → yalnız `startIfNeeded(…)`
    ve `updateAnchorFrames(…)`. En pahalısı buydu: `updateAnchorFrames` tur
    AKTİFKEN elle `objectWillChange.send()` yolluyor ve anchor frame'leri
    SCROLL'un HER KARESİNDE üretiliyor → bir tutorial turu boyunca kök her
    karede yeniden değerlendiriliyordu (120Hz = 8.33 ms bütçe).

Bu kusurun şekli boşluktur: derleme geçer, testler yeşildir, oyun açılır.
[[feedback_var_olmak_anlamli_degil]] — abonelik VARDI, okuma YOKTU.

═══ NEDEN HAM SAYI DEĞİL, SINIFLANDIRMA ════════════════════════════════════
"Kökte en fazla N `@EnvironmentObject` olsun" demek YANILTICIDIR
([[feedback_ham_sayi_yaniltir]]): iki abonelik sökülüp yerine bir tanesi
eklenirse sayı düşer ama kusur yaşar. Bu nöbet SAYMAZ, SINIFLANDIRIR: her
`<ad>.<üye>` kullanımı METOT ÇAĞRISI mı (arkasında `(` var) yoksa PROPERTY
OKUMASI mı? Kökteki her `@EnvironmentObject`un EN AZ BİR property okuması
olmak ZORUNDADIR. Yoksa o bağ, bedeli ödenip karşılığı alınmayan bir bağdır.

═══ VE "SİLEREK DÜZELTME" AYRI BİR KUSURDUR ════════════════════════════════
Aboneliği kaldırmanın en kolay yolu ÇAĞRIYI da silmektir — o zaman nöbet
yeşil yanar, unread rozeti hiç yenilenmez, push izni hiç istenmez, tutorial
turu hiç açılmaz. [[feedback_transform_dont_delete]]. Bu yüzden nöbet İKİ
sayıyı birden ister: abonelik GİTMİŞ **ve** çağrı DURUYOR olmalı. Çağrının
yeni adresi de doğrulanır (`shared` bildirimi kendi dosyasında, leaf modifier
kendi `@EnvironmentObject`uyla).

═══ KENDİ KURULUMUNU ÖLÇMEZ ════════════════════════════════════════════════
Yasak KÖK bölgede okunur, kanıt BAŞKA yerlerden gelir:
  · MainTabView.swift kök `struct` bölgesi  → yasağın uygulandığı yer
  · MainTabView.swift DOSYA SEVİYESİ struct'ları (CoachmarkBridge) → çağrının
    yeni adresi; kök bölgeden ayrı dilimlenir
  · UserViewModel.swift / NotificationsDevicesViewModel.swift → `shared`
    bildirimi ve yayın sayısı
  · CoachmarkEngine.swift → TutorialCoordinator'ın yayın sayısı
Hiçbir iddia, iddianın yazıldığı satırdan doğrulanmaz.

═══ VAKUM KORUMASI ═════════════════════════════════════════════════════════
"Bakamadım" ile "temiz" bu depoda asla aynı şekle sahip olamaz:
  · dosya yoksa                          → 1
  · kök bölge bulunamazsa / kısaysa      → 1
  · kökte HİÇ `@EnvironmentObject` yoksa → 1 (sembol yeniden adlandırılmış)
  · kök bölge `lfaStore`u ya da leaf'in `coachmark`ını YUTARSA → 1
    (dilimleyici bozulmuş demektir; sessizce doğru cevap veremez)

═══ ÜÇ KÖK (bulgu #54, 2026-09-22) ═════════════════════════════════════════
Nöbet doğduğunda tek kök `MainTabView`dı. M1-B2 iki kök daha doğurdu:
`SKKabukKapisi` (hangi kabuk kurulacak — TabView'ın ÜSTÜNDE) ve `SKKokKabuk`
(SK'nin beş dünyalı TabView'ı). Tek yola bakan nöbet SK kökünde
`@EnvironmentObject var userVM: UserViewModel` doğsa YEŞİL kalırdı. Artık
`KOKLER` listesindeki HER kökte A (okunmayan bağ) ve B (geri dönemez tip)
koşar ve her kökün dilimlenen gövde boyu (satır · karakter) basılır.
  · kök dosyası yoksa                        → 🔴 VAKUM
  · `struct <Kök>: View {` dilimlenemezse      → 🔴 ÖLÇEMEDİM
  · gövde kökün kendi satır eşiğinden kısaysa  → 🔴 ÖLÇEMEDİM
  · kökte HİÇ gözlem bağı yoksa               → 🔴 ÖLÇEMEDİM
Bağ sınıfı genişledi: `@EnvironmentObject` yanında `@ObservedObject` ve
`@StateObject` da sınıflandırılır — SK kökleri gözlemi `@ObservedObject …
= X.ortak` ile kurar ve yayın maliyeti ikisinde AYNIDIR. (Bugün MainTabView
kökünde bu iki sarmalayıcı yok; Classic'in hükmü değişmedi.) C (taşındı
kanıtı), D (CoachmarkBridge leaf'i) ve dilim kanıtı Classic'e özgü
gerçeklerdir, yalnız `MainTabView`da koşar: SK kökünde o tesisat BUGÜN YOK
(`SKKokKabuk.swift` başlığı, "BEDELİ YAZILI" — M1-E kararı).

Kullanım:  python3 tools/numbers/kok_gozlem_guard.py
Çıkış   :  ihlalde 1, ölçülemediğinde de 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KOK_VIEW = IOS_KOK / "CryptoHighway" / "View" / "MainTabView.swift"
USER_VM = IOS_KOK / "CryptoHighway" / "ViewModel" / "UserViewModel.swift"
NOTIF_VM = (
    IOS_KOK / "CryptoHighway" / "ViewModel" / "Notifications"
    / "NotificationsDevicesViewModel.swift"
)
COACH_MOTOR = IOS_KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"

KOK_STRUCT = "MainTabView"

# ── KÖK LİSTESİ (bulgu #54) ──────────────────────────────────────────────
# (struct adı, dosya, dilim için asgari satır, Classic'e özgü kanıtlar koşsun mu)
# Ölçüm günü (2026-09-22): MainTabView 904 · SKKokKabuk 133 · SKKabukKapisi
# 25 satır (tam-satır yorumlar sökülmüş). MainTabView eşiği nöbetin doğuş
# eşiği; SK eşikleri bugünkü boyun ~yarısı — kalite çıtası değil, "dilim
# boşa koştu" alarmı.
KOKLER = (
    (KOK_STRUCT, KOK_VIEW, 300, True),
    ("SKKokKabuk", IOS_KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKokKabuk.swift", 60, False),
    ("SKKabukKapisi", IOS_KOK / "CryptoHighway" / "SK" / "Kabuk" / "SKKabukKapisi.swift", 10, False),
    # Dördüncü kök (M1-C): uyanış. Ölçüm günü (2026-09-24) ~12 satır.
    ("SKUyanisRoot", IOS_KOK / "CryptoHighway" / "SK" / "Uyanis" / "SKUyanisRoot.swift", 6, False),
)

# ── BAĞSIZ KÖKLER (M1-C, 2026-09-24) ──────────────────────────────────────
# Uyanış kökü (not §5) gövdesinde HİÇ gözlem bağı taşımaz: akış nesnesi
# coordinator'dan `let` gelir ve onu yalnız yapraklar gözler. Bu köklerde
# "bağ yok" VAKUM değil KURALDIR — ama boş liste yine kanıt değildir: dilimin
# doğru yere baktığını pozitif bir ÇAPA kanıtlar (kökün `let` bildirimi).
# Çapa yoksa 🔴 ÖLÇEMEDİM; bağ belirirse 🔴 İNCE KÖK İHLALİ.
BAGSIZ_KOKLER = {
    "SKUyanisRoot": r"\blet\s+akis\s*:\s*SKUyanisAkisi\b",
}

# ── GERİ DÖNEMEZ: adı ve SEBEBİ birlikte yaşar ────────────────────────────
# Sadece "property okumuyor" kuralına bırakılamaz: bir gün bu sınıflardan
# birinin tek bir property'si okunursa kural susardı, oysa maliyet o sınıfın
# yayın SIKLIĞINDAN geliyor (anchor frame'i scroll'un her karesinde yayılır).
# Bu yüzden çapa AD ve TİPtir, sayı değil ([[feedback_satir_referansi_curur]]).
KOKTE_YASAK = {
    "UserViewModel":
        "16 @Published taşıyor ve kökte tek kullanımı `getUnreadNotificationCount()` "
        "metot çağrısıydı; wallet/unread her yenilendiğinde 1690 satırlık kök + ~20 "
        "overlay host'u boşuna geçersiz kılınıyordu. Erişim yolu: `UserViewModel.shared`.",
    "NotificationsDevicesViewModel":
        "Kökte tek kullanımı `requestPermissionAndRegister(…)` metot çağrısıydı; "
        "cihaz kaydı sırasında `isRegistering` iki kez yayın yapıyor ve karşılığında "
        "ekranda hiçbir şey değişmiyordu. Erişim yolu: "
        "`NotificationsDevicesViewModel.shared`.",
    "TutorialCoordinator":
        "`updateAnchorFrames` tur aktifken HER SCROLL KARESİNDE elle "
        "`objectWillChange.send()` yolluyor; kök buna abone olursa 120Hz bütçesi "
        "her karede kök gövdesini ödemek zorunda kalır. Erişim yolu: "
        "`CoachmarkBridge` leaf modifier'ı.",
}

# ── TAŞINDI KANITI: abonelik gitti VE çağrı duruyor ───────────────────────
# (dosya, aranan metin, kalem adı, kusur açıklaması)
TASINDI_KANITI = [
    (USER_VM, "static weak var shared: UserViewModel?", "UserViewModel.shared bildirimi",
     "Kök artık `UserViewModel.shared` üzerinden çağırıyor; bildirim silinirse "
     "unread sayacı sessizce yenilenmez olur."),
    (KOK_VIEW, "UserViewModel.shared?.getUnreadNotificationCount()",
     "unread çağrısı (kökte)",
     "Abonelik söküldü diye ÇAĞRI da silinirse bildirim rozeti hiç tazelenmez — "
     "sessiz kayıp, nöbet ise yeşil kalırdı."),
    (NOTIF_VM, "static weak var shared: NotificationsDevicesViewModel?",
     "NotificationsDevicesViewModel.shared bildirimi",
     "Push izni/cihaz kaydı bu yoldan çağrılıyor."),
    (KOK_VIEW, "NotificationsDevicesViewModel.shared?.requestPermissionAndRegister(",
     "push izin çağrısı (kökte)",
     "Çağrı silinirse push izni HİÇ istenmez; hata belirtisi 'hiçbir şey olmaması'dır."),
]

# ── LEAF ADRESİ: coachmark'ın yeni sahibi ─────────────────────────────────
LEAF_STRUCT = "CoachmarkBridge"
LEAF_ZORUNLU = [
    ("@EnvironmentObject", "leaf nesneyi KENDİ tutmalı — yoksa kökten geri kaçar"),
    ("TutorialCoordinator", "tuttuğu tip adıyla yazılı olmalı"),
    ("coachmark.updateAnchorFrames(", "anchor frame akışı taşındı, silinmedi"),
    ("coachmark.startIfNeeded(.secondTap)", "ikinci-dokunuş kapsülü taşındı, silinmedi"),
    ("coachmark.startIfNeeded(.chainBadge)", "zincir-rozeti kapsülü taşındı, silinmedi"),
]

# Kök bölgeye SIZMAMASI gereken semboller — dilimleyicinin doğruluk kanıtı.
# `lfaStore` (OmegatsuTransparencyModifier) ve leaf'in `coachmark`ı DOSYA
# SEVİYESİNDE yaşar; kök kümesinde görünürlerse dilim tüm dosyayı yutmuştur
# ve nöbetin bütün hükmü çöpe gider.
DILIM_KANITI = ("lfaStore", "coachmark")

# Dosya seviyesinde yeni bir bildirimin başladığını gösteren desen (sütun 0).
UST_DUZEY = re.compile(
    r"^(?:@\w+[^\n]*\n)?(?:public\s+|internal\s+|private\s+|fileprivate\s+)?"
    r"(?:final\s+)?(?:struct|class|enum|extension|protocol|actor)\s",
)

ENV_BILDIRIM = re.compile(
    r"@EnvironmentObject\s+"
    r"(?:private\s+|fileprivate\s+|internal\s+|public\s+)?"
    r"var\s+(\w+)\s*:\s*([\w.]+)"
)

# Gözlem bağı kuran diğer iki sarmalayıcı. Tip ya açıkça yazılır (`: Tip`) ya da
# başlatıcıdan okunur (`= Tip.ortak` · `= Tip(`).
GOZLEM_BILDIRIM = re.compile(
    r"@(?:ObservedObject|StateObject)\s+"
    r"(?:private\s+|fileprivate\s+|internal\s+|public\s+)?"
    r"var\s+(\w+)\s*(?::\s*([\w.]+)|=\s*([A-Za-z_]\w*))"
)


def satir_yorumlarini_sok(kaynak: str) -> str:
    """Yalnız TAM SATIR yorumlarını düşürür (`//` ve `///`).

    Satır-içi `//` kesilmez: bu depoda `https://` içeren satırlar var ve
    körlemesine kesmek nöbeti yanlış-alarm makinesine çevirir (emsal:
    tab_gorunurluk_guard.py). Aradığımız bildirimler zaten satır başındadır.
    """
    return "\n".join(s for s in kaynak.split("\n") if not s.lstrip().startswith("//"))


def kok_bolge(kod: str, ad: str = KOK_STRUCT,
              dosya_sonu_serbest: bool = False) -> tuple[str, str] | None:
    """(kök struct gövdesi, dosya-seviyesi geri kalan) döndürür.

    Kök `struct MainTabView: View {` satırından başlar, DOSYA SEVİYESİNDE
    (sütun 0) başlayan bir sonraki bildirime kadar sürer. Süslü parantez
    sayma yerine bu seçildi çünkü Swift dizeleri/yorumları içindeki
    parantezler sayacı sessizce kaydırır — ve sessiz kayma tam olarak bu
    nöbetin karşı durduğu şeydir.
    """
    bas = re.search(rf"^struct\s+{re.escape(ad)}\s*:\s*View\s*\{{", kod, re.MULTILINE)
    if not bas:
        return None
    govde_bas = bas.end()
    kalan = kod[govde_bas:]
    son = None
    for m in re.finditer(r"^\S", kalan, re.MULTILINE):
        parca = kalan[m.start():m.start() + 200]
        if UST_DUZEY.match(parca):
            son = m.start()
            break
    if son is None:
        # Classic kökünde dosya sonu bir DİLİM HATASIDIR (arkasında leaf'ler
        # yaşar). Tek struct'lı SK kök dosyasında ise kök dosyanın sonuna dek sürer.
        if not dosya_sonu_serbest:
            return None
        son = len(kalan)
    return kalan[:son], kalan[son:]


def gozlem_baglari(kok: str) -> list[tuple[str, str, str]]:
    """(sarmalayıcı, ad, tip) — kökteki TÜM gözlem bağları."""
    baglar = [("@EnvironmentObject", ad, tip) for ad, tip in ENV_BILDIRIM.findall(kok)]
    for ad, acik, bas in GOZLEM_BILDIRIM.findall(kok):
        baglar.append(("@ObservedObject/@StateObject", ad, acik or bas))
    return baglar


# ── @Observable OKUMASI (orkestra denetimi D, 2026-09-25) ─────────────────
# Observation çerçevesinde abonelik SARMALAYICISIZ doğar: kök gövdesi
# `akis.vurus` diye bir @Observable alanını OKURSA o alanın her değişiminde
# kök yeniden değerlendirilir — `@EnvironmentObject`le aynı bedel, ama yukarıdaki
# üç desen (EnvironmentObject/ObservedObject/StateObject) bunu GÖRMEZDİ.
# Tip listesi kaynaktan türetilir (`@Observable` + `class Ad`); kökte o tipte
# tutulan bir değerin PROPERTY okuması, `Tip.<statik>.<alan>` okuması,
# `@Environment(Tip.self)` ve `@Bindable` gözlem sayılır.
OBS_TIP = re.compile(r"@Observable\b[^\n]*\n(?:\s*@\w+[^\n]*\n)*\s*(?:public\s+|internal\s+|final\s+)*class\s+(\w+)")
OBS_CAPA = "SKUyanisAkisi"


def observable_tipler() -> set[str]:
    tipler: set[str] = set()
    for f in (IOS_KOK / "CryptoHighway").rglob("*.swift"):
        metin = f.read_text(encoding="utf-8", errors="replace")
        if "@Observable" in metin:
            tipler.update(OBS_TIP.findall(satir_yorumlarini_sok(metin)))
    return tipler


def observable_okumalari(kok: str, tipler: set[str]) -> list[str]:
    okuma: list[str] = []
    for tip in sorted(tipler):
        t = re.escape(tip)
        for ad in re.findall(rf"\b(?:let|var)\s+(\w+)\s*:\s*{t}\b", kok):
            ozellik, _ = kullanim_sinifla(kok, ad)
            okuma += [f"{o} ({tip})" for o in ozellik]
        for m in re.finditer(rf"\b{t}\s*\.\s*\w+\s*\.\s*(\w+)", kok):
            if not kok[m.end():].lstrip().startswith("("):
                okuma.append(f"{m.group(0)} ({tip})")
        if re.search(rf"@Environment\(\s*{t}\.self", kok):
            okuma.append(f"@Environment({tip}.self)")
        if re.search(rf"@Bindable\b[^\n]*:\s*{t}\b", kok):
            okuma.append(f"@Bindable {tip}")
    return okuma


def kullanim_sinifla(bolge: str, ad: str) -> tuple[list[str], list[str]]:
    """`<ad>.<üye>` kullanımlarını (property okumaları, metot çağrıları)."""
    ozellik: list[str] = []
    metot: list[str] = []
    desen = re.compile(rf"(?<![A-Za-z0-9_.]) *(\$?){re.escape(ad)}\s*\.\s*(\w+)")
    for m in desen.finditer(bolge):
        uye = m.group(2)
        # `$vm.foo` projeksiyondur (Binding) — metot değil, gerçek okumadır.
        if m.group(1) == "$":
            ozellik.append(f"${ad}.{uye}")
            continue
        kuyruk = bolge[m.end():].lstrip()
        (metot if kuyruk.startswith("(") else ozellik).append(f"{ad}.{uye}")
    return ozellik, metot


def yayin_sayisi(yol: Path) -> int:
    """`@Published` BİLDİRİMLERİNİ sayar — anmalarını değil.

    Düz `grep -c @Published` burada yanıltır ([[feedback_ham_sayi_yaniltir]]):
    bu dosyaların başlıklarında sökülen aboneliğin gerekçesi yazılı ve içinde
    `@Published` kelimesi geçiyor. Sayaç `var` görmeden hüküm vermez.
    """
    kod = satir_yorumlarini_sok(yol.read_text(encoding="utf-8"))
    return len(re.findall(r"@Published\s+(?:private\(set\)\s+)?var\s", kod))


def main() -> int:
    for y in (KOK_VIEW, USER_VM, NOTIF_VM, COACH_MOTOR):
        if not y.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {y.name} yok — 'bakamadım' ile 'temiz' aynı değildir.")
            return 1

    obs_tipler = observable_tipler()
    if OBS_CAPA not in obs_tipler:
        print(f"🔴 ÖLÇEMEDİM (VAKUM): @Observable tip taraması `{OBS_CAPA}`ı bulamadı "
              f"(bulunan: {sorted(obs_tipler)}) — desen bozulmuşsa kökteki @Observable "
              "okumaları görünmez olur.")
        return 1

    ihlaller: list[str] = []
    rapor: list[str] = []
    olcum: list[str] = [f"@Observable tipler: {len(obs_tipler)}"]
    dosya_seviyesi = ""
    kok_satir = 0
    bildirim_sayisi = 0

    for kok_ad, kok_yol, asgari, classic in KOKLER:
        if not kok_yol.exists():
            print(f"🔴 VAKUM: kök `{kok_ad}` dosyası yok ({kok_yol.relative_to(IOS_KOK)}) — "
                  "bakılamayan kök TEMİZ sayılmaz.")
            return 1
        kod = satir_yorumlarini_sok(kok_yol.read_text(encoding="utf-8"))
        dilim = kok_bolge(kod, kok_ad, dosya_sonu_serbest=not classic)
        if dilim is None:
            print(f"🔴 ÖLÇEMEDİM (VAKUM): `struct {kok_ad}: View` bölgesi dilimlenemedi "
                  "(sembol yeniden adlandırılmış ya da dosya yapısı değişmiş).")
            print("   Bölge okunamadan verilen 'ihlal yok' hükmü YALANDIR.")
            return 1
        kok, geri = dilim
        satir, karakter = kok.count("\n"), len(kok.strip())
        if satir < asgari:
            print(f"🔴 ÖLÇEMEDİM (VAKUM): `{kok_ad}` kök bölgesi yalnız {satir} satır · "
                  f"{karakter} karakter (beklenen {asgari}+ satır) — dilimleyici erken "
                  "kesmiş ya da gövde boş, denetim boşluğa bakıyor.")
            return 1
        olcum.append(f"{kok_ad}: gövde {satir} satır · {karakter} karakter (eşik {asgari} satır)")

        baglar = gozlem_baglari(kok)
        env = [b for b in baglar if b[0] == "@EnvironmentObject"]
        obs = observable_okumalari(kok, obs_tipler)
        if kok_ad in BAGSIZ_KOKLER:
            for o in obs:
                ihlaller.append(
                    f"İNCE KÖK İHLALİ [{kok_ad}]: @Observable okuması `{o}` — kök "
                    "gövdesi akışın alanını okursa her değişimde yeniden değerlendirilir; "
                    "okumayı yaprağa taşı.")
            if not re.search(BAGSIZ_KOKLER[kok_ad], kok):
                print(f"🔴 ÖLÇEMEDİM (VAKUM): bağsız kök `{kok_ad}` çapasını taşımıyor "
                      f"(`{BAGSIZ_KOKLER[kok_ad]}`) — dilim yanlış yere bakıyor olabilir; "
                      "'bağ yok' hükmü çapasız verilemez.")
                return 1
            for sarmal, ad, tip in baglar:
                ihlaller.append(
                    f"İNCE KÖK İHLALİ [{kok_ad}]: `{sarmal} var {ad}: {tip}` — bu kök "
                    "gövdesinde gözlem bağı TAŞIMAZ (M1-C not §5); gözlemi yaprağa taşı.")
            olcum.append(f"{kok_ad}: bağsız kök · çapa var · bağ {len(baglar)} · @Observable okuma {len(obs)}")
            continue
        if obs:
            olcum.append(f"{kok_ad}: @Observable okuma {len(obs)} ({', '.join(obs[:3])})")
        if not baglar or (classic and not env):
            print(f"🔴 ÖLÇEMEDİM (VAKUM): `{kok_ad}` kökünde TEK BİR "
                  f"{'`@EnvironmentObject`' if classic else 'gözlem bağı'} bile bulunamadı. "
                  "Sembol yeniden adlandırılmışsa bu nöbet sessizce yeşil yanardı; "
                  "boş liste üzerinde 'ihlal yok' demek yalandır (`all([])`).")
            return 1

        if classic:
            kok_satir, bildirim_sayisi, dosya_seviyesi = satir, len(env), geri
            # 🔴 DİLİM KANITI: dosya-seviyesi modifier'ların nesneleri kökte GÖRÜNMEMELİ.
            sizinti = sorted({ad for _, ad, _ in env} & set(DILIM_KANITI))
            if sizinti:
                print(f"🔴 VAKUM: kök dilimi dosya-seviyesi sembolleri yuttu: {sizinti}. "
                      "Bunlar leaf modifier'lara ait; kök kümesinde görünüyorlarsa "
                      "dilimleyici tüm dosyayı okuyor ve bu nöbetin HER hükmü geçersizdir.")
                return 1

        # ══ A · GÖZLENEN AMA OKUNMAYAN BAĞ ═════════════════════════════════
        for sarmal, ad, tip in baglar:
            ozellik, metot = kullanim_sinifla(kok, ad)
            rapor.append(f"{kok_ad}.{ad}: {tip} → {len(ozellik)} property, {len(metot)} metot")
            if ozellik:
                continue
            ihlaller.append(
                f"GÖZLENEN AMA OKUNMAYAN [{kok_ad}]: `{sarmal} var {ad}: {tip}` kökte "
                f"{len(metot)} METOT çağrısıyla kullanılıyor, PROPERTY okuması SIFIR "
                f"({', '.join(sorted(set(metot))[:4]) or '—'}). Bir metodu çağırmak için "
                "gözlemci olmak gerekmez: bu bağ, sınıfın HER yayınında kökü ve "
                "altındaki host'ları geçersiz kılar, ekranda hiçbir şey "
                "değiştirmez. Nesneye abonesiz eriş (bkz. bu dosyanın başlığı)."
            )

        # ══ B · GERİ DÖNEMEZ TİPLER ════════════════════════════════════════
        for sarmal, ad, tip in baglar:
            if tip in KOKTE_YASAK:
                ihlaller.append(
                    f"KÖKE GERİ DÖNDÜ [{kok_ad}]: `{sarmal} var {ad}: {tip}`. "
                    f"{KOKTE_YASAK[tip]} Bu tip kökte GÖZLENEMEZ — bir property "
                    "okuması eklemek de bunu meşrulaştırmaz, çünkü maliyet okumadan "
                    "değil YAYIN SIKLIĞINDAN gelir."
                )

    # ══ C · TAŞINDI KANITI (silerek düzeltme yasağı) ═══════════════════════
    #
    # 🔴 YORUM KOD DEĞİLDİR. Bu blok önce ham metinde arıyordu ve mutasyon
    # testi onu YAKALADI: `shared` bildirimini `//` ile susturmak nöbeti
    # YEŞİL bırakıyordu — çağrı ölmüş, kapı hâlâ "duruyor" diyordu. Aynı
    # ders bu depoda `hitch_olcum_guard.py` başlığında da yazılı: bir sembolün
    # ADININ geçmesi, o sembolün YAŞADIĞI anlamına gelmez.
    for yol, aranan, kalem, gerekce in TASINDI_KANITI:
        if aranan not in satir_yorumlarini_sok(yol.read_text(encoding="utf-8")):
            ihlaller.append(
                f"ÇAĞRI KAYBOLDU: {kalem} — `{aranan}` {yol.name} içinde YOK. {gerekce} "
                "Aboneliği kaldırmak çağrıyı kaldırmak DEĞİLDİR "
                "([[feedback_transform_dont_delete]])."
            )

    # ══ D · LEAF ADRESİ AYAKTA MI ══════════════════════════════════════════
    leaf_bas = re.search(rf"struct\s+{LEAF_STRUCT}\s*:\s*ViewModifier\s*\{{", dosya_seviyesi)
    if not leaf_bas:
        ihlaller.append(
            f"LEAF YOK: `struct {LEAF_STRUCT}: ViewModifier` dosya seviyesinde bulunamadı. "
            "TutorialCoordinator'ın yeni adresi burasıydı; leaf silinirse ya tur ölür ya "
            "da gözlem köke geri döner."
        )
    else:
        leaf_govde = dosya_seviyesi[leaf_bas.end():leaf_bas.end() + 4000]
        for iz, neden in LEAF_ZORUNLU:
            if iz not in leaf_govde:
                ihlaller.append(
                    f"LEAF EKSİK: `{LEAF_STRUCT}` gövdesinde `{iz}` yok — {neden}."
                )

    if ihlaller:
        print(f"🔴 KÖK GÖZLEM İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print()
        print(f"   ⓘ ölçüm: {' | '.join(olcum)}")
        print(f"   ⓘ sınıflandırma: {'; '.join(rapor)}")
        return 1

    print(f"✅ KÖK GÖZLEM TEMİZ — {len(KOKLER)} kök, okunmayan bağ yok")
    for o in olcum:
        print(f"   · {o}")
    print(f"   · Classic kökü {kok_satir} satır, {bildirim_sayisi} @EnvironmentObject")
    for s in rapor:
        print(f"   · {s}")
    print(f"   · kökten sökülen yayın yüzeyi: UserViewModel {yayin_sayisi(USER_VM)} + "
          f"NotificationsDevicesViewModel {yayin_sayisi(NOTIF_VM)} + "
          f"TutorialCoordinator (CoachmarkEngine {yayin_sayisi(COACH_MOTOR)}) @Published")
    print(f"   · çağrılar yeni adreslerinde: {len(TASINDI_KANITI)} kanıt + "
          f"{LEAF_STRUCT} leaf'i ayakta")
    return 0


if __name__ == "__main__":
    sys.exit(main())
