#!/usr/bin/env python3
"""HATA SÖZLEŞMESİ NÖBETİ (2026-09-06, HAT ㉚ · 20.29)

Sunucu bir hata olduğunda telefona kısa bir KOD yollar; telefon o kodu tanıyıp oyuncuya anlaşılır
bir cümle gösterir. Kod tanınmazsa oyuncu **"An error occurred"** görür — ve kimse fark etmez.

ÖLÇÜLDÜ (2026-09-06): sunucunun `ErrorCode` enum'undaki **17 koddan 8'i** iOS kaynaklarında
HİÇBİR YERDE geçmiyordu: CONFLICT · UNAUTHORIZED_REQUEST · FORBIDDEN_REQUEST ·
**AGE_REQUIREMENT_NOT_MET** · RATE_LIMITED{,_NETWORK,_USER,_SIGNUP}.
En pahalısı yaş kapısıydı: sunucu o kodu TAM DA istemci doğru cümleyi kurabilsin diye eklemişti
(`error.ts` yorumu: *"403'ün varsayılanı INVALID_CREDENTIAL'dı; istemci 'yetkiniz yok' diyordu"*)
ve istemci onu HİÇ öğrenmemişti — kayıt hunisinin tam ortasında.
Aynı sınıfın kardeşi ⑮'te ölçülmüştü: sunucu `INVALID_CREDENTİAL` (Türkçe **İ**) dönüyordu.

⚠ ÇAPRAZ-DEPO TUZAĞI (DURUM'da yazılı): "karşı depo yoksa nöbet sessizce yeşil" bu deponun bilinen
kusuru. Bu yüzden sözleşme bir ANLIK GÖRÜNTÜ dosyasında yaşar (`sunucu-hata-kodlari.txt`):
kural 1-3 HER makinede koşar; sunucu deposu VARSA kural 4 ayrıca anlık görüntünün bayat olup
olmadığını ölçer ve başarı satırı hangisinin koştuğunu SÖYLER.

Korunanlar:
  1. Anlık görüntüdeki HER kod `AppErrorCode` ham değerlerinde VAR.
  2. Anlık görüntüdeki HER kod `ErrorMapper.backendErrorMap` anahtarlarında VAR (kod tanınıp
     CÜMLEYE çevrilmeli; yalnız enum'a eklemek oyuncuya hiçbir şey söylemez).
  3. Kodlar SAF ASCII (`[A-Z0-9_]`) — "İ" vakası ikinci kez doğmasın.
  4. Sunucu deposu erişilebilirse: anlık görüntü CANLI enum ile birebir (bayat = kırmızı).
  5. VAKUM: anlık görüntü en az 10 kod taşır (boş dosya "hepsi eşleşti" demek olurdu).

Mutasyon: bir kod `AppErrorCode`dan düşer ⇒ 🔴 · mapper girdisi silinir ⇒ 🔴 ·
anlık görüntüye Türkçe İ'li kod ⇒ 🔴 · anlık görüntü canlı enum'dan sapar ⇒ 🔴 · dosya boşalır ⇒ 🔴.
"""
import re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
APP = KOK / "CryptoHighway"
ANLIK = Path(__file__).resolve().parent / "sunucu-hata-kodlari.txt"
APPERR = APP / "Model/AppError.swift"
MAPPER = APP / "Utils/ErrorMapper.swift"
# Sunucu deposu (varsa) — bu makinedeki kanonik yol.
SUNUCU = ortak_kok("ev") / "src/core/types/error.ts"

ASCII_KOD = re.compile(r"^[A-Z0-9_]+$")


def anlik_kodlar() -> list:
    if not ANLIK.exists():
        return []
    satirlar = ANLIK.read_text(encoding="utf-8").splitlines()
    return [s.strip() for s in satirlar if s.strip() and not s.lstrip().startswith("#")]


def canli_kodlar():
    """Sunucu deposu erişilebilirse canlı enum; değilse None (ÖLÇÜLEMEDİ)."""
    if not SUNUCU.exists():
        return None
    m = re.search(r"export enum ErrorCode \{(.*?)\n\}", SUNUCU.read_text(encoding="utf-8"), re.S)
    if not m:
        return None
    return re.findall(r"^\s*\w+\s*=\s*'([^']+)'", m.group(1), re.M)


# 🔴 KAPSAM DERSİ (10.6, 2026-09-07): BU NÖBET YEŞİLDİ VE EKSİKTİ.
#
# Sözleşme yalnız sunucunun `ErrorCode` ENUM'una bakıyordu (17 kod) ve
# "hepsi cümleye çevriliyor" diyordu. Ama sunucu kodların çoğunu enum'a
# koymadan, `HttpError`a HAM DİZE olarak geçiriyor: ölçüldü, enum DIŞINDA
# en az 96 kod var. Yani nöbet 113 kodun 17'sini kapsıyordu ve bir okuyucu
# "tüm hata kodları oyuncuya cümle olarak ulaşıyor" diye anlardı.
# ⇒ [[feedback_arac_kapsami]]: aracın VARLIĞI kapsamı değildir.
#
# Kapsam CANLI YÜZEYE göre genişletildi: sohbet uygulamada AÇIK bir yüzey,
# o yüzden sohbet/engelleme/şikâyet ailesi ZORUNLU hâle geldi.
#
# 🔴 İKİNCİ KAPSAM DERSİ (10.7, 2026-09-10): bu satırın eski hâli
# "clash · barter · gift · invite — iOS yüzeyi henüz yok" diyordu ve bu
# bir ÖLÇÜM değil bir SANIydı. Ölçüldü: `pushFriends` 5 yerden açılıyor
# (hediye/takas sheet'leri oradan), `ClashMatchView`/`ClashViewModel` var —
# üç aile oyuncuya ULAŞIYORDU ve hatası ham İngilizce basılıyordu. Sosyal
# dört aile ZORUNLU'ya alındı. INVITE_ (photon/room oda daveti) eşlendi ama
# zorunlu DEĞİL: `RiftService` 9 uç çağırıyor, hiçbiri davet değil (ölçüm).
# Yüzey iddiası bundan sonra ÖLÇÜMSÜZ basılmaz.
CANLI_YUZEY_ONEKLERI = ("CHAT_", "BLOCK_", "REPORT_", "FRIEND_", "GIFT_", "BARTER_", "CLASH_")

# ⚠ Bu kodlar sunucuda YOK ama istemci onları KENDİ üretiyor (bağlantı yok
# gibi yerel durumlar). Zorunluluk listesinden dışlanır, çünkü sözleşmenin
# konusu SUNUCUNUN döndürdüğü kodlardır.
ISTEMCI_URETIMI = {"CHAT_OFFLINE", "CHAT_RATE_LIMIT"}


def ham_kodlar():
    """Sunucuda `HttpError`a HAM DİZE olarak geçen hata kodları (enum dışı).

    ⚠ TARAYICI DAR TUTULDU VE SEBEBİ ŞU: ilk yazımda desen
    `(,|kod:)\s*'[A-Z_]+'` idi ve **273** "kod" saydı — içinde `ACTIVE`,
    `ANDROID`, `APS_MASTER` gibi DURUM ve EŞYA sabitleri vardı. Nöbet o sayıyı
    basacaktı ve yarın biri onu "273 hata kodu kapsam dışı" diye okuyacaktı.
    **Sınıflandırılmamış bir sayı basmak, yanlış bir sayı basmaktır**
    ([[feedback_ham_sayi_yaniltir]]).

    Şimdi yalnız İKİ gerçek konum sayılır:
      · `HttpError(...)` çağrısının içindeki SON büyük-harf dizesi (kod
        argümanı; çağrı çok satırlı olabilir, pencere `);`ye kadar okunur)
      · soket yanıtlarındaki `kod: 'X'`
    """
    if not SUNUCU.exists():
        return None
    src = SUNUCU.parent.parent.parent  # …/src
    bulunan = set()
    KOD = re.compile(r"'([A-Z][A-Z0-9_]{3,})'")
    for yol in src.rglob("*.ts"):
        if "/logs/" in str(yol):
            continue
        metin = yol.read_text(encoding="utf-8", errors="ignore")

        # (a) HttpError çağrıları — pencere `);`ye kadar.
        for m in re.finditer(r"HttpError\(", metin):
            bas = m.end()
            son = metin.find(");", bas)
            if son < 0 or son - bas > 600:
                son = min(bas + 600, len(metin))
            adaylar = KOD.findall(metin[bas:son])
            if adaylar:
                bulunan.add(adaylar[-1])  # kod SON argümandır

        # (b) soket yanıtı: kod: 'X'
        for m in re.finditer(r"kod:\s*'([A-Z][A-Z0-9_]{3,})'", metin):
            bulunan.add(m.group(1))

    return sorted(bulunan)


def main() -> int:
    hata = []
    kodlar = anlik_kodlar()

    # 🔴 KURAL 6 (10.6) — CANLI YÜZEYİN kodları CÜMLEYE ÇEVRİLMEK ZORUNDA.
    #
    # ⚠ BU KURAL İLK YAZIMINDA İKİ KEZ SÜSTÜ ve mutasyon ikisini de yakaladı:
    #
    # (a) VARLIK ≠ EŞLEME. Kural `"REPORT_SELF"` dizesini TÜM kaynakta
    #     arıyordu; `ErrorMapper` girdisini silen mutasyon YEŞİL geçti çünkü
    #     aynı dize `AppError.swift`teki enum ham değerinde (`case reportSelf =
    #     "REPORT_SELF"`) hâlâ duruyordu. *Bir jeton, iki geçiş* — enum'a
    #     eklemek oyuncuya HİÇBİR ŞEY söylemez; cümleye çeviren EŞLEMEDİR.
    #     ⇒ Kod, EŞLEME dosyalarında (ErrorMapper girdisi ya da ChatViewModel
    #     `case` satırı) aranır.
    #
    # (b) NÖBET KENDİ DEVRE DIŞI KALMASINI GÖRMÜYORDU. Zorunlu listeyi
    #     boşaltan ya da tarayıcıyı körleştiren mutasyonlar yeşil geçti:
    #     boş kümede "eksik yok" her zaman doğrudur ([[feedback_vakum_basari]]).
    #     ⇒ VAKUM KAPISI: tarayıcı ölçemezse ya da zorunlu küme beklenenden
    #     küçükse KIRMIZI.
    ham = ham_kodlar()
    kapsam_disi = 0
    ham_toplam = 0
    cumleli = 0

    if ham is None:
        hata.append("ham kod tarayıcısı ÖLÇEMEDİ (sunucu deposu yok/okunamadı) — kapsam bilinmiyor")
    else:
        # EŞLEME kaynakları: kodu CÜMLEYE çeviren yerler (enum DEĞİL).
        esleme = ""
        for yol in (MAPPER, APP / "ViewModel/ChatViewModel.swift"):
            if yol.exists():
                esleme += yol.read_text(encoding="utf-8", errors="ignore")

        zorunlu = [k for k in ham if k.startswith(CANLI_YUZEY_ONEKLERI)]
        # Susturma kodu ÇOK SATIRLI çağrıdan gelir; dar tarayıcı onu kaçırabilir.
        # Açıkça eklenir — kendi kapsam sınırımı gizlemem.
        if "CHAT_MUTED" not in zorunlu:
            zorunlu.append("CHAT_MUTED")
        zorunlu = sorted(set(zorunlu) - ISTEMCI_URETIMI)

        # VAKUM: canlı yüzeyde bu kadar az kod varsa tarayıcı ya da önek listesi
        # bozulmuştur. Taban 40: sohbet ailesi tek başına ~19 verir; sosyal dört
        # aile düşerse (mutasyon MH2) burası yakalar.
        if len(zorunlu) < 40:
            hata.append(
                "VAKUM: canlı yüzey zorunlu kümesi %d kod (en az 40 beklenir) — "
                "tarayıcı ya da önek listesi bozulmuş; boş kümede 'eksik yok' her zaman doğrudur"
                % len(zorunlu)
            )

        eksik = [k for k in zorunlu if f'"{k}"' not in esleme]
        if eksik:
            hata.append(
                "CANLI YÜZEY kodları CÜMLEYE çevrilmiyor (%d): %s"
                % (len(eksik), " ".join(eksik))
            )
        # Kapsam DIŞI = sunucunun yolladığı ve telefonda CÜMLEYE ÇEVRİLMEYEN kod.
        # (Eski ölçü "zorunlu önek dışında kalan" idi — eşlenmiş kodu da sayıyordu.)
        ham_toplam = len(ham)
        cumleli = len([k for k in ham if f'"{k}"' in esleme])
        kapsam_disi = ham_toplam - cumleli

    # 5. VAKUM
    if len(kodlar) < 10:
        hata.append(f"anlık görüntü {len(kodlar)} kod taşıyor (en az 10) — boş dosya 'hepsi eşleşti' derdi")

    # 3. ASCII
    for k in kodlar:
        if not ASCII_KOD.match(k):
            hata.append(f"ASCII DIŞI / biçimsiz kod: {k!r} — 'İ' vakası (⑮) ikinci kez doğuyor")

    if not APPERR.exists() or not MAPPER.exists():
        hata.append("AppError.swift / ErrorMapper.swift bulunamadı (vakum)")
        kodlar = []

    if kodlar:
        apperr = APPERR.read_text(encoding="utf-8")
        mapper = MAPPER.read_text(encoding="utf-8")
        m = re.search(r"enum AppErrorCode: String \{(.*?)\n\}", apperr, re.S)
        ham = set(re.findall(r'=\s*"([^"]+)"', m.group(1))) if m else set()
        if not ham:
            hata.append("AppErrorCode ham değerleri okunamadı (vakum)")
        # backendErrorMap anahtarları
        mm = re.search(r"backendErrorMap:\s*\n?\s*\[String: \(code: AppErrorCode, key: String\)\] = \[(.*?)\n\s*\]", mapper, re.S)
        anahtarlar = set(re.findall(r'^\s*"([A-Z0-9_]+)":', mm.group(1), re.M)) if mm else set()
        if not anahtarlar:
            hata.append("backendErrorMap anahtarları okunamadı (vakum)")

        for k in kodlar:
            if k not in ham:
                hata.append(f"`{k}` AppErrorCode'da YOK — sunucu bu kodu yolluyor, istemci tanımıyor")
            if k not in anahtarlar:
                hata.append(f"`{k}` ErrorMapper'da YOK — kod tanınsa bile oyuncuya CÜMLE olmuyor "
                            "(\"An error occurred\")")

    # 4. anlık görüntü bayat mı (sunucu deposu varsa)
    canli = canli_kodlar()
    if canli is not None:
        eksik = [k for k in canli if k not in kodlar]
        fazla = [k for k in kodlar if k not in canli]
        if eksik:
            hata.append(f"anlık görüntü BAYAT — sunucuda yeni kod(lar): {eksik}")
        if fazla:
            hata.append(f"anlık görüntüde sunucuda OLMAYAN kod(lar): {fazla}")

    if hata:
        print("🔴 HATA SÖZLEŞMESİ NÖBETİ")
        for h in hata:
            print(f"   • {h}")
        print("   Kural: sunucunun her hata kodu iOS'ta hem TANINIR hem CÜMLEYE çevrilir.")
        print(f"   Anlık görüntü: {ANLIK.relative_to(KOK)}")
        return 1
    tazelik = ("sunucu deposu okundu, anlık görüntü GÜNCEL" if canli is not None
               else "⚠ sunucu deposu YOK → tazelik ÖLÇÜLEMEDİ (kural 1-3 koştu)")
    print(f"✅ hata sözleşmesi: {len(kodlar)} kod tanınıyor ve cümleye çevriliyor · {tazelik}")
    print(f"   kapsam: enum {len(kodlar)} + canlı yüzey ({'/'.join(CANLI_YUZEY_ONEKLERI)}) ZORUNLU")
    print(f"   sunucu ham ~{ham_toplam} kod · cümleye çevrilen {cumleli} · cümlesiz ~{kapsam_disi} "
          "(yüzey iddiası ÖLÇÜMSÜZ BASILMAZ — 10.7 dersi: 'yüzey yok' sanılan sosyal aile 5 yerden açılıyordu)")
    print("   ⚠ ~ İŞARETİ KASITLI: dar tarayıcı bile küçük bir bulaşma taşır "
          "(ör. `details` içindeki eşya kodu `APS_MASTER`). Sayı BÜYÜKLÜK bildirir, "
          "kesin envanter DEĞİL — sınıflandırılmamış sayı hüküm sayılmaz.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
