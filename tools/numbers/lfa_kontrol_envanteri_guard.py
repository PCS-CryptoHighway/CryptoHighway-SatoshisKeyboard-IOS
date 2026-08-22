#!/usr/bin/env python3
"""
LFA KONTROL ENVANTERİ — donmuş mekaniğe dokunan her tuş BİLDİRİLMİŞ olmalı
(2026-08-22, kalem PK-doktrin-32)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`pushLFACoreSettings()` rotasının açtığı ekran (`LFAGame`) doktrin gereklerinin
ROTA ADIYLA hiçbirinde geçmiyor. 2026-08-22'de `~/.claude/plans/piksel/
gerek-ham.json` (3742 gerek) programatik tarandı:

    LFACoreSettings 0 · lfaCoreSettings 0 · pushLFACoreSettings 0
    selectPassive   0 · availablePassives 0 · "BADGE PASSIVE"    0

Ekran denetimden TÜMÜYLE dışarıda DEĞİL — `LFAGame` adıyla 5 gerekte anılıyor.
Ama beşinin de sınıfı ZeroLaw ya da APS/CPS DİL kalemi. Yani ekranın GÖRÜNEN
yüzü denetleniyor, DOKUNDUĞU MEKANİK denetlenmiyor.

🔴 ASIL BULGU: bu ekrandaki beş kontrolden biri LFA PASİFİNİ doğrudan
değiştiriyor —

    .confirmationDialog("Select Badge Passive", isPresented: $showPassiveSheet)
        ForEach(badgeSlot.availablePassives, id: \\.self) { passive in
            Button(passive) { lfaVM.selectPassive(slot: 1, itemCode: passive) { … } }

`pasif`, LFA-DONUK listesinde (combo/drop/tier/leaderboard/quantum/**pasif**)
ADIYLA yazılıdır. Buna karşın bu tuşu ne bir doktrin gereği ne de bir freeze
tablosu çiviliyordu: donmuş bir mekaniği oynatan bir kontrol, envanterde
"dialog · adet 1" satırından ibaretti.

═══ NÖBETİN YAPTIĞI ═════════════════════════════════════════════════════════
Kontrolleri KODDAN sayar, `yuzeyler.json`daki BİLDİRİMLE karşılaştırır ve
donmuş-mekanik çağrılarının bildirimde `lfaKilidi: true` ile işaretlendiğini
doğrular. Yeni bir tuş eklenip bildirilmezse — ya da bildirilen bir çapa
çürürse — kırmızı yanar.

═══ 🔴 NEDEN "5" SAYISI KODA YAZILMADI ══════════════════════════════════════
[[feedback_vakum_basari]] · "bir kapı DURUMA çapalanmamalı". Bu oturumda bir
test `expect(MOUNT_KONUMU).toBe(-1)` yazmış ("bugün mount YOK") ve mount inince
KIRILMIŞTI — düzeltmeyi cezalandırdı.

Burada `KONTROL_SAYISI = 5` yazmak aynı tuzaktır: meşru bir altıncı tuş
eklendiğinde nöbet, tuşun BİLDİRİLMEMİŞ olmasına değil VAR OLMASINA kızardı.
O yüzden çapa DURUM değil EŞİTLİKTİR:

        koddan ölçülen kontrol kümesi  ==  yuzeyler.json'da bildirilen küme

Altıncı tuş + bildirimi = YEŞİL. Altıncı tuş, bildirim yok = KIRMIZI.
Sayı hiçbir yerde sabitlenmez; sabitlenen ŞEY, envanterin kodla aynı gerçeği
söylemesidir.

═══ SAYIM KURALI (tekrar üretilebilir olsun diye ADIYLA yazılır) ════════════
KONTROL sayılır:
  · bu dosyada bildirilen `Button` — `role: .cancel` taşıyanlar HARİÇ
  · sayfa gövdesinde çağrılan ve KENDİSİ etkileşimli olan çocuk `View`
    (mekanik keşif: `struct <Ad>: View` deposu bulunur, içinde kontrol aranır)

KONTROL sayılmaz — ve NEDENİ bildirimde de yazılıdır:
  · `role: .cancel` butonu → KAPANIŞ, eylem değil. Sayıma girseydi her
    dialog'lu ekranın sayısı sunum biçimine göre şişerdi.
  · `.sheet` içinde sunulan çocuk `View` → AYRI YÜZEY, kendi kaydı var.
    `.confirmationDialog` ise BU ekranın kendi eylem listesidir (butonları
    burada bildirilir, burada iş görür) — o yüzden SAYILIR.
  · `#Preview` bloğu → Xcode canvas'ı oyuncu değildir ([[yuzey_an_guard]] ile
    aynı ilke). Sökülmezse ekranın kendisi (`LFAGame()`) çocuk sanılırdı.

═══ VAKUM ═══════════════════════════════════════════════════════════════════
"Ölçemedim" ile "temiz" ASLA aynı şekle sahip olmaz:
  · dosya yok / okunamadı            → çıkış 2
  · koddan SIFIR kontrol ölçüldü     → çıkış 2 (ayrıştırıcı çöktü demektir)
  · donuk-API haritası çürüdü        → çıkış 2 (sembol depoda yoksa ölçemeyiz)
  · rota artık bu ekrana çıkmıyor    → çıkış 2 (yanlış ekranı ölçüyor olurduk)
Ve DEDEKTÖRÜN kendisi SENTETİK girdiyle sınanır (R0) — günün durumuyla değil.

⚠ KAPSAM — GÖRÜLMEYEN ADIYLA YAZILIR:
  · Nöbet YALNIZ `LFAGame.swift` yüzeyini ölçer. Diğer LFA ekranlarının
    kontrol envanteri ÇIKARILMADI; bu nöbet onların sessizliğini göremez.
  · Pasifin SAYISAL değeri sunucuda (`item.blueprint.ts#calculateItemStats`)
    yaşar ve orada MUTASYON-KANITLI bir jest tablosu ister. O kalem bu turda
    yazılamadı — `tests/` bu dalganın yazma kapsamı dışında; rapora düşüldü.

Çıkış kodları: 0 temiz · 1 ihlal · 2 VAKUM (ölçüm yapılamadı).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
EKRAN = KAYNAK / "View" / "Main" / "Game" / "LFAGame.swift"
ROUTER = KAYNAK / "Routing" / "MainFlowRouter.swift"
ENVANTER = Path.home() / ".claude" / "plans" / "piksel" / "yuzeyler.json"

KAYIT_ADI = "LFAGame#dialog"

# Rotanın bu ekrana çıktığını çiviler. Rota başka bir görünüme çevrilirse
# envanter YANLIŞ EKRANI ölçüyor olur — sessizce yeşil kalmasın.
ROTA_CASE = "case .lfaCoreSettings"
ROTA_HEDEF = "LFAGame()"
ROTA_ITICI = "func pushLFACoreSettings()"

# ═══ DONMUŞ MEKANİK API HARİTASI ═════════════════════════════════════════
# Doktrin terimi → o terimi bir KONTROLDEN yazan sembol. Liste doktrinden
# gelir (combo/drop/tier/leaderboard/quantum/pasif); sembolün hâlâ var olduğu
# ÖLÇÜLÜR — sembol yeniden adlandırılırsa nöbet "ölçemedim" der, yeşil demez.
DONUK_API: dict[str, str] = {
    "selectPassive": "pasif — LFA-DONUK listesinde ADIYLA yazılı",
    "configureEquipmentStats": "LFA Core motorunun girdi sınırı (cps/mugetsu dörtlüsü)",
}


# ═══ AYIKLAYICILAR (saf fonksiyonlar — R0 bunları SENTETİK girdiyle sınar) ══

def yorumlari_ayikla(src: str) -> str:
    """Blok ve satır yorumlarını söker.

    🔴 BİR YORUM, KODU TAKLİT EDEBİLİR. Bu oturumda bir nöbet sınırı ham
    metinde aranıyordu ve bir YORUM içindeki `app.use(authenticator)` metni
    sınırı 47 satır kaydırdı. Bu dosyanın KENDİ başlığı bile
    `lfaVM.selectPassive(...)` metnini içeriyor — tehlike varsayımsal değil.

    `//` yalnız o ana kadarki tırnak sayısı ÇİFT iken kesilir; böylece
    string içindeki `//` (URL) korunur.
    """
    bloksuz = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in bloksuz.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        tirnak = once.count('"') + once.count("'")
        cikti.append(satir if tirnak % 2 == 1 else once)
    return "\n".join(cikti)


def _blok_sonu(src: str, acilis: int) -> int:
    """`acilis` konumundaki `{` ile eşleşen `}`nin konumunu döndürür."""
    derinlik = 0
    for i in range(acilis, len(src)):
        if src[i] == "{":
            derinlik += 1
        elif src[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return len(src)


def sunum_araliklari(src: str) -> list[tuple[int, int]]:
    """`.sheet(...) { … }` ve `#Preview { … }` bloklarının aralıkları.

    İkisi de ÇOCUK GÖRÜNÜM keşfinden düşülür: `.sheet` başka bir yüzeyi
    sunar, `#Preview` ise oyuncunun hiç görmediği canvas'tır.
    """
    araliklar: list[tuple[int, int]] = []
    for kalip in (r"\.sheet\s*\(", r"#Preview\b"):
        for m in re.finditer(kalip, src):
            acilis = src.find("{", m.start())
            if acilis < 0:
                continue
            araliklar.append((m.start(), _blok_sonu(src, acilis)))
    return araliklar


def _icinde_mi(konum: int, araliklar: list[tuple[int, int]]) -> bool:
    return any(a <= konum <= b for a, b in araliklar)


def butonlari_bul(src: str) -> list[str]:
    """Eylem butonları: `Button` bildirimleri, `role: .cancel` HARİÇ.

    Dönen liste, her butonun ayırt edici ilk satırıdır (tanı çıktısı için).
    """
    bulunan: list[str] = []
    for m in re.finditer(r"\bButton\s*[({]", src):
        bas = m.start()
        # `Button(` biçiminde argüman listesini oku; `role: .cancel` var mı?
        kuyruk = src[bas : bas + 200]
        if m.group(0).endswith("("):
            derinlik = 0
            son = bas
            for i in range(m.end() - 1, min(len(src), bas + 400)):
                if src[i] == "(":
                    derinlik += 1
                elif src[i] == ")":
                    derinlik -= 1
                    if derinlik == 0:
                        son = i
                        break
            arg = src[bas : son + 1]
            if re.search(r"role\s*:\s*\.cancel", arg):
                continue  # KAPANIŞ — eylem değil
        bulunan.append(" ".join(kuyruk.split())[:70])
    return bulunan


def cocuk_gorunumleri_bul(src: str, kendi_adi: str) -> list[str]:
    """Sayfa gövdesinde argümansız çağrılan ETKİLEŞİMLİ çocuk görünümler.

    Ad LİSTESİ ELLE YAZILMAZ — `struct <Ad>: View` deposu aranır ve o dosyada
    kontrol (`Button` / `onTapGesture`) olup olmadığına BAKILIR. Elle liste,
    yeni bir bölüm eklendiğinde sessizce eksik kalırdı.
    """
    dis = sunum_araliklari(src)
    adaylar = {
        m.group(1)
        for m in re.finditer(r"\b([A-Z][A-Za-z0-9_]*)\s*\(\s*\)", src)
        if not _icinde_mi(m.start(), dis)
    }
    adaylar.discard(kendi_adi)

    etkilesimli: list[str] = []
    for ad in sorted(adaylar):
        for yol in KAYNAK.rglob(f"{ad}.swift"):
            govde = yorumlari_ayikla(yol.read_text(encoding="utf-8", errors="ignore"))
            if not re.search(rf"struct\s+{ad}\s*:\s*View", govde):
                continue
            if re.search(r"\bButton\s*[({]|onTapGesture", govde):
                etkilesimli.append(f"{ad}()")
            break
    return etkilesimli


# ═══ NÖBET ═══════════════════════════════════════════════════════════════

def main() -> int:
    hata: list[str] = []
    vakum: list[str] = []

    # ── R0 · DEDEKTÖR SAĞLAM — SENTETİK girdi, günün durumu DEĞİL.
    # Bu, nöbetin KENDİ körlüğünü ölçen tek testtir. Ayıklayıcı bozulursa
    # aşağıdaki her ölçüm sonsuza dek "uyumlu" der.
    s_yorum = 'let a = 1 // Button { lfaVM.selectPassive(slot: 1) }'
    if yorumlari_ayikla(s_yorum).strip() != "let a = 1":
        vakum.append("R0: satır yorumu ayıklanamadı — yorumdaki tuş KOD sayılır.")
    if yorumlari_ayikla('/* Button { } */ let b = 2').strip() != "let b = 2":
        vakum.append("R0: blok yorumu ayıklanamadı.")
    if yorumlari_ayikla('let u = "http://a//b"').strip() != 'let u = "http://a//b"':
        vakum.append("R0: string içindeki `//` yanlışlıkla kesildi.")

    s_kod = (
        'Button { x() } label: { Text("A") }\n'
        'Button("B") { y() }\n'
        'Button(AppLocale.t("common.cancel"), role: .cancel) {}\n'
    )
    s_bulunan = butonlari_bul(s_kod)
    if len(s_bulunan) != 2:
        vakum.append(
            f"R0: sentetik girdide 3 Button'dan 2 eylem beklenirken {len(s_bulunan)} ölçüldü "
            "— `role: .cancel` ayrımı ya da buton ayrıştırıcı bozuk."
        )
    # Ters yön: ayıklayıcı sökülürse yorumdaki buton SAYILIR mı? (sayılmalı DEĞİL)
    if len(butonlari_bul(yorumlari_ayikla("// Button { z() }"))) != 0:
        vakum.append("R0: yorum içindeki Button eylem sayıldı.")

    if vakum:
        for v in vakum:
            print(f"🔴 VAKUM · {v}")
        return 2

    # ── Kaynakları oku
    for yol in (EKRAN, ROUTER, ENVANTER):
        if not yol.exists():
            print(f"🔴 VAKUM · ÖLÇÜLEMEDİ: {yol} yok — kontrol envanteri denetlenemedi.")
            return 2

    kod = yorumlari_ayikla(EKRAN.read_text(encoding="utf-8"))
    router = yorumlari_ayikla(ROUTER.read_text(encoding="utf-8"))
    env = json.loads(ENVANTER.read_text(encoding="utf-8"))

    kayit = next((y for y in env.get("yuzeyler", []) if y.get("ad") == KAYIT_ADI), None)
    if kayit is None:
        print(f"🔴 VAKUM · `{KAYIT_ADI}` kaydı envanterde YOK — karşılaştıracak bildirim yok.")
        return 2

    # ── R1 · ROTA: ölçtüğümüz ekran, rotanın gerçekten açtığı ekran mı?
    # Kapı kendi kurulumunu değil, ROTA→GÖRÜNÜM eşleşmesini ölçer.
    rota_satiri = re.search(
        rf"{re.escape(ROTA_CASE)}\s*:\s*{re.escape(ROTA_HEDEF)}", router
    )
    if not rota_satiri:
        print(
            f"🔴 VAKUM · `{ROTA_CASE}: {ROTA_HEDEF}` bulunamadı — rota başka bir "
            "görünüme çevrilmiş olabilir; envanter YANLIŞ EKRANI ölçüyor olurdu."
        )
        return 2
    if ROTA_ITICI not in router:
        print(f"🔴 VAKUM · `{ROTA_ITICI}` yok — yüzeye giden itici kaybolmuş.")
        return 2

    # ── R2 · DONUK API HARİTASI ÇÜRÜMEDİ Mİ
    # Sembol depoda hiç yoksa "ihlal yok" demek yalandır: ölçemiyoruz.
    for sembol in DONUK_API:
        bulundu = any(
            sembol in p.read_text(encoding="utf-8", errors="ignore")
            for p in KAYNAK.rglob("*.swift")
        )
        if not bulundu:
            print(
                f"🔴 VAKUM · donuk-API haritası çürük: `{sembol}` depoda hiç geçmiyor "
                "(yeniden adlandırılmış olabilir). Harita güncellenmeden ölçüm yapılamaz."
            )
            return 2

    # ── R3 · KODDAN SAYIM
    butonlar = butonlari_bul(kod)
    cocuklar = cocuk_gorunumleri_bul(kod, kendi_adi=EKRAN.stem)
    olculen = len(butonlar) + len(cocuklar)

    # 🔴 VAKUM: sıfır kontrol = ayrıştırıcı çöktü. Boş liste her karşılaştırmayı
    # geçirir ([[feedback_vakum_basari]] · `all([])`).
    if olculen == 0:
        print("🔴 VAKUM · koddan SIFIR kontrol ölçüldü — ayrıştırıcı çökmüş.")
        return 2

    # ── R4 · ENVANTER EŞİTLİĞİ (sayı SABİTLENMEZ, EŞİTLİK sabitlenir)
    bildirilen = kayit.get("kontroller") or []
    if len(bildirilen) != olculen:
        hata.append(
            f"SAYIM EŞİTSİZ: kodda {olculen} kontrol ölçüldü "
            f"({len(butonlar)} Button + {len(cocuklar)} etkileşimli çocuk: {cocuklar}), "
            f"`{KAYIT_ADI}` kaydında {len(bildirilen)} bildirildi. "
            "Yeni bir tuş eklendiyse envantere ADIYLA + `lfaKilidi` sınıfıyla yazılmalı."
        )

    # ── R5 · ÇAPALAR ÇÜRÜMEDİ Mİ (SEMBOLLE çapala, satırla değil)
    for k in bildirilen:
        capa = k.get("capa", "")
        if not capa:
            hata.append(f"BİLDİRİM EKSİK: `{k.get('ad','?')}` için `capa` yok — çapasız kalem ölçülemez.")
            continue
        adet = kod.count(capa)
        if adet == 0:
            hata.append(
                f"ÇAPA ÇÜRÜDÜ: `{capa}` ({k.get('ad')}) artık kodda YOK. "
                "Kontrol söküldüyse envanterden de düşülmeli; adı değiştiyse çapa yenilenmeli."
            )
        elif adet > 1:
            hata.append(
                f"ÇAPA BELİRSİZ: `{capa}` kodda {adet} kez geçiyor — hangi kontrolü "
                "çapaladığı ayırt edilemez, daha dar bir sembol seçilmeli."
            )

    # ── R6 · KİLİT SINIFLANDIRMASI — asıl doktrin kapısı.
    # Bu ekranda geçen HER donuk-mekanik çağrısı, bildirimde `lfaKilidi: true`
    # olan bir kontrolün `donukCagri` listesinde yazılı olmalı.
    kodda_gecen = {s for s in DONUK_API if s in kod}
    bildirilen_cagri: dict[str, dict] = {}
    for k in bildirilen:
        for c in k.get("donukCagri", []) or []:
            bildirilen_cagri[c] = k

    for sembol in sorted(kodda_gecen - set(bildirilen_cagri)):
        hata.append(
            f"🔴 DONUK ÇAĞRI BİLDİRİLMEMİŞ: `{sembol}` bu ekranda çağrılıyor "
            f"({DONUK_API[sembol]}) ama hiçbir kontrolün `donukCagri` listesinde yok. "
            "Donmuş bir mekaniği oynatan tuş, envanterde sessiz kalamaz."
        )
    for sembol in sorted(set(bildirilen_cagri) - kodda_gecen):
        hata.append(
            f"BİLDİRİM BAYAT: `{sembol}` envanterde bildirilmiş ama ekranda artık "
            "çağrılmıyor — kayıt gerçeği aşmış."
        )
    for sembol, k in sorted(bildirilen_cagri.items()):
        if sembol in kodda_gecen and not k.get("lfaKilidi"):
            hata.append(
                f"🔴 YANLIŞ SINIF: `{k.get('ad')}` donuk mekaniği çağırıyor (`{sembol}`) "
                "ama `lfaKilidi: false` bildirilmiş."
            )

    # ── HÜKÜM
    if hata:
        print("🔴 LFA KONTROL ENVANTERİ — İHLAL")
        for h in hata:
            print(f"  ✕ {h}")
        return 1

    kilitli = sum(1 for k in bildirilen if k.get("lfaKilidi"))
    print(
        f"✅ {olculen} kontrol ölçüldü = {len(bildirilen)} bildirildi "
        f"({kilitli} LFA-KİLİTLİ, donuk çağrı: {sorted(kodda_gecen)}); rota ✓ çapalar ✓"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
