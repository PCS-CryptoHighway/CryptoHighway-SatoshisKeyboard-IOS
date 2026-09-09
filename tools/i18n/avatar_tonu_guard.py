#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AVATAR TONU — "sakinleştirme" dili KURULMAZ, antrenman dili KURULUR (indeks:11.8).

Kaynak: `10-pazarlama-oyuncu-bulma-plani.md` §2.2 (ikincil avatar — "odak
arayan rekabetçi"). Belge bu kitleyi tarif ederken bir TON YASAĞI koyuyor:

    "Bu avatara seslenirken brief'in ton yasağı geçerli — 'mindfulness /
     kişisel gelişim / meditasyon' kelimeleri KURULMAZ; kullanılacak
     çerçeve: antrenman, disiplin, tutanak, mertebe."

NİYE BU BİR CİLA DEĞİL: §2.2 kitlenin ürüne NİYE geldiğini de yazıyor —
*"Forest/Headspace denemiş, 'sakinleştirme' yaklaşımı ona YUMUŞAK gelmiş"*.
Yani sakinleştirme dili bu oyuncuyu çekmez, **kaçırır**. Ve §2.1'in birincil
avatarı zaten *"yine mi kazanç vaadi"* bıkkınlığıyla geliyor. Ton, bu üründe
bir zevk meselesi değil bir KİTLE meselesidir.

ÖLÇÜM (2026-09-09): on bir yasaklı kelimenin hepsi iki tabloda da **0**.
Ton bugün tutuyor — ama onu tutan hiçbir mekanizma YOKTU (`grep -rl mindful
tools/` → boş). Hatırlamak bir mekanizma değildir
([[feedback_hatirlamak_mekanizma_degil]]); bu nöbet o hatırlamayı çiviler.

Üç yasa:
  Y1  YASAK: "sakinleştirme/kişisel gelişim" sözlüğü iki tabloda da 0 kalır.
  Y2  ÇERÇEVE VAR: antrenman dili (TR: antrenman · disiplin · odak ·
      sıralama · rekor / EN: training · discipline · record · rank ·
      focus) tablolarda GERÇEKTEN geçer. Yalnız yokluğu
      ölçen bir kapı, sesi tamamen silinmiş bir uygulamada da yeşil yanar
      ([[feedback_vakum_basari]]).
  Y3  VAKUM: tablo okunamaz ya da anahtar sayısı çökmüşse KIRMIZI.

⚠ YORUMLAR SOYULUR. `.strings` dosyaları `/* … */` yorumları taşır ve bu depo
yasaklarını YORUMDA yazar — bu dosyanın kendi başlığı gibi. Yorumu koda
saymak, kuralı anlatan cümleyi ihlal sanmaktır
([[feedback_yorum_kodu_taklit_eder]]).
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TABLOLAR = {
    "EN": KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "TR": KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# §2.2 + brief §9.4 — kurulmayacak çerçeve.
#
# 🔴 KELİME SINIRI ŞART — MUTASYON ÖĞRETTİ: liste ilk yazımda düz metin
# araması yapıyordu ve `"zen "` jetonu Türkçe **`düzen`** kelimesinin içinde
# eşleşti. Mutasyon turunda kapı DOĞRU kırmızı yandı ama YANLIŞ SEBEPLE —
# ve yanlış sebeple kırmızı yanan bir mutasyon kanıt değildir
# ([[feedback_mutasyon_yesil_kalirsa]]). Daha ağırı: `düzen` yaygın bir
# kelimedir; bu jeton canlıda bir gün haksız alarm verir ve haksız alarm
# kapıyı öldürür.
# ⇒ Her jeton KELİME SINIRIYLA aranır. Kök eşleşmesi istenen jetonlar
#   (`mindful` → mindfulness, `meditat` → meditation) sonuna serbest ek alır;
#   tek başına anlamlı olanlar (`zen`) tam kelime aranır.
YASAK = (
    r"mindful\w*", r"meditat\w*", r"meditas\w*",
    r"kişisel gelişim", r"kisisel gelisim",
    r"self[- ]help", r"wellness", r"inner peace",
    r"iç huzur", r"ic huzur", r"zen", r"serenity", r"relaxation",
)
# Kurulacak çerçeve — ses tek kelimeyle taşınmaz, ÇOĞU bulunmalı.
#
# ⚠ ÇERÇEVE DİLE GÖRE AYRILIR VE EŞİK ÖLÇÜMDEN GELİR. İlk yazımda tek bir
# sekiz kelimelik liste kurdum ve eşiği 6 UYDURDUM ("herhâlde 8/8 geçer") —
# EN tablosunda Türkçe kelime aranmayacağı için kapı daha ilk koşuda haksız
# yere kırmızı yandı. Uydurulmuş eşik ölçülmüş kusurdan pahalıdır: yanlış
# alarm kapıyı öldürür ([[feedback_ham_sayi_yaniltir]]).
#
# ÖLÇÜM 2026-09-09 (isabet sayısı):
#   TR  antrenman 13 · disiplin 11 · odak 15 · sıralama 17 · rekor 11
#       (§2.2'nin yazdığı "tutanak" ve "mertebe" bu üründe KULLANILMIYOR —
#        kaynak belgenin kelimesi değil, ürünün KENDİ kelimesi çivilenir)
#   EN  training 12 · discipline 13 · record 21 · rank 55 · focus 37
CERCEVE = {
    "TR": ("antrenman", "disiplin", "odak", "sıralama", "rekor"),
    "EN": ("training", "discipline", "record", "rank", "focus"),
}
CERCEVE_ESIK = 4          # ölçüm: iki dilde de 5/5; eşik bir kelimelik payla 4
MIN_ANAHTAR = 500


def yorumsuz(metin: str) -> str:
    """`/* … */` bloklarını BOŞLUKLA değiştirir — satır sayısı korunur."""
    return re.sub(r"/\*.*?\*/", " ", metin, flags=re.S)


def main() -> int:
    tablolar = {}
    for dil, p in TABLOLAR.items():
        if not p.exists():
            print("🔴 VAKUM: %s tablosu yok (%s) — kapı ÖLÇEMEZ." % (dil, p.name))
            return 2
        ham = p.read_text(encoding="utf-8")
        kod = yorumsuz(ham)
        anahtar = len(re.findall(r'^\s*"(?:[^"\\]|\\.)*"\s*=', kod, re.M))
        if anahtar < MIN_ANAHTAR:
            print("🔴 VAKUM: %s tablosunda %d anahtar (beklenen ≥%d) — dosya "
                  "budanmış olabilir; 'ihlal yok' burada iyi haber DEĞİL."
                  % (dil, anahtar, MIN_ANAHTAR))
            return 2
        tablolar[dil] = kod

    ihlal = []

    # ═══ Y1 · YASAK ══════════════════════════════════════════════════════
    for dil, kod in tablolar.items():
        kucuk = kod.lower()
        for k in YASAK:
            desen = re.compile(r"(?<!\w)" + k + r"(?!\w)", re.I)
            m = desen.search(kucuk)
            if m:
                satir = kucuk[:m.start()].count("\n") + 1
                ihlal.append(
                    "%s tablosunda `%s` GEÇİYOR (satır ~%d, eşleşen: %r). §2.2 "
                    "bu çerçeveyi yasaklıyor: hedef oyuncu 'sakinleştirme' "
                    "yaklaşımını ZATEN denemiş ve YUMUŞAK bulmuş; bu dil onu "
                    "çekmez, KAÇIRIR."
                    % (dil, k, satir, m.group(0)))

    # ═══ Y2 · ÇERÇEVE VAR ════════════════════════════════════════════════
    for dil, kod in tablolar.items():
        kucuk = kod.lower()
        kelimeler = CERCEVE[dil]
        bulunan = [c for c in kelimeler if c in kucuk]
        if len(bulunan) < CERCEVE_ESIK:
            ihlal.append(
                "%s tablosunda antrenman çerçevesi ZAYIF: %d/%d kelime var "
                "(eşik %d) — bulunan: %s. Yalnız yasağı ölçen bir kapı, sesi "
                "tamamen silinmiş bir uygulamada da yeşil yanar."
                % (dil, len(bulunan), len(kelimeler), CERCEVE_ESIK,
                   " · ".join(bulunan) or "hiçbiri"))

    if ihlal:
        print("🔴 AVATAR TONU KAYMIŞ — %d kusur" % len(ihlal))
        for i in ihlal:
            print("  ✕ " + i)
        return 1

    print("✅ AVATAR TONU TEMİZ — %d yasaklı çerçeve kelimesinin 0'ı geçiyor · "
          "antrenman dili iki dilde de ayakta (eşik %d/%d, dile göre)"
          % (len(YASAK), CERCEVE_ESIK, len(CERCEVE["TR"])))
    return 0


sys.exit(main())
