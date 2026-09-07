#!/usr/bin/env python3
"""
ABONELİK YÖNETİM KAPISI NÖBETİ — Apple 3.1.2 (18.3, 2026-09-07)

═══ NİYE VAR ════════════════════════════════════════════════════════════════
Oyuncu aboneliğini uygulamadan yönetebilmelidir (iptal · plan değişimi ·
geri yükleme). Kapı VAR: Profil → abonelik kartı → "Aboneliği Yönet" →
Apple'ın `apps.apple.com/account/subscriptions` sayfası. Ama hiçbir şey onu
korumuyordu: düğme silinse, dize anahtarı değişse ya da URL bozulsa HİÇBİR
KAPI KIRMIZI YANMAZDI — kusur ancak App Store incelemesinde görülürdü.

⚠ VE İKİ SESSİZLİK VARDI (bu turda kapandı):
  1. `UIApplication.shared.open(url)` sonucu OKUNMUYORDU. Açılış düşerse
     oyuncu dokunur ve HİÇBİR ŞEY OLMAZ — tam da İPTAL yolunda. "Sessizce
     hiçbir şey olmadı" bir davranış değil bir ARIZADIR.
  2. Dokunuş hiçbir yere yazılmıyordu ⇒ "kimse iptale kalkmadı" ile "herkes
     kalktı ve gitti" AYNI ŞEKLE sahipti.

⚠ KARANLIK DESEN YASAĞI: bu nöbet kapının VARLIĞINI şart koşar, ASLA
zorlaştırılmasını değil. Ölçüm dokunuşun ARDINDAN gelir; onay penceresi,
"emin misin" adımı ya da geciktirme EKLENMEZ.

MUTASYON KANITI (bu dosyanın kendi sınavı):
  MA1 düğme silinir                       → 🔴
  MA2 URL bozulur                         → 🔴
  MA3 `open` sonucu yine yok sayılır      → 🔴
  MA4 telemetri sökülür                   → 🔴
  MA5 dize anahtarı bir dilden düşer      → 🔴
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GORUNUM = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/SubscriptionStatus.swift"
TELEMETRI = KOK / "CryptoHighway/Service/FunnelTelemetry.swift"
DIZELER = [
    KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
]

APPLE_URL = "https://apps.apple.com/account/subscriptions"
ANAHTAR = "subs.manage"
OLAY = "manage_subscription_tap"


def yorumsuz(metin: str) -> str:
    """Blok ve satır yorumlarını atar.

    ⚠ ŞART: bu deponun yorumları kusuru ANLATIR ve onların metnini kanıt
    saymak nöbeti süse çevirir (2026-09-07'de bir mühür mutasyonu tam olarak
    böyle ısırmamıştı). Kural ÇALIŞAN satıra bakar.
    """
    metin = re.sub(r"/\*[\s\S]*?\*/", "", metin)
    return "\n".join(l for l in metin.split("\n") if not l.strip().startswith("//"))


def main() -> int:
    hatalar = []

    if not GORUNUM.exists():
        print(f"🔴 KAPI DOSYASI YOK: {GORUNUM.relative_to(KOK)}")
        return 1

    kod = yorumsuz(GORUNUM.read_text(encoding="utf-8"))

    # VAKUM: gerçekten bir gövde okuduk mu (boş dosya → her kural yeşil kalırdı).
    if len(kod) < 500:
        print("🔴 VAKUM: kapı dosyası şüpheli biçimde küçük — tarama kör olabilir")
        return 1

    # 1 · KAPI VAR: yönetim fonksiyonu ve ona bağlı DÜĞME.
    #
    # ⚠ BU KURAL BİR KEZ SÜSTÜ ve mutasyon (MA1) onu yakaladı. İlk hâli
    # *"dosyada `openSubscriptionManagement()` geçiyor mu"* diye soruyordu.
    # Düğmedeki ÇAĞRIYI silen mutasyon YEŞİL geçti — çünkü aynı metin
    # FONKSİYON TANIMINDA (`private func openSubscriptionManagement() {`)
    # hâlâ duruyordu. Bir jeton, iki geçiş: "var mı" sorusu KAÇ KEZ ve
    # HANGİ ROLLE geçtiğine kördür.
    #
    # Kural ROLE çekildi: `func` içermeyen bir satırda ÇAĞRI olmalı.
    cagri_satirlari = [
        l for l in kod.split("\n")
        if "openSubscriptionManagement()" in l and "func " not in l
    ]
    if not cagri_satirlari:
        hatalar.append("Abonelik yönetim kapısı ÇAĞRILMIYOR (Apple 3.1.2 yüzeyi kayboldu)")

    # 2 · APPLE ADRESİ birebir.
    if APPLE_URL not in kod:
        hatalar.append(f"Apple abonelik adresi bozuldu (beklenen: {APPLE_URL})")

    # 3 · AÇILIŞ SONUCU OKUNUR: `open(url)` tek başına yeterli DEĞİL.
    #     Kapanış (completion) bloğu olmadan başarısızlık sessiz kalır.
    acilis = re.search(r"UIApplication\.shared\.open\(\s*url\s*\)\s*\{", kod)
    if not acilis:
        hatalar.append("`open` sonucu OKUNMUYOR — açılış düşerse oyuncu sessiz bir duvara çarpar")

    # 4 · TELEMETRİ: dokunuş ölçülür ve `opened` ayrımı taşır.
    if OLAY not in yorumsuz(TELEMETRI.read_text(encoding="utf-8")):
        hatalar.append(f"Telemetri olayı tanımlı değil: {OLAY}")
    # ⚠ BU KURAL DA SÜSTÜ (MA4). İlk hâli *"`.manageSubscriptionTap` geçiyor
    # mu"* diye soruyordu; olay İKİ dalda yazılıyor (URL kurulamadı · açılış
    # sonucu) ve BİRİNİ söken mutasyon yeşil geçti çünkü öteki jetonu ayakta
    # tutuyordu. İki dal iki AYRI arızayı sayar: "kapı hiç açılamadı" ile
    # "açıldı/açılmadı" aynı şey değildir. İKİSİ DE şart.
    olcum_sayisi = kod.count(".manageSubscriptionTap")
    if olcum_sayisi < 2:
        hatalar.append(
            "Dokunuş ölçümü EKSİK (%d/2 dal) — 'kapı hiç açılamadı' ile 'açıldı mı' ayrı sayılmalı"
            % olcum_sayisi
        )
    if '"opened"' not in kod:
        hatalar.append("`opened` ayrımı yok — 'tıkladı ama açılmadı' arızası sayılamaz")

    # 5 · DİZE İKİ DİLDE: eksik dil, oyuncunun kapıyı okuyamaması demektir.
    for yol in DIZELER:
        if not yol.exists():
            hatalar.append(f"Dize dosyası yok: {yol.name}")
            continue
        if f'"{ANAHTAR}"' not in yol.read_text(encoding="utf-8"):
            hatalar.append(f"`{ANAHTAR}` anahtarı eksik: {yol.parent.name}")

    if hatalar:
        print("🔴 ABONELİK YÖNETİM KAPISI — %d KUSUR" % len(hatalar))
        for h in hatalar:
            print(f"   · {h}")
        return 1

    print("✅ abonelik yönetim kapısı: düğme + Apple adresi + açılış sonucu + telemetri + EN/TR dizeler")
    return 0


if __name__ == "__main__":
    sys.exit(main())
