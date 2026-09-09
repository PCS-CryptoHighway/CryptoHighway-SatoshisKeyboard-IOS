#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""EŞİK ANI SESSİZCE DÜŞMEZ — koç slot yarışı (PK-dil-17).

🔴 ÖLÇÜLEN KUSUR: LFA koçunun TEK slotu var ve `showCoachPrompt`
`guard !coachVisible else { return }` ile doluyken gelen HER cümleyi
sessizce düşürüyordu. Düşenler eşit değildi:

  • ORTAM — `coachTick`in saniyede bir dönen %18'lik zarı. Doktrin
    cümlesi, hiçbir mekanizmaya bağlı değil, her an tekrar gelir.
    Düşmesi bedava.
  • EŞİK — `canUltimate` · `canOmegatsu` · omegatsu penceresi kapanışı ·
    önceki oturumun rekorunu geçme ritüeli. Oyuncunun O ANDA yaptığı şeye
    bağlı, TEK ATIŞLIK; düşerse bir daha gelmez.

Zar bir saniye önce tuttuysa oyuncunun omegatsu penceresini açtığı an
SESSİZ kalıyordu — oyunun en anlamlı anı rastgele bir ortam cümlesine
yeniliyordu. Ve kaybın izi yoktu: düşen bir cümle hiçbir yere yazılmaz.

⚠ DEFTERİN İDDİASI YARIM DOĞRUYDU. Kalem *"doktrinin en ağır cümleleri
EŞİK ANINA değil %18'lik zara bağlı patlıyor"* diyordu. Ölçüm: eşik anları
ZATEN kendi havuzlarından konuşuyor (`coachUltimatePrompts` ·
`coachOmegatsuPrompts` · `coachOmegatsuConsumedPrompts` · ritüel). Kusur
"eşik konuşmuyor" değil, "eşiğin cümlesi ORTAMA yeniliyor"du.

Dört yasa:
  Y1  `showCoachPrompt` bir `esikAni` ayrımı taşır — ayrım yoksa iki sınıf
      cümle aynı kılıkta düşer ([[feedback_nonfatal_sayilmali]]).
  Y2  Dolu slotta EŞİK cümlesi KUYRUĞA yazılır (`coachPending`), ortam
      cümlesi düşer. Kuyruk yazımı erken dönüşten ÖNCE olmalı.
  Y3  Kuyruk BOŞALTILIR: gizlenme dalında `coachPending` okunup yeniden
      gösterilir — yazılıp hiç okunmayan kuyruk, kaybı gizlemenin ikinci
      adıdır ([[feedback_var_olmak_anlamli_degil]]).
  Y4  Dört EŞİK çağrısının DÖRDÜ de işaretli; ve `coachTick`in ORTAM
      çağrıları işaretli DEĞİL (işaretlenirse zar da kuyruğa girer ve
      koç sürekli konuşan bir gürültüye döner).

⚠ ÖNCELEME YASAK: görünen cümleyi ortasından kesmek o anı da bozar ve LFA
yüzeyinde iki revert geçmişi olan tam bu sınıf değişikliktir. Kapı bu
yüzden `coachVisible = true`ya giden ikinci bir yol ARAMAZ — kuyruk arar.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
VIEW = KOK / "CryptoHighway/View/Main/Game/LFAPlayView.swift"
EŞIK_HAVUZLARI = ("coachUltimatePrompts", "coachOmegatsuPrompts",
                  "coachOmegatsuConsumedPrompts")


def _yorum_soy(kaynak: str) -> str:
    cikti, i, n = [], 0, len(kaynak)
    durum, tirnak = "normal", ""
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
            if ch == '"':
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
        if ch == "\\":
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == tirnak:
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _govde(kod: str, imza: str):
    m = re.search(r"func\s+" + re.escape(imza) + r"\s*\(", kod)
    if not m:
        return None
    bas = kod.find("{", m.end())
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


def main() -> int:
    if not VIEW.exists():
        print("🔴 VAKUM: dosya yok — %s" % VIEW.relative_to(KOK))
        return 2
    kod = _yorum_soy(VIEW.read_text(encoding="utf-8"))
    govde = _govde(kod, "showCoachPrompt")
    if govde is None:
        print("🔴 VAKUM: `showCoachPrompt` gövdesi ayrıştırılamadı.")
        return 2
    tick = _govde(kod, "coachTick")
    if tick is None:
        print("🔴 VAKUM: `coachTick` gövdesi ayrıştırılamadı — ORTAM çağrıları "
              "ölçülemez.")
        return 2

    ihlal = []

    # ═══ Y1 · ayrım var mı ═══════════════════════════════════════════════
    if not re.search(r"\besikAni\s*:\s*Bool", kod):
        ihlal.append(
            "`showCoachPrompt` EŞİK/ORTAM ayrımı (`esikAni: Bool`) taşımıyor — "
            "ayrım yoksa tek-atışlık bir eşik cümlesi ile her an tekrar gelen "
            "bir ortam cümlesi aynı kılıkta düşer.")

    # ═══ Y2 · dolu slotta EŞİK kuyruğa, erken dönüşten ÖNCE ══════════════
    m_guard = re.search(r"guard\s+!coachVisible\s+else\s*\{", govde)
    if m_guard is None:
        ihlal.append(
            "`showCoachPrompt` içinde `guard !coachVisible` kapısı YOK — kapı "
            "yanlış gövdeyi ölçüyor ya da slot mantığı değişmiş.")
    else:
        blok_bas = govde.find("{", m_guard.start())
        d, blok_son = 0, None
        for j in range(blok_bas, len(govde)):
            if govde[j] == "{":
                d += 1
            elif govde[j] == "}":
                d -= 1
                if d == 0:
                    blok_son = j
                    break
        blok = govde[blok_bas:blok_son + 1] if blok_son else ""
        m_yaz = re.search(r"if\s+esikAni\b[^\n]*coachPending\s*=", blok)
        m_ret = re.search(r"\breturn\b", blok)
        if m_yaz is None:
            ihlal.append(
                "Dolu slotta EŞİK cümlesi KUYRUĞA yazılmıyor — tek-atışlık an "
                "sessizce düşer ve düşenin hiçbir izi kalmaz.")
        elif m_ret is not None and m_ret.start() < m_yaz.start():
            ihlal.append(
                "Kuyruk yazımı erken dönüşten SONRA — o satıra hiç ulaşılmaz.")

    # ═══ Y3 · kuyruk BOŞALTILIYOR mu ═════════════════════════════════════
    if not re.search(r"if\s+let\s+\w+\s*=\s*coachPending", govde):
        ihlal.append(
            "`coachPending` hiç OKUNMUYOR — yazılıp okunmayan kuyruk, kaybı "
            "gizlemenin ikinci adımıdır. Var olmak anlamlı olmak değildir.")
    elif not re.search(r"coachPending\s*=\s*nil", govde):
        ihlal.append(
            "`coachPending` boşaltılmıyor — aynı eşik cümlesi tekrar tekrar "
            "konuşur.")

    # ═══ Y4 · dört EŞİK çağrısı işaretli · ORTAM işaretli DEĞİL ══════════
    isaretli = len(re.findall(r"esikAni\s*:\s*true", kod))
    if isaretli != 4:
        ihlal.append(
            "EŞİK olarak işaretli çağrı sayısı %d, beklenen 4 (ultimate açıldı "
            "· omegatsu açıldı · omegatsu penceresi kapandı · rekor ritüeli). "
            "Eksik olan her biri sessizce düşmeye devam eder." % isaretli)
    for havuz in EŞIK_HAVUZLARI:
        if havuz not in kod:
            ihlal.append(
                "`%s` havuzu YOK — eşik anının kendi sesi kaybolmuş." % havuz)
    if re.search(r"esikAni\s*:\s*true", tick):
        ihlal.append(
            "`coachTick` ORTAM çağrısı EŞİK olarak işaretlenmiş — saniyede bir "
            "dönen zar kuyruğa girerse koç sürekli konuşan bir gürültüye "
            "döner ve gürültü uyarıyı öldürür.")

    if ihlal:
        print("🔴 EŞİK ANI SESSİZ DÜŞÜYOR — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ EŞİK ANI KORUNUYOR — %d eşik çağrısı işaretli · dolu slotta "
          "kuyruğa alınıyor · kuyruk gizlenme dalında boşaltılıyor · "
          "`coachTick` zarı ORTAM olarak kalıyor (önceleme YOK)" % isaretli)
    return 0


sys.exit(main())
