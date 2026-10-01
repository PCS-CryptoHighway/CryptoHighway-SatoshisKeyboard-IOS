#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""TME **ATTACK** BUTONUNUN ROTASI — sunucu ne yollarsa kart onu TANIMALI.

KUSUR (2026-09-08 ölçümü, indeks:5.1 · R6 teknik RET'i):
`tme.service.ts`de `ctaRoute` SABİT `'terminal'`di ve yanındaki yorum kendi
kuralını yazıyordu:

    "`tickTme` YALNIZ iki yerden çağrılıyor … Çağrı noktaları artarsa bu satır
     ONLARA GÖRE dallanır — sabit kalırsa sessizce yanlışa döner."

Çağrı noktaları **2 → 4** oldu (`lfa.socket.ts:237` OMEGATSU_COMPLETE eklendi),
satır dallanmadı. Yani kart, hareketin üretildiği ÜÇ kapıdan yalnız
sonuncusunu gösteriyordu ve doktrinin İLK halkasını (odak) hiç anmıyordu.
Kural bir YORUMDA duruyordu; yorum korumaz ([[feedback_hatirlamak_mekanizma_degil]]).

BU NÖBET İKİ DEPOYU BİRDEN OKUR. Beş yasa:

  Y1  Sunucunun ürettiği HER rota değeri iOS kartında ELE ALINIR.
      (Elle alınmayan rota = CANLI ÖLÜ BUTON: iOS bilinmeyende `break` yapar.)
  Y2  HER hareket metriğinin bir kapısı vardır (`TME_METRIC_ROUTE` tam).
  Y3  Rota TÜRETİLİR — `ctaRoute:` üretim noktalarında dize LİTERALİ olamaz.
  Y4  Kartın gittiği sekme CANLI olmalı: `showLfaTab`/`showActivityTab`
      `false` ise o sekmeye rotalamak ölü butondur (C-15 mührü).
  Y5  Bilinmeyen rota dalı KORUNUR (`default:` → uydurma varış YOK).

⚠ SUNUCU BULUNAMAZSA KIRMIZI, ATLAMA YOK — "ölçemedim" ile "doğru" aynı şekle
sahip olamaz ([[feedback_vakum_basari]]).
"""
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
KART = "CryptoHighway/Components/TrueMind/TrueMindCard.swift"
TAB = "CryptoHighway/View/MainTabView.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")
SUNUCU_DOSYA = "src/features/tme/tme.service.ts"

# `case "lfa":` — Swift switch kolu. Yorumdaki `"lfa"` YAKALANMAZ çünkü
# desen `case` anahtar kelimesini ZORUNLU kılar ([[feedback_yorum_kodu_taklit_eder]]).
#
# 🔴 VE YALNIZ ROTA SWITCH'İNİN GÖVDESİNDE ARANIR. İlk yazımım dosyanın
#    TAMAMINDA arıyordu ve `debtAccent` switch'inin `case "brandRed":` kolları
#    da sayılıyordu: "4 rota ele alınıyor" diyordu, gerçek 2. Bir dizenin
#    dosyada BULUNMASI onun O ROLDE olduğunu göstermez
#    ([[feedback_varlik_sorgusu_kordur]]).
SWIFT_CASE = re.compile(r'^\s*case\s+"([a-zA-Z0-9_]+)"\s*:', re.M)


def _switch_govdesi(kod: str, basli: str):
    """`switch <basli> {` … eşleşen `}` — girintiden BAĞIMSIZ."""
    yer = kod.find(basli)
    if yer == -1:
        return None
    bas = kod.find("{", yer)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None
# `ctaRoute: <şu>` — sunucu üretim noktaları.
CTA_URETIM = re.compile(r"ctaRoute:\s*([^,\n]+)")


def _yorum_soy_ts(kaynak: str) -> str:
    """TS blok/satır yorumlarını ve dize içeriğini KORUYARAK yorumları siler."""
    cikti, i, n = [], 0, len(kaynak)
    durum = "normal"
    while i < n:
        ch = kaynak[i]
        iki = kaynak[i:i + 2]
        if durum == "normal":
            if iki == "/*":
                durum, i = "blok", i + 2
                continue
            if iki == "//":
                durum, i = "satir", i + 2
                continue
            if ch in "\"'`":
                durum, tirnak = "dize", ch
                cikti.append(ch)
                i += 1
                continue
            cikti.append(ch)
            i += 1
            continue
        if durum == "blok":
            if iki == "*/":
                durum, i = "normal", i + 2
            else:
                if ch == "\n":
                    cikti.append(ch)
                i += 1
            continue
        if durum == "satir":
            if ch == "\n":
                durum = "normal"
                cikti.append(ch)
            i += 1
            continue
        # dize
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _yorum_soy_swift(kaynak: str) -> str:
    return _yorum_soy_ts(kaynak)


def _liste(kod: str, ad: str):
    """`export const AD = [ 'a', 'b' ] as const;` → ['a','b'] (sıra KORUNUR)."""
    m = re.search(r"\b" + ad + r"\b\s*=\s*\[(.*?)\]", kod, re.S)
    if not m:
        return None
    return re.findall(r"['\"]([A-Za-z0-9_]+)['\"]", m.group(1))


def _tablo(kod: str, ad: str):
    """`export const AD: Record<..> = { K: 'v', ... };` → {K: v}."""
    m = re.search(r"\b" + ad + r"\b\s*:[^=]*=\s*\{(.*?)\n\}", kod, re.S)
    if not m:
        return None
    return dict(re.findall(r"([A-Za-z0-9_]+)\s*:\s*['\"]([A-Za-z0-9_]+)['\"]", m.group(1)))


def main() -> int:
    kart_p = KOK / KART
    tab_p = KOK / TAB
    if not kart_p.exists() or not tab_p.exists():
        print(f"🔴 VAKUM: kart ya da sekme dosyası yok — {KART} / {TAB}")
        return 2

    sunucu = None
    for kok in SUNUCU_ADAYLARI:
        p = kok / SUNUCU_DOSYA
        if p.exists():
            sunucu = p
            break
    if sunucu is None:
        print("🔴 VAKUM: sunucu dosyası bulunamadı — " + SUNUCU_DOSYA)
        print("   Ölçemeyen bir nöbet YEŞİL YANMAZ; iki depo da yerinde olmalı.")
        return 2

    ts = _yorum_soy_ts(sunucu.read_text(encoding="utf-8"))
    kart = _yorum_soy_swift(kart_p.read_text(encoding="utf-8"))
    tabkod = _yorum_soy_swift(tab_p.read_text(encoding="utf-8"))

    metrikler = _liste(ts, "TME_MOVEMENT_METRICS")
    rotalar = _liste(ts, "TME_CTA_ROUTES")
    tablo = _tablo(ts, "TME_METRIC_ROUTE")
    if not metrikler or not rotalar or tablo is None:
        print("🔴 VAKUM: sunucudan metrik/rota tablosu ayrıştırılamadı "
              f"(metrik={metrikler} rota={rotalar} tablo={tablo}).")
        return 2

    ihlal = []

    # ═══ Y2 · HER METRİĞİN KAPISI VAR ════════════════════════════════════
    for m in metrikler:
        if m not in tablo:
            ihlal.append(
                f"`{m}` hareket metriğinin KAPISI yok (`TME_METRIC_ROUTE`). "
                "Sayılan ama gösterilmeyen bir kapı, oyuncuya yanlış ekranı "
                "işaret eder.")
    for m, r in tablo.items():
        if r not in rotalar:
            ihlal.append(f"`{m}` → `{r}` rotası sözlükte YOK ({rotalar}).")

    # ═══ Y1 · SUNUCUNUN YOLLAYABİLDİĞİ HER ROTA KARTTA ELE ALINIR ════════
    govde = _switch_govdesi(kart, "switch h.ctaRoute")
    ele_alinan = set(SWIFT_CASE.findall(govde)) if govde else set()
    uretilebilir = {tablo[m] for m in metrikler if m in tablo}
    for r in sorted(uretilebilir):
        if r not in ele_alinan:
            ihlal.append(
                f"Sunucu `{r}` rotasını YOLLAYABİLİYOR ama `TrueMindCard` bu "
                "değeri ele almıyor → ATTACK butonu basılınca HİÇBİR ŞEY "
                "yapmaz. Canlı ölü buton, sessiz kayıptır.")

    # ═══ Y3 · ROTA TÜRETİLİR, LİTERAL DEĞİL ══════════════════════════════
    for ifade in CTA_URETIM.findall(ts):
        gov = ifade.strip()
        if gov.startswith("'") or gov.startswith('"'):
            ihlal.append(
                f"`ctaRoute: {gov}` — rota ELLE YAZILMIŞ. Sabit bir rota, çağrı "
                "noktaları değişince sessizce yanlışa döner; tam olarak bu "
                "kusur yaşandı. `tmeCtaRoute()` ile TÜRETİLMELİ.")

    # ═══ Y4 · GİDİLEN SEKME CANLI OLMALI ═════════════════════════════════
    olu = set()
    for m in re.finditer(r"let\s+show([A-Za-z]+)Tab\s*=\s*false", tabkod):
        olu.add(m.group(1)[0].lower() + m.group(1)[1:])
    for m in re.finditer(r"selectedBottomTab\s*=\s*\.([A-Za-z]+)", kart):
        if m.group(1) in olu:
            ihlal.append(
                f"Kart `.{m.group(1)}` sekmesine rotalıyor ama o sekme KAPALI "
                f"(`show{m.group(1)[0].upper()}{m.group(1)[1:]}Tab = false`) — "
                "varış yok, buton ölü. Enum'da case olması onu canlı yapmaz "
                "([[feedback_var_olmak_anlamli_degil]]).")

    # ═══ Y5 · BİLİNMEYEN ROTA DALI KORUNUR ═══════════════════════════════
    if not govde:
        ihlal.append(
            "`switch h.ctaRoute` bloğu bulunamadı — rota dallanması SÖKÜLMÜŞ "
            "olabilir; tek `if` bir kapıyı ele alır, ötekini sessizce düşürür.")
    elif "default:" not in govde:
        ihlal.append(
            "`switch h.ctaRoute` içinde `default:` yok — sunucu yeni bir rota "
            "yollarsa derleyici değil OYUNCU öğrenir. Uydurma varış YOK "
            "kuralının taşıyıcısı bu daldır.")

    if ihlal:
        print("🔴 TME ATTACK ROTASI KIRIK")
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print(f"✅ ATTACK rotası tutuyor: {len(metrikler)} metriğin hepsi kapılı · "
          f"sunucu {sorted(uretilebilir)} yollayabilir, kart {len(ele_alinan)} "
          f"rotayı ele alıyor · literal rota 0 · kapalı sekmeye rota 0 · "
          "bilinmeyen rota dalı yerinde")
    return 0


sys.exit(main())
