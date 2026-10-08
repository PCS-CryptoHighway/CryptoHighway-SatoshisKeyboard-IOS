#!/usr/bin/env python3
"""
DEEP-LINK ŞEMA SAHİPLİĞİ NÖBETİ — KAYITLI HER ŞEMANIN BİR SAHİBİ VARDIR
(2026-08-22, kalem TR-05)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`Info.plist` → `CFBundleURLTypes` içinde `cryptohighway` şeması KAYITLIYDI —
yani iOS, o linke dokunulduğunda uygulamayı AÇIYORDU. Ama depoda o URL'i
tüketen tek bir satır yoktu: `onOpenURL` SIFIR isabet, `openURLContexts` yok,
`application(_:open:options:)` yok.

Sonuç, bu deponun en sevmediği şekildi: BAŞARISIZLIK, BAŞARIYLA AYNI ŞEKLE
SAHİPTİ. Linke dokunan kullanıcı uygulamanın açıldığını görüyor — link
"çalışmış" gibi duruyor — ama hedefe gidilmiyor, oyuncu köke düşüyordu.
Paylaşılan / tıklanan / e-postaya konan her `cryptohighway://…` linki ölüydü
ve hiçbir ölçüm bunu söylemiyordu.

Bir şemayı plist'e YAZMAK onu ÇALIŞIR YAPMAZ. Çalışır yapan şey işleyicidir;
işleyicinin var olduğunu iddia eden şey de bu nöbettir.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
R1 ŞEMA SAHİPLİĞİ — `Info.plist`teki HER şemanın bir sahibi vardır: ya
   `DeepLinkRouter.scheme` onu tanır, ya da SDK'ya ait olduğu gerekçesiyle
   bu dosyada YAZILI istisnadır. Sahipsiz şema = KIRMIZI.

R2 İKİZ ÇİVİSİ — `DeepLinkRouter.acceptedPaths` ile
   `PushDeepLinkHost.route(_:)`in `case` etiketleri EŞİT olmak zorundadır.
   Yol → eylem eşlemesi TEK yerde (PushDeepLinkHost) yaşar; buradaki küme
   yalnız SÖZ DAĞARCIĞIDIR. İki liste ayrışırsa URL linki ile push linki
   farklı gerçeklere gider ve ayrışma SESSİZ olur — *"dört kopya kaçınılmaz
   olarak dört farklı gerçeğe ayrışır."*

R3 SESSİZ YUTMA YOK — bilinmeyen hedef bir `break`e düşüp kaybolamaz;
   `DeepLinkRouter` onu hem TİPLE (`unknownTarget`) hem KAYITLA
   (`recordUnhandled`) görünür kılar. Ölçülmeyen bir no-op, kusurla
   çalışmayı yine aynı şekle sokar.

R4 BAĞLAMA — şemayı işleten bir OS giriş noktası GERÇEKTEN vardır ve
   `DeepLinkRouter`e ulaşır. Çağrılmayan bir yönlendirici kapı değil süstür;
   R1'in iddiasını da boşa çıkarır.
   ⚠ Bu uygulama UIKit yaşam döngüsüdür (`SceneDelegate` + `AppCoordinator`),
   SwiftUI `App` DEĞİL — doğru kanca `.onOpenURL` değil, `SceneDelegate`in
   URL geri çağrılarıdır. Soğuk açılış (`willConnectTo` →
   `connectionOptions.urlContexts`) ile sıcak açılış
   (`scene(_:openURLContexts:)`) AYRI kancalardır; yalnız birini bağlamak
   linklerin yarısını ölü bırakır, o yüzden İKİSİ de aranır.

R5 SUNUCU SÖZ DAĞARCIĞI — sunucunun `notification-template.seed.ts` içinde
   ürettiği her `deepLink` değeri istemcinin kabul ettiği sözcüklerden
   biridir. Sunucu gönderip istemci tanımıyorsa link yine ölüdür.

R6 SÖZLEŞME VARIŞI (M3 I4-K, 2026-09-28) — mimari notun sözleşmeye
   bağladığı yollar YALNIZ var olmaz, DOĞRU YERE iner: `SOZLESME_VARISLARI`
   tablosundaki her yol kabul kümesinde ve `PushDeepLinkHost`ta kendi
   `case`inin gövdesi tablodaki çağrıyı taşır. R2 eşitliği "iki listede de
   var"ı ölçer; "nereye gidiyor"u ölçmez — `/invite` Terminal'e bağlansa R2
   yeşil kalırdı.

R7 TRAIN ÜRETİCİSİ (TI-5, 2026-10-08) — Train bildirimleri seed şablonundan
   DEĞİL, `src/features/sk-train/*.ts` içindeki `bildir({...})` çağrılarından
   doğar; R5 onları görmez. Oradaki her `deepLink: '…'` literali kabul
   kümesindedir (değilse KIRMIZI). Üretici SIFIRSA bu kırmızı değil ÖLÇÜLMÜŞ
   BULGUdur ve öyle yazılır: push `deepLink` taşımaz, dokunuş köke düşer —
   `/train` bugün yalnız URL ile iner. Train klasörü okunamazsa NOT (atlandı).

═══ KENDİ KURULUMUNU ÖLÇMEZ ════════════════════════════════════════════════
Hiçbir iddia, iddianın yazıldığı dosyadan doğrulanmaz:
  · Info.plist            → hangi şemalar KAYITLI (gerçek)
  · DeepLinkRouter.swift  → hangi şemaya + hangi sözcüklere SAHİP ÇIKILIYOR
  · PushDeepLinkHost.swift→ yol → eylem eşlemesinin TEK gerçek kaynağı
  · SceneDelegate/AppDelegate → giriş noktası GERÇEKTEN bağlı mı
  · sunucu seed'i         → sahada ÜRETİLEN yollar
Şemayı plist'ten, sahipliği Swift'ten okur; ikisini birbirine karşı tutar.

Çıkış kodu: ihlal varsa 1. ÖLÇÜLEMEDİYSE de 1 — "bakamadım" ile "temiz" bu
depoda asla aynı şekle sahip olmaz ([[feedback_vakum_basari]]).
"""
from __future__ import annotations

import plistlib
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
PLIST = IOS_KOK / "CryptoHighway" / "Info.plist"
ROUTER = IOS_KOK / "CryptoHighway" / "Utils" / "DeepLinkRouter.swift"
PUSH_HOST = IOS_KOK / "CryptoHighway" / "Components" / "MainTab" / "PushDeepLinkHost.swift"
GIRIS_NOKTALARI = (
    IOS_KOK / "CryptoHighway" / "SceneDelegate.swift",
    IOS_KOK / "CryptoHighway" / "AppDelegate.swift",
)
# Sunucu deposu kardeş konumda; yoksa R5 ATLANDI olarak RAPORLANIR (susmaz).
#
# 🔴 R5 BİR KEZ KÖR KALDI (19.4, 2026-09-10): `deepLink:` literalleri
# `notification-template.seed.ts`te DEĞİL, onun okuduğu
# `notification-templates.data.ts`te yaşıyor. Nöbet seed dosyasına bakıp
# "tek bir deepLink bulunamadı" NOTU düşüp YEŞİL kalıyordu — ve sunucu
# `leaderboard_reward` şablonuna `/inventory` eklediğinde (08-27 sonrası)
# iOS sözlüğünde `/inventory` YOKTU: ödül bildirimi açılıyor, hiçbir yere
# gitmiyordu. Artık iki dosya da okunur, worktree ÖNCE, ve sunucu VARKEN
# sıfır deepLink bir NOT değil VAKUM KIRMIZISIdır.
_SUNUCU_KOKLER = (
    ortak_kok("kardes") / ".claude" / "worktrees" / "kusak-0",
    ortak_kok("kardes"),
)
SUNUCU_SEED_DOSYALARI = ("notification-template.seed.ts", "notification-templates.data.ts")


def sunucu_seed_dosyalari():
    for kok in _SUNUCU_KOKLER:
        d = kok / "src" / "seed"
        if d.is_dir():
            return [d / ad for ad in SUNUCU_SEED_DOSYALARI if (d / ad).is_file()], kok
    return [], None


SUNUCU_SEED = _SUNUCU_KOKLER[1] / "src" / "seed" / "notification-template.seed.ts"  # eski ad, hata metni için

# ── SDK'YA AİT ŞEMALAR — gerekçe metniyle yaşar ───────────────────────────
# Bir şemanın işleyicisi olmaması HER ZAMAN kusur değildir. GoogleSignIn 9.0.0
# `signIn(withPresenting:)` ile ASWebAuthenticationSession kullanır: OAuth
# dönüşü doğrudan o oturuma teslim edilir, app delegate URL kancasına HİÇ
# uğramaz. Ters-client-ID şeması yine de plist'te kayıtlı olmak zorundadır
# (SDK uyumluluğu). Bu şemayı BİZİM tüketmemiz gerekmez — tüketirsek OAuth
# dönüşünü bozarız.
SDK_SEMALARI = {
    "com.googleusercontent.apps.": (
        "GoogleSignIn-iOS 9.0.0 ters-client-ID şeması. `signIn(withPresenting:)` "
        "ASWebAuthenticationSession kullanır; dönüş app delegate'e uğramaz. "
        "Kayıt SDK uyumluluğu için; işleyici GEREKMEZ (tüketmek OAuth'u bozar)."
    ),
}

# Soğuk açılış ve sıcak açılış AYRI kancalardır — ikisi de aranır.
#
# ⚠ `openURLContexts` ÇIPLAK sözcük olarak aranır, ardından iki nokta
# BEKLENMEZ. İlk yazımda kalıp `openURLContexts\s*:` idi ve mutasyon testinde
# yakalandı: gerçek Swift imzası `scene(_:openURLContexts URLContexts:)` —
# yani dış etiketi bir BOŞLUK ve iç ad izler, iki nokta DEĞİL. O kalıpla nöbet
# bağlama doğru yapılsa bile "yarım bağlama" diye KIRMIZI kalırdı; yani
# sürekli-kırmızı bir kapı olurdu ve sürekli kırmızı kapı, sürekli yeşil kapı
# kadar sessizdir — kimse ona bakmaz.
#
# Soğuk açılış tarafında ÇIPLAK `urlContexts` YETMEZ: `openURLContexts`
# etiketinin iç adı da `urlContexts` yazılabilir ve o zaman SICAK kanca
# soğuk kancayı taklit ederdi (tek kanca iki kanca gibi görünür). Bu yüzden
# soğuk açılış, gerçekten gerekli olan erişimle çapalanır:
# `connectionOptions.urlContexts`.
BAGLAMA_KANCALARI = {
    "sıcak açılış": re.compile(r"\bopenURLContexts\b"),
    "soğuk açılış": re.compile(r"connectionOptions\s*\.\s*urlContexts\b"),
}


def tam_satir_yorumlarini_sok(kaynak: str) -> str:
    """Yalnız TAM SATIR yorumlarını düşürür.

    Satır-içi `//` KESİLMEZ: bu depoda `https://` içeren satırlar var ve
    körlemesine kesmek nöbeti yanlış-alarm makinesine çevirir (bu depoda
    yanlış alarm bir kapıyı iki kez öldürdü). Aradığımız `case "/x":`
    etiketleri zaten satır başındadır.
    """
    return "\n".join(s for s in kaynak.split("\n") if not s.lstrip().startswith("//"))


def plist_semalari() -> list[str] | None:
    """Info.plist'te KAYITLI şemalar. Okunamazsa None — 'temiz' DEĞİL."""
    try:
        with PLIST.open("rb") as f:
            veri = plistlib.load(f)
    except Exception:
        return None
    semalar: list[str] = []
    for giris in veri.get("CFBundleURLTypes", []) or []:
        for s in giris.get("CFBundleURLSchemes", []) or []:
            if isinstance(s, str) and s.strip():
                semalar.append(s.strip())
    return semalar


def kume_literalleri(kaynak: str, sembol: str) -> set[str] | None:
    """`static let <sembol>: Set<String> = [ "a", "b" ]` içindeki dizeler."""
    m = re.search(
        r"static\s+let\s+" + re.escape(sembol) + r"\s*:\s*Set<String>\s*=\s*\[(.*?)\]",
        kaynak,
        re.S,
    )
    if not m:
        return None
    # 🔴 YORUM SATIRLARI ATILIR — yoksa bir YORUMUN İÇİNDEKİ tırnak "yol"
    # sanılır. Yaşandı (2026-08-27): kümeye eklenen satırların üstüne yazılan
    # açıklama tırnak taşıyordu ve nöbet onu sahte bir yol olarak raporladı.
    # Ayrıştırıcı ne ölçtüğünü bilmiyorsa, hükmü de bilmiyor demektir.
    govde = "\n".join(
        satir for satir in m.group(1).split("\n") if not satir.strip().startswith("//")
    )
    return set(re.findall(r'"([^"]+)"', govde))


# yol → PushDeepLinkHost gövdesinde bulunması ZORUNLU çağrı (kaynak: M3-MIMARI-NOTU §1.2 · §8 I4-K)
SOZLESME_VARISLARI = {
    "/invite": "router.pushSkInviteGift()",
    # TI-5 (plan IOS-TRAIN-ISTEMCI E7): Train LESSONS kökü, çekmecenin TRAIN satırıyla aynı yol.
    "/train": 'SKKabukDurumu.ortak.dunyaKokuneGit(.train, pil: "lessons", router: router)',
}

# R7 · Train bildirim üreticisi (sunucu kökü altında)
TRAIN_URETICI_DIZINI = Path("src") / "features" / "sk-train"


def case_govdesi(ham: str, yol: str) -> str | None:
    m = re.search(r'case\s+"%s"\s*:(.*?)(?=\n\s*case\s+"|\n\s*default\s*:)' % re.escape(yol), ham, flags=re.S)
    return m.group(1) if m else None


def main() -> int:
    ihlaller: list[str] = []
    notlar: list[str] = []

    # ══ VAKUM KAPISI ═══════════════════════════════════════════════════════
    semalar = plist_semalari()
    if semalar is None:
        print(f"🔴 ÖLÇÜLEMEDİ: {PLIST} okunamadı/ayrıştırılamadı.")
        print("   Plist'e bakamamak 'kayıtlı şema yok' DEMEK DEĞİLDİR.")
        return 1
    if not semalar:
        print("🔴 VAKUM: Info.plist'te tek bir `CFBundleURLSchemes` kaydı bulunamadı.")
        print("   Şema gerçekten kaldırıldıysa bu nöbet güncellenmeli; aksi hâlde")
        print("   ayrıştırma kırık demektir. 'Sıfır şema' burada iyi haber DEĞİL.")
        return 1

    if not PUSH_HOST.exists():
        print(f"🔴 ÖLÇÜLEMEDİ: {PUSH_HOST.name} yok — yol sözlüğünün TEK gerçek")
        print("   kaynağı okunamıyor; R2 ikiz çivisi anlamsız olurdu.")
        return 1

    push_ham = tam_satir_yorumlarini_sok(PUSH_HOST.read_text(encoding="utf-8"))
    push_yollari = set(re.findall(r'case\s+"([^"]+)"\s*:', push_ham))
    if not push_yollari:
        print("🔴 VAKUM: PushDeepLinkHost'ta tek bir `case \"/…\":` etiketi bulunamadı.")
        print("   Yönlendirici yeniden yazılmış olabilir; eşitlik denetimi yalan olurdu.")
        return 1

    # ══ R1 · ŞEMA SAHİPLİĞİ ════════════════════════════════════════════════
    router_var = ROUTER.exists()
    router_ham = ROUTER.read_text(encoding="utf-8") if router_var else ""
    m_sema = re.search(r'static\s+let\s+scheme\s*=\s*"([^"]+)"', router_ham)
    sahiplenilen = m_sema.group(1) if m_sema else None

    if not router_var:
        ihlaller.append(
            f"SAHİP YOK: {ROUTER.relative_to(IOS_KOK)} bulunamadı. Info.plist "
            f"{semalar} şemalarını KAYITLI tutuyor; kayıtlı şema uygulamayı AÇAR. "
            "İşleyicisi olmayan şema, linke dokunan kullanıcıya 'çalıştı' gibi görünür "
            "ve hiçbir yere gitmez."
        )
    elif sahiplenilen is None:
        ihlaller.append(
            "SEMBOL KAYBOLDU: `DeepLinkRouter.scheme` literali okunamadı — "
            "sahiplik iddiası doğrulanamıyor (yeniden adlandırılmış olabilir)."
        )

    for s in semalar:
        if sahiplenilen is not None and s.lower() == sahiplenilen.lower():
            continue
        gerekce = next((g for on, g in SDK_SEMALARI.items() if s.startswith(on)), None)
        if gerekce:
            notlar.append(f"SDK şeması (işleyici gerekmez): `{s[:38]}…` — {gerekce}")
            continue
        ihlaller.append(
            f"SAHİPSİZ ŞEMA: `{s}` Info.plist'te kayıtlı ama hiçbir işleyici sahip "
            "çıkmıyor. Ya `DeepLinkRouter` onu tanıyacak, ya SDK istisnası olarak "
            "gerekçesiyle bu nöbete yazılacak, ya da plist'ten kaldırılacak. "
            "Kayıtlı-ama-sahipsiz şema ÖLÜ LİNK üretir."
        )

    # ══ R2 · İKİZ ÇİVİSİ ═══════════════════════════════════════════════════
    kabul = kume_literalleri(router_ham, "acceptedPaths") if router_var else None
    if router_var and kabul is None:
        ihlaller.append(
            "SEMBOL KAYBOLDU: `DeepLinkRouter.acceptedPaths` okunamadı — "
            "söz dağarcığı ile PushDeepLinkHost eşitliği ÖLÇÜLEMİYOR."
        )
    elif kabul is not None and kabul != push_yollari:
        fazla = sorted(kabul - push_yollari)
        eksik = sorted(push_yollari - kabul)
        ihlaller.append(
            "SÖZ DAĞARCIĞI AYRIŞTI — `DeepLinkRouter.acceptedPaths` ile "
            "`PushDeepLinkHost.route(_:)` eşit değil. "
            f"Router'da fazla (hiçbir eyleme bağlı DEĞİL, sessizce hiçbir yere gider): {fazla or '—'} · "
            f"Router'da eksik (URL linki REDDEDER ama push linki ÇALIŞIR — aynı hedef, iki gerçek): {eksik or '—'}"
        )

    # ══ R3 · SESSİZ YUTMA YOK ══════════════════════════════════════════════
    if router_var:
        if "unknownTarget" not in router_ham:
            ihlaller.append(
                "SESSİZ YUTMA: `DeepLinkRouter`de `unknownTarget` sonucu yok. "
                "Bilinmeyen hedef tipsiz bir no-op'a düşerse 'yanlış link' ile "
                "'çalışan link' çağıran taraf için AYNI şekle sahip olur."
            )
        if "recordUnhandled" not in router_ham:
            ihlaller.append(
                "ÖLÇÜM YOK: bilinmeyen hedef için `recordUnhandled` kaydı yok. "
                "Tip döndürmek yetmez — kimse bakmazsa iz kalmaz."
            )

    # ══ R4 · BAĞLAMA ═══════════════════════════════════════════════════════
    bagli_dosya = None
    bulunan_kancalar: set[str] = set()
    for yol in GIRIS_NOKTALARI:
        if not yol.exists():
            continue
        ham = tam_satir_yorumlarini_sok(yol.read_text(encoding="utf-8"))
        if "DeepLinkRouter.handle(" not in ham:
            continue
        bagli_dosya = yol.name
        for ad, kalip in BAGLAMA_KANCALARI.items():
            if kalip.search(ham):
                bulunan_kancalar.add(ad)

    if bagli_dosya is None:
        ihlaller.append(
            "BAĞLANMAMIŞ: hiçbir OS giriş noktası `DeepLinkRouter.handle(` çağırmıyor "
            f"(bakılan: {', '.join(y.name for y in GIRIS_NOKTALARI)}). Yönlendirici "
            "DOĞDU ama şemayı hâlâ kimse işletmiyor; link bugün de ölü. "
            "⚠ Bu uygulama UIKit yaşam döngüsüdür — kanca `.onOpenURL` DEĞİL, "
            "`SceneDelegate`tir: soğuk açılışta `willConnectTo` içindeki "
            "`connectionOptions.urlContexts`, sıcak açılışta "
            "`scene(_:openURLContexts:)`. TR-05'in bağlama kalemi bekliyor."
        )
    else:
        eksik_kanca = sorted(set(BAGLAMA_KANCALARI) - bulunan_kancalar)
        if eksik_kanca:
            ihlaller.append(
                f"YARIM BAĞLAMA: `{bagli_dosya}` yönlendiriciyi çağırıyor ama "
                f"{eksik_kanca} kancası yok. Soğuk açılış ile sıcak açılış AYRI "
                "geri çağrılardır; yalnız birini bağlamak linklerin yarısını ölü "
                "bırakır — ve çalışan yarı, ölü yarıyı gizler."
            )

    # ══ R6 · SÖZLEŞME VARIŞI ══════════════════════════════════════════════
    for yol, cagri in SOZLESME_VARISLARI.items():
        if kabul is not None and yol not in kabul:
            ihlaller.append(f"R6 SÖZLEŞME YOLU YOK: `{yol}` `acceptedPaths`te değil (M3 sözleşmesi).")
        govde = case_govdesi(push_ham, yol)
        if govde is None:
            ihlaller.append(f"R6 SÖZLEŞME YOLU YOK: `PushDeepLinkHost`ta `case \"{yol}\":` yok.")
        elif cagri not in govde:
            ihlaller.append(f"R6 YANLIŞ VARIŞ: `{yol}` gövdesi `{cagri}` çağırmıyor — link var ama sözleşmedeki ekrana inmiyor.")

    # ══ R5 · SUNUCU SÖZ DAĞARCIĞI ══════════════════════════════════════════
    seed_dosyalari, sunucu_kok = sunucu_seed_dosyalari()
    if sunucu_kok is None:
        notlar.append(
            f"R5 ATLANDI: sunucu deposu yok ({SUNUCU_SEED.parent}). Atlandı — SESSİZ değil."
        )
    elif kabul is not None:
        seed_yollari = set()
        for sd in seed_dosyalari:
            seed_yollari |= set(re.findall(r"deepLink:\s*'([^']+)'", sd.read_text(encoding="utf-8")))
        if not seed_yollari:
            ihlaller.append(
                f"R5 VAKUM: sunucu deposu VAR ({sunucu_kok.name}) ama {len(seed_dosyalari)} seed dosyasında "
                "tek bir `deepLink:` yok — tarayıcı kör, 'hepsi tanınıyor' denemez."
            )
        else:
            notlar.append(f"R5 kök: {sunucu_kok.name} · dosya: {', '.join(d.name for d in seed_dosyalari)}")
            tanimsiz = sorted(seed_yollari - kabul)
            if tanimsiz:
                ihlaller.append(
                    f"SUNUCU TANIMSIZ YOL ÜRETİYOR: {tanimsiz} — bildirim şablonları "
                    "bu hedefleri sahaya gönderiyor ama istemci sözlüğünde yoklar. "
                    "Bildirim gelir, dokunulur, uygulama açılır, hiçbir yere gidilmez."
                )
            else:
                notlar.append(f"R5: sunucunun ürettiği {len(seed_yollari)} yolun hepsi tanınıyor.")

    # ══ R7 · TRAIN ÜRETİCİSİ ═══════════════════════════════════════════════
    if sunucu_kok is not None and kabul is not None:
        tdir = sunucu_kok / TRAIN_URETICI_DIZINI
        if not tdir.is_dir():
            notlar.append(f"R7 ATLANDI: {tdir} yok (Train sunucu kodu bu kökte değil) — SESSİZ değil.")
        else:
            train_yollari: set[str] = set()
            for ts in sorted(tdir.rglob("*.ts")):
                train_yollari |= set(re.findall(r"deepLink:\s*['\"`]([^'\"`]+)['\"`]", ts.read_text(encoding="utf-8")))
            if not train_yollari:
                notlar.append(
                    "R7 BULGU (ölçüldü): Train `bildir()` çağrıları `deepLink` YAZMIYOR — "
                    "P02 sinyal push'una dokunuş köke düşer; `/train` yalnız URL ile iner (Server dilimi bekler)."
                )
            else:
                tanimsiz = sorted(train_yollari - kabul)
                if tanimsiz:
                    ihlaller.append(
                        f"R7 TRAIN TANIMSIZ YOL ÜRETİYOR: {tanimsiz} — Train bildirimi bu hedefi "
                        "gönderiyor ama istemci sözlüğünde yok; dokunuş hiçbir yere gitmez."
                    )
                else:
                    notlar.append(f"R7: Train üreticisinin {len(train_yollari)} yolu tanınıyor: {sorted(train_yollari)}")

    # ══ HÜKÜM ══════════════════════════════════════════════════════════════
    if ihlaller:
        print(f"🔴 DEEP-LINK SAHİPLİĞİ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}\n")
        for n in notlar:
            print(f"   · {n}")
        return 1

    print("✅ DEEP-LINK ŞEMA SAHİPLİĞİ TEMİZ")
    print(f"   · Info.plist'te {len(semalar)} şema; sahiplenilen: `{sahiplenilen}`")
    print(f"   · söz dağarcığı PushDeepLinkHost ile EŞİT ({len(push_yollari)} yol)")
    print(f"   · bağlama: {bagli_dosya} · kancalar {sorted(bulunan_kancalar)}")
    for n in notlar:
        print(f"   · {n}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
