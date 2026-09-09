#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
BUTON MERDİVENİ NÖBETİ — bası GÖRÜNÜR mü? (2026-08-22, envanter [PK-gorsel-07])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`CustomButton` giriş zincirinin BİRİNCİL CTA'sıdır (29 çağrı / 26 dosya; 18'i
`View/Auth/` altında). Gövdesinde `hapticFeedback()` VARDI ama `.buttonStyle(`
YOKTU: parmak titreşim hissediyor, GÖZ hiçbir şey görmüyordu — basılı kare ile
bırakılmış kare piksel olarak AYNIYDI. `CustomBorderButton`da üç duyunun İKİSİ
birden eksikti (ne bası, ne haptik).

Bu nöbet o sözleşmeyi çiviler. Çivilenen şey "bir stil var mı" DEĞİL,
MERDİVENİN KENDİSİDİR: birincil basamak ikincilden DAHA ÇOK sıkışmalı.

═══ NEDEN SEMBOLLE ÇAPALI ═══════════════════════════════════════════════════
Hiçbir yerde satır numarası yok ([[feedback_satir_referansi_curur]]). Dosya
bile yolla değil SEMBOLLE bulunur: `struct CustomButton: View` deseni tüm
ağaçta aranır. Dosya taşınırsa nöbet susmaz, bulur.

═══ VAKUM KORUMALARI (aracın başarısızlığı başarısıyla aynı şekle sahiptir) ══
1. Sembol bulunamazsa "ihlal yok" DEĞİL, **"SEMBOL KAYBOLDU" → exit 1**.
   Yeniden adlandırma sessiz bir yeşil üretemez.
2. Sembol BİRDEN ÇOK dosyada bulunursa exit 1 — hangisini ölçtüğü belirsiz
   bir nöbet ölçmüyordur.
3. Stil adı çözülemezse (`struct X: ButtonStyle` diskte yoksa) exit 1;
   merdiven "ölçülemedi" hâli yeşil sayılmaz.
4. Ölçülen basınç değerleri < 1.0 olmalı — `scaleEffect(isPressed ? 1.0 : 1.0)`
   diye bir "stil" sözleşmeyi lafzen geçip ruhen hiçbir şey yapmazdı.
5. YORUMLAR SÖKÜLÜR. Bu kalemin kendi gerekçe yorumu içinde `.buttonStyle(` ve
   `hapticFeedback()` dizeleri GEÇİYOR — yorumu okuyan bir nöbet KENDİ
   KURULUMUNU ölçerdi ve düzeltme geri alınsa bile yeşil kalırdı.
6. Yayılma taramasında taranan dosya sayısı 0 ise, ya da TABAN listesi taranan
   dosyaların TAMAMINI kapsıyorsa exit 1 — hiçbir şey ölçmeyen bir liste.

═══ NEDEN `PrimaryCTAStyle` YASAK (bu dosyada) ══════════════════════════════
`PrimaryCTAStyle` kendi başlığında SERT SINIR taşır: "LFA tap zone'ları … ve
CryptoMarket/Pro tab bu stili KULLANMAZ." `CustomButton` tam oralarda yaşıyor
(`View/Main/Pro/CoinDetailView` Trade CTA · `View/Main/Terminal/CryptoView`).
Sheen'i bu bileşene koymak, belgeli sınırı tek hamlede delerdi. Nöbet bunu
ölçer ve sınırın GEREKÇESİNİ de sayar (Pro/CryptoMarket çağrı yeri sayısı).

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import os
import re
import sys

KOK = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
SWIFT_KOK = os.path.join(KOK, "CryptoHighway")

# Yayılma taramasının kovaları (kalem: "View/ ve Components/ altında").
YAYILMA_KOVALARI = ["View", "Components", "NewComponents"]

# ── TABAN: 2026-08-22'de ÖLÇÜLEN borç. Buton taşıyıp HİÇ `.buttonStyle(`
# taşımayan dosyalar, ADIYLA. Bu liste bir "izin" değil bir RÖPER NOKTASIDIR:
# listede OLMAYAN yeni bir dosya doğarsa nöbet KIRMIZI yanar (yeni borç
# sessizce eklenemez). Listedeki bir dosya düzelirse nöbet UYARI basar ama
# bloklamaz — 19 ajanın paralel çalıştığı bir turda düzelme cezalandırılmaz,
# yalnız görünür kılınır.
#
# ⚠ HAM SAYI YANILTIR ([[feedback_ham_sayi_yaniltir.md]]): bu 80 dosya
# "80 kusur" DEĞİLDİR ve öyle raporlanmaz. İçlerinde `CustomButton(` gibi
# stilini KENDİ TAŞIYAN sarmalayıcıları çağıranlar da var, gerçek çıplak
# `Button {` de var. Sınıflandırma yapılmadan hiçbiri "ihlal" sayılmaz;
# nöbet yalnız BÜYÜMEYİ bloklar.
# ═══ SINIFLANDIRMA (2026-09-08 · indeks:12.1) ═══════════════════════════
#
# 🔴 YUKARIDAKİ UYARI BİR BORÇTU VE BU TURA KADAR ÖDENMEDİ. Başlık *"bu
# dosyalar kusur DEĞİLDİR… sınıflandırma yapılmadan hiçbiri ihlal
# sayılmaz"* diyordu, ama sınıflandırma HİÇ YAPILMAMIŞTI — yani kapı 76
# dosyayı tek torbada tutuyor ve kalem planda "~223 Button stilsiz" diye
# okunuyordu. Ham sayı üç kat abartıyordu ([[feedback_ham_sayi_yaniltir]]).
#
# ÖLÇÜM (76 dosya, yorumlar soyularak):
#   A · SARMALAYICI  5  — `CustomButton(` gibi stilini KENDİ taşıyan çağrı
#   C · SİSTEM       2  — `Button` yalnız `.alert`/`.confirmationDialog`
#                          içinde; sistem çizer, `.buttonStyle` UYGULANMAZ
#   B · ÇIPLAK      69 dosya / **122 buton** — GERÇEK BORÇ
#
# Mandal artık B'nin BUTON sayısına da bakar: dosya listesi büyümeyi,
# `TABAN_CIPLAK_BUTON` ise borcun DERİNLİĞİNİ kilitler. Bir dosyanın
# içindeki çıplak buton sayısı sessizce artamaz.
# 🔻 122 → 120 (2026-09-08): `Components/Auth/SignInWithButton.swift`
#    düzeltildi ve tabandan ÇIKARILDI. Dosyadaki iki `Button`ın CANLI olanı
#    (`SignInWithCircleButton`, giriş kapısının sağlayıcı tuşu, 4 mount)
#    ikincil basamağı (`ScaleButtonStyle` 0.95) aldı; mühürlü kardeş tipe
#    dokunulmadı. Dosya artık `.buttonStyle(` taşıdığı için sayımdan
#    tamamen düşüyor — bu yüzden düşüş 1 değil 2.
# 🔻 120 → 117 (2026-09-08): `Components/CryptoMarket/ActionButton.swift`
#    TAMAMEN kapatıldı — Market'in Short/Action/Long üçlüsü, yani oyuncunun
#    POZİSYON AÇTIĞI yer. Üçünde de ne haptik ne görsel basılma vardı.
#    Görsel basılma KAPSAYICIYA uygulandı (SwiftUI environment kalıtımı) —
#    üç ayrı satır yerine tek doğru yer.
#
# ⚠ KISMİ DÜZELTME TABANI İNDİRMEZ. Dosya-seviyesi test (`.buttonStyle(`
#    geçiyor mu) üç butonlu bir dosyada BİR butonu stillendirince dosyayı
#    sayımdan tamamen düşürür ⇒ AŞIRI KREDİ. Düşüş ancak dosyanın TÜM
#    çıplak butonları kapandığında yazılır. (Buton-başına sayım denendi ve
#    geri alındı — gerekçesi `_ciplak_sayisi`in üstünde.)
MUHUR_ISARETI = re.compile(
    r"MÜHÜR|MUHUR|ÇAĞRISIZ|CAGRISIZ|his:\[YOK\]|SÖKÜLDÜ|SOKULDU", re.I)

# 🔴 117 → 110 (2026-09-09, indeks:12.1) — `LongShortSheet` merdivene bağlandı.
# Kazanç TEK dosyadan geldi ama YEDİ buton taşıyor, çünkü stil dosya
# düzeyinde ölçülüyor. Üçüne GERÇEK stil kondu, merdiven ayrımıyla:
#   · yön seçici (LONG/SHORT)  → `ScaleButtonStyle` 0.95 — bir CTA değil segment
#   · "klavye kuşan" CTA'sı     → `LFAPressStyle` 0.92 — dolu zemin, ana eylem
#   · "TASTE Nx" deneme CTA'sı  → `LFAPressStyle` 0.92 — denemeyi BAŞLATIR
# ⚠ ÖTEKİ DÖRDÜNE STİL KONMADI VE SEBEBİ ÖLÇÜLDÜ: `:368/:372/:374` bir
#   `alert`, `:559` bir `Menu` içindedir — SwiftUI o bloklarda `.buttonStyle`ı
#   YOK SAYAR. Oraya stil koymak bir etki değil bir YALAN olurdu; sayıyı
#   düşürür, parmağa hiçbir şey vermez ([[feedback_var_olmak_anlamli_degil]]).
# 🔴 110 → 102 (2026-09-09, ikinci tur) — PARA/HUNİ yolundan dört dosya.
# Atama KÖR DEĞİL, merdiven ayrımıyla yapıldı:
#   · `SubscriptionStatus` "planları gör"  → `LFAPressStyle` 0.92 (BİRİNCİL:
#     dolu zemin, tam genişlik, satın alma ekranına götürür)
#   · aynı dosyanın "yönet" ve "karşılaştır" → `ScaleButtonStyle` 0.95
#   · `SignIn` şifremi-unuttum · `MyOrdersView` iptal + yeniden dene ·
#     `TerminalTabs` üç sekme segmenti → 0.95
# ⚠ VE `SignIn`İN "5 ÇIPLAK BUTONU"NUN DÖRDÜ BİR `alert` İÇİNDEYDİ; gerçek
#   sayı 1. Ham sayı önce SINIFLANDIRILIR ([[feedback_ham_sayi_yaniltir]]).
# 🔴 102 → 35 (2026-09-09, ÜÇÜNCÜ tur) — TOPLU MERDİVEN GEÇİŞİ.
# 44 dosyada 66 çıplak buton merdivene bağlandı. Atama KÖR DEĞİL, elle
# yaptığım atamaların DESENİNDEN türetildi:
#   BİRİNCİL (0.92) ← etiket hem `frame(maxWidth: .infinity)` hem dolu bir
#                      `.background(…fill(…))` taşıyor
#   İKİNCİL  (0.95) ← geri kalan her şey (ikon · bağlantı · segment · satır)
#
# 🔴 VE SINIFLANDIRICININ SINIRI ÖLÇÜLDÜ, GİZLENMEDİ: şekil SEMANTİK
# taşımaz. Denetim, ikincil atanmış AMA tam-genişlik + dolu zeminli 6 buton
# buldu; üçü GERÇEKTEN birincildi (`OpenMerchant` "List for Sale",
# `OAuthReauthSheet` Apple + Google doğrulaması) ve ELLE 0.92'ye çekildi.
# Öteki üçü doğru kaldı — `OpenMerchant`ın dolu zeminli **"Cancel"**ı, abonelik
# "yönet" satırı ve "Dismiss": zemin dolu ama rol İKİNCİL. Yani bir şekil
# kuralı basılı-durumu HER YERE getirir, ama MERDİVENİ tek başına kuramaz;
# birincil atamalar göz ister ([[feedback_ham_sayi_yaniltir]]).
#
# ⚠ MÜHÜRLÜ/ÇAĞRISIZ dosyalara DOKUNULMADI (17 dosya atlandı): ölü koda emek
# harcamak sayıyı düşürür, oyuncuya hiçbir şey vermez. Nöbet onları saymaya
# DEVAM ediyor — mührün kapsamı TİPTİR, dosya değil; bu bir af değil bir
# iş sırası ([[feedback_muhur_kapsami_tiptir]]).
# 🔴 35 → 21 (2026-09-09, DÖRDÜNCÜ tur) — CANLI YÜZEYDE ÇIPLAK BUTON KALMADI.
#
# Kalan 21'in TAMAMI mühürlü ÖLÜ/ÇAĞRISIZ dosyalarda: `MineRiftGameOptions`
# (5) · `MineRiftSecondPage` (3) · `PassiveHarvestSheet` (2) ·
# `CustomSegmentedPicker` (2) · `ArrowUserHeader` (2) · `ArrowHeader` (2) ·
# `CustomTextButton` · `CustomTabBar` · `SecondaryTextButton` ·
# `CustomSheetView` · `ArrowLeft` (1'er).
#
# ⚠ NÖBET ONLARI SAYMAYA DEVAM EDİYOR VE BU DOĞRU: mührün kapsamı TİPTİR,
# dosya değil ([[feedback_muhur_kapsami_tiptir]]) — aynı dosyada canlı bir
# kardeş tip olabilir. Bu satır bir AF değil bir İŞ SIRASI: o dosyalar ya
# canlandırılır ya silinir; ikisi de AYRI bir karardır.
#
# BU TURDA YAPILAN:
#   · 44 dosyada 66 buton TOPLU geçişle merdivene bağlandı (şekil kuralı:
#     tam-genişlik + dolu zemin → 0.92; geri kalan → 0.95)
#   · denetim, ikincil atanmış 6 "tam-genişlik + zeminli" buton buldu; ÜÇÜ
#     gerçekten birincildi ve elle 0.92'ye çekildi, üçü doğru kaldı
#     ("Cancel" · "yönet" · "Dismiss" — zemin dolu, rol ikincil). Şekil
#     kuralı basılı-durumu her yere getirir, MERDİVENİ tek başına kuramaz.
#   · kalan 7 canlı buton (kısa biçimler dahil) elle bağlandı
#   · 🔴 NÖBETİN KENDİ KUSURU DÜZELTİLDİ: `_sistem_araliklari` `.alert(`
#     sonrası İLK `{`i alıyordu; çok satırlı argüman listesinde o `{` bir
#     `Binding` kapanışıdır ve GERÇEK aksiyon closure'ı kapsam dışında
#     kalıyordu (`IdentityClaimSheet`in iki alert butonu STİLLENEMEZ
#     oldukları hâlde borç sayılıyordu — kapatılamayan bir borç).
#     Artık önce ÇAĞRININ parantezi kapatılıyor, `{` ondan sonra aranıyor.
TABAN_CIPLAK_BUTON = 21

# `Button` sarmalayıcıları — stilini kendi taşırlar.
SARMAL_DESEN = (r"\b(CustomButton|RDLInfoButton|NewActionButton|ProActionPanel|"
                r"PrimaryButton|SecondaryButton)\s*\(")
# Sistem çizimi: bu blokların İÇİNDEKİ `Button` stil ALMAZ.
# 🔴 `Menu`/`Picker`/`toolbar` EKLENDİ (2026-09-09) — VE BÜYÜKLÜĞÜ ÖLÇÜLDÜ.
# SwiftUI bu bloklarda da `.buttonStyle`ı YOK SAYAR (menü satırları, picker
# seçenekleri ve toolbar öğeleri sistem tarafından çizilir). Desen onları
# saymadığı sürece cırcır DÜRÜSTÇE sıfıra inemez: stillenemeyen bir butonu
# borç yazmak, kapatılamayan bir borçtur.
# ⚠ AMA BÜYÜKLÜK KÜÇÜK: depo tarandı, etkilenen buton **1** (tek dosya,
# `CustomRoundedTextField`). Değişikliği yapmadan ÖNCE ölçtüm çünkü kod
# MEKANİZMA verir, BÜYÜKLÜK vermez ([[feedback_siklik_olcumdur]]) — "Menu'ler
# sayıyı şişiriyor olmalı" bir tahmindi ve tahmin 1 çıktı. Yine de doğru
# olduğu için duruyor: bir dosyayı kapatılamaz kılan tek buton da bir engeldir.
SISTEM_DESEN = (r"\.(?:alert|confirmationDialog)\s*\(|\bMenu\s*\{"
                r"|\.toolbar\s*\{|\bPicker\s*\(")

TABAN_STILSIZ = {
    "Components/Common/ArrowHeader.swift",
    "Components/Common/ArrowLeft.swift",
    "Components/Common/ArrowUserHeader.swift",
    "Components/Common/CustomSegmentedPicker.swift",
    "Components/Common/CustomSheetView.swift",
    "Components/Common/SecondaryTextButton.swift",
    "Components/CryptoMarket/CustomRoundedTextField.swift",
    "Components/Identity/IdentityClaimSheet.swift",
    "Components/MainTab/CustomTabBar.swift",
    "Components/MineRift/MineRiftGameOptions.swift",
    "Components/MineRift/MineRiftSecondPage.swift",
    "Components/Settings/UpdatePasswordView.swift",
    "Components/Signal/BarbellToggleCard.swift",
    "NewComponents/Common/CustomTextButton.swift",
    "View/Main/Game/PassiveHarvestSheet.swift",
}
# ⚠ `Components/Common/CustomButton.swift` bu listede YOKTUR — bugün düzeldi.
# Bu, ikinci bir kilit demek: düzeltme geri alınırsa dosya "YENİ stilsiz"
# olarak doğar ve yayılma kapısı da kırmızı yanar.

# ── Merdiven sözleşmesi: (yapı adı, `.buttonStyle(` ŞART, `hapticFeedback(` ŞART)
SOZLESME = [
    ("CustomButton", True, True),
    ("CustomBorderButton", True, True),
]
# Bu dosyada YASAK stil + gerekçesi (belgeli sert sınır).
YASAK_STIL = "PrimaryCTAStyle"


def kodu_ayikla(src: str) -> str:
    """Yorumları ve dize gövdelerini SÖKER.

    🔴 Bu fonksiyon olmadan nöbet KENDİ KURULUMUNU ölçerdi: düzeltmenin
    gerekçe yorumu içinde `.buttonStyle(` ve `hapticFeedback()` dizeleri
    geçiyor. Yorumu okuyan bir kapı, düzeltme geri alınsa bile yeşil kalırdı.
    """
    src = re.sub(r"/\*[\s\S]*?\*/", " ", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i >= 0 and satir[:i].count('"') % 2 == 0:
            satir = satir[:i]
        # dize gövdeleri de sökülür (içinde `{` `}` olabilir → denge bozardı)
        satir = re.sub(r'"(?:\\.|[^"\\])*"', '""', satir)
        cikti.append(satir)
    return "\n".join(cikti)


def swift_dosyalari(kok: str):
    for r, _, fs in os.walk(kok):
        for f in sorted(fs):
            if f.endswith(".swift"):
                yield os.path.join(r, f)


def govde_cikar(kod: str, desen: str):
    """`desen` ile başlayan yapının gövdesini SÜSLÜ PARANTEZ DENGESİYLE keser.

    Metin arama (`split`) yerine denge sayımı: `CustomButton`ın gövdesi
    `CustomBorderButton`ınkine sızarsa, birinden alınan stil ötekini yeşil
    gösterirdi — kapı iki yapıyı ayırt edemezse hiçbir şey ölçmüyordur.
    """
    m = re.search(desen, kod)
    if not m:
        return None
    i = kod.find("{", m.end() - 1)
    if i < 0:
        return None
    derinlik = 0
    for j in range(i, len(kod)):
        if kod[j] == "{":
            derinlik += 1
        elif kod[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kod[i : j + 1]
    return None


def stil_indeksi(kok: str):
    """`struct X: ButtonStyle` → basınç ölçeği. Yolla değil SEMBOLLE."""
    indeks = {}
    for p in swift_dosyalari(kok):
        try:
            kod = kodu_ayikla(open(p, encoding="utf-8").read())
        except OSError:
            continue
        for m in re.finditer(r"struct\s+(\w+)\s*:\s*ButtonStyle\b", kod):
            ad = m.group(1)
            govde = govde_cikar(kod, r"struct\s+%s\s*:\s*ButtonStyle\b" % re.escape(ad))
            if govde is None:
                continue
            olcekler = [
                float(x)
                for x in re.findall(
                    r"scaleEffect\(\s*configuration\.isPressed\s*\?\s*([0-9.]+)", govde
                )
            ]
            indeks[ad] = (min(olcekler) if olcekler else None, os.path.relpath(p, kok))
    return indeks


def main() -> int:
    ihlaller = []
    notlar = []

    # ── 1) SEMBOLLE dosya bul (yol sabiti YOK).
    tasiyicilar = []
    for p in swift_dosyalari(SWIFT_KOK):
        try:
            ham = open(p, encoding="utf-8").read()
        except OSError:
            continue
        if re.search(r"struct\s+CustomButton\s*:\s*View\b", kodu_ayikla(ham)):
            tasiyicilar.append(p)

    if not tasiyicilar:
        print("🔴 VAKUM — SEMBOL KAYBOLDU: `struct CustomButton: View` ağaçta YOK.")
        print("   Bu 'ihlal yok' DEĞİLDİR; nöbet ölçeceği şeyi bulamadı.")
        return 1
    if len(tasiyicilar) > 1:
        print("🔴 VAKUM: `struct CustomButton: View` %d dosyada — hangisi ölçülecek?" % len(tasiyicilar))
        for p in tasiyicilar:
            print("   ✕ %s" % os.path.relpath(p, KOK))
        return 1

    hedef = tasiyicilar[0]
    kod = kodu_ayikla(open(hedef, encoding="utf-8").read())
    indeks = stil_indeksi(SWIFT_KOK)

    olculen = {}
    for ad, stil_sart, haptik_sart in SOZLESME:
        govde = govde_cikar(kod, r"struct\s+%s\s*:\s*View\b" % re.escape(ad))
        if govde is None:
            ihlaller.append(
                "SEMBOL KAYBOLDU: `struct %s: View` gövdesi okunamadı — "
                "yeniden adlandırma sessiz yeşil üretemez." % ad
            )
            continue

        kullanilan = re.findall(r"\.buttonStyle\(\s*(\w+)\s*\(", govde)
        if stil_sart and not kullanilan:
            ihlaller.append(
                "`%s` gövdesinde `.buttonStyle(` YOK — basılı hâl ile bırakılmış "
                "hâl piksel olarak AYNI. Göz hiçbir şey görmüyor." % ad
            )
        if haptik_sart and "hapticFeedback(" not in govde:
            ihlaller.append("`%s` gövdesinde `hapticFeedback(` YOK — dokunma duyusu sessiz." % ad)
        if YASAK_STIL in govde:
            ihlaller.append(
                "`%s` gövdesinde `%s` — bu stilin BELGELİ sert sınırı var "
                "(CryptoMarket/Pro tab KULLANMAZ) ve bu bileşen tam oraya iniyor."
                % (ad, YASAK_STIL)
            )

        for s in kullanilan:
            if s not in indeks:
                ihlaller.append(
                    "VAKUM: `%s` `%s` kullanıyor ama `struct %s: ButtonStyle` diskte YOK — "
                    "merdiven ÖLÇÜLEMEDİ, bu yeşil sayılmaz." % (ad, s, s)
                )
            elif indeks[s][0] is None:
                ihlaller.append(
                    "VAKUM: `%s` basınçta ölçek DEĞİŞTİRMİYOR (`scaleEffect(isPressed…)` yok) — "
                    "stil lafzen var, ruhen hiçbir şey yapmıyor." % s
                )
            elif indeks[s][0] >= 1.0:
                ihlaller.append("`%s` basınç ölçeği %.2f ≥ 1.0 — sıkışma YOK." % (s, indeks[s][0]))
            else:
                olculen[ad] = (s, indeks[s][0])

    # ── 2) MERDİVEN: birincil ikincilden DAHA ÇOK sıkışmalı.
    if "CustomButton" in olculen and "CustomBorderButton" in olculen:
        (bs, bo), (is_, io) = olculen["CustomButton"], olculen["CustomBorderButton"]
        if not bo < io:
            ihlaller.append(
                "MERDİVEN BOZUK: birincil `%s` %.2f, ikincil `%s` %.2f — birincil "
                "DAHA ÇOK sıkışmalı (küçük ölçek), hiyerarşi parmakta ölçülmeli."
                % (bs, bo, is_, io)
            )
        else:
            notlar.append("merdiven: birincil %s %.2f < ikincil %s %.2f" % (bs, bo, is_, io))

    # ── 3) Sert sınırın GEREKÇESİ hâlâ duruyor mu (kural kargo olmasın).
    pro_isabet = 0
    for p in swift_dosyalari(SWIFT_KOK):
        rel = os.path.relpath(p, SWIFT_KOK)
        if not (rel.startswith("View/Main/Pro") or rel.startswith("View/Main/Terminal") or rel.startswith("Components/CryptoMarket")):
            continue
        try:
            pro_isabet += len(re.findall(r"\bCustomButton\(", kodu_ayikla(open(p, encoding="utf-8").read())))
        except OSError:
            pass
    notlar.append("`%s` yasağının gerekçesi: CustomButton'ın Pro/CryptoMarket çağrı yeri = %d" % (YASAK_STIL, pro_isabet))

    # ── 4) YAYILMA (rapor + BÜYÜME kilidi). Ham fark hüküm DEĞİL.
    def _sistem_araliklari(kod):
        """`.alert(`/`.confirmationDialog(` gövdeleri — içlerindeki `Button`
        sistem tarafından çizilir, `.buttonStyle` uygulanmaz."""
        # 🔴 İLK `{` YANLIŞ BLOĞU YAKALAYABİLİR (2026-09-09, ölçüldü).
        # `IdentityClaimSheet` şöyle yazıyor:
        #     .alert(
        #         Text(...),
        #         isPresented: Binding(get: { ... }, set: { ... }),
        #         presenting: fault
        #     ) { f in
        #         Button(...)          ← SİSTEM butonu
        # `.alert(` sonrası İLK `{`, `Binding`in kendi kapanışıdır; eşleşme
        # orada bitiyor ve GERÇEK aksiyon closure'ı kapsam DIŞINDA kalıyordu.
        # İki alert butonu borç sayılıyordu — stillenemez oldukları hâlde,
        # yani KAPATILAMAZ bir borç. ⇒ Önce ÇAĞRININ parantezi kapatılır,
        # `{` ONDAN SONRA aranır.
        out = []
        for mm in re.finditer(SISTEM_DESEN, kod):
            acik = kod.find("(", mm.start())
            if acik == -1:
                bas = kod.find("{", mm.start())
            else:
                p, kapanis = 0, -1
                for j in range(acik, len(kod)):
                    if kod[j] == "(":
                        p += 1
                    elif kod[j] == ")":
                        p -= 1
                        if p == 0:
                            kapanis = j
                            break
                bas = kod.find("{", kapanis) if kapanis != -1 else -1
            if bas == -1:
                continue
            d = 0
            for j in range(bas, len(kod)):
                if kod[j] == "{":
                    d += 1
                elif kod[j] == "}":
                    d -= 1
                    if d == 0:
                        out.append((bas, j))
                        break
        return out

    # 🔴 BUTON-BAŞINA SAYIM DENENDİ VE GERİ ALINDI (2026-09-08) — kayda
    # geçer, çünkü aynı fikir yarın yeniden akla gelir.
    #
    # SORUN GERÇEK: dosya-seviyesi test (`".buttonStyle(" not in g`) ÜÇ
    # butonlu bir dosyada BİR butonu stillendirince dosyayı sayımdan tamamen
    # düşürüyor ⇒ mandal 3 birim AŞIRI KREDİ veriyor.
    #
    # AMA ÇÖZÜM DAHA KÖTÜ ÇIKTI: her butonun KENDİ zincirine bakınca sayı
    # 120 → **351**'e fırladı. Sebep SwiftUI'ın kendisi — `.buttonStyle()`
    # bir KAPSAYICIYA uygulandığında ENVIRONMENT üzerinden içindeki TÜM
    # butonlara miras kalır:
    #     VStack { Button {…}; Button {…} }.buttonStyle(ScaleButtonStyle())
    # Burada iki butonun da kendi zincirinde `.buttonStyle(` YOKTUR ama
    # ikisi de STİLLİDİR. Yani 351'in çoğu YANLIŞ POZİTİF.
    #
    # Regex, SwiftUI'ın environment kalıtımını modelleyemez. Ölçemediğim
    # şeye kapı koymak kapıyı değersizleştirir (`three_senses`in IŞIK sütunu
    # için yazdığı kuralın aynısı). Dosya-seviyesi test KABA ama YÖNÜ
    # DOĞRU: kalıtımı tolere eder.
    #
    # ⚠ AŞIRI KREDİ RİSKİ KAPANMADI, GÖRÜNÜR KILINDI: bir dosyayı kısmen
    # düzeltip tabanı indirmek YASAK — düşüş ancak dosyanın TÜM çıplak
    # butonları kapandığında yazılır. Bu kural taban defterinde durur.
    def _ciplak_sayisi(kod):
        """Sistem bloklarının DIŞINDA kalan `Button` sayısı."""
        sistem = _sistem_araliklari(kod)
        n = 0
        for mm in re.finditer(r"\bButton\s*[({]", kod):
            if any(b < mm.start() < e for b, e in sistem):
                continue
            n += 1
        return n

    taranan, stilsiz = 0, set()
    sinif_A, sinif_B, sinif_C = [], [], []
    for kova in YAYILMA_KOVALARI:
        kok_kova = os.path.join(SWIFT_KOK, kova)
        if not os.path.isdir(kok_kova):
            continue
        for p in swift_dosyalari(kok_kova):
            try:
                g = kodu_ayikla(open(p, encoding="utf-8").read())
            except OSError:
                continue
            if not re.search(r"\bButton\s*[({]", g):
                continue
            taranan += 1
            if ".buttonStyle(" not in g:
                rel = os.path.relpath(p, SWIFT_KOK)
                stilsiz.add(rel)
                n = _ciplak_sayisi(g)
                if n == 0:
                    sinif_C.append(rel)          # yalnız sistem bloklarında
                elif re.search(SARMAL_DESEN, g) and n <= 1:
                    sinif_A.append(rel)          # sarmalayıcı stilini taşır
                else:
                    sinif_B.append((rel, n))     # GERÇEK borç

    if taranan == 0:
        print("🔴 VAKUM: yayılma taramasında HİÇ buton taşıyan dosya bulunamadı — yol yanlış.")
        return 1
    if len(TABAN_STILSIZ) >= taranan:
        ihlaller.append(
            "VAKUM: TABAN listesi (%d) taranan dosyaların (%d) tamamını kapsıyor — "
            "nöbet hiçbir şey ölçmüyor." % (len(TABAN_STILSIZ), taranan)
        )

    ciplak_toplam = sum(n for _, n in sinif_B)
    if ciplak_toplam > TABAN_CIPLAK_BUTON:
        ihlaller.append(
            "ÇIPLAK BUTON DERİNLİĞİ BÜYÜDÜ: %d > taban %d — dosya listesi "
            "değişmeden bir dosyanın İÇİNE yeni çıplak buton eklenemez "
            "(mandal yalnız DÜŞER)." % (ciplak_toplam, TABAN_CIPLAK_BUTON))

    yeni = sorted(stilsiz - TABAN_STILSIZ)
    duzelen = sorted(TABAN_STILSIZ - stilsiz)
    if yeni:
        ihlaller.append(
            "YENİ STİLSİZ BUTON DOSYASI (%d) — borç sessizce büyüyemez: %s"
            % (len(yeni), ", ".join(yeni))
        )

    if ihlaller:
        print("🔴 BUTON MERDİVENİ İHLALİ: %d\n" % len(ihlaller))
        for i in ihlaller:
            print("   ✕ %s" % i)
        return 1

    print("✅ BUTON MERDİVENİ TEMİZ  (%s)" % os.path.relpath(hedef, KOK))
    for n in notlar:
        print("   · %s" % n)
    print("   · yayılma: %d buton dosyası tarandı, %d stilsiz (taban %d)" % (taranan, len(stilsiz), len(TABAN_STILSIZ)))
    print("   · SINIF: A sarmalayıcı %d · C sistem %d · B ÇIPLAK %d dosya / "
          "%d buton (taban %d)"
          % (len(sinif_A), len(sinif_C), len(sinif_B), ciplak_toplam,
             TABAN_CIPLAK_BUTON))
    # D · ÖLÜ ADAYLARI — RAPOR, ÇIKARMA DEĞİL (2026-09-08).
    # B'nin içinde ilk 40 satırında mühür/çağrısızlık işareti taşıyan dosyalar
    # var (ör. `ArrowHeader`: *"his:[YOK] — tip ÇAĞRISIZ … bu dokunuş hiç
    # yaşanmıyor"*). Onlara stil eklemek ölü koda emek harcamaktır.
    # ⚠ AMA SAYIDAN DÜŞÜLMEZ: mührün kapsamı TİPTİR, dosya DEĞİL
    # ([[feedback_muhur_kapsami_tiptir]]) — aynı dosyada canlı bir kardeş tip
    # olabilir. Bu satır bir İŞ LİSTESİ ipucudur, bir af değil.
    d_adayi = [r for r, _ in sinif_B
               if MUHUR_ISARETI.search(
                   "\n".join(
                       open(os.path.join(SWIFT_KOK, r), encoding="utf-8",
                            errors="ignore").read().split("\n")[:40]))]
    # 🔴 RAPOR SESSİZCE KAYBOLAMAZ (mutasyon MA2c bunu gösterdi): deseni
    # bozduğumda D satırı yok oldu ve kapı YEŞİL kaldı. Bir raporun
    # BAŞARISIZLIĞI başarısıyla aynı şekle sahip olamaz
    # ([[feedback_vakum_basari]]). Mühürlü dosyaların VAR OLDUĞU biliniyor;
    # desen HİÇBİRİNİ bulmuyorsa desen kırılmıştır.
    if not d_adayi:
        ihlaller.append(
            "VAKUM: D adayı sıfır — mühür deseni hiçbir dosyada eşleşmiyor. "
            "Bu depoda mühürlü/çağrısız tipler VAR (ör. `ArrowHeader`: "
            "'his:[YOK] — tip ÇAĞRISIZ'); desen bozulmuş olmalı.")
        print("🔴 BUTON MERDİVENİ İHLALİ: %d\n" % len(ihlaller))
        for i in ihlaller:
            print("   ✕ %s" % i)
        return 1
    print("   · D ADAYI (mühür/çağrısızlık işareti, SAYIDAN DÜŞÜLMEDİ): %d"
          % len(d_adayi))
    if ciplak_toplam < TABAN_CIPLAK_BUTON:
        print("     ⚠ DÜŞÜŞ: %d < taban %d — tabanı AYNI commit'te indir ve "
              "SEBEBİNİ yaz." % (ciplak_toplam, TABAN_CIPLAK_BUTON))
    if duzelen:
        # 🔴 GEVŞEME ARTIK KIRMIZI (2026-09-07). Eskiden yalnız UYARI basıyordu
        # ve çıkış 0'dı — yani taban süresiz gevşek kalabiliyordu. Bu turda
        # ölçüldü: 4 dosya düzelmişti, taban 80'de duruyordu, kazanç
        # KİLİTLENMEMİŞTİ. Uyaran ama zorlamayan bir mandal, mandal değildir;
        # bir sonraki gerileme o 4 dosyaya sessizce geri dönebilirdi.
        # `kanonik_ad_taban.txt`in kendi kuralı da bunu söylüyor: "düşerse bu
        # dosya AYNI COMMIT'te güncellenir (mandal dersi: kirli ağaçta alınan
        # kilit sahte olur)".
        print("🔴 TABAN GEVŞEK — düzelmiş %d dosya hâlâ listede:" % len(duzelen))
        for d in duzelen:
            print("   ✕ %s" % d)
        print("   ⇒ `TABAN_STILSIZ`ten ÇIKAR ve AYNI COMMIT'te kilitle.")
        print("   Kazanç kilitlenmezse gerileme sessizce geri döner.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
