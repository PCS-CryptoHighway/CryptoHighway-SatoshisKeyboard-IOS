#!/usr/bin/env python3
"""
SK ÇEKMECE KAPSAMI NÖBETİ — her `SKYol` bir rayda ya da çekmecede (M3 I4-K, 2026-09-28)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
`SKCekmeceIcerigi.swift`in başlığı 2026-09-21'den beri şunu söylüyordu:
*"`sk_cekmece_kapsami_guard` her `SKYol` durumunun ya bir RAYDA ya da bu
listelerde geçtiğini sayar."* Ölçüldü (2026-09-28): bu adla bir nöbet
DİSKTE YOKTU. Söz verilmiş ama hiç kurulmamış bir kapı, kapının kendisinden
daha tehlikelidir — okuyan korunduğunu sanar. M3 dokuz yeni `SKYol` açarken
kapı kuruldu.

═══ YASALAR ════════════════════════════════════════════════════════════════
  C1 · KAPSAM — `enum SKYol`un her vakası `SKDunya.swift` raylarında ya da
       `SKCekmeceIcerigi.swift`te en az bir `.yol(.<vaka>)` ile geçer.
       Hiçbir yere bağlanmayan yol = oyuncunun ulaşamadığı ekran (plan §0.3:
       *"eksiltme yasak … rayda olmayan her şey çekmecede"*).
       C1b · KÖK OLARAK ÇİZİLEN — ilk koşuda ölçüldü: `.signal` ve `.lfa` hiçbir
       `.yol(` ile geçmiyor, çünkü ekranları bir DÜNYANIN KÖKÜ olarak
       `SKDunyaKoku`da çiziliyor (Signal · Signals → `Signal(`, Train · Dōjō →
       `LFAPlayView()`). Bu istisna değil ölçümdür: `KOK_OLARAK` tablosundaki
       her yol için `SKDunyaKoku.swift`te çizim ifadesi aranır; yoksa KIRMIZI.
  C2 · HAYALET YOK — iki dosyadaki her `.yol(.x)` gerçekten `SKYol`da var.
  C3 · SK FAZLASI — `skFazlasi` satırlarının adı ve SIRASI tabloyla birebir.
  C4 · M3 VARIŞI — çekmecedeki M3 satırları (TOKEN LAUNCH · INVITE & GIFT ·
       TRANSPARENCY) tablodaki yola bağlı; `henuzYok`a geri düşerse KIRMIZI.
       Raydaki M3 çipleri `sk_kabuk_sozlesme_guard` Y7'de.
  C5 · M4 VARIŞI (I5-0 2026-09-29) — çekmecedeki M4 satırları (LFK · PVP
       ROYALE · MERGE FALL) tablodaki yola bağlı; PVP ROYALE Arena'dır, M4'ün
       (M4 notu §1.2 G1). Raydaki dört M4 çipi `sk_kabuk_sozlesme_guard` Y8'de.
       C4b · M2 VARIŞI (I3-k 2026-09-29, M2 notu §9 D2 "tek ekran, iki kapı") —
       STREAK & QUESTS · SK WALLET · SK INVENTORY mevcut ekrana bağlı;
       `henuzYok`a geri düşerse ya da başka yola bağlanırsa KIRMIZI.
       (BOARDS I4-K2'de SK'nin kendi board köküne geçti → C6.)
  C6 · KABUK 2 VARIŞI (I4-K2 2026-10-02) — BOARDS `.yol(.skBoards)` (M0
       `CHIP2 'BOARDS':'boards'`; CH tablosu Pro › LEADERBOARDS'ta kalır).
  C7 · KÖK SATIRI ÖLÜ DEĞİL (denetim EKSİLTME 2026-10-01: 11 satır '›' ile
       çizilip dokunuşta sessizce düşüyordu) — (a) dünya bölümü satırı
       dünyasını ve pil tarafını taşır; (b) `git` `.kok`u o dünyanın köküne
       götürür (`dunyaKokuneGit`) ve çekmeceyi KAPATIR, `.yol`u iter; (c)
       satır düğmesi `git(satir)` çağırır; (d) `dunyaKokuneGit` çipi düşürür,
       yığını boşaltır, başka dünyaysa dünya ister. Sayım: raylardaki `.kok`
       satırları (ölçülür, ≥ 9).
  C8 · PULSE (I4-K2 · 1.3 `SideMenuView:156…349`) — `NABIZ` tablosundaki
       her satır kendi defter anahtarına bağlı ve o yol çekmecede gerçekten
       var; satır `PulseMark` çizer, çekmece açılınca defteri tazeler.
  C9 · KAPI SATIRI (I4-K2) — bayrağı kapalı satır basılmaz ve "CLOSED" der;
       çekmece açılınca kapı kaynakları tazelenir.
  C10 · KENDİ RAYI (dil-rol K8, 2026-10-06 · TF 2009: Workshop › PACKS, Signal
       › ALERTS, MORE · SK › BOARDS/INVITE & GIFT/TRANSPARENCY o anki dünyanın
       yığınına itiliyordu) — `.yol` satırı sahibi varsa `raydaAc` ile açılır,
       sahipsizse (CH bölümleri) itilir; TEK EŞLEME `SKCekmeceIcerigi.sahip`
       (dünya satırı → kendi dünyası + pil · MORE · SK → `.terminal`, M0
       `rows('left',MORE_SK)`); TEK KURAL `raydaAc`: rayda içeride açılan çip
       dünya içinde seçilir, değilse O dünyanın yığınına itilir; dünya
       değişirken İTME bekler ve kabuk isteği aldıktan sonra koşar. X331
       (2026-11-16): dünya içi ÇİP beklemez, dünya isteğinden önce seçilir —
       sekmeyle aynı işlemde eklenen sayfanın `.task`ı iptal kalıyordu
       (çekmece › DERSLER: `GET /sk/train/dersler` gitmedi, sahte ÇEVRİMDIŞI);
       ayrıntı `x331_cekmece_cip_guard`.

═══ VAKUM ════════════════════════════════════════════════════════════════════
Yorumlar sökülür (`sk_kabuk_sozlesme_guard.kodu_ayikla`, kendi sınavıyla).
`SKYol` < ASGARI_YOL vaka ya da `.yol(` isabeti < ASGARI_YOL ise tarama boşa koşmuştur.
"""
from __future__ import annotations

import importlib.util
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KABUK = KOK / "CryptoHighway" / "SK" / "Kabuk"
YOL = KABUK / "SKYol.swift"
DUNYA = KABUK / "SKDunya.swift"
CEKMECE = KABUK / "SKCekmeceIcerigi.swift"

# plan §0.3 "Raydan çıkanlar çekmecede" + M0 `chrome.js` MORE_SK — sıra karardır.
# D-a (2026-10-08): "STREAK & QUESTS" → STREAK + DAILY QUESTS (görevlerin evi Activity).
SK_FAZLASI = ["LFK", "TOKEN LAUNCH", "PVP ROYALE", "MERGE FALL", "BOARDS",
              "STREAK", "DAILY QUESTS", "INVITE & GIFT", "TRANSPARENCY", "SK WALLET",
              "SK INVENTORY"]
# M3-MIMARI-NOTU §2 · §8 I4-K
M3_CEKMECE = {"TOKEN LAUNCH": ".yol(.tokenLaunch)",
              "INVITE & GIFT": ".yol(.inviteGift)",
              "TRANSPARENCY": ".yol(.transparency)"}
# M4-MIMARI-NOTU §2.5 · §8.1 I5-0
M4_CEKMECE = {"LFK": ".yol(.lfk)",
              "PVP ROYALE": ".yol(.arenaRoyale)",
              "MERGE FALL": ".yol(.mergeFall)"}
# M2-MIMARI-NOTU §8.2 I3-k · §9 D2
# sk-streak-anatomi (2026-10-08): STREAK → SK'nin kendi sayfası (M0 `streak`);
# CH StreakHub Pro rayı STREAK çipinde kalır (`sk_streak_kapisi_guard` K4).
M2_CEKMECE = {"STREAK": ".yol(.skStreak)",
              "DAILY QUESTS": ".yol(.dailyQuests)",
              "SK WALLET": ".yol(.wallet)",
              "SK INVENTORY": ".yol(.inventory)"}
# I4-K2 · denetim EKSİLTME 2026-10-01
KABUK2_CEKMECE = {"BOARDS": ".yol(.skBoards)"}
# TI-0 (2026-10-08): 84 → 88 vaka (dört Train yolu); taban sayıya çekildi — yol
# silmek eksiltmedir, vakum onu da yakalar.
# D-a (2026-10-08): + dailyQuests = 89. sk-streak-anatomi: + skStreak = 90.
ASGARI_YOL = 90
DUNYA_KOKU = KABUK / "SKDunyaKoku.swift"
# yol → SKDunyaKoku'daki çizim ifadesi (kodda, yorumda değil)
KOK_OLARAK = {"signal": "Signal(onOpenMarket:", "lfa": "LFAPlayView()",
              "skEnvanter": "SKEnvanterKoku()"}
CEKMECE_SW = KABUK / "SKCekmece.swift"
KABUK_DURUMU = KABUK / "SKKabukDurumu.swift"
# C8 · satırın yolu → defter kaynağı (boşluksuz, `nabiz` switch'inden)
NABIZ = {
    ".yol(.activity)":       ".kategori(.activityHub)",
    ".yol(.dailyChallenge)": ".anahtar(.dailyChallenge)",
    ".yol(.highwayPass)":    ".anahtar(.seasonTiers)",
    ".yol(.liveEvents)":     ".anahtar(.liveEventJoin)",
    ".yol(.notifications)":  ".anahtar(.unreadNotices)",
    ".yol(.myOrders)":       ".anahtar(.openOrders)",
    ".yol(.dmInbox)":        ".dmOkunmamis",
}
ASGARI_KOK_SATIRI = 9


def _sokucu():
    spec = importlib.util.spec_from_file_location(
        "sk_kabuk_sozlesme_guard_sokucu", Path(__file__).with_name("sk_kabuk_sozlesme_guard.py"))
    # Nöbet modülü içe aktarılınca `sys.exit(main())` koşar; yalnız sökücüyü al.
    metin = Path(spec.origin).read_text(encoding="utf-8")
    bas = metin.index("def kodu_ayikla(")
    son = metin.index("\ndef ", bas + 1)
    alan: dict = {}
    exec(metin[bas:son], alan)
    return alan["kodu_ayikla"]


def _bl(metin: str, bas: str) -> str | None:
    """`bas`tan sonraki ilk `{`in dengeli içi (boşluksuz metinde)."""
    i = metin.find(bas)
    if i < 0:
        return None
    j = metin.find("{", i + len(bas) - 1)
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j + 1:k]
    return None


def kabuk2_yasalari(ayikla, dunya: str, cekmece: str, hata: list[str]) -> int:
    """C7–C9 (I4-K2). `dunya`/`cekmece` yorumu sökülmüş metinler."""
    bos = lambda t: re.sub(r"\s+", "", t)
    for f in (CEKMECE_SW, KABUK_DURUMU):
        if not f.exists():
            hata.append(f"C7 · VAKUM — {f.relative_to(KOK)} yok")
            return 0
    cw = bos(ayikla(CEKMECE_SW.read_text(encoding="utf-8")))
    kd = bos(ayikla(KABUK_DURUMU.read_text(encoding="utf-8")))

    # ── C7 · kök satırı ─────────────────────────────────────────────────
    kok_satiri = len(re.findall(r"hedef:\s*\.kok\b", dunya))
    if kok_satiri < ASGARI_KOK_SATIRI:
        hata.append(f"C7 · VAKUM — raylarda {kok_satiri} `.kok` satırı (≥ {ASGARI_KOK_SATIRI} beklenir)")
    if "SKCekmeceSatiri(ad:$0.ad,hedef:$0.hedef,dunya:dunya,pil:secenek.anahtar)" not in cw:
        hata.append("C7 · dünya bölümü satırı dünyasını/pilini taşımıyor — kök satırı nereye gideceğini bilmez")
    git = _bl(cw, "privatefuncgit(_satir:SKCekmeceSatiri){") or ""
    kok_dali = git.split("case.kok:", 1)[1].split("case.", 1)[0] if "case.kok:" in git else ""
    if "kapat({durum.dunyaKokuneGit(dunya,pil:pil,router:router)})" not in kok_dali:
        hata.append("C7 · `.kok` satırı dünyasının köküne GİTMİYOR ya da çekmeceyi kapatmıyor (ölü satır)")
    if ("case.yol(letyol):ifletsahip=SKCekmeceIcerigi.sahip(satir){kapat({durum.raydaAc(yol,"
            "dunya:sahip.dunya,pil:sahip.pil,router:router)})}else{kapat({yol.yurut(router)})}") not in git:
        hata.append("C7 · `.yol` satırı ekranı itmiyor (C10: sahibi varsa `raydaAc`, yoksa `yurut`)")
    if "hapticFeedback(style:.light)git(satir)" not in cw:
        hata.append("C7 · satır düğmesi `git(satir)` çağırmıyor")
    dk = _bl(kd, "funcdunyaKokuneGit(_dunya:SKDunya,pil:String?,router:MainFlowRouter){") or ""
    for parca, ne in (("cipSec(dunya,nil)", "açık çipi düşürmüyor"),
                      ("router.skYiginiBosalt(dunya.yigin)", "yığını boşaltmıyor"),
                      ("ifrouter.activeTab!=dunya.yigin{dunyaIste(dunya)}", "dünyayı istemiyor"),
                      ("ifletpil,dunya!=.pro{sec(dunya,pil)}", "pil tarafını seçmiyor")):
        if parca not in dk:
            hata.append(f"C7 · `dunyaKokuneGit` {ne}")

    # ── C8 · PULSE ──────────────────────────────────────────────────────
    nb = _bl(bos(cekmece), "staticfuncnabiz(_satir:SKCekmeceSatiri)->Nabiz?{") or ""
    baglar = set(re.findall(r"\.yol\(\.(\w+)\)", dunya) + re.findall(r"\.yol\(\.(\w+)\)", cekmece))
    for yol, kaynak in NABIZ.items():
        if f"case{yol}:return{kaynak}" not in nb:
            hata.append(f"C8 · PULSE · `{yol}` satırı `{kaynak}` defterine bağlı değil")
        if yol[6:-1] not in baglar:
            hata.append(f"C8 · PULSE · `{yol}` çekmecede satır değil — rozet boşa yanar")
    if "case.kokwheresatir.dunya==.pro:return.anahtar(.reforgeTrial)" not in nb:
        hata.append("C8 · PULSE · PRO kök satırı deneme rozetini taşımıyor (1.3 'Pro' satırı)")
    if "PulseMark(count:isaret.sayi,kind:isaret.tur)" not in cw:
        hata.append("C8 · PULSE · satır rozet çizmiyor (`PulseMark` yok)")
    if "PulseLedger.shared.refresh()" not in cw:
        hata.append("C8 · PULSE · çekmece açılınca defter tazelenmiyor")

    # ── C9 · kapı satırı ────────────────────────────────────────────────
    for parca, ne in (("letkapali=kapilar.kapali(satir.hedef)", "kapıyı ölçmüyor"),
                      ("letacik=satir.hedef.hazirMi&&!kapali", "kapalı satırı açık sayıyor"),
                      (".disabled(!acik)", "kapalı satır basılabiliyor"),
                      ('SKKabukMetin.t("kabuk.kapi.kapali")', "kapalı satıra rozet yazmıyor"),
                      ("kapilar.tazele()", "açılışta kapı kaynaklarını tazelemiyor")):
        if parca not in cw:
            hata.append(f"C9 · çekmece {ne} (`{parca}` yok)")

    # ── C10 · kendi rayı (dil-rol K8) ───────────────────────────────────
    cb = bos(cekmece)
    sahip = _bl(cb, "staticfuncsahip(_satir:SKCekmeceSatiri)->(dunya:SKDunya,pil:String?)?{") or ""
    for parca, ne in (("ifletd=satir.dunya{return(d,satir.pil)}", "dünya satırını kendi dünyasına bağlamıyor"),
                      ("ifskFazlasi.contains(where:{$0.ad==satir.ad}){return(skFazlasiDunyasi,nil)}",
                       "MORE · SK satırını sahip dünyaya bağlamıyor"),
                      ("returnnil", "sahipsiz (CH) satırı ayırmıyor")):
        if parca not in sahip:
            hata.append(f"C10 · `sahip` {ne}")
    if "staticletskFazlasiDunyasi:SKDunya=.terminal" not in cb:
        hata.append("C10 · MORE · SK sahibi Terminal değil (M0 `rows('left',MORE_SK)`)")
    ra = _bl(kd, "funcraydaAc(_yol:SKYol,dunya:SKDunya,pil:String?,router:MainFlowRouter){") or ""
    for parca, ne in (("letcip=SKRayKoku.cip(yol,dunya:dunya,pilDegeri:pilDegeri(dunya,", "rayın çipini sormuyor"),
                      ("self?.cipSec(dunya,cip.ad)", "rayda içeride açılan çipi dünya içinde seçmiyor"),
                      ("yol.yurut(router)", "raysız ekranı itmiyor"),
                      ("router.skYiginiBosalt(dunya.yigin)", "sahip dünyanın yığınını boşaltmıyor"),
                      ("ifcip!=nil{bekleyenAcilis=nilac()}else{bekleyenAcilis=ac}dunyaIste(dunya)",
                       "dünya değişirken itmeyi bekletmiyor ya da dünya içi çipi şimdi seçmiyor (X331)"),
                      ("ifletpil,dunya!=.pro{sec(dunya,pil)}", "pil tarafını seçmiyor")):
        if parca not in ra:
            hata.append(f"C10 · `raydaAc` {ne}")
    kk = KABUK / "SKKokKabuk.swift"
    kkm = bos(ayikla(kk.read_text(encoding="utf-8"))) if kk.exists() else ""
    if "durum.dunyaIstegiAlindi()durum.bekleyenAcilisiKos()" not in kkm:
        hata.append("C10 · `SKKokKabuk` dünya isteğinden sonra bekleyen açılışı koşmuyor")
    return kok_satiri


def main() -> int:
    for f in (YOL, DUNYA, CEKMECE):
        if not f.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {f.relative_to(KOK)} yok")
            return 1
    ayikla = _sokucu()
    ornek = ayikla('.yol(.a)\n// .yol(.hayalet)\n/* .yol(.hayalet2) */\n"x // y"\n')
    if "hayalet" in ornek or ".yol(.a)" not in ornek or '"x // y"' not in ornek:
        print("🔴 VAKUM — sökücü kendi sınavını geçemedi")
        return 1

    yol_kod = ayikla(YOL.read_text(encoding="utf-8"))
    m = re.search(r"enum SKYol\b[^{]*\{(.*?)@MainActor", yol_kod, re.S)
    if not m:
        print("🔴 VAKUM — `enum SKYol` gövdesi bulunamadı")
        return 1
    vakalar = re.findall(r"^\s*case\s+(\w+)\s*$", m.group(1), re.M)
    if len(vakalar) < ASGARI_YOL:
        print(f"🔴 VAKUM — `SKYol` {len(vakalar)} vaka (≥ {ASGARI_YOL} beklenir)")
        return 1

    dunya = ayikla(DUNYA.read_text(encoding="utf-8"))
    cekmece = ayikla(CEKMECE.read_text(encoding="utf-8"))
    baglar = re.findall(r"\.yol\(\.(\w+)\)", dunya) + re.findall(r"\.yol\(\.(\w+)\)", cekmece)
    if len(baglar) < ASGARI_YOL:
        print(f"🔴 VAKUM — `.yol(` isabeti {len(baglar)} (≥ {ASGARI_YOL} beklenir)")
        return 1

    hata: list[str] = []
    vs = set(vakalar)
    kok_kod = ayikla(DUNYA_KOKU.read_text(encoding="utf-8")) if DUNYA_KOKU.exists() else ""
    for v, cizim in KOK_OLARAK.items():
        if cizim not in kok_kod:
            hata.append(f"C1b · `SKYol.{v}` kök olarak sayılıyor ama `SKDunyaKoku` `{cizim}` çizmiyor")
    for v in vakalar:
        if v in KOK_OLARAK:
            continue
        if v not in baglar:
            hata.append(f"C1 · `SKYol.{v}` hiçbir rayda ve çekmecede yok — ekran ULAŞILAMAZ")
    for b in sorted(set(baglar) - vs):
        hata.append(f"C2 · `.yol(.{b})` `SKYol`da yok (hayalet yol)")

    fm = re.search(r"static let skFazlasi\s*:\s*\[SKCekmeceSatiri\]\s*=\s*\[(.*?)\n    \]", cekmece, re.S)
    if not fm:
        hata.append("C3 · `skFazlasi` listesi bulunamadı")
        fazla = {}
    else:
        satirlar = re.findall(r'ad:\s*"([^"]*)",\s*hedef:\s*(\.[^\n]*?)\),?\s*$', fm.group(1), re.M)
        adlar = [a for a, _ in satirlar]
        fazla = {a: re.sub(r"\s+", "", h) for a, h in satirlar}
        if adlar != SK_FAZLASI:
            hata.append(f"C3 · `skFazlasi` tabloyla aynı değil:\n        tablo: {SK_FAZLASI}\n        kod  : {adlar}")
    for ad, beklenen in M3_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C4 · çekmece › {ad} varışı `{fazla.get(ad)}` — M3 sözleşmesi `{beklenen}`")
    for ad, beklenen in M4_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C5 · çekmece › {ad} varışı `{fazla.get(ad)}` — M4 sözleşmesi `{beklenen}`")
    for ad, beklenen in M2_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C4b · çekmece › {ad} varışı `{fazla.get(ad)}` — M2 sözleşmesi `{beklenen}`")
    for ad, beklenen in KABUK2_CEKMECE.items():
        if fazla.get(ad) != beklenen:
            hata.append(f"C6 · çekmece › {ad} varışı `{fazla.get(ad)}` — kabuk 2 sözleşmesi `{beklenen}`")

    kok_satiri = kabuk2_yasalari(ayikla, dunya, cekmece, hata)

    if hata:
        print("🔴 SK ÇEKMECE KAPSAMI:")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ SK ÇEKMECE KAPSAMI: {len(vakalar)} `SKYol` vakasının hepsi rayda ya da çekmecede "
          f"(C1; {len(KOK_OLARAK)}'si dünya kökü C1b) · hayalet yol 0 (C2) · skFazlasi {len(SK_FAZLASI)} satır sırasıyla (C3) · "
          f"M3 çekmece varışı {len(M3_CEKMECE)} (C4) · M2 çekmece varışı {len(M2_CEKMECE)} (C4b) · M4 çekmece varışı {len(M4_CEKMECE)} (C5) · "
          f"kabuk 2 varışı {len(KABUK2_CEKMECE)} (C6) · {kok_satiri} kök satırı köke gider (C7) · PULSE {len(NABIZ)} satır (C8) · kapı satırı (C9) · kendi rayı (C10)")
    return 0


sys.exit(main())
