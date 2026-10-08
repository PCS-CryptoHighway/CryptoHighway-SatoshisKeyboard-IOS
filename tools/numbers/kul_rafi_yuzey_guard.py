#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""KÜL RAFI — THE ASH SHELF · iOS YÜZEY SÖZLEŞMESİ nöbeti (2026-09-11).

═══ NİYE VAR ═══════════════════════════════════════════════════════════════
İçerik iki yerde zaten çivili: sunucu bildirimi (tests/icerik/kul-rafi-nobet.
test.ts, 8 yasa) ve iOS aynası (tools/numbers/kul_rafi_icerik_guard.py, Y0-Y7).
Bu nöbet ÜÇÜNCÜ katı çiviler: HAREKET + UX sözleşmesi
(ContentPacks/kul-rafi/kul-rafi-icerik.json). O dosya oyuncu metni taşımaz
(her etiket bir ANAHTARDIR), sunucunun yapısal gerçeklerini AYNALAR ve iOS'un
gerçek token/hareket sözlüğüne bağlanır. Bulunma sebebi ölçüldü:
2026-09-10 bildirimi nötr tarafı `textSecondary`/`surfaceNeutral` diye
adlandırmıştı — iOS'ta ikisi de YOK (Color.swift `static let` 0, colorset 0).
Sunucu nöbeti iOS deposunu OKUMAZ; o ölü ad yalnız burada görülebilirdi.

Denetlediği yüzey:
  ContentPacks/kul-rafi/kul-rafi-icerik.json                 (yüzey sözleşmesi)
  <sunucu>/src/content/kul-rafi/kul-rafi.icerik.ts           (tek gerçek kaynak)
  ContentPacks/kul-rafi/AshShelf.en.strings.pending           (anahtar varlığı)
  CryptoHighway/Localization/en.lproj/Localizable.strings     (canlı anahtar varlığı)
  CryptoHighway/Extensions&Enums/Color.swift + Assets.xcassets (token gerçekliği)
  CryptoHighway/Extensions&Enums/RDLMotion.swift               (hareket sözlüğü)
  CryptoHighway/**/*.swift                                      (host struct'ları)
  karne/perf-taban-2026-08-22/OLCUM.md                          (kare bütçesi tabanı)

═══ DOKUZ YASA + VAKUM ═════════════════════════════════════════════════════
 Z0  KANALSIZ İÇERİK YOK — her dokunuş hedefi ve her hareket anı sunucu
     KANALLAR kümesinden bir `kanal` taşır. Küme burada YENİDEN YAZILMAZ,
     kaynaktan okunur (üreteç).
 Z1  AYNA ≡ KAYNAK — `ayna_kontrolu` (kül tablosu · eşikler · kapı durum/token/
     ücretli · kazanım tokenları · sink · muafiyet) kaynaktan yeniden okunanla
     birebir. Aynada bir sayıyı elle düzeltmek KIRMIZI; doğru yol kaynaktır.
 Z2  TOKEN GERÇEK — kul-rafi'nin KULLANDIĞI her token adı (kapılar · eşikler ·
     METINLER · dokunuş hedefleri · KAZANIM kümesi) iOS'ta çözülür: Color.swift
     `static let <ad>` ya da Assets.xcassets colorset'inin Xcode üretilmiş
     sembolü. Paylaşılan SATIN_ALIM kümesindeki çözülmeyen adlar `⚠ BULGU` olarak
     BASILIR (kırmızı değil — kardeş bildirimler taşıyor); bir kul-rafi kalemi
     onlardan birini GİYERSE kırmızı.
 Z3  KAZANILAN ≠ SATIN ALINAN — KAZANIM dilli hedef KAZANIM token'ı, SATIN_ALIM
     dilli hedef nötr token giyer; kapıya bağlı hedefin dili ve token'ı kaynağın
     kapısıyla birebir (ücretli kaynak harcayan kapı ALTIN GİYEMEZ).
 Z4  HAREKET KAPISI — RDLMotion.swift `honest`/`akici` VAR; her an: token
     'yok' | 'host:<Struct>' (struct iOS'ta var) | 'RDLMotion.<t>' (`static let
     <t>: Animation` var); RDLMotion token'lı an ÖLÇÜLMEDEN URETILDI OLAMAZ
     (`olcum_kaniti` dosyası yoksa durum PARK-OLCUM); Reduce Motion hâli yazılı
     (boşluk değil); yaşam döngüsü yazılı; repeatForever ⇒ onDisappear +
     disablesAnimations; ses yalnız host'tan (izole ses YOK); ekran girişi
     başına ceremony ≤ 1.
 Z5  DOKUNUŞ — her hedef ≥44pt, VoiceOver rolü düğme, jest yalnız tap; etiket/
     ipucu alanları CÜMLE değil ANAHTAR: `ayna` kaynaklı anahtar `ash.` ile
     başlar ve EN aynasında VAR, `canli` kaynaklı anahtar canlı EN tablosunda
     VAR; üç kapının üçü de birer hedef; devre dışı hedef sebep anahtarı taşır.
 Z6  LFA DOKUNULMAZ — yüzey kökü kaynaktaki her METINLER yüzeyinin ÖNEKİ, kök
     'LFA' içermez; `lfa_temas` ve `tap_zone` 'SIFIR' ile başlar.
 Z7  PARK ≡ UX — kaynakta PARK olan kapının hedefi devre dışı + sebep anahtarı
     `ash.gate.<id>.parked`; CANLI kapının hedefi devre dışı DEĞİL — tek istisna
     KAPSAMLI AÇIK kapı: `devre_disi: "kapsam"` + `ash.gate.<id>.scope`.
     Z7b: sunucu `kul-kaynagi.ts`te `<kapı>Kapisi` kararı olan kapı "kapsam" olmak
     ZORUNDA (karar dosyası okunamazsa kırmızı).
 Z8  ÖLÇÜM DÜRÜSTLÜĞÜ — herhangi bir an PARK-OLCUM ya da kapı PARK ise üst
     `durum` PARK-OLCUM; `hareket.taban_dosyasi` diskte VAR ve dayanak onu
     anar; kazanım eğrisi GÜN DEĞİL zincirle ölçülür (telemetri sıfır).
 VAKUM — 0 hedef / 0 an / 0 çözülen token / 0 ayna anahtarı / 0 kanal ⇒ yeşil YALAN.

═══ ÖRTÜLER (yalnız mutasyon sınavı için — canlı koşumda YOK) ═════════════
  KUL_RAFI_YUZEY_JSON      sözleşme .json yolu
  KUL_RAFI_KAYNAK          bildirim .ts yolu
  KUL_RAFI_BEKLEYEN_DIZIN  bekleyen üçlünün dizini (EN aynası)
  KUL_RAFI_CANLI_EN        canlı EN Localizable yolu
  KUL_RAFI_COLOR_SWIFT     Color.swift yolu
  KUL_RAFI_XCASSETS        Assets.xcassets kökü
  KUL_RAFI_RDLMOTION       RDLMotion.swift yolu
  KUL_RAFI_SWIFT_KOK       host struct'larının aranacağı kök
  KUL_RAFI_TABAN_KOK       `taban_dosyasi` göreli yolunun kökü
Her örtü çıktıda `⚠ ÖRTÜ` satırıyla BASILIR; örtülü koşum kanonik koşum değildir.

═══ MUTASYON KANITI (karne/kul-rafi/yuzey-* + ContentPacks/kul-rafi/yuzey-mutasyon-karnesi-*.txt) ═
  MZ1  hedef kanalsız                                   → 🔴 Z0
  MZ2  ayna kül tablosu Primal 4→5                       → 🔴 Z1
  MZ3  kaynak+ayna: SACRIFICE 'surfaceNeutral' (ölü ad)  → 🔴 Z2 (bugünün kusuru)
  MZ4  kaynak+ayna: SACRIFICE brandGold giyer            → 🔴 Z3
  MZ5  .reveal anı ölçülmeden URETILDI                   → 🔴 Z4
  MZ6  statik an repeatForever, onDisappear yok          → 🔴 Z4
  MZ7  token RDLMotion.bounce (sözlükte yok)             → 🔴 Z4
  MZ8  KEEP 40pt                                         → 🔴 Z5
  MZ9  SACRIFICE etiketi aynada olmayan anahtar          → 🔴 Z5
  MZ10 yüzey kökü LFA'ya taşınır                         → 🔴 Z6
  MZ11 SPLIT hedefi kapsamını kaybeder (sunucu KAPSAMLI) → 🔴 Z7 (Z7b)
  MZ12 üst durum URETILDI (an PARK-OLCUM iken)            → 🔴 Z8
  MZ13 taban dosyası olmayan yola çevrilir                → 🔴 Z8
  MZ14 hedef okuyucu körleştirilir (VAKUM)                → 🔴 (yeşil DÖNMEMELİ)
  MK1  JSON anahtar sırası + `_not` alanları               → 🟢 KALMALI
  MK2  bir anın serbest metni yeniden yazılır             → 🟢 KALMALI
  MK3  kaynakta TR eşik adı değişir                        → 🟢 KALMALI
"""
import importlib.util
import json
import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAPSAM_KARARI = "src/features/user/item/kul-kaynagi.ts"   # SPLIT kapsamının TEK karar yeri (sunucu)
PAKET = KOK / "ContentPacks/kul-rafi"
URETEC_YOLU = PAKET / "gen_kul_rafi_strings.py"

DIZE = re.compile(r'^\s*(?:/\*[^*]*\*/\s*)*"(?P<anahtar>[^"]+)"\s*=\s*"(?:[^"\\]|\\.)*"\s*;')
KAPI_ADLARI = ("KEEP", "SPLIT", "SACRIFICE")
GECERLI_DURUM = {"URETILDI", "PARK-OLCUM"}
BOS_REDUCE = {"", "yok", "boş", "bos", "none", "hidden", "gizli", "-", "—"}


def _gorunen_yol(p):
    """Depo kökünün adı + göreli yol: karne ve çıktı kişisel yol (ev dizini) taşımaz."""
    p = Path(p)
    kok = next((k for k in p.parents if (k / ".git").exists()), None)
    return f"{kok.name}/{p.relative_to(kok)}" if kok else p.name


def ortu(ad, varsayilan):
    v = os.environ.get(ad)
    if v:
        print(f"⚠ ÖRTÜ {ad}={v}")
        return Path(v)
    return varsayilan


def uretec_yukle():
    spec = importlib.util.spec_from_file_location("gen_kul_rafi_strings", URETEC_YOLU)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def kaynak_ek_oku(uretec, yol: Path) -> dict:
    """Üretecin okumadığı yapısal blokları aynı ayrıştırıcıyla söker."""
    ts = uretec.yorumsuz(yol.read_text(encoding="utf-8"))
    return {
        "kazanim": uretec.deger("[" + uretec.blok(ts, "KAZANIM_TOKENLARI") + "]"),
        "satin_alim": uretec.deger("[" + uretec.blok(ts, "SATIN_ALIM_TOKENLARI") + "]"),
        "sink": uretec.alanlar(uretec.blok(ts, "KUL_SINKI")),
        "muafiyet": uretec.alanlar(uretec.blok(ts, "MUAFIYET")),
    }


def xcode_sembolu(ad: str) -> str:
    """Assets.xcassets colorset adı → Xcode'un ürettiği Swift sembolü (kebab → camel)."""
    parcalar = [p for p in re.split(r"[^A-Za-z0-9]+", ad) if p]
    if not parcalar:
        return ad
    ilk = parcalar[0][:1].lower() + parcalar[0][1:]
    return ilk + "".join(p[:1].upper() + p[1:] for p in parcalar[1:])


def ios_tokenlari(color_swift: Path, xcassets: Path) -> set:
    tokenlar = set()
    if color_swift.exists():
        tokenlar |= set(re.findall(r"static\s+let\s+([A-Za-z_][A-Za-z0-9_]*)\s*[:=]", color_swift.read_text(encoding="utf-8", errors="replace")))
    if xcassets.exists():
        for cs in xcassets.rglob("*.colorset"):
            ad = cs.name[: -len(".colorset")]
            tokenlar.add(ad)
            tokenlar.add(xcode_sembolu(ad))
    return tokenlar


def anahtarlari_oku(yol: Path) -> set:
    if not yol.exists():
        return set()
    return {m.group("anahtar") for m in (DIZE.match(s) for s in yol.read_text(encoding="utf-8", errors="replace").splitlines()) if m}


def struct_var_mi(swift_kok: Path, ad: str, onbellek: dict) -> bool:
    if ad in onbellek:
        return onbellek[ad]
    desen = re.compile(r"\bstruct\s+" + re.escape(ad) + r"\b")
    bulundu = False
    if swift_kok.exists():
        for s in swift_kok.rglob("*.swift"):
            try:
                if desen.search(s.read_text(encoding="utf-8", errors="replace")):
                    bulundu = True
                    break
            except OSError:
                continue
    onbellek[ad] = bulundu
    return bulundu


def kosu():
    ihlaller, bulgular = [], []
    sayac = {"hedef": 0, "an": 0, "token": 0, "ayna_anahtar": 0, "kanal": 0}
    uretec = uretec_yukle()

    yuzey_yolu = ortu("KUL_RAFI_YUZEY_JSON", PAKET / "kul-rafi-icerik.json")
    bekleyen = ortu("KUL_RAFI_BEKLEYEN_DIZIN", PAKET)
    canli_en = ortu("KUL_RAFI_CANLI_EN", KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings")
    color_swift = ortu("KUL_RAFI_COLOR_SWIFT", KOK / "CryptoHighway/Extensions&Enums/Color.swift")
    xcassets = ortu("KUL_RAFI_XCASSETS", KOK / "CryptoHighway/Assets.xcassets")
    rdl_yolu = ortu("KUL_RAFI_RDLMOTION", KOK / "CryptoHighway/Extensions&Enums/RDLMotion.swift")
    swift_kok = ortu("KUL_RAFI_SWIFT_KOK", KOK / "CryptoHighway")
    taban_kok = ortu("KUL_RAFI_TABAN_KOK", KOK)
    kaynak_ortu = os.environ.get("KUL_RAFI_KAYNAK")
    if kaynak_ortu:
        print(f"⚠ ÖRTÜ KUL_RAFI_KAYNAK={kaynak_ortu}")

    # ── sözleşme ──────────────────────────────────────────────────────────
    if not yuzey_yolu.exists():
        return [f"Z1 · yüzey sözleşmesi YOK: {_gorunen_yol(yuzey_yolu)}"], sayac, bulgular
    try:
        soz = json.loads(yuzey_yolu.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        return [f"Z1 · yüzey sözleşmesi JSON değil: {e}"], sayac, bulgular
    hedefler = list((soz.get("ux") or {}).get("dokunus_hedefleri") or [])
    anlar = list((soz.get("hareket") or {}).get("anlar") or [])
    sayac["hedef"], sayac["an"] = len(hedefler), len(anlar)

    # ── kaynak ────────────────────────────────────────────────────────────
    bildirim, ek = None, None
    try:
        kaynak = uretec.kaynak_bul(kaynak_ortu)
        bildirim = uretec.bildirim_oku(kaynak)
        ek = kaynak_ek_oku(uretec, kaynak)
        sayac["kaynak"] = _gorunen_yol(kaynak)   # depo adı + göreli yol: çıktı (ve karne) kişisel yol taşımaz
    except uretec.Hata as e:
        ihlaller.append(f"Z1 · kaynak OKUNAMADI: {e}")
    kanallar = set(bildirim["kanallar"]) if bildirim else set()
    sayac["kanal"] = len(kanallar)
    kazanim = list(ek["kazanim"]) if ek else []
    satin_alim = list(ek["satin_alim"]) if ek else []
    kapilar = {g["kimlik"]: g for g in bildirim["kapilar"]} if bildirim else {}

    # ── Z0 · KANAL ────────────────────────────────────────────────────────
    for h in hedefler:
        if not h.get("kanal") or h.get("kanal") not in kanallar:
            ihlaller.append(f"Z0 · hedef `{h.get('ad')}` kanalsız ya da kanal kümede yok: {h.get('kanal')!r}")
    for a in anlar:
        if not a.get("kanal") or a.get("kanal") not in kanallar:
            ihlaller.append(f"Z0 · an `{a.get('an')}` kanalsız ya da kanal kümede yok: {a.get('kanal')!r}")

    # ── Z1 · AYNA ≡ KAYNAK ────────────────────────────────────────────────
    ayna = soz.get("ayna_kontrolu") or {}
    if bildirim and ek:
        if dict(ayna.get("kul_tablosu") or {}) != dict(bildirim["tablo"]):
            ihlaller.append(f"Z1 · kül tablosu aynada {ayna.get('kul_tablosu')} ≠ kaynakta {dict(bildirim['tablo'])}")
        kaynak_esik = {e["kimlik"]: e["kul"] for e in bildirim["esikler"]}
        if dict(ayna.get("esikler") or {}) != kaynak_esik:
            ihlaller.append(f"Z1 · eşikler aynada {ayna.get('esikler')} ≠ kaynakta {kaynak_esik}")
        for ad in KAPI_ADLARI:
            k, a = kapilar.get(ad), (ayna.get("kapilar") or {}).get(ad)
            if not k or not a:
                ihlaller.append(f"Z1 · kapı {ad} kaynakta ya da aynada YOK")
                continue
            for alan in ("durum", "token", "ucretliKaynakHarcar"):
                if a.get(alan) != k.get(alan):
                    ihlaller.append(f"Z1 · kapı {ad}.{alan}: ayna {a.get(alan)!r} ≠ kaynak {k.get(alan)!r}")
        if list(ayna.get("kazanim_tokenlari") or []) != kazanim:
            ihlaller.append(f"Z1 · kazanım tokenları: ayna {ayna.get('kazanim_tokenlari')} ≠ kaynak {kazanim}")
        sink_a, sink_k = ayna.get("sink") or {}, ek["sink"]
        for alan in ("hedef", "hedefTipi", "sarfKodu", "satilir", "tersYon"):
            if sink_a.get(alan) != sink_k.get(alan):
                ihlaller.append(f"Z1 · sink.{alan}: ayna {sink_a.get(alan)!r} ≠ kaynak {sink_k.get(alan)!r}")
        muaf_a, muaf_k = ayna.get("muafiyet") or {}, ek["muafiyet"]
        for alan in ("yontem", "tipAlani", "tipSembolu", "kodListesi"):
            if muaf_a.get(alan) != muaf_k.get(alan):
                ihlaller.append(f"Z1 · muafiyet.{alan}: ayna {muaf_a.get(alan)!r} ≠ kaynak {muaf_k.get(alan)!r}")

    # ── Z2 · TOKEN GERÇEK ─────────────────────────────────────────────────
    ios = ios_tokenlari(color_swift, xcassets)
    kullanilan = {}
    if bildirim:
        for g in bildirim["kapilar"]:
            kullanilan.setdefault(g.get("token"), set()).add(f"kapı {g['kimlik']}")
        for e in bildirim["esikler"]:
            kullanilan.setdefault(e.get("token"), set()).add(f"eşik {e['kimlik']}")
        for m in bildirim["metinler"]:
            kullanilan.setdefault(m.get("token"), set()).add(f"metin {m['kimlik']}")
    for t in kazanim:
        kullanilan.setdefault(t, set()).add("KAZANIM kümesi")
    for h in hedefler:
        kullanilan.setdefault(h.get("token"), set()).add(f"hedef {h.get('ad')}")
    for t, yerler in sorted(kullanilan.items(), key=lambda x: str(x[0])):
        if t in ios:
            sayac["token"] += 1
        else:
            ihlaller.append(f"Z2 · token `{t}` iOS'ta YOK (Color.swift static let / xcassets colorset) — kullanan: {', '.join(sorted(yerler))}")
    for t in satin_alim:
        if t not in ios and t not in kullanilan:
            bulgular.append(f"⚠ BULGU Z2 · paylaşılan SATIN_ALIM kümesinde iOS'ta çözülmeyen ad: `{t}` (kul-rafi kullanmıyor; kardeş bildirimler taşıyor)")

    # ── Z3 · KAZANILAN ≠ SATIN ALINAN ─────────────────────────────────────
    for h in hedefler:
        dil, t, ad = h.get("gorsel_dil"), h.get("token"), h.get("ad")
        if dil == "KAZANIM":
            if t not in kazanim:
                ihlaller.append(f"Z3 · hedef `{ad}` KAZANIM dilinde ama token KAZANIM kümesinde değil: {t!r}")
        elif dil == "SATIN_ALIM":
            if t in kazanim or t not in satin_alim:
                ihlaller.append(f"Z3 · hedef `{ad}` SATIN_ALIM dilinde ama nötr token giymiyor: {t!r}")
        else:
            ihlaller.append(f"Z3 · hedef `{ad}` görsel dili tanımsız: {dil!r}")
        kapi = h.get("kapi")
        if kapi:
            k = kapilar.get(kapi)
            if not k:
                ihlaller.append(f"Z3 · hedef `{ad}` kaynakta olmayan kapıya bağlı: {kapi}")
                continue
            beklenen_dil = "SATIN_ALIM" if k.get("ucretliKaynakHarcar") else "KAZANIM"
            if dil != beklenen_dil:
                ihlaller.append(f"Z3 · kapı {kapi} ücretli={k.get('ucretliKaynakHarcar')} ⇒ dil {beklenen_dil} olmalı, hedefte {dil}")
            if t != k.get("token"):
                ihlaller.append(f"Z3 · kapı {kapi} token'ı hedefte {t!r}, kaynakta {k.get('token')!r}")
            if k.get("ucretliKaynakHarcar") and t in kazanim:
                ihlaller.append(f"Z3 · ücretli kaynak harcayan kapı {kapi} ALTIN GİYEMEZ: {t}")

    # ── Z4 · HAREKET KAPISI ───────────────────────────────────────────────
    rdl_tokenlar, kapi_var = set(), False
    if rdl_yolu.exists():
        rdl = rdl_yolu.read_text(encoding="utf-8", errors="replace")
        rdl_tokenlar = set(re.findall(r"static\s+let\s+([A-Za-z_][A-Za-z0-9_]*)\s*:\s*Animation\b", rdl))
        kapi_var = bool(re.search(r"static\s+func\s+honest\s*\(", rdl)) and bool(re.search(r"static\s+func\s+akici\s*<", rdl) or re.search(r"static\s+func\s+akici\s*\(", rdl))
    if not kapi_var:
        ihlaller.append(f"Z4 · RDLMotion.honest / akici kapısı BULUNAMADI: {rdl_yolu}")
    onbellek = {}
    ceremony_toplam = 0
    for a in anlar:
        ad, t, durum = a.get("an"), str(a.get("token", "")), a.get("durum")
        if durum not in GECERLI_DURUM:
            ihlaller.append(f"Z4 · an `{ad}` durumu tanımsız: {durum!r} (URETILDI | PARK-OLCUM)")
        if t == "yok":
            pass
        elif t.startswith("host:"):
            if not struct_var_mi(swift_kok, t[len("host:"):], onbellek):
                ihlaller.append(f"Z4 · an `{ad}` host'u iOS'ta YOK: {t}")
            if a.get("ses") != "host":
                ihlaller.append(f"Z4 · an `{ad}` host taşıyor ama ses 'host' değil: {a.get('ses')!r}")
        elif t.startswith("RDLMotion."):
            if t[len("RDLMotion."):] not in rdl_tokenlar:
                ihlaller.append(f"Z4 · an `{ad}` RDLMotion sözlüğünde olmayan token: {t}")
            if durum == "URETILDI":
                kanit = a.get("olcum_kaniti")
                if not kanit or not (taban_kok / kanit).exists():
                    ihlaller.append(f"Z4 · an `{ad}` RDLMotion token'lı ve URETILDI ama ölçüm kanıtı YOK — ölçülmemiş maliyet eklenmez (PARK-OLCUM olmalı)")
        else:
            ihlaller.append(f"Z4 · an `{ad}` token biçimi tanımsız: {t!r} ('yok' | 'host:<Struct>' | 'RDLMotion.<t>')")
        if not t.startswith("host:") and a.get("ses") not in ("yok", None):
            ihlaller.append(f"Z4 · an `{ad}` izole ses taşıyor: {a.get('ses')!r} — ses yalnız host'tan")
        rm = str(a.get("reduce_motion", "")).strip()
        if len(rm) < 20 or rm.lower() in BOS_REDUCE:
            ihlaller.append(f"Z4 · an `{ad}` Reduce Motion hâli yazılı değil (boşluk değil, dürüst hâl): {rm!r}")
        if len(str(a.get("yasam_dongusu", "")).strip()) < 12:
            ihlaller.append(f"Z4 · an `{ad}` yaşam döngüsü yazılı değil")
        if not str(a.get("kare_butcesi_ms", "")).strip():
            ihlaller.append(f"Z4 · an `{ad}` kare bütçesi yazılı değil")
        if not isinstance(a.get("travel"), bool):
            ihlaller.append(f"Z4 · an `{ad}` travel bool değil")
        if a.get("tekrar") == "repeatForever":
            if a.get("durdurma") != "onDisappear" or a.get("snap") != "disablesAnimations":
                ihlaller.append(f"Z4 · an `{ad}` repeatForever ama onDisappear/disablesAnimations yok")
        elif a.get("tekrar") not in ("yok", None):
            ihlaller.append(f"Z4 · an `{ad}` tekrar biçimi tanımsız: {a.get('tekrar')!r}")
        ceremony_toplam += int(a.get("ekran_girisi_ceremony") or 0)
    if ceremony_toplam > 1:
        ihlaller.append(f"Z4 · ekran girişi başına ceremony EN FAZLA BİR (RDL yasa 2) — {ceremony_toplam}")

    # ── Z5 · DOKUNUŞ ──────────────────────────────────────────────────────
    ayna_anahtarlari = anahtarlari_oku(bekleyen / uretec.EN_AD)
    canli_anahtarlar = anahtarlari_oku(canli_en)
    sayac["ayna_anahtar"] = len(ayna_anahtarlari)
    if not canli_anahtarlar:
        ihlaller.append(f"Z5 · canlı EN tablosu okunamadı: {canli_en}")
    gorulen_kapilar = []
    for h in hedefler:
        ad = h.get("ad")
        if not isinstance(h.get("min_pt"), (int, float)) or h.get("min_pt") < 44:
            ihlaller.append(f"Z5 · hedef `{ad}` hedef alanı <44pt: {h.get('min_pt')!r}")
        if h.get("voiceover_rol") != "düğme":
            ihlaller.append(f"Z5 · hedef `{ad}` VoiceOver rolü düğme değil: {h.get('voiceover_rol')!r}")
        if h.get("jest") != "tap":
            ihlaller.append(f"Z5 · hedef `{ad}` tap dışı jest: {h.get('jest')!r}")
        kaynak_turu = h.get("anahtar_kaynagi", "ayna")
        etiketler = list(h.get("etiket_anahtarlari") or [])
        if not etiketler:
            ihlaller.append(f"Z5 · hedef `{ad}` etiket anahtarı yok")
        for anahtar in etiketler + list(h.get("ipucu_anahtarlari") or []):
            if " " in anahtar or not re.fullmatch(r"[A-Za-z0-9_.]+", anahtar):
                ihlaller.append(f"Z5 · hedef `{ad}` etiketi CÜMLE, anahtar değil: {anahtar!r}")
                continue
            if kaynak_turu == "ayna":
                if not anahtar.startswith("ash."):
                    ihlaller.append(f"Z5 · hedef `{ad}` ayna anahtarı `ash.` ile başlamıyor: {anahtar}")
                elif anahtar not in ayna_anahtarlari:
                    ihlaller.append(f"Z5 · hedef `{ad}` anahtarı EN aynasında YOK: {anahtar}")
            elif kaynak_turu == "canli":
                if anahtar not in canli_anahtarlar:
                    ihlaller.append(f"Z5 · hedef `{ad}` canlı anahtarı EN tablosunda YOK: {anahtar}")
            else:
                ihlaller.append(f"Z5 · hedef `{ad}` anahtar kaynağı tanımsız: {kaynak_turu!r}")
        if h.get("devre_disi"):
            sebep = h.get("devre_disi_sebep_anahtari")
            if not sebep or sebep not in ayna_anahtarlari or sebep not in (h.get("ipucu_anahtarlari") or []):
                ihlaller.append(f"Z5 · hedef `{ad}` devre dışı ama sebep anahtarı aynada/ipucunda YOK: {sebep!r}")
        if h.get("kapi"):
            gorulen_kapilar.append(h["kapi"])
    for ad in KAPI_ADLARI:
        if gorulen_kapilar.count(ad) != 1:
            ihlaller.append(f"Z5 · kapı {ad} için tam BİR dokunuş hedefi olmalı, {gorulen_kapilar.count(ad)} var")
    if len(hedefler) < 4:
        ihlaller.append(f"Z5 · dokunuş hedefi sayısı {len(hedefler)} — üç kapı + raf en az dört")

    # ── Z6 · LFA DOKUNULMAZ ───────────────────────────────────────────────
    yuzey = soz.get("yuzey") or {}
    kok = str(yuzey.get("kok", ""))
    if not kok or "LFA" in kok.upper():
        ihlaller.append(f"Z6 · yüzey kökü boş ya da LFA'ya dokunuyor: {kok!r}")
    if bildirim:
        for m in bildirim["metinler"]:
            if m.get("kimlik") in uretec.MANTRA_KIMLIKLERI:
                continue
            if not str(m.get("yuzey", "")).startswith(kok):
                ihlaller.append(f"Z6 · kaynak metni `{m.get('kimlik')}` yüzeyi kökle başlamıyor: {m.get('yuzey')!r} ∉ {kok!r}")
    if not str(yuzey.get("lfa_temas", "")).startswith("SIFIR"):
        ihlaller.append("Z6 · yuzey.lfa_temas 'SIFIR' ile başlamıyor")
    if not str((soz.get("hareket") or {}).get("tap_zone", "")).startswith("SIFIR TEMAS"):
        ihlaller.append("Z6 · hareket.tap_zone 'SIFIR TEMAS' ile başlamıyor")

    # ── Z7 · PARK ≡ UX ────────────────────────────────────────────────────
    hedef_kapi = {h.get("kapi"): h for h in hedefler if h.get("kapi")}
    for ad, k in kapilar.items():
        h = hedef_kapi.get(ad)
        if not h:
            continue
        if k.get("durum") == "PARK":
            if not h.get("devre_disi") or h.get("devre_disi_sebep_anahtari") != f"ash.gate.{ad.lower()}.parked":
                ihlaller.append(f"Z7 · kapı {ad} kaynakta PARK ama hedef devre dışı değil ya da sebep anahtarı `ash.gate.{ad.lower()}.parked` değil")
        elif h.get("devre_disi") == "kapsam":
            # ÜÇÜNCÜ HÂL (2026-09-11): kapı KAPALI değil, KAPSAMLI açık. Düğme kapsam
            # dışındaki parçada sönük ama GİZLİ DEĞİL ve sebebi kapsam cümlesidir.
            # "Açık" demek yetmez — NEREDE açık olduğu oyuncuya yazılır; bu yüzden
            # kapsam anahtarı ZORUNLU ve adı `.scope` olmak zorunda (park ile karışmaz).
            if h.get("devre_disi_sebep_anahtari") != f"ash.gate.{ad.lower()}.scope":
                ihlaller.append(f"Z7 · kapı {ad} KAPSAMLI açık ama sebep anahtarı `ash.gate.{ad.lower()}.scope` değil")
        elif h.get("devre_disi"):
            ihlaller.append(f"Z7 · kapı {ad} kaynakta CANLI ama hedef devre dışı — bayat park")

    # Z7b · KAPSAM KARARI SUNUCUDA (2026-10-08, MZ11 kaçağı). Bildirim SPLIT'i
    # CANLI der; hangi parçada açık olduğu ise TEK karar yerinde yazılı:
    # `kul-kaynagi.ts#<kapı>Kapisi` (fails-closed). Böyle bir karar fonksiyonu
    # olan kapının hedefi "kapsam" OLMAK ZORUNDA — yoksa düğme her parçada açık
    # görünür, sunucu ödeme rayı olan parçada reddeder: ekran yalan söyler.
    # Karar dosyası okunamazsa bakılmayan yer yeşil sayılmaz.
    if bildirim is not None:
        # Karar dosyası GERÇEK sunucudan okunur (örtü yalnız bildirimi değiştirir:
        # MK3 kaynağı geçici kopyaya çevirir, kopyanın yanında karar dosyası yoktur).
        karar_ortu = os.environ.get("KUL_RAFI_KAPSAM_KARARI")
        try:
            gercek = uretec.kaynak_bul(None)
            karar_yolu = Path(karar_ortu) if karar_ortu else Path(str(gercek)[: -len(uretec.GORELI)]) / KAPSAM_KARARI
        except uretec.Hata:
            karar_yolu = Path(karar_ortu) if karar_ortu else None
        if karar_yolu is None or not karar_yolu.exists():
            ihlaller.append(f"Z7 · kapsam kararı ({KAPSAM_KARARI}) OKUNAMADI — kapsamlı kapı denetlenemedi")
        else:
            kapsamli = {a.upper() for a in re.findall(r"export function (\w+)Kapisi\(", karar_yolu.read_text(encoding="utf-8"))}
            sayac["kapsamli_kapi"] = len(kapsamli)
            if not kapsamli:
                ihlaller.append(f"Z7 · kapsam kararı ({KAPSAM_KARARI}) okundu ama `export function <kapı>Kapisi(` YOK — desen çürümüş olabilir")
            for ad in sorted(kapsamli & set(kapilar)):
                h = hedef_kapi.get(ad)
                if h is not None and h.get("devre_disi") != "kapsam":
                    ihlaller.append(f"Z7 · kapı {ad} sunucuda KAPSAMLI (`{ad.lower()}Kapisi`) ama hedef `devre_disi: \"kapsam\"` değil ({h.get('devre_disi')!r}) — düğme kapsam dışı parçada da açık görünür")

    # ── Z8 · ÖLÇÜM DÜRÜSTLÜĞÜ ─────────────────────────────────────────────
    park_var = any(a.get("durum") == "PARK-OLCUM" for a in anlar) or any(k.get("durum") == "PARK" for k in kapilar.values())
    if park_var and soz.get("durum") != "PARK-OLCUM":
        ihlaller.append(f"Z8 · park edilmiş an/kapı var ama üst durum {soz.get('durum')!r} — PARK-OLCUM olmalı")
    hareket = soz.get("hareket") or {}
    taban = str(hareket.get("taban_dosyasi", ""))
    if not taban or not (taban_kok / taban).exists():
        ihlaller.append(f"Z8 · kare bütçesi taban dosyası diskte YOK: {taban!r}")
    elif taban not in str(hareket.get("kare_butcesi_dayanak", "")):
        ihlaller.append("Z8 · kare_butcesi_dayanak taban dosyasını anmıyor")
    if not str((soz.get("kazanim_egrisi") or {}).get("olcu", "")).startswith("GÜN DEĞİL"):
        ihlaller.append("Z8 · kazanım eğrisi ölçüsü 'GÜN DEĞİL' ile başlamıyor — telemetri sıfırken gün uydurulmaz")

    return ihlaller, sayac, bulgular


def main():
    ihlaller, sayac, bulgular = kosu()
    print("═" * 74)
    print("KÜL RAFI — THE ASH SHELF · iOS yüzey sözleşmesi nöbeti")
    print(f"  hedef: {sayac.get('hedef', 0)} · an: {sayac.get('an', 0)} · çözülen token: {sayac.get('token', 0)} · ayna anahtarı: {sayac.get('ayna_anahtar', 0)} · kanal: {sayac.get('kanal', 0)}")
    print(f"  kaynak: {sayac.get('kaynak', '—')}")
    print("═" * 74)
    for b in bulgular:
        print(b)
    if ihlaller:
        for i in ihlaller:
            print(f"🔴 {i}")
        print(f"\n🔴 {len(ihlaller)} İHLAL")
        return 1
    if min(sayac.get("hedef", 0), sayac.get("an", 0), sayac.get("token", 0), sayac.get("ayna_anahtar", 0), sayac.get("kanal", 0)) == 0:
        print("🔴 VAKUM — hedef/an/token/ayna anahtarı/kanal taranmadı; yeşil bu hâlde anlamsızdır")
        return 1
    print(f"✅ TEMİZ — dokuz yasa tutuyor · {sayac['hedef']} hedef · {sayac['an']} an · {sayac['token']} token iOS'ta çözüldü")
    return 0


if __name__ == "__main__":
    sys.exit(main())
