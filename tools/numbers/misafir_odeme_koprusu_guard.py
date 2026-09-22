#!/usr/bin/env python3
"""
MİSAFİR ÖDEME KÖPRÜSÜ NÖBETİ — para duvarı bir çıkmaz olamaz (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Misafir Satın Al'a bastığında `IAPManager` StoreKit akışı BAŞLAMADAN
`StoreError.accountLinkRequired` fırlatıyor ve `purchaseFaultAlert` açılıyor.
Ama ilerleten aksiyon YALNIZ `if paymentTaken` dalındaydı ve misafir
duvarında `paymentTaken` **false**. Yani oyuncuya *"Hesabını bağla"* deniyor
ve **bağlayacak yol verilmiyordu**; tek düğme "OK".

`PurchaseAlerts.swift`in kendi başlığındaki yasa:
    "Yalnız 'OK' taşıyan alert bir ÇIKMAZDIR."

⚠ VE ÇÖZÜM ZATEN KURULUYDU: `.presentAccountLink` bildirimi `MainTabView`daki
`AccountLinkBridge`i tetikleyip `LinkAccountSheet`i açıyor. Ama o bildirim tüm
depoda YALNIZ 2 yerden post ediliyordu (`DailyReturnViewModel`,
`QuestHomeViewModel`) — **hiçbir satın alma yolundan değil.** Köprü vardı,
para yüzeyinden çağrılmıyordu.

ÖLÇÜLEN SONUÇ (prod): misafir→kalıcı dönüşüm **0/14**. Ve misafir ödeyemez —
yani son haftanın 9 yeni kullanıcısının tamamı gelir denkleminin dışındaydı.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `purchaseFaultAlert` misafir duvarı için İLERLETEN aksiyon taşır.
2. 🔴 O aksiyon `.presentAccountLink` post eder (köprüyü gerçekten çağırır).
3. 🔴 `purchaseFaultAlert` çağıran HER yüzey `isGuestWall` geçirir — biri
   atlanırsa o yüzeyde çıkmaz geri gelir (ikiz ekran kuralı).
4. Duvar işareti hata KODUNDAN türetilir (`accountLinkRequired`), metinden değil.

═══ İKİNCİ DALGA: KÖPRÜ ÖLÇÜLEBİLİR Mİ (2026-08-22, PK-surec-09) ════════════
Yukarıdaki dört madde köprünün ULAŞILABİLİR olduğunu çiviliyor. Ama köprü
indiği gün TELEMETRİSİ YOKTU: duvar kaç kez gösterildi, kaç kişi bağlamaya
başladı, kaç kişi bitirdi — üçü de ölçülmüyordu. Yani "0/14 dönüşümü
düzelttik" iddiası ile köprünün HİÇ İNMEMİŞ OLMASI aynı şekle sahipti:
ikisinde de sayı 0 ([[feedback_vakum_basari]]).

Bu bölüm AYRI bir dosyaya YAZILMADI (ikiz yaratma yasağı): tek bir köprü
hakkındaki gerçeği iki dosyaya bölmek, o iki dosyanın zamanla iki ayrı
gerçeğe ayrışması demektir. Ulaşılabilirlik ve ölçülebilirlik AYNI
mekanizmanın iki iddiasıdır ve aynı yerde durur.

5. 🔴 `.presentAccountLink` post eden HER nokta bir KAYNAK etiketi taşır
   (`object:` non-nil). Etiketsiz post, dört rayı tek isimsiz sayıya düşürür
   ve "hangi ray tıkandı" sorusunu ölçülemez kılar.
6. 🔴 `FunnelEvent` üç huni adını da tanımlar: `guest_wall_shown` ·
   `account_link_start` · `account_link_done`.
7. 🔴 ÇİFT SAYIM KAPISI — `guestWallShown` TÜM depoda TEK yerden basılır ve o
   yer köprünün dinleyicisidir (`AccountLinkBridge`), post noktaları DEĞİL.
   Dörde dağıtılırsa tek duvar gösterimi 2-4 kez sayılır, dönüşümün PAYDASI
   şişer ve ölçü düzeltmeyi BAŞARISIZ gösterir — ölçmemekten kötüdür.
8. 🔴 `accountLinkDone` YALNIZ başarı dalında basılır: `catch`ten ÖNCE gelir.
   Her akışta basan bir "done", vazgeçen koşuyu da dönüşüm sayar ve metriği
   yapısal olarak %100 gösterir.

⚠ KAPSAM: yalnız `purchaseFaultAlert` yolu denetlenir. Başka bir para
duvarı başka bir alert kullanıyorsa bu nöbet onu görmez.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
ALERT = KAYNAK / "Components" / "Common" / "PurchaseAlerts.swift"


def kodu_ayikla(src: str) -> str:
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def swift_dosyalari() -> list[Path]:
    return [
        y
        for y in KAYNAK.rglob("*.swift")
        if not any(p in str(y) for p in ("/build/", "DerivedData", "/Pods/"))
    ]


def dengeli(kod: str, acilis: int) -> str:
    """`(` konumundan DENGELİ kapanışa kadarki argüman metni."""
    derinlik = 0
    for i in range(acilis, len(kod)):
        if kod[i] == "(":
            derinlik += 1
        elif kod[i] == ")":
            derinlik -= 1
            if derinlik == 0:
                return kod[acilis + 1 : i]
    return kod[acilis + 1 :]


POST = re.compile(r"NotificationCenter\.default\.post\s*\(")


def post_noktalari(kod: str) -> list[tuple[str, bool]]:
    """`.presentAccountLink` post çağrıları → (argüman metni, etiketli mi).

    Etiketli = `object:` var VE `nil` DEĞİL.
    """
    bulunan: list[tuple[str, bool]] = []
    for m in POST.finditer(kod):
        govde = dengeli(kod, m.end() - 1)
        if "presentAccountLink" not in govde:
            continue
        om = re.search(r"object\s*:\s*([^,\)]+)", govde)
        etiketli = bool(om) and om.group(1).strip() != "nil"
        bulunan.append((govde, etiketli))
    return bulunan


def sentetik_vakum() -> list[str]:
    """DEDEKTÖRÜN ÇALIŞTIĞINI kanıtlar — deponun BUGÜNKÜ hâlini DEĞİL.

    🔴 Bu ayrım bu oturumda pahalıya öğrenildi: bir nöbet
    `expect(MOUNT_KONUMU).toBe(-1)` yazmıştı ("bugün mount YOK") ve mount
    inince KIRILDI — düzeltmeyi cezalandırdı. Vakum çapası günün durumuna
    değil, dedektörün ayırt etme gücüne bağlanır. Girdi bu yüzden SENTETİK:
    depo tertemiz de olsa, tamamen bozuk da olsa bu dört iddia aynı kalır.
    """
    hata: list[str] = []

    kirli = 'NotificationCenter.default.post(name: .presentAccountLink, object: nil)'
    temiz = 'NotificationCenter.default.post(name: .presentAccountLink, object: "x")'
    ilgisiz = 'NotificationCenter.default.post(name: .showInAppToast, object: nil)'

    b = post_noktalari(kodu_ayikla(kirli))
    if len(b) != 1 or b[0][1]:
        hata.append("dedektör ETİKETSİZ postu yakalayamıyor (sentetik kirli girdi).")

    b = post_noktalari(kodu_ayikla(temiz))
    if len(b) != 1 or not b[0][1]:
        hata.append("dedektör ETİKETLİ postu yanlışlıkla ihlal sayıyor (sentetik temiz girdi).")

    if post_noktalari(kodu_ayikla(ilgisiz)):
        hata.append("dedektör BAŞKA bir bildirimi bu köprü sanıyor (sentetik ilgisiz girdi).")

    # [[feedback_vakum_basari]] — BİR YORUM, KODU TAKLİT EDEBİLİR. Yorum
    # içindeki bir post çağrısı sayılırsa nöbet hayalet ihlal üretir.
    if post_noktalari(kodu_ayikla("// " + kirli)):
        hata.append("dedektör YORUM içindeki postu KOD sayıyor (yorum ayıklayıcı kör).")

    return hata


def main() -> int:
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası — yol yanlış.")
        return 1
    if not ALERT.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {ALERT.name} yok.")
        return 1
    if kodu_ayikla("// isGuestWall").strip():
        print("🔴 DEDEKTÖR KÖR: yorum ayıklayıcı bozuk.")
        return 1
    # Ölçüm dedektörü ÖNCE kendini kanıtlar; kanıtlayamazsa hiçbir yeşil
    # iddia basılmaz (bir kapı kendi kurulumunu ölçmemeli, ama kendi
    # ÇALIŞTIĞINI ölçmek zorundadır).
    if kor := sentetik_vakum():
        print(f"🔴 VAKUM: ölçüm dedektörü SENTETİK girdide çuvalladı ({len(kor)})\n")
        for k in kor:
            print(f"   ✕ {k}")
        print("\n   Bu hâlde '0 ihlal' bir hüküm DEĞİLDİR.")
        return 1

    alert_kod = kodu_ayikla(ALERT.read_text(encoding="utf-8"))
    ihlaller: list[str] = []

    # ── 1. Alert misafir dalı taşıyor mu
    if "isGuestWall" not in alert_kod:
        ihlaller.append(
            "`purchaseFaultAlert` `isGuestWall` parametresi taşımıyor — misafir "
            "duvarında ilerleten aksiyon çizilemez, alert bir ÇIKMAZ olur."
        )
    if "presentAccountLink" not in alert_kod:
        ihlaller.append(
            "Misafir dalı `.presentAccountLink` POST ETMİYOR — köprü var ama "
            "para yüzeyinden çağrılmıyor (kusurun tam hâli)."
        )

    # ── 2. Çağıran HER yüzey isGuestWall geçiriyor mu (ikiz ekran kuralı)
    cagiranlar: list[tuple[Path, int, bool]] = []
    for y in dosyalar:
        if y == ALERT:
            continue
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"\.purchaseFaultAlert\(", kod):
            # çağrının kapanışına kadar oku (parantez dengesi)
            d = 0
            j = kod.index("(", m.start() + len(".purchaseFaultAlert") - 1)
            k = j
            for k in range(j, min(len(kod), j + 2000)):
                if kod[k] == "(":
                    d += 1
                elif kod[k] == ")":
                    d -= 1
                    if d == 0:
                        break
            govde = kod[j : k + 1]
            satir = kod[: m.start()].count("\n") + 1
            cagiranlar.append((y, satir, "isGuestWall" in govde))

    # 🔴 VAKUM: hiç çağıran bulunamadıysa tarama boşa koşmuştur.
    if not cagiranlar:
        print("🔴 VAKUM: `purchaseFaultAlert` çağıran YÜZEY BULUNAMADI — desen bozuk.")
        return 1

    eksik = [(y, s) for y, s, var in cagiranlar if not var]
    for y, s in eksik:
        ihlaller.append(
            f"{y.name}:{s} → `purchaseFaultAlert` çağırıyor ama `isGuestWall` "
            "GEÇİRMİYOR. O yüzeyde misafir duvarı yine çıkmaz olur (ikiz ekran kuralı)."
        )

    # ── 3. IAPManager.purchase ÇAĞIRAN HER YOL köprüyü soruyor mu
    #
    # 🔴 NÖBETİN İLK HÂLİ BU DÖRDÜNÜ KAÇIRDI ve kendi kapsam notu bunu
    # yazıyordu: "yalnız purchaseFaultAlert yolu denetlenir." Gerçekten öyle
    # oldu — 7 para noktasının 3'ü alert kullanıyor, 4'ü kendi `errorMessage`
    # yolunu kullanıyordu ve nöbet onları GÖRMEDİ. Kapsam notu bir mazeret
    # değil, kapatılacak bir borçtur.
    cagiran_dosyalar: list[tuple[Path, bool]] = []
    for y in dosyalar:
        if y.name in ("IAPManager.swift", ALERT.name):
            continue
        kod = kodu_ayikla(y.read_text(encoding="utf-8", errors="replace"))
        if not re.search(r"iapManager\.purchase\(|IAPManager\.shared\.purchase\(", kod):
            continue
        # Köprüyü ya doğrudan sorar ya alert'e isGuestWall geçirir.
        korumali = ("misafirDuvariniAc" in kod) or ("isGuestWall" in kod)
        cagiran_dosyalar.append((y, korumali))

    if not cagiran_dosyalar:
        print("🔴 VAKUM: `iapManager.purchase(` çağıran dosya BULUNAMADI — desen bozuk.")
        return 1

    for y, korumali in cagiran_dosyalar:
        if not korumali:
            ihlaller.append(
                f"{y.name} → `iapManager.purchase(` çağırıyor ama misafir duvarını "
                "SORMUYOR (`misafirDuvariniAc` ya da `isGuestWall` yok). O yolda "
                "misafir çıkmaza düşer."
            )

    # ── 5-8 · KÖPRÜ ÖLÇÜLEBİLİR Mİ (PK-surec-09)
    #
    # Kaynak dosyaları TEK kez okunur; aşağıdaki dört iddia aynı kod
    # metninden beslenir.
    kodlar = {
        y: kodu_ayikla(y.read_text(encoding="utf-8", errors="replace")) for y in dosyalar
    }

    # ── 5 · her post noktası KAYNAK etiketi taşıyor mu
    etiketsiz: list[str] = []
    post_sayisi = 0
    for y, kod in kodlar.items():
        for govde, etiketli in post_noktalari(kod):
            post_sayisi += 1
            if not etiketli:
                etiketsiz.append(y.name)
    # 🔴 VAKUM: post noktası hiç bulunamadıysa tarama boşa koşmuştur.
    if post_sayisi == 0:
        print("🔴 VAKUM: `.presentAccountLink` POST NOKTASI BULUNAMADI — desen bozuk.")
        return 1
    for ad in etiketsiz:
        ihlaller.append(
            f"{ad} → `.presentAccountLink` post ediyor ama `object:` KAYNAK "
            "etiketi taşımıyor. Etiketsiz post dört rayı tek isimsiz sayıya "
            "düşürür; 'hangi ray tıkandı' ölçülemez olur."
        )

    # ── 6 · üç huni adı da tanımlı mı
    huni = KAYNAK / "Service" / "FunnelTelemetry.swift"
    if not huni.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {huni.name} yok.")
        return 1
    huni_kod = kodlar.get(huni) or kodu_ayikla(huni.read_text(encoding="utf-8"))
    for ad in ("guest_wall_shown", "account_link_start", "account_link_done"):
        if f'"{ad}"' not in huni_kod:
            ihlaller.append(
                f"`FunnelEvent` `{ad}` adını TANIMLAMIYOR — olay adı kapalı "
                "sözlükten gelir; sözlükte yoksa o adım hiç ölçülemez."
            )

    # ── 7 · ÇİFT SAYIM KAPISI: guestWallShown KÖK BAŞINA TEK yerden, ve o
    #    yer köprü. ⚠ 2026-09-22 (M1-B düzeltme · denetim #21): iki kök var —
    #    Classic (`MainTabView.AccountLinkBridge`) ve SK (`SKKokKatmani.
    #    SKHesapBagiKoprusu`, 1b gereği ikiz). İki kök AYNI ANDA YAŞAMAZ
    #    (`SKKabukKapisi` tek `if`), yani bir duvar gösterimi yine TEK kez
    #    sayılır. İzin DAR: yalnız bu iki dosya, her biri kendi köprüsüyle ve
    #    dosya başına TEK basım. Üçüncü bir dosya ya da post noktası KIRMIZI.
    KOK_KOPRULERI = {"MainTabView.swift": "AccountLinkBridge",
                     "SKKokKatmani.swift": "SKHesapBagiKoprusu"}
    shown = [y for y, kod in kodlar.items() if ".guestWallShown" in kod]
    if len(shown) == 0:
        ihlaller.append(
            "`guestWallShown` HİÇBİR yerden basılmıyor — huninin PAYDASI yok; "
            "dönüşüm oranı hesaplanamaz (kusurun ta kendisi)."
        )
    for y in shown:
        kopru = KOK_KOPRULERI.get(y.name)
        if kopru is None:
            ihlaller.append(
                f"`guestWallShown` {y.name} içinden basılıyor — kök köprüsü değil. "
                "Sayım noktası kök başına TEK olmalı: post noktası tek duvar "
                "gösterimini 2-4 kez saydırır, PAYDA şişer."
            )
        elif kopru not in kodlar[y]:
            ihlaller.append(
                f"`guestWallShown` {y.name} içinden basılıyor ama o dosyada "
                f"`{kopru}` YOK. Sayım, sunumu fiilen doğuran dinleyicide olmalı."
            )
        elif kodlar[y].count(".guestWallShown") != 1:
            ihlaller.append(
                f"{y.name}: `guestWallShown` {kodlar[y].count('.guestWallShown')} kez "
                "basılıyor (beklenen: kök başına 1)."
            )

    # ── 8 · accountLinkDone YALNIZ başarı dalında
    done = [y for y, kod in kodlar.items() if ".accountLinkDone" in kod]
    if len(done) != 1:
        ihlaller.append(
            f"`accountLinkDone` {len(done)} dosyadan basılıyor (beklenen: 1 — "
            "`LinkAccountSheet`in başarı dalı). Huninin ÇIKIŞI tek yerde doğar."
        )
    else:
        kod = kodlar[done[0]]
        # DOSYA İÇİ sayım da şart: yalnız İLK isabete bakmak, `catch` dalına
        # EKLENEN ikinci bir "done"u görmezden gelirdi (ilk isabet hâlâ
        # başarı dalındadır ve kapı yeşil kalırdı). Kusur tam olarak
        # "her akışta done basmak" olduğuna göre, sayı da iddianın parçasıdır.
        kez = kod.count(".accountLinkDone")
        if kez != 1:
            ihlaller.append(
                f"{done[0].name}: `accountLinkDone` aynı dosyada {kez} kez "
                "basılıyor (beklenen: 1). İkinci bir çağrı hemen hemen daima "
                "hata/iptal dalındadır ve dönüşümü yapısal olarak %100 gösterir."
            )
        c = kod.find("catch")
        if c != -1 and kod.index(".accountLinkDone") > c:
            ihlaller.append(
                f"{done[0].name}: `accountLinkDone` `catch` bloğundan SONRA "
                "geliyor — hata dalında basılıyor. Her akışta basan bir 'done' "
                "vazgeçen koşuyu da dönüşüm sayar ve metriği yapısal olarak "
                "%100 gösterir."
            )

    if ihlaller:
        print(f"🔴 MİSAFİR ÖDEME KÖPRÜSÜ KIRIK: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        return 1

    print("✅ MİSAFİR ÖDEME KÖPRÜSÜ TEMİZ")
    print(f"   · {len(cagiranlar)} para yüzeyinin {len(cagiranlar)}'i `isGuestWall` geçiriyor")
    print("   · Misafir dalı `.presentAccountLink` post ediyor (köprü gerçekten çağrılıyor)")
    print(f"   · {len(cagiran_dosyalar)} satın alma yolunun {len(cagiran_dosyalar)}'i köprüyü soruyor")
    print("   ── ölçülebilirlik (PK-surec-09)")
    print(f"   · {post_sayisi} post noktasının {post_sayisi}'i KAYNAK etiketi taşıyor")
    print("   · `FunnelEvent` üç huni adını da tanımlıyor (shown → start → done)")
    print(f"   · `guestWallShown` kök başına TEK yerden: {', '.join(sorted(y.name for y in shown))} "
          "(iki kök aynı anda yaşamaz — çift sayım kapalı)")
    print(f"   · `accountLinkDone` yalnız {done[0].name} başarı dalında (`catch`ten önce)")
    print("   ⚠ KAPSAM: `purchaseFaultAlert` + `iapManager.purchase(` çağıran her")
    print("     dosya. Satın alma BAŞKA bir sarmalayıcıdan geçerse görülmez.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
