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

ASGARI_KOK_SATIR = 300


def satir_yorumlarini_sok(kaynak: str) -> str:
    """Yalnız TAM SATIR yorumlarını düşürür (`//` ve `///`).

    Satır-içi `//` kesilmez: bu depoda `https://` içeren satırlar var ve
    körlemesine kesmek nöbeti yanlış-alarm makinesine çevirir (emsal:
    tab_gorunurluk_guard.py). Aradığımız bildirimler zaten satır başındadır.
    """
    return "\n".join(s for s in kaynak.split("\n") if not s.lstrip().startswith("//"))


def kok_bolge(kod: str) -> tuple[str, str] | None:
    """(kök struct gövdesi, dosya-seviyesi geri kalan) döndürür.

    Kök `struct MainTabView: View {` satırından başlar, DOSYA SEVİYESİNDE
    (sütun 0) başlayan bir sonraki bildirime kadar sürer. Süslü parantez
    sayma yerine bu seçildi çünkü Swift dizeleri/yorumları içindeki
    parantezler sayacı sessizce kaydırır — ve sessiz kayma tam olarak bu
    nöbetin karşı durduğu şeydir.
    """
    bas = re.search(rf"^struct\s+{KOK_STRUCT}\s*:\s*View\s*\{{", kod, re.MULTILINE)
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
        return None
    return kalan[:son], kalan[son:]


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

    ham = KOK_VIEW.read_text(encoding="utf-8")
    kod = satir_yorumlarini_sok(ham)

    dilim = kok_bolge(kod)
    if dilim is None:
        print(f"🔴 VAKUM: `struct {KOK_STRUCT}: View` bölgesi dilimlenemedi "
              "(sembol yeniden adlandırılmış ya da dosya yapısı değişmiş).")
        print("   Bölge okunamadan verilen 'ihlal yok' hükmü YALANDIR.")
        return 1
    kok, dosya_seviyesi = dilim

    kok_satir = kok.count("\n")
    if kok_satir < ASGARI_KOK_SATIR:
        print(f"🔴 VAKUM: kök bölge yalnız {kok_satir} satır (beklenen {ASGARI_KOK_SATIR}+) — "
              "dilimleyici erken kesmiş, denetim boşluğa bakıyor.")
        return 1

    bildirimler = ENV_BILDIRIM.findall(kok)
    if not bildirimler:
        print("🔴 VAKUM: kökte TEK BİR `@EnvironmentObject` bile bulunamadı. "
              "Sembol yeniden adlandırılmışsa bu nöbet sessizce yeşil yanardı; "
              "boş liste üzerinde 'ihlal yok' demek yalandır (`all([])`).")
        return 1

    kok_adlar = {ad for ad, _ in bildirimler}

    # 🔴 DİLİM KANITI: dosya-seviyesi modifier'ların nesneleri kökte GÖRÜNMEMELİ.
    sizinti = sorted(kok_adlar & set(DILIM_KANITI))
    if sizinti:
        print(f"🔴 VAKUM: kök dilimi dosya-seviyesi sembolleri yuttu: {sizinti}. "
              "Bunlar leaf modifier'lara ait; kök kümesinde görünüyorlarsa dilimleyici "
              "tüm dosyayı okuyor ve bu nöbetin HER hükmü geçersizdir.")
        return 1

    ihlaller: list[str] = []
    rapor: list[str] = []

    # ══ A · GÖZLENEN AMA OKUNMAYAN BAĞ ═════════════════════════════════════
    for ad, tip in bildirimler:
        ozellik, metot = kullanim_sinifla(kok, ad)
        rapor.append(f"{ad}: {tip} → {len(ozellik)} property, {len(metot)} metot")
        if ozellik:
            continue
        ihlaller.append(
            f"GÖZLENEN AMA OKUNMAYAN: `@EnvironmentObject var {ad}: {tip}` kökte "
            f"{len(metot)} METOT çağrısıyla kullanılıyor, PROPERTY okuması SIFIR "
            f"({', '.join(sorted(set(metot))[:4]) or '—'}). Bir metodu çağırmak için "
            "gözlemci olmak gerekmez: bu bağ, sınıfın HER yayınında 1690 satırlık "
            "kökü ve ~20 overlay host'unu geçersiz kılar, ekranda hiçbir şey "
            "değiştirmez. Nesneye abonesiz eriş (bkz. bu dosyanın başlığı)."
        )

    # ══ B · GERİ DÖNEMEZ TİPLER ════════════════════════════════════════════
    for ad, tip in bildirimler:
        if tip in KOKTE_YASAK:
            ihlaller.append(
                f"KÖKE GERİ DÖNDÜ: `{ad}: {tip}`. {KOKTE_YASAK[tip]} "
                "Bu tip kökte GÖZLENEMEZ — bir property okuması eklemek de bunu "
                "meşrulaştırmaz, çünkü maliyet okumadan değil YAYIN SIKLIĞINDAN gelir."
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
        print(f"   ⓘ kök bölge {kok_satir} satır · sınıflandırma: {'; '.join(rapor)}")
        return 1

    print("✅ KÖK GÖZLEM TEMİZ — okunmayan bağ yok")
    print(f"   · kök bölge {kok_satir} satır, {len(bildirimler)} @EnvironmentObject")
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
