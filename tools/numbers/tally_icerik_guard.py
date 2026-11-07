#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""THE TALLY / ÇETELE — içerik nöbeti (2026-09-10 · indeks 21.6 · toplama-hatti).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
Bu hattın varoluş sebebi tek cümle: **İÇERİK KAZANIMLA GELİR** ve **KANALI
OLMAYAN İÇERİK ÜRETİLMEZ.** Çetele, koleksiyon eylemlerinin (zincir · yaldız
· kazanılmış relik · tamamlanmış hat) tek bir kalıcı sayım hattını beslediği,
sekiz düğümlü, GERİ SAYIMSIZ ve son düğümü hep açık bir hattır; her düğüm bir
kozmetik NİŞAN öder, para değil. Bu yüzeyin bozulma biçimleri ekranda bağırmaz
— hepsi sessizdir ve hepsi "iyi niyetli bir satır" ile gelir:

  · biri "çabuk açılsın" diye bir düğümü Gold sayacına bağlar,
  · biri ilk düğümü 50'ye çeker ve yeni oyuncu ilk gün hiçbir şeye ulaşamaz,
  · biri nişanı Item satırı yapar; ensureTradePairForItem ona GOLD çifti açar,
    nişan Terminal'de alınır olur ve sınır sessizce çöker,
  · biri kilitli düğüme de altın verir ve kanıt ile hedef aynı dile düşer,
  · biri "son 3 gün" yazar — kazanılmış hak süreli baskıya döner,
  · biri kasa yokken şeridi monte eder; oyuncu ulaştığı düğümde hiçliğe varır,
  · biri sayımı cihazda türetir ve UserDefaults'a yazar — kasa sahte olur.

Denetlediği yüzey:
  ContentPacks/toplama-hatti/toplama-hatti-icerik.json   (tek gerçek kaynak)
  CryptoHighway/Localization/{en,tr}.lproj/Tally.strings
  CryptoHighway/Components/Tally/TallyMetin.swift · TallyCekirdegi.swift · TallySeridi.swift
  tools/toplama-hatti/tally_cekirdek_sinav.swift          (ÇALIŞAN sınav)
  CryptoHighway/ViewModel/AchievementsViewModel.swift     (22 sayaç — salt okunur)
  ~/.claude/plans/piksel/yuzeyler.json                    (mühür ↔ harita)
  sunucu deposu (kanal kanıtları — salt okunur)

═══ ON SEKİZ YASA ═══════════════════════════════════════════════════════════
 Y0  VAKUM       dosyalar var, JSON okunur, ≥8 düğüm, tablolar taban üstü,
                 sunucu deposu BULUNDU, swiftc VAR. "Ölçemedim" yeşil olamaz.
 Y1  KANAL       her aile `_kanal_kumesi`nden bir kanal taşır; her nişan
                 `dugum` kanalını; her kanal kanıtı (dosya + sembol + ROL)
                 sunucuda yorumsuz gövdede bulunur. Şerit kanal cümlesini
                 GÖREN oyuncuya (`kaynakBlogu`) ve VoiceOver'a (`sesliCumle`)
                 AYRI AYRI çizer — set-merdiveni M2 dersi.
 Y2  ALTIN       KAZANILAN ≠ SATIN ALINAN: her nişan `kazanilan` + `brandGold`;
                 hiçbir aile satın alınabilir değil ve yalnız izinli sunucu
                 alanlarını okur; şeritte `brandGold` YALNIZ ulaşılmış
                 dallarda (`dugumIsareti` · `bekleyenBlogu` · `bekleyenKarti`
                 · `dolapKarosu` · `kutlamaYuku`); `kilitliEtiket` ve `kaynakBlogu` altınsız.
 Y3  ULAŞILIR    eşikler kesin artan; 1. düğüm ≤ chain:1 (İLK GÜN); 2. ≤
                 chain:1+chain:10; 3. ≤ +yaldız; son ≤ kaynak tavanı; zincir
                 eşikleri AchievementsViewModel'in canlı eşikleriyle BİREBİR;
                 ÇALIŞAN SINAV (xcrun swiftc) yeşil.
 Y4  ÖLÜ VARIŞ   `durum` PARK ise `yuzey` null, şerit MÜHÜRLÜ, dış çağıran 0,
                 harita ULASILAMAZ — dördü birden; kasa (`src/features/tally`)
                 inmişse PARK-SUNUCU BAYATTIR (kırmızı); kasa yokken CANLI
                 yazılamaz. Çift yönlü.
 Y5  ACELE YOK   geri sayım / son şans / süre dili (EN+TR) SIFIR.
 Y6  YUMUŞATMA   sakinleştirme dili ("endişelenme / no rush / take your time")
                 SIFIR — zorluk bir bedel değil bir MÜLKİYET KANITIDIR.
 Y7  HAREKET     `ÖLÇÜM BORCU` literali dururken şeritte animasyon sembolü
                 YOK; ham `withAnimation(` her Tally dosyasında YASAK;
                 `repeatForever` ⇒ `onDisappear`; TimelineView/Canvas/blur/
                 Timer yok.
 Y8  LFA DONUK   Tally dosyaları LFA mekaniği okumaz ve JEST kurmaz;
                 çekirdek SwiftUI import etmez.
 Y9  PARİTE      EN ≡ TR anahtar kümesi; [K] anahtarlar (`tally.mantra` ·
                 `tally.sigil.*.name`) iki dilde AYNI; `.desc` ve `.lore`
                 (KARAR 132 e, X39) TR'de ÇEVRİLMİŞ (EN kopyası değil);
                 `TallyMetin.enYedek` ≡ EN.
 Y10 ERİŞİM      DRAW düğmesi native `Button` + `minHeight: 44` +
                 `contentShape` + label + hint; `normalize(44)` YASAK.
                 HAT (KARAR 87, Blok 132 — önce özet, ayrıntı istenince):
                 hat `children: .contain` kabıdır (`.ignore` değil); İLK öğesi
                 özet cümlesidir (`sesliCumle`, düğümlerden ÖNCE); sekiz düğüm
                 kendi etiketiyle (`dugumSesi`) ayrı odaktır; alttaki "düğüm
                 N / 8" satırı özetin tekrarı olduğu için VoiceOver'dan gizli.
 Y11 KASA        çekirdek ve şerit ham alan (`longestChainCount` · `gildedAt`
                 · `acquisition` · `userItems`) ve cihaz deposu (`UserDefaults`
                 · `@AppStorage`) okumaz; `TallyDefteri` + `tutarliMi` var;
                 dedupe ön eki `tally:` — `season:` boru hattı KULLANILMAZ.
 Y12 KOZMETİK    her nişan `odul_turu=kozmetik`, `item_satiri=false`; nişan
                 metinlerinde para/ödül sözlüğü (gold · p1x · elmas · gem ·
                 scroll) YOK.
 Y13 22 SAYAÇ    JSON sınıflandırması AchievementsViewModel'deki id kümesiyle
                 BİREBİR; her karar {BAGLI, SARTLI, BAGLANMAZ} + gerekçe;
                 para hareketli sayaçlar (wealth-gold-1k · collector-100 ·
                 forge-*) BAGLANMAZ; BAGLI/SARTLI'nın ailesi var.
 Y14 AYNA        Swift çekirdek tabloları ≡ JSON (düğümler · zincir
                 basamakları · aile vuruşları/havuzları · glifler · 22 sayaç);
                 kazanılan rengi ÇEKİRDEKTE YOK (import edemez → ham kopya olurdu),
                 şerit `Color.brandGoldHex` der; kasa
                 inmişse sunucu tablosu ≡ JSON (silahlı).
 Y15 AD          oyuncuya görünen metinde `crest` (Orders amblemi) · `notch`
                 (TrueMind arkı) · `ladder` (tier hattı) · `seal` (THE EARNED
                 SEAL) · `vow/oath` GEÇMEZ — tek ada iki mekanik yasak (T18).
 Y16 KUTLAMA     çekim töreni kanonik host'a gider (`AchievementUnlockPayload`
                 + `isMilestone`); Tally dosyalarında izole ses/haptik YOK.
 Y17 ÖZET        (KARAR 87 e, Blok 143) VoiceOver özeti yalnız karar bilgisi:
                 çetele · sonraki düğüm · bekleyen nişan (≤ 3 sayı); "düğüm
                 N / 8" ve kanal cümlesi özette YOK; kanal cümlesi özetin
                 `accessibilityHint`i (`tally.channel`); 0 nişanda yan cümle
                 kurulmaz; nişan tekil/çoğul `Tally.stringsdict`ten
                 (`TallyMetin.cogul`, EN "1 sigil" · "2 sigils"); yeni TR
                 satırları `tally_onaysiz_tr.txt` defterinde (KARAR 81).
                 Y17b (X39 · Onay 240): `tally.sigil.*.lore` TR baytı
                 `tally_onay240.txt` sha256[:12]'sine eşit; her lore ya mühürde
                 ya onaysız defterde; ikisinde birden değil; mühür ≥ 8.

═══ YORUM AYIKLANIR ════════════════════════════════════════════════════════
Her kod araması yorumsuz gövdede yapılır (tools/ortak/kaynak.py): kusuru
ANLATAN yorum kusurun metnini alıntılar. Bu dosyanın kendi başlığı da o
alıntıları taşır.

═══ KOMUTLAR ═══════════════════════════════════════════════════════════════
  python3 tools/numbers/tally_icerik_guard.py
  python3 tools/numbers/tally_icerik_guard.py --kok DIZIN --yuzeyler DOSYA   # gölge ağaç
  CHW_SERVER=<sunucu kökü> python3 tools/numbers/tally_icerik_guard.py
Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import json
import os
import hashlib
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari, yorumsuz  # noqa: E402
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]

ICERIK = "ContentPacks/toplama-hatti/toplama-hatti-icerik.json"
EN = "CryptoHighway/Localization/en.lproj/Tally.strings"
TR = "CryptoHighway/Localization/tr.lproj/Tally.strings"
METIN = "CryptoHighway/Components/Tally/TallyMetin.swift"
CEKIRDEK = "CryptoHighway/Components/Tally/TallyCekirdegi.swift"
SERIT = "CryptoHighway/Components/Tally/TallySeridi.swift"
SINAV = "tools/toplama-hatti/tally_cekirdek_sinav.swift"
ACH_VM = "CryptoHighway/ViewModel/AchievementsViewModel.swift"
COLOR = "CryptoHighway/Extensions&Enums/Color.swift"
TALLY_KLASORU = "CryptoHighway/Components/Tally"
YUZEYLER_VARSAYILAN = Path.home() / ".claude" / "plans" / "piksel" / "yuzeyler.json"

TABAN_ANAHTAR = 40
TABAN_DUGUM = 8
MUHUR_LITERALI = "MÜHÜRLÜ — ULAŞILAMAZ"
BORC_LITERALI = "ÖLÇÜM BORCU"
KASA_DIZINI = "src/features/tally"
KASA_DOSYASI = "src/features/tally/tally.katalogu.ts"

# Y2 — ailelerin okuyabildiği sunucu alanları (kapalı küme) ve para hareketli alanlar.
IZINLI_ALANLAR = ("longestChainCount", "gildedAt", "acquisition")
PARA_HAREKETLI_ALANLAR = ("GOLD", "Gold", "p1xBalance", "quantity", "level", "balance")
ALTIN_IZINLI_GOVDELER = ("dugumIsareti", "bekleyenBlogu", "bekleyenKarti", "dolapKarosu",
    # Kutlama yükü tanım gereği ULAŞILMIŞ daldır (kart yalnız düğüm
    # ulaşınca doğar) ve kazanılan rengi artık defterden okur.
    "kutlamaYuku",
)
ALTIN_YASAK_GOVDELER = ("kilitliEtiket", "kaynakBlogu", "kaynakSatiri", "kayitDurumu", "toplamNotu", "mantraSatiri")
ALTIN_AILESI = ("brandGold", "FFD700", "tierPremium")

# Y5 · Y6 — sözlükler (küçük harfe indirgenmiş metinde aranır).
ACELE_SOZLUGU = (
    "last chance", "hurry", "expires", "expire", "ends in", "time left", "limited time",
    "countdown", "only today", "today only", "before it's gone", "don't miss", "refreshes in",
    "resets in", "son şans", "acele", "süre doluyor", "kaçırma", "sınırlı süre", "geri sayım",
    "sona eriyor", "kalan süre", "bitiyor", "yenilenir",
)
YUMUSATMA_SOZLUGU = (
    "don't worry", "no worries", "no rush", "take your time", "it's okay", "its okay",
    "no pressure", "relax", "you can always", "endişelenme", "merak etme", "acelesi yok",
    "sorun değil", "rahat ol", "istediğin zaman", "her zaman yapabilirsin",
)
# Y12 — para/ödül sözlüğü (sözcük sınırı, nişan metinleri).
ODUL_SOZLUGU = ("gold", "p1x", "diamond", "gem", "gems", "elmas", "scroll", "coin", "coins", "token")
# Y15 — başka mekaniklerin adları.
AD_CAKISMASI = ("crest", "notch", "ladder", "seal", "vow", "oath", "çentik")

# Y7 — hareket sembolleri.
HAREKET_SEMBOLLERI = (
    "withAnimation", ".animation(", "repeatForever", "RDLMotion", "Animation.",
    "TimelineView", "Canvas", ".blur(", "Timer.publish", ".transition(",
)
# Y8 — LFA mekaniği ve jest.
LFA_SEMBOLLERI = ("LFAViewModel", "LFAStore", "scoreBN", "comboCount", "calculateDrop", "BASE_DROP_RATES", "resolveDrop", "equipItem")
JESTLER = ("onTapGesture", "DragGesture", "LongPressGesture", "MagnificationGesture")
# Y11 — ham alan + cihaz deposu.
HAM_ALANLAR = ("longestChainCount", "gildedAt", "acquisition", "userItems", "masteryCount", "currentStreak", "longestStreak")
CIHAZ_DEPOSU = ("UserDefaults", "@AppStorage")
# Y13 — para hareketli sayaçlar.
PARA_HAREKETLI_SAYACLAR = {"wealth-gold-1k", "collector-100"}
PARA_HAREKETLI_ONEKLER = ("forge-",)
# Y16 — izole ses/haptik.
IZOLE_SES = ("AVAudioPlayer", "AudioServicesPlaySystemSound", "SoundManager", ".play(", "UIImpactFeedbackGenerator", "UINotificationFeedbackGenerator")


# ── yardımcılar ─────────────────────────────────────────────────────────────

def oku(yol: Path) -> str:
    return yol.read_text(encoding="utf-8", errors="replace")


def govde(kaynak: str, ad: str) -> str | None:
    """`var ad` / `func ad(` bildiriminin süslü-parantez gövdesi (yorumsuz kaynakta)."""
    m = re.search(r"(?:var|func)\s+" + re.escape(ad) + r"\b", kaynak)
    if not m:
        return None
    i = kaynak.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(kaynak):
        c = kaynak[j]
        if c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:j + 1]
        j += 1
    return None


def sunucu_kokunu_bul(gereken: list[str]) -> Path | None:
    """Kanal kanıtlarının HEPSİNİ taşıyan ilk sunucu kökü. CHW_SERVER önce;
    sonra ana depo ve worktree'leri. `kazanim.ts` yalnız yeni dalda var —
    o yüzden 'ilk bulunan' değil 'hepsini taşıyan' seçilir."""
    adaylar: list[Path] = []
    if os.environ.get("CHW_SERVER"):
        adaylar.append(Path(os.environ["CHW_SERVER"]))
    tabani = ortak_kok("kardes")
    wt = tabani / ".claude" / "worktrees"
    if wt.is_dir():
        adaylar.extend(sorted(p for p in wt.iterdir() if p.is_dir()))
    adaylar.append(tabani)
    for aday in adaylar:
        if all((aday / g).is_file() for g in gereken):
            return aday
    return None


def sozluk_tara(metinler: list[tuple[str, str]], sozluk: tuple[str, ...], yasa: str, etiket: str, ihlaller: list[str]) -> None:
    for yer, metin in metinler:
        alt = metin.lower()
        for soz in sozluk:
            if soz in alt:
                ihlaller.append(f"{yasa} · {yer}: {etiket} — '{soz}'")


def sozcuk_tara(metinler: list[tuple[str, str]], sozluk: tuple[str, ...], yasa: str, etiket: str, ihlaller: list[str]) -> None:
    """Sözcük SINIRLI arama — `state` ⊃ `stat` sahte ihlali (set-merdiveni dersi)."""
    for yer, metin in metinler:
        alt = metin.lower()
        for soz in sozluk:
            if re.search(r"(?<![\w])" + re.escape(soz) + r"(?![\w])", alt):
                ihlaller.append(f"{yasa} · {yer}: {etiket} — '{soz}'")


def sinav_kos(kok: Path) -> tuple[bool, str]:
    """Çekirdek + sınav derlenir ve ÇALIŞTIRILIR. swiftc yoksa (False, sebep)."""
    if shutil.which("xcrun") is None:
        return False, "xcrun YOK — çalışan sınav koşulamadı"
    with tempfile.TemporaryDirectory() as tmp:
        cikti = Path(tmp) / "sinav"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-o", str(cikti), str(kok / CEKIRDEK),
             str(kok / "CryptoHighway/Utils/BuyukHarf.swift"), str(kok / SINAV)],
            capture_output=True, text=True,
        )
        if derle.returncode != 0:
            return False, "DERLENMEDİ:\n" + (derle.stderr or derle.stdout)[-1500:]
        kos = subprocess.run([str(cikti)], capture_output=True, text=True)
        return kos.returncode == 0, kos.stdout + kos.stderr


def ach_esikleri(vm: str) -> dict[str, int]:
    """AchievementsViewModel'den id → threshold (yorumsuz gövde)."""
    sonuc: dict[str, int] = {}
    for m in re.finditer(r'id:\s*"([a-z0-9-]+)"(.*?)threshold:\s*([0-9_]+)', vm, flags=re.S):
        sonuc[m.group(1)] = int(m.group(3).replace("_", ""))
    return sonuc


def yedek_sozlugu(metin_swift: str) -> dict[str, str]:
    m = re.search(r"static let enYedek: \[String: String\] = \[(.*?)\n    \]", metin_swift, flags=re.S)
    if not m:
        return {}
    return {k: v for k, v in re.findall(r'^\s*"(tally\.[A-Za-z0-9_.\-]+)":\s*"((?:[^"\\]|\\.)*)",\s*$', m.group(1), flags=re.M)}


# ── koşu ───────────────────────────────────────────────────────────────────

def kosu(kok: Path, yuzeyler_yolu: Path) -> tuple[list[str], dict]:
    ihlaller: list[str] = []
    sayac: dict = {}

    # ── Y0 VAKUM · dosyalar ──────────────────────────────────────────────
    yollar = {
        "içerik": kok / ICERIK, "EN": kok / EN, "TR": kok / TR, "metin": kok / METIN,
        "çekirdek": kok / CEKIRDEK, "şerit": kok / SERIT, "sınav": kok / SINAV,
        "başarım VM": kok / ACH_VM, "Color": kok / COLOR,
    }
    for etiket, yol in yollar.items():
        if not yol.is_file():
            ihlaller.append(f"Y0 · VAKUM — {etiket} dosyası YOK: {yol}")
    if ihlaller:
        return ihlaller, sayac

    try:
        veri = json.loads(oku(yollar["içerik"]))
    except ValueError as e:
        return [f"Y0 · VAKUM — içerik JSON okunamadı: {e}"], sayac

    en_ham, tr_ham = oku(yollar["EN"]), oku(yollar["TR"])
    en, tr = strings_kayitlari(en_ham), strings_kayitlari(tr_ham)
    metin_ham = oku(yollar["metin"])
    cekirdek_ham = oku(yollar["çekirdek"])
    serit_ham = oku(yollar["şerit"])
    metin = yorumsuz(metin_ham)
    cekirdek = yorumsuz(cekirdek_ham)
    serit = yorumsuz(serit_ham)
    vm = yorumsuz(oku(yollar["başarım VM"]))
    color = yorumsuz(oku(yollar["Color"]))

    dugumler = veri.get("dugumler", [])
    sigiller = veri.get("sigiller", [])
    aileler = veri.get("aileler", [])
    kalemler = veri.get("sayac_siniflandirmasi", {}).get("kalemler", [])
    kanal_kumesi = {k for k in veri.get("_kanal_kumesi", {}) if not k.startswith("_") and k != "aciklama"}
    sayac.update(dugum=len(dugumler), sigil=len(sigiller), aile=len(aileler), sayac=len(kalemler), en=len(en), tr=len(tr))

    if len(dugumler) < TABAN_DUGUM:
        ihlaller.append(f"Y0 · VAKUM — düğüm sayısı taban altı ({len(dugumler)} < {TABAN_DUGUM})")
    if len(sigiller) < TABAN_DUGUM:
        ihlaller.append(f"Y0 · VAKUM — nişan sayısı taban altı ({len(sigiller)} < {TABAN_DUGUM})")
    if len(en) < TABAN_ANAHTAR or len(tr) < TABAN_ANAHTAR:
        ihlaller.append(f"Y0 · VAKUM — tally.* anahtar sayısı taban altı (EN {len(en)} · TR {len(tr)} < {TABAN_ANAHTAR})")
    if not aileler or not kalemler:
        ihlaller.append("Y0 · VAKUM — aile ya da sayaç tablosu BOŞ")

    kanitlar = veri.get("kanal_kanitlari", [])
    gereken = sorted({k.get("dosya", "") for k in kanitlar})
    sunucu = sunucu_kokunu_bul(gereken)
    sayac["sunucu"] = sunucu.name if sunucu else "—"   # klasör adı: çıktı (ve karne) kişisel yol taşımaz
    if sunucu is None:
        ihlaller.append("Y0 · VAKUM — SUNUCU DEPOSU BULUNAMADI (kanal kanıtlarının hepsini taşıyan kök yok; CHW_SERVER=<kök> ile koş). Ölçemediğini 'temiz' saymak vakum başarısıdır.")
    if ihlaller:
        return ihlaller, sayac

    # ── Y1 KANAL ─────────────────────────────────────────────────────────
    for aile in aileler:
        k = aile.get("kanal")
        if not k or k not in kanal_kumesi:
            ihlaller.append(f"Y1 · aile `{aile.get('id')}`: kanalsız ya da küme dışı kanal ({k!r})")
        ek = aile.get("kanal_ek")
        if ek and ek not in kanal_kumesi:
            ihlaller.append(f"Y1 · aile `{aile.get('id')}`: ek kanal küme dışı ({ek!r})")
    sigil_ids = {s.get("id") for s in sigiller}
    for s in sigiller:
        if s.get("kanal") != "dugum" or "dugum" not in kanal_kumesi:
            ihlaller.append(f"Y1 · nişan `{s.get('id')}`: kanalı `dugum` değil ({s.get('kanal')!r})")
        if s.get("dugum") not in {d.get("sira") for d in dugumler}:
            ihlaller.append(f"Y1 · nişan `{s.get('id')}`: düğümü yok ({s.get('dugum')!r})")
    for d in dugumler:
        if d.get("sigil") not in sigil_ids:
            ihlaller.append(f"Y1 · düğüm {d.get('sira')}: nişanı yok ({d.get('sigil')!r}) — ödemeyen düğüm ölü düğümdür")
    for k in kanitlar:
        dosya = sunucu / k.get("dosya", "")
        if not dosya.is_file():
            ihlaller.append(f"Y1 · kanal kanıtı dosyası YOK: {k.get('dosya')}")
            continue
        govde_ = oku(dosya)
        if dosya.suffix in (".ts", ".swift", ".js"):
            govde_ = yorumsuz(govde_)
        if k.get("sembol", "") not in govde_:
            ihlaller.append(f"Y1 · kanal kanıtı `{k.get('kanal')}`: `{k.get('sembol')}` {k.get('dosya')} yorumsuz gövdesinde YOK — kanal canlı değil")
    kaynak_govdesi = govde(serit, "kaynakBlogu") or ""
    sesli_govdesi = govde(serit, "sesliCumle") or ""
    hat_govdesi = govde(serit, "hatBlogu") or ""
    if '"tally.channel"' not in kaynak_govdesi:
        ihlaller.append("Y1 · şerit `kaynakBlogu` kanal cümlesini (`tally.channel`) ÇİZMİYOR — gören oyuncu kanalı kaybeder")
    if '"tally.a11y.line"' not in sesli_govdesi:
        ihlaller.append("Y1 · şerit `sesliCumle` `tally.a11y.line`i OKUMUYOR — VoiceOver özeti kayıp")
    # KARAR 87 (e): VoiceOver kanalı özetin ipucudur (duraklamadan sonra okunur).
    if not re.search(r'\.accessibilityLabel\(sesliCumle\)\s*\.accessibilityHint\(TallyMetin\.t\("tally\.channel"\)\)', hat_govdesi):
        ihlaller.append("Y1 · özet öğesinin `accessibilityHint`i kanal cümlesi (`tally.channel`) değil — VoiceOver kanalı kaybeder")
    for dil, tablo in (("EN", en), ("TR", tr)):
        if len(tablo.get("tally.channel", "")) < 40:
            ihlaller.append(f"Y1 · {dil} `tally.channel` kanal cümlesi YOK ya da güdük")

    # ── Y2 ALTIN — KAZANILAN ≠ SATIN ALINAN ──────────────────────────────
    for s in sigiller:
        if s.get("edinim") != "kazanilan":
            ihlaller.append(f"Y2 · nişan `{s.get('id')}`: edinim `{s.get('edinim')}` — nişan yalnız KAZANILIR")
        if s.get("token") != "brandGold":
            ihlaller.append(f"Y2 · nişan `{s.get('id')}`: token `{s.get('token')}` — kazanılan nişan brandGold taşır")
    for aile in aileler:
        if aile.get("satin_alinabilir") is not False:
            ihlaller.append(f"Y2 · aile `{aile.get('id')}`: `satin_alinabilir` false DEĞİL")
        alan = aile.get("sunucu_alani", "")
        if not any(a in alan for a in IZINLI_ALANLAR):
            ihlaller.append(f"Y2 · aile `{aile.get('id')}`: sunucu alanı izinli kümede değil ({alan!r})")
        for p in PARA_HAREKETLI_ALANLAR:
            if re.search(r"(?<![\w])" + re.escape(p) + r"(?![\w])", alan):
                ihlaller.append(f"Y2 · aile `{aile.get('id')}`: PARA HAREKETLİ alan okuyor ({p})")
    toplam_altin = serit.count("brandGold")
    izinli_altin = sum((govde(serit, g) or "").count("brandGold") for g in ALTIN_IZINLI_GOVDELER)
    if toplam_altin == 0:
        ihlaller.append("Y2 · şeritte brandGold HİÇ yok — kazanılan nişanın kanıt rengi kayıp")
    elif toplam_altin != izinli_altin:
        ihlaller.append(f"Y2 · şeritte brandGold izinli dalların DIŞINA sızdı (toplam {toplam_altin} · izinli {izinli_altin})")
    for g in ALTIN_YASAK_GOVDELER:
        gv = govde(serit, g) or ""
        for tok in ALTIN_AILESI:
            if tok in gv:
                ihlaller.append(f"Y2 · şerit `{g}` gövdesinde altın ailesi token ({tok}) — kilitli/kanal dili altın olamaz")

    # ── Y3 ULAŞILABİLİRLİK ───────────────────────────────────────────────
    esikler = [d.get("esik", 0) for d in dugumler]
    if any(esikler[i] >= esikler[i + 1] for i in range(len(esikler) - 1)):
        ihlaller.append(f"Y3 · düğüm eşikleri kesin artan değil: {esikler}")
    zincir = next((a for a in aileler if a.get("id") == "chain"), None)
    yaldiz = next((a for a in aileler if a.get("id") == "gild"), None)
    if zincir and yaldiz and len(esikler) >= 3:
        bas = zincir.get("basamaklar", [])
        chain1 = bas[0]["vurus"] if bas else 0
        chain10 = bas[1]["vurus"] if len(bas) > 1 else 0
        if esikler[0] > chain1:
            ihlaller.append(f"Y3 · 1. düğüm ({esikler[0]}) ilk zincirle ({chain1}) ULAŞILAMAZ — ilk gün ölü hat")
        if esikler[1] > chain1 + chain10:
            ihlaller.append(f"Y3 · 2. düğüm ({esikler[1]}) 10 zincirle ({chain1 + chain10}) ULAŞILAMAZ")
        if esikler[2] > chain1 + chain10 + yaldiz.get("vurus_her", 0):
            ihlaller.append(f"Y3 · 3. düğüm ({esikler[2]}) 10 zincir + ilk yaldızla ULAŞILAMAZ")
        tavan = sum(b["vurus"] for b in bas)
        for a in aileler:
            if a.get("id") != "chain":
                tavan += a.get("vurus_her", 0) * a.get("havuz", 0)
        if veri.get("tavan_toplam") != tavan:
            ihlaller.append(f"Y3 · `tavan_toplam` {veri.get('tavan_toplam')} ≠ ailelerden hesaplanan {tavan}")
        if esikler[-1] > tavan:
            ihlaller.append(f"Y3 · son düğüm ({esikler[-1]}) kaynak tavanının ({tavan}) ÜSTÜNDE — büyük ödül ulaşılamaz")
        canli = ach_esikleri(vm)
        beklenen = {
            "combat-first-omegatsu": 1, "combat-chains-10": 10, "combat-chains-100": 100,
            "combat-chains-500": 500, "combat-chains-1000": 1000,
        }
        canli_zincir = sorted(v for k, v in canli.items() if k in beklenen)
        json_zincir = [b["esik"] for b in bas]
        if canli_zincir != json_zincir:
            ihlaller.append(f"Y3 · zincir eşikleri başarım kataloğuyla ayrışıyor (JSON {json_zincir} · VM {canli_zincir})")
    sinav_ok, sinav_cikti = sinav_kos(kok)
    sayac["sinav"] = "yeşil" if sinav_ok else "KIRMIZI"
    if not sinav_ok:
        ozet = " | ".join(s.strip() for s in sinav_cikti.strip().splitlines()[-6:])
        ihlaller.append(f"Y3 · ÇALIŞAN SINAV KIRMIZI — {ozet}")

    # ── Y4 ÖLÜ VARIŞ YOK — çift yönlü ────────────────────────────────────
    durum = str(veri.get("durum", ""))
    park = durum.startswith("PARK")
    muhurlu = MUHUR_LITERALI in serit_ham
    disaridan: list[str] = []
    kaynak_dizini = kok / "CryptoHighway"
    for swift in kaynak_dizini.rglob("*.swift"):
        if "/build/" in str(swift) or swift.parent == kok / TALLY_KLASORU:
            continue
        if re.search(r"\bTallySeridi\b", yorumsuz(oku(swift))):
            disaridan.append(swift.relative_to(kok).as_posix())
    sayac["dis_cagri"] = len(disaridan)
    halka = None
    if yuzeyler_yolu.is_file():
        try:
            harita = json.loads(oku(yuzeyler_yolu))
            for y in harita.get("yuzeyler", []):
                if y.get("ad") == "TallySeridi":
                    halka = y.get("halka")
                    an = str(y.get("an", ""))
                    if halka == "ULASILAMAZ" and not an.startswith("ULAŞILAMAZ"):
                        ihlaller.append("Y4 · harita `TallySeridi` ULASILAMAZ ama `an` hükümle BAŞLAMIYOR")
                    break
        except ValueError:
            halka = None
    if halka is None:
        ihlaller.append(f"Y4 · yuzeyler.json OKUNAMADI ya da `TallySeridi` kaydı yok ({yuzeyler_yolu}) — bakılmayan yer yeşil sayılmaz")
    kasa_var = (sunucu / KASA_DIZINI).is_dir()
    sayac["kasa"] = "VAR" if kasa_var else "yok"
    if park:
        if veri.get("yuzey") is not None:
            ihlaller.append(f"Y4 · durum `{durum}` ama `yuzey` dolu ({veri.get('yuzey')!r}) — kasa yokken kapı ekrana konmuş")
        if not muhurlu:
            ihlaller.append("Y4 · durum PARK ama şeritte MÜHÜR yok")
        if disaridan:
            ihlaller.append(f"Y4 · durum PARK ama `TallySeridi` dışarıdan çağrılıyor ({len(disaridan)}): {', '.join(disaridan[:3])} — ölü varış")
        if halka is not None and halka != "ULASILAMAZ":
            ihlaller.append(f"Y4 · durum PARK ama harita halka `{halka}` — harita ile durum ayrışıyor")
        if kasa_var and durum == "PARK-SUNUCU":
            ihlaller.append("Y4 · kasa sunucuda İNMİŞ (src/features/tally var) ama durum hâlâ PARK-SUNUCU — park BAYAT")
    else:
        if veri.get("yuzey") is None:
            ihlaller.append(f"Y4 · durum `{durum}` ama `yuzey` null")
        if muhurlu:
            ihlaller.append("Y4 · durum CANLI ama şerit hâlâ MÜHÜRLÜ")
        if not disaridan:
            ihlaller.append("Y4 · durum CANLI ama `TallySeridi`i kimse çağırmıyor — ölü kapı mühürsüz")
        if halka == "ULASILAMAZ":
            ihlaller.append("Y4 · durum CANLI ama harita ULASILAMAZ diyor")
        if not kasa_var:
            ihlaller.append("Y4 · durum CANLI ama kasa sunucuda YOK — oyuncu ulaştığı düğümde hiçliğe varır")

    # ── Y5 · Y6 — sözlükler (oyuncuya görünen metin) ─────────────────────
    gorunen: list[tuple[str, str]] = [(f"EN {k}", v) for k, v in en.items()] + [(f"TR {k}", v) for k, v in tr.items()]
    for s in sigiller:
        gorunen.append((f"JSON sigil {s.get('id')} ad", str(s.get("ad_EN", ""))))
        gorunen.append((f"JSON sigil {s.get('id')} lore", str(s.get("lore_EN", ""))))
    for a in aileler:
        gorunen.append((f"JSON aile {a.get('id')} ad", str(a.get("ad_EN", ""))))
    sozluk_tara(gorunen, ACELE_SOZLUGU, "Y5", "sahte aciliyet", ihlaller)
    sozluk_tara(gorunen, YUMUSATMA_SOZLUGU, "Y6", "sakinleştirme dili", ihlaller)

    # ── Y7 HAREKET ───────────────────────────────────────────────────────
    for ad_, ham_, kod_ in (("şerit", serit_ham, serit), ("çekirdek", cekirdek_ham, cekirdek), ("metin", metin_ham, metin)):
        if re.search(r"\bwithAnimation\s*\(", kod_):
            ihlaller.append(f"Y7 · {ad_}: ham `withAnimation(` — RDLMotion kapısını atlar")
        if "repeatForever" in kod_ and "onDisappear" not in kod_:
            ihlaller.append(f"Y7 · {ad_}: `repeatForever` var ama `onDisappear` YOK")
    if BORC_LITERALI not in serit_ham:
        ihlaller.append("Y7 · şeritte `ÖLÇÜM BORCU` kaydı yok — borç görünmezse efekt ölçülmeden girer")
    else:
        for sym in HAREKET_SEMBOLLERI:
            if sym in serit:
                ihlaller.append(f"Y7 · şeritte `{sym}` — ÖLÇÜM BORCU dururken hareket giremez (ölçülmemiş maliyet)")

    # ── Y8 LFA DONUK ─────────────────────────────────────────────────────
    tally_kod = "\n".join((serit, cekirdek, metin))
    for sym in LFA_SEMBOLLERI:
        if sym in tally_kod:
            ihlaller.append(f"Y8 · Tally dosyaları LFA mekaniği okuyor (`{sym}`) — LFA DONUK")
    for sym in JESTLER:
        if sym in tally_kod:
            ihlaller.append(f"Y8 · Tally dosyalarında JEST (`{sym}`) — tap zone'a sıfır temas")
    if "import SwiftUI" in cekirdek:
        ihlaller.append("Y8 · çekirdek SwiftUI import ediyor — saf çekirdek bağımlılıksızdır")

    # ── Y9 PARİTE + [K] + YEDEK ──────────────────────────────────────────
    if set(en) != set(tr):
        eksik_tr = sorted(set(en) - set(tr))[:5]
        eksik_en = sorted(set(tr) - set(en))[:5]
        ihlaller.append(f"Y9 · EN/TR anahtar kümesi ayrışıyor (TR'de eksik {eksik_tr} · EN'de eksik {eksik_en})")
    k_anahtarlar = [k for k in en if k == "tally.mantra" or (k.startswith("tally.sigil.") and k.endswith(".name"))]
    for k in k_anahtarlar:
        if k in tr and tr[k] != en[k]:
            ihlaller.append(f"Y9 · [K] `{k}` TR'de farklı — doktrin damgası/kazanılmış ad ÇEVRİLMEZ")
    for k in en:
        if k.startswith("tally.sigil.") and k.endswith((".desc", ".lore")) and k in tr and tr[k] == en[k]:
            ihlaller.append(f"Y9 · `{k}` TR'de EN kopyası — açıklama ÇEVRİLİR")
    yedek = yedek_sozlugu(metin)
    if not yedek:
        ihlaller.append("Y9 · `TallyMetin.enYedek` okunamadı")
    else:
        if set(yedek) != set(en):
            ihlaller.append(f"Y9 · `enYedek` anahtar kümesi EN tablosundan ayrışıyor (yedek {len(yedek)} · EN {len(en)})")
        for k, v in yedek.items():
            if k in en and en[k] != v:
                ihlaller.append(f"Y9 · `enYedek[{k}]` ≠ EN tablosu — yedek ayna değil ikinci gerçek olmuş")
    for s in sigiller:
        sid = s.get("id")
        if en.get(f"tally.sigil.{sid}.name") != s.get("ad_EN"):
            ihlaller.append(f"Y9 · nişan `{sid}` adı JSON ile EN tablosunda ayrışıyor")
        if en.get(f"tally.sigil.{sid}.lore") != s.get("lore_EN"):
            ihlaller.append(f"Y9 · nişan `{sid}` lore'u JSON ile EN tablosunda ayrışıyor")

    # ── Y10 ERİŞİM ───────────────────────────────────────────────────────
    dugme = govde(serit, "cekmeDugmesi") or ""
    if not dugme:
        ihlaller.append("Y10 · `cekmeDugmesi` gövdesi yok — çekim düğmesi kayıp")
    else:
        for gerek, etiket in (("Button", "native Button"), ("minHeight: 44", "≥44pt hedef"), (".contentShape(Rectangle())", "contentShape"),
                              (".accessibilityLabel(", "VoiceOver etiketi"), (".accessibilityHint(", "VoiceOver ipucu")):
            if gerek not in dugme:
                ihlaller.append(f"Y10 · çekim düğmesinde {etiket} YOK (`{gerek}`)")
    if "normalize(44)" in serit:
        ihlaller.append("Y10 · `normalize(44)` — HIG eşiği mutlaktır, ölçeklenmez")
    hat = govde(serit, "hatBlogu") or ""
    # KARAR 87 — hat kap, özet önce, düğümler ayrı odak, tekrar satırı gizli.
    kaplar = re.findall(r"\.accessibilityElement\(children: \.(\w+)\)", hat)
    if not kaplar or kaplar[-1] != "contain":
        ihlaller.append("Y10 · hat `children: .contain` kabı değil — düğüm etiketleri VoiceOver'a ulaşmaz (KARAR 87)")
    ozet = hat.find(".accessibilityLabel(sesliCumle)")
    dugum_yeri = hat.find("ForEach(TallyHatti.dugumler)")
    if ozet < 0 or hat.count(".accessibilityLabel(sesliCumle)") != 1:
        ihlaller.append("Y10 · hatta tek özet öğesi (`sesliCumle`) yok")
    elif dugum_yeri < 0 or ozet > dugum_yeri:
        ihlaller.append("Y10 · özet düğümlerden SONRA — önce özet, ayrıntı istenince (KARAR 87)")
    if not re.search(r'TallyMetin\.tf\("tally\.knot"[^\n]*\)\s*(?:\.[^\n]*\n\s*)*?\.accessibilityHidden\(true\)', hat):
        ihlaller.append("Y10 · \"düğüm N / 8\" satırı VoiceOver'a açık — özetin tekrarı (KARAR 87)")
    dugum_govde = govde(serit, "dugumIsareti") or ""
    if ".accessibilityElement(children: .ignore)" not in dugum_govde or ".accessibilityLabel(dugumSesi(" not in dugum_govde:
        ihlaller.append("Y10 · düğüm işareti tek öğe + `dugumSesi` etiketi değil")

    # ── Y17 ÖZET (KARAR 87 e) ────────────────────────────────────────────
    bicim = re.compile(r"%(?:\d+\$)?(?:@|d|ld|lu|u|f|#@\w+@)")
    for dil, tablo in (("EN", en), ("TR", tr)):
        for k, azami in (("tally.a11y.line", 2), ("tally.a11y.line.pending", 3)):
            v = tablo.get(k, "")
            if not v:
                ihlaller.append(f"Y17 · {dil} `{k}` YOK")
                continue
            if len(bicim.findall(v)) != azami:
                ihlaller.append(f"Y17 · {dil} `{k}` «{v}» {azami} yer tutucu değil — özet yalnız çetele · sonraki · bekleyen")
            if re.search(r"chamber|odadan|of %|/ ?%", v):
                ihlaller.append(f"Y17 · {dil} `{k}` «{v}» kanal cümlesi ya da 'düğüm N / 8' taşıyor — özet kısa kalır")
    for yasak in ('"tally.knot"', "TallyHatti.ulasilan(", "TallyHatti.sayi"):
        if yasak in sesli_govdesi:
            ihlaller.append(f"Y17 · `sesliCumle` `{yasak}` okuyor — 'düğüm N / 8' özetten düşer (sekiz düğüm ayrı odakta)")
    if '"tally.a11y.line.pending"' not in sesli_govdesi or 'TallyMetin.cogul("tally.a11y.pending"' not in sesli_govdesi:
        ihlaller.append("Y17 · `sesliCumle` bekleyen nişanı `TallyMetin.cogul(\"tally.a11y.pending\"…)` ile kurmuyor")
    if not re.search(r"bekleyenler\.isEmpty|bekleyenler\.count\s*(?:>|==)\s*0", sesli_govdesi):
        ihlaller.append("Y17 · `sesliCumle` 0 nişanda yan cümleyi atlamıyor — '0 sigils waiting' ZeroLaw'a aykırı")
    cogul_govde = govde(metin, "cogul") or ""
    if "bundle(for: AppLocale.code)" not in cogul_govde or "table: tablo" not in cogul_govde:
        ihlaller.append("Y17 · `TallyMetin.cogul` uygulama dilinin `Tally` tablosunu okumuyor")
    import plistlib
    sd: dict[str, dict] = {}
    for dil in ("en", "tr"):
        yol = kok / f"CryptoHighway/Localization/{dil}.lproj/Tally.stringsdict"
        try:
            sd[dil] = plistlib.loads(yol.read_bytes())
        except (OSError, ValueError) as e:
            ihlaller.append(f"Y17 · {dil} `Tally.stringsdict` okunamadı ({e.__class__.__name__})")
    if len(sd) == 2:
        if set(sd["en"]) != set(sd["tr"]):
            ihlaller.append("Y17 · `Tally.stringsdict` EN/TR anahtar kümesi ayrışıyor")
        def kural(dil: str) -> dict:
            g = sd[dil].get("tally.a11y.pending", {})
            alt = [v for k, v in g.items() if isinstance(v, dict)]
            return alt[0] if alt else {}
        en_k, tr_k = kural("en"), kural("tr")
        if "sigils" in en_k.get("one", "sigils") or "sigils" not in en_k.get("other", ""):
            ihlaller.append(f"Y17 · EN tekil/çoğul yanlış (one «{en_k.get('one')}» · other «{en_k.get('other')}») — '1 sigils' hatası")
        if not tr_k.get("other") or tr_k.get("other") == en_k.get("other"):
            ihlaller.append("Y17 · TR `tally.a11y.pending` yok ya da EN kopyası")
    defter = kok / "tools/numbers/tally_onaysiz_tr.txt"
    if not defter.is_file():
        ihlaller.append("Y17 · onaysız TR defteri `tally_onaysiz_tr.txt` YOK (KARAR 81)")
    else:
        satirlar = [x.split("#", 1)[0].strip() for x in defter.read_text(encoding="utf-8").splitlines()]
        satirlar = [x for x in satirlar if x]
        tr_sd = set(sd.get("tr", {}))
        for k in satirlar:
            if k not in tr and k not in tr_sd:
                ihlaller.append(f"Y17 · defter satırı TR tablosunda yok: {k}")
            elif k in tr and tr[k] == en.get(k):
                ihlaller.append(f"Y17 · defter satırı TR'si EN kopyası: {k}")
        if len(satirlar) != len(set(satirlar)):
            ihlaller.append("Y17 · defterde yinelenen satır")
        # Y17b · Onay 240 mührü (X39, KARAR 132 e): lore TR baytı okuyanın sha'sına çivili; her lore ya mühürde ya defterde.
        muhur_f = kok / "tools/numbers/tally_onay240.txt"
        muhur = {}
        if muhur_f.is_file():
            for x in muhur_f.read_text(encoding="utf-8").splitlines():
                if x.strip() and not x.startswith("#"):
                    a, _, s = x.partition("\t")
                    muhur[a.strip()] = s.strip()
        if len(muhur) < 8:
            ihlaller.append(f"Y17b · Onay 240 mührü {len(muhur)} < 8 satır (`tally_onay240.txt`)")
        for k, s in muhur.items():
            v = tr.get(k)
            simdi = hashlib.sha256(v.encode()).hexdigest()[:12] if v is not None else "yok"
            if simdi != s:
                ihlaller.append(f"Y17b · Onay 240 baytı: `{k}` sha {simdi} ≠ okunan {s}")
            if k in satirlar:
                ihlaller.append(f"Y17b · `{k}` hem mühürlü (Onay 240) hem onaysız defterde")
        for k in tr:
            if k.startswith("tally.sigil.") and k.endswith(".lore") and k not in muhur and k not in satirlar:
                ihlaller.append(f"Y17b · `{k}` TR lore ne mühürde ne onaysız defterde (KARAR 81)")

    # ── Y11 KASA SUNUCUDA ────────────────────────────────────────────────
    for sym in HAM_ALANLAR:
        if re.search(r"(?<![\w])" + re.escape(sym) + r"(?![\w])", cekirdek):
            ihlaller.append(f"Y11 · çekirdek ham alan okuyor (`{sym}`) — sayım istemciden türetilemez")
        if re.search(r"(?<![\w])" + re.escape(sym) + r"(?![\w])", serit):
            ihlaller.append(f"Y11 · şerit ham alan okuyor (`{sym}`) — şerit yalnız sunucu defterini çizer")
    for sym in CIHAZ_DEPOSU:
        if sym in cekirdek or sym in serit:
            ihlaller.append(f"Y11 · Tally dosyaları cihaz deposu kullanıyor (`{sym}`) — kasa cihazda olamaz")
    if "struct TallyDefteri: Codable" not in cekirdek:
        ihlaller.append("Y11 · `TallyDefteri` (sunucu DTO aynası) yok")
    if "static func tutarliMi(" not in cekirdek:
        ihlaller.append("Y11 · `tutarliMi` yok — toplam yeniden üretilmeden kırılım basılamaz")
    soz = veri.get("sunucu_sozlesmesi", {})
    if soz.get("dedupe_on_eki") != "tally:":
        ihlaller.append(f"Y11 · dedupe ön eki `tally:` değil ({soz.get('dedupe_on_eki')!r})")
    for alan_adi in ("dedupe_olay", "dedupe_nisan"):
        deger = str(soz.get(alan_adi, ""))
        if "season:" in deger:
            ihlaller.append(f"Y11 · `{alan_adi}` SeasonXpEvent anahtarını (`season:`) kullanıyor — aynı Omegatsu iki boru hattında sayılır")
    if not str(soz.get("dedupe_olay", "")).startswith("tally:"):
        ihlaller.append("Y11 · `dedupe_olay` `tally:` ile başlamıyor")
    for a in aileler:
        if not str(a.get("dedupe", "")).startswith("tally:"):
            ihlaller.append(f"Y11 · aile `{a.get('id')}` dedupe anahtarı `tally:` ile başlamıyor ({a.get('dedupe')!r})")

    # ── Y12 ÖDÜL KOZMETİK ────────────────────────────────────────────────
    for s in sigiller:
        if s.get("odul_turu") != "kozmetik":
            ihlaller.append(f"Y12 · nişan `{s.get('id')}`: ödül türü `{s.get('odul_turu')}` — hat yalnız KOZMETİK öder")
        if s.get("item_satiri") is not False:
            ihlaller.append(f"Y12 · nişan `{s.get('id')}`: `item_satiri` false DEĞİL — Item olan nişana GOLD çifti açılır, Terminal'de alınır")
    nisan_metinleri = [(f"{dil} {k}", v) for dil, tablo in (("EN", en), ("TR", tr)) for k, v in tablo.items()
                       if k.startswith("tally.sigil.") or k in ("tally.draw", "tally.pending.one", "tally.pending.many", "tally.cabinet.empty")]
    nisan_metinleri += [(f"JSON sigil {s.get('id')}", f"{s.get('ad_EN', '')} {s.get('lore_EN', '')}") for s in sigiller]
    sozcuk_tara(nisan_metinleri, ODUL_SOZLUGU, "Y12", "nişan metninde para/ödül dili", ihlaller)

    # ── Y13 22 SAYAÇ ─────────────────────────────────────────────────────
    vm_idler = set(re.findall(r'id:\s*"([a-z0-9-]+)"', vm))
    json_idler = [k.get("id") for k in kalemler]
    if len(json_idler) != len(set(json_idler)):
        ihlaller.append("Y13 · sınıflandırmada tekrar eden sayaç id'si")
    if set(json_idler) != vm_idler:
        ihlaller.append(f"Y13 · sınıflandırma kümesi AchievementsViewModel ile ayrışıyor (JSON'da yok {sorted(vm_idler - set(json_idler))[:5]} · VM'de yok {sorted(set(json_idler) - vm_idler)[:5]})")
    aile_idler = {a.get("id") for a in aileler}
    for k in kalemler:
        kid, karar, aile_, neden = k.get("id"), k.get("karar"), k.get("aile"), str(k.get("neden", ""))
        if karar not in ("BAGLI", "SARTLI", "BAGLANMAZ"):
            ihlaller.append(f"Y13 · `{kid}` kararı tanımsız ({karar!r})")
        if len(neden) < 40:
            ihlaller.append(f"Y13 · `{kid}` gerekçesi güdük — karar bir yorum değil bir hükümdür")
        para = kid in PARA_HAREKETLI_SAYACLAR or any(str(kid).startswith(p) for p in PARA_HAREKETLI_ONEKLER)
        if para and karar != "BAGLANMAZ":
            ihlaller.append(f"Y13 · `{kid}` PARA HAREKETLİ sayaç ama {karar} — parayla vuruş yazdırır")
        if karar in ("BAGLI", "SARTLI") and aile_ not in aile_idler:
            ihlaller.append(f"Y13 · `{kid}` {karar} ama ailesi yok/tanımsız ({aile_!r})")
        if karar == "BAGLANMAZ" and aile_ is not None:
            ihlaller.append(f"Y13 · `{kid}` BAGLANMAZ ama aile taşıyor ({aile_!r})")

    # ── Y14 AYNA — Swift çekirdek ≡ JSON (≡ kasa, inmişse) ───────────────
    swift_dugumler = [(int(a), int(b), c) for a, b, c in re.findall(r'TallyDugumu\(sira:\s*(\d+),\s*esik:\s*(\d+),\s*sigilId:\s*"([^"]+)"\)', cekirdek)]
    json_dugumler = [(d.get("sira"), d.get("esik"), d.get("sigil")) for d in dugumler]
    if swift_dugumler != json_dugumler:
        ihlaller.append(f"Y14 · düğüm tablosu Swift ≠ JSON (Swift {swift_dugumler[:3]}… · JSON {json_dugumler[:3]}…)")
    zb = re.search(r"zincirBasamaklari:\s*\[\(esik: Int, vurus: Int\)\]\s*=\s*\[(.*?)\]", cekirdek, flags=re.S)
    swift_zincir = [(int(a), int(b)) for a, b in re.findall(r"\((\d+),\s*(\d+)\)", zb.group(1))] if zb else []
    json_zincir_c = [(b.get("esik"), b.get("vurus")) for b in (zincir or {}).get("basamaklar", [])]
    if swift_zincir != json_zincir_c:
        ihlaller.append(f"Y14 · zincir basamakları Swift ≠ JSON ({swift_zincir} · {json_zincir_c})")
    for swift_ad, aile_id, alan in (("yaldizVurusu", "gild", "vurus_her"), ("yaldizHavuzu", "gild", "havuz"),
                                    ("relikVurusu", "relic", "vurus_her"), ("relikHavuzu", "relic", "havuz"),
                                    ("hatVurusu", "line", "vurus_her"), ("hatHavuzu", "line", "havuz")):
        m = re.search(r"static let " + swift_ad + r"\s*=\s*(\d+)", cekirdek)
        j = next((a.get(alan) for a in aileler if a.get("id") == aile_id), None)
        if not m or int(m.group(1)) != j:
            ihlaller.append(f"Y14 · `{swift_ad}` Swift ≠ JSON ({m.group(1) if m else '—'} · {j})")
    glif_blogu = re.search(r"static let glifler:\s*\[String:\s*String\]\s*=\s*\[(.*?)\n\s*\]", cekirdek, flags=re.S)
    swift_glifler = dict(re.findall(r'"([a-z\-]+)":\s*"([a-z0-9.]+)",', glif_blogu.group(1) if glif_blogu else ""))
    json_glifler = {s.get("id"): s.get("glif") for s in sigiller}
    if swift_glifler != json_glifler:
        ihlaller.append("Y14 · glif tablosu Swift ≠ JSON")
    swift_sayac = {(i, k, a) for i, k, a in re.findall(r'SayacBaglantisi\(id:\s*"([^"]+)",\s*karar:\s*\.(\w+),\s*aile:\s*(?:\.(\w+)|nil)\)', cekirdek)}
    karar_es = {"bagli": "BAGLI", "sartli": "SARTLI", "baglanmaz": "BAGLANMAZ"}
    json_sayac = {(k.get("id"), next((s for s, b in karar_es.items() if b == k.get("karar")), "?"), k.get("aile") or "") for k in kalemler}
    if swift_sayac != json_sayac:
        ihlaller.append(f"Y14 · 22 sayaç tablosu Swift ≠ JSON (fark {sorted(swift_sayac ^ json_sayac)[:3]})")
    # Y14 · KAZANILAN RENGİ — eski yasa iki HAM KOPYAYI eşitlikle karşılaştırıyordu.
    # Eşitlik sürer, KİMLİK sürmez: kopya bir gün sessizce ayrışır ve nöbet ancak
    # SONRADAN bağırır. Saf çekirdek hiçbir şey import etmez (mühürlü saflık), yani
    # renk defterine ULAŞAMAZ — renk taşırsa ancak ham kopya taşıyabilir. Bu yüzden
    # renk çekirdekten SÖKÜLDÜ; karar tek tüketicide (şerit) ve defterden konuşuyor.
    if re.search(r"altinHex", cekirdek):
        ihlaller.append("Y14 · saf çekirdek yine renk taşıyor (`altinHex`) — import edemediği için ancak HAM KOPYA olabilir")
    if not re.search(r"categoryColor:\s*Color\.brandGoldHex", serit):
        ihlaller.append("Y14 · kutlama yükü kazanılan rengi defterden (`Color.brandGoldHex`) almıyor")
    if not re.search(r'static let brandGoldHex\s*=\s*"[0-9A-Fa-f]{6}"', color):
        ihlaller.append("Y14 · `Color.brandGoldHex` renk defterinde yok — ayna kaynağı kaybolmuş")
    kasa_dosyasi = sunucu / KASA_DOSYASI
    if kasa_dosyasi.is_file():
        kasa = yorumsuz(oku(kasa_dosyasi))
        for e in esikler:
            if not re.search(r"(?<![\w])" + str(e) + r"(?![\w])", kasa):
                ihlaller.append(f"Y14 · kasa inmiş ama eşik {e} sunucu tablosunda yok — sunucu ≠ JSON")
        if "tally:" not in kasa:
            ihlaller.append("Y14 · kasa inmiş ama `tally:` dedupe ön eki yok")

    # ── Y15 AD ÇAKIŞMASI ─────────────────────────────────────────────────
    sozcuk_tara([(f"EN {k}", v) for k, v in en.items()] + [(f"TR {k}", v) for k, v in tr.items()],
                AD_CAKISMASI, "Y15", "başka mekaniğin adı", ihlaller)

    # ── Y16 KUTLAMA GRAMERİ ──────────────────────────────────────────────
    if "AchievementUnlockPayload(" not in serit or "isMilestone: kart.isMilestone" not in serit:
        ihlaller.append("Y16 · çekim töreni kanonik host'a bağlı değil (`AchievementUnlockPayload` + `isMilestone`)")
    for sym in IZOLE_SES:
        if sym in tally_kod:
            ihlaller.append(f"Y16 · izole ses/haptik (`{sym}`) — tören host'un DNA'sıyla çalar, tek başına değil")

    return ihlaller, sayac


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--kok", default=str(IOS_KOK), help="gölge ağaç kökü (mutasyon sınavı)")
    ap.add_argument("--yuzeyler", default=str(YUZEYLER_VARSAYILAN), help="yüzey haritası")
    a = ap.parse_args()

    ihlaller, sayac = kosu(Path(a.kok).resolve(), Path(a.yuzeyler).expanduser())
    print("═" * 74)
    print("THE TALLY / ÇETELE — içerik nöbeti")
    print(f"  düğüm: {sayac.get('dugum', 0)} · nişan: {sayac.get('sigil', 0)} · aile: {sayac.get('aile', 0)} · sayaç: {sayac.get('sayac', 0)} · EN/TR: {sayac.get('en', 0)}/{sayac.get('tr', 0)}")
    print(f"  sunucu kökü: {sayac.get('sunucu', '—')} · kasa: {sayac.get('kasa', '—')} · dış çağrı: {sayac.get('dis_cagri', '—')} · çalışan sınav: {sayac.get('sinav', '—')}")
    print("═" * 74)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n✕ {len(ihlaller)} İHLAL")
        return 1
    if sayac.get("dugum", 0) == 0 or sayac.get("en", 0) == 0:
        print("🔴 VAKUM — hiçbir düğüm/dize taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TALLY — on sekiz yasa tutuyor · {sayac.get('dugum')} düğüm · {sayac.get('sayac')} sayaç sınıflı · çalışan sınav yeşil")
    return 0


if __name__ == "__main__":
    sys.exit(main())
