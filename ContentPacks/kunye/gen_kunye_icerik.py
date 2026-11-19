#!/usr/bin/env python3
"""
KÜNYE — ÜÇ BLOK · veri tablosu ÜRETİCİSİ (2026-09-10 · kunye-uc-blok)

Tablo ELLE YAZILMAZ: eşya havuzu, dal kümesi ve kanal çapaları SUNUCU
kaynağından regex'le okunur ve `kunye-icerik.json` içine dökülür. Bir kaynak
okunamazsa üretim DURUR (vakum) — boş tablo "temiz tablo" değildir.

Okunan kaynaklar (kusak-0 sunucu worktree'si):
  · src/scripts/migrate-items.ts      → 23 kalem (20 non-consumable + 3 basic)
  · scripts/seed-{bushido,tempest,tetsu}-line.ts → 15 kimlik relic'i
  · src/features/items/item.blueprint.ts → ITEM_BLUEPRINTS anahtarları (8 dal)
  · src/features/reward/early-user-reward.service.ts → EARLY_USER_REWARD_ITEMS
  · src/features/lfa/lfa.drop.ts       → BASIC_CONSUMABLE_CODES (havuz süzgeci)

Kullanım: python3 ContentPacks/kunye/gen_kunye_icerik.py   (json'u yeniden yazar)
"""
from __future__ import annotations

import json
import pathlib
import re
import sys

IOS = pathlib.Path(__file__).resolve().parents[2]
SRV = pathlib.Path.home() / "Documents/CryptoH1/CryptoHighwayServer"
CIKTI = pathlib.Path(__file__).resolve().parent / "kunye-icerik.json"


def oku(rel: str) -> str:
    p = SRV / rel
    if not p.exists():
        print(f"🔴 VAKUM: kaynak yok — {p}")
        sys.exit(2)
    return p.read_text(encoding="utf-8")


def yorumsuz(s: str) -> str:
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)


# ── 1 · havuz (migrate-items.ts) ──────────────────────────────────────────────
migrate = yorumsuz(oku("src/scripts/migrate-items.ts"))
havuz: list[dict] = []
for m in re.finditer(
    r"\{\s*itemCode:\s*'([A-Z_0-9]+)',\s*name:\s*'([^']*)',\s*desc:\s*'([^']*)',\s*consumable:\s*(true|false),\s*gameSlug:\s*'([^']*)'",
    migrate,
):
    havuz.append({"kod": m.group(1), "ad": m.group(2), "aciklama": m.group(3),
                  "consumable": m.group(4) == "true", "oyun": m.group(5), "kaynak": "src/scripts/migrate-items.ts"})
if len(havuz) < 20:
    print(f"🔴 VAKUM: migrate-items.ts'ten {len(havuz)} kalem okundu (<20) — desen çürümüş olabilir")
    sys.exit(2)

# ── 1b · master seed (ULTIMATE_MASTER yalnız burada doğar) ────────────────────
# migrate-items.ts ULTIMATE_MASTER'ı TAŞIMAZ; abonelik masterı `master-items.seed.ts`
# ile seed'lenir. İlk üretim bunu kaçırdı ve dal kümesi 7 çıktı (8 olmalı) —
# tablo iki seed'in BİRLEŞİMİDİR, tekinin değil ([[feedback_yokluk_iddiasi]]).
master = yorumsuz(oku("src/seed/master-items.seed.ts"))
master_sayi = 0
for m in re.finditer(r"itemCode:\s*'([A-Z_]+)',\s*name:\s*'([^']*)'[^}]*?consumable:\s*(true|false)", master, flags=re.S):
    kod = m.group(1)
    if any(h["kod"] == kod for h in havuz):
        continue
    havuz.append({"kod": kod, "ad": m.group(2), "aciklama": "", "consumable": m.group(3) == "true",
                  "oyun": "lfa-core", "kaynak": "src/seed/master-items.seed.ts"})
    master_sayi += 1
if "ULTIMATE_MASTER" not in {h["kod"] for h in havuz}:
    print("🔴 VAKUM: ULTIMATE_MASTER hiçbir seed'de okunamadı — abonelik masterı havuzdan düşmüş olur")
    sys.exit(2)

# ── 2 · kimlik relic'leri (scripts/seed-*-line.ts) ────────────────────────────
hatlar = {"bushido": "BUSHIDŌ", "tempest": "TEMPEST", "tetsu": "TETSU"}
for hat, ad in hatlar.items():
    kaynak = yorumsuz(oku(f"scripts/seed-{hat}-line.ts"))
    sayi = 0
    for m in re.finditer(r"itemCode:\s*'([A-Z_]+)'[^}]*?name:\s*'([^']*)'", kaynak, flags=re.S):
        kod = m.group(1)
        if kod in ("GOLD", "FIRE_MASTER"):          # seed'in kendi yardımcı satırları
            continue
        if any(h["kod"] == kod for h in havuz):
            continue
        havuz.append({"kod": kod, "ad": m.group(2), "aciklama": "", "consumable": False,
                      "oyun": "identity", "hat": ad, "kaynak": f"scripts/seed-{hat}-line.ts"})
        sayi += 1
    if sayi != 5:
        print(f"🔴 VAKUM: {hat} hattından {sayi} relic okundu (5 bekleniyordu)")
        sys.exit(2)

# ── 3 · dal kümesi (ITEM_BLUEPRINTS) ──────────────────────────────────────────
blueprint = yorumsuz(oku("src/features/items/item.blueprint.ts"))
govde = blueprint[blueprint.index("ITEM_BLUEPRINTS"):]
dal_kumesi = re.findall(r"^\s{2}([A-Z_]+):\s*\{", govde, flags=re.M)
if len(dal_kumesi) != 8:
    print(f"🔴 VAKUM: ITEM_BLUEPRINTS {len(dal_kumesi)} anahtar (8 bekleniyordu)")
    sys.exit(2)

# ── 4 · erken-kullanıcı ve havuz süzgeci ──────────────────────────────────────
erken = yorumsuz(oku("src/features/reward/early-user-reward.service.ts"))
m = re.search(r"EARLY_USER_REWARD_ITEMS\s*=\s*\[([^\]]*)\]", erken)
erken_kodlar = re.findall(r"'([A-Z_]+)'", m.group(1)) if m else []
m2 = re.search(r"EARLY_USER_TOTAL_SLOTS\s*=\s*([\d_]+)", erken)
erken_kontenjan = int(m2.group(1).replace("_", "")) if m2 else None
dusus = yorumsuz(oku("src/features/lfa/lfa.drop.ts"))
m3 = re.search(r"BASIC_CONSUMABLE_CODES\s*=\s*\[([^\]]*)\]", dusus)
basic_kodlar = re.findall(r"'([A-Z_]+)'", m3.group(1)) if m3 else []
if not erken_kodlar or erken_kontenjan is None or not basic_kodlar:
    print("🔴 VAKUM: erken-kullanıcı listesi / kontenjan / basic süzgeci okunamadı")
    sys.exit(2)

# ── 5 · dal ROLÜ — her kodun sunucuda İŞLEYEN satırı (varlık değil, rol) ───────
ROL = {
    "ATACK_MASTER":    ("src/features/lfa/lfa.service.ts", r"itemCode === 'ATACK_MASTER'", "appliedCombo += effects.comboDamageBonus"),
    "APS_MASTER":      ("src/features/lfa/lfa.service.ts", r"itemCode === 'APS_MASTER'", "effects.cpsMasterLimit = Math.max"),
    "OMEGATSU_MASTER": ("src/features/lfa/lfa.service.ts", r"itemCode === 'OMEGATSU_MASTER'", "effects.mugetsuMultiplier = Math.max(effects.mugetsuMultiplier, level)"),
    "FIRE_MASTER":     ("src/features/lfa/lfa.service.ts", r"itemCode === 'FIRE_MASTER'", "effects.fireStackLimit = Math.max"),
    "PRISM_REFRACTOR": ("src/features/lfa/lfa.service.ts", r"itemCode === 'PRISM_REFRACTOR'", "effects.phaseMultiplierBonus += level"),
    "ULTIMATE_MASTER": ("src/features/lfa/lfa.service.ts", r"itemCode === 'ULTIMATE_MASTER'", "effects.p1xBonusPercent += stats.usdMultiplier"),
    "KEYBOARD":        ("src/features/leverage/deployment/deployment.service.ts", r"resolveKeyboardMultiplier", "KEYBOARD_REQUIRED"),
    "REFINE_MASTER":   ("src/features/refinement/refinement.service.ts", r"REFINE_FIRE_ITEM_CODE = 'REFINE_MASTER'", "REFINE_MASTER_INSUFFICIENT"),
}
for kod, (dosya, desen, ikinci) in ROL.items():
    k = yorumsuz(oku(dosya))
    if not re.search(desen, k) or ikinci not in k:
        print(f"🔴 VAKUM: {kod} dalı sunucuda ROL olarak bulunamadı ({dosya})")
        sys.exit(2)

# ── 6 · tablo ─────────────────────────────────────────────────────────────────
def kanallar(h: dict) -> list[str]:
    if h["consumable"]:
        return ["lfa-drop-basic", "siralama-dilimi-26-100"]
    k = ["lfa-drop", "siralama-dilimi"]
    if h["kod"] in erken_kodlar:
        k.append("erken-kullanici")
    return k

tablo = []
for h in sorted(havuz, key=lambda x: (x["consumable"], x["kod"] not in dal_kumesi, x["kod"])):
    dal = h["kod"] in dal_kumesi
    tablo.append({
        "kod": h["kod"],
        "ad": h["ad"],
        "kaynak": h["kaynak"],
        "consumable": h["consumable"],
        "hat": h.get("hat"),
        "dal": dal,
        "dalRolu": {"dosya": ROL[h["kod"]][0], "desen": ROL[h["kod"]][1], "isleyenSatir": ROL[h["kod"]][2]} if dal else None,
        # KARAR 133 (d) · #330: Copy Scroll malzeme → «tüketilir»; öteki consumable'lar bedel → «harcanır».
        "blok1": "kunye.effect." + h["kod"] if dal else (("kunye.effect.consumable.material" if h["kod"] == "REFINEMENT_COPY_SCROLL" else "kunye.effect.consumable") if h["consumable"] else "kunye.effect.none"),
        "blok2": "reforge-onizleme" if dal else (("yok-tuketilir" if h["kod"] == "REFINEMENT_COPY_SCROLL" else "yok-harcanir") if h["consumable"] else "kunye.ladder.noPath"),
        "blok3Set": h.get("hat"),
        "kanallar": kanallar(h),
    })

non_cons = [t for t in tablo if not t["consumable"]]
dalli = [t for t in non_cons if t["dal"]]

icerik = {
    "sistem": "kunye-uc-blok",
    "ad_EN": "THE CARD IS A CONTRACT",
    "ad_TR_govde": "künye — üç blok",
    "tur": "item-ailesi",
    "surum": "1",
    "tarih": "2026-09-10",
    "uretici": "ContentPacks/kunye/gen_kunye_icerik.py — tablo ELLE YAZILMADI; sunucu seed + blueprint + kanal dosyalarından regex'le üretildi, bir kaynak yoksa üretim durur.",
    "ilke": "Bir eşyanın künyesi bir REKLAM değil bir SÖZLEŞMEDİR: ne yaptığı, kilitli olanın şartı ve karşılığı aynı kartta, sayıyla yazılıdır. Vaat edilen her satırın arkasında işleyen bir dal vardır; kilitli satır silinmez, şartıyla gösterilir.",
    "mantra": {
        "id": "kunye.mantra",
        "EN": "A CARD IS A CONTRACT. EVERY LINE HAS A WORKING BRANCH BEHIND IT.",
        "K": True,
        "not": "Doktrin damgası — EN kanonik, TR tablosunda da EN kalır ([K]). Ekrana basılmaz; sicilin dilidir (KunyeUcBlok.swift başlığı + Kunye.strings)."
    },
    "yuzey": {
        "ekran": "Profile › Inventory › eşya satırı → ItemStageView (tam ekran sahne) › sicil bandı",
        "dokunus": 1,
        "montaj": "ItemStageView.bottomPanel → KunyeUcBlok(item:) — bandın ETKİ hücresinin YERİNE (aynı ekranda iki 'ne yapar' grameri yaşamaz); bant ViewThatFits ile sığmazsa kaydırılır",
        "bosDurum": "Misafir hesap 0. günde eşya taşımaz ⇒ künye AÇILMAZ (sahne yalnız sahip olunan satırdan açılır); envanterin kilitli vitrini LockedRelicTile gramerine düşer (silüet + kanal, tier iddiası yok)."
    },
    "_kanal_kumesi": {
        "aciklama": "KAPALI KÜME. Tablodaki her kalem buradan en az BİR kanal adı taşır (nöbet Y2). Her kanalın kanıtı VARLIK değil ROL sorgusudur: çağrı/kayıt/mount satırı sunucu deposunda aranır; bulunmazsa nöbet kırmızı.",
        "siralama-dilimi": {
            "ne": "Günlük 00:00 UTC (+haftalık pazartesi, +aylık ayın 1'i) ilk 25 → GARANTİLİ non-consumable eşya, RNG yok; ödül seviyesi rütbeyle gelir (1 → Primal 11010 · 2-3 → Ancient 1010 · 4-10 → Paragon 10 · 11-25 → Normal 0). 26-100 → Basic consumable.",
            "dosya": "src/workers/lfa-leaderboard-reward.worker.ts",
            "rol": ["startLFALeaderboardRewardWorker", "cron.schedule", "EARNED_RANK", "consumable: false"],
            "kayit": {"dosya": "src/workers/run-worker.ts", "rol": "startLFALeaderboardRewardWorker()"},
            "bayrak": "YOK",
            "olu_ikiz": "src/workers/lfa-cycle.worker.ts#executeDailyCycleReset — dosya dışında 0 çağrı (run-worker.ts: cron'ları kaldırıldı, duplicate-reward yarışı). Kanal SANILMAZ."
        },
        "lfa-drop": {
            "ne": "Omegatsu sonunda kademeli düşüş; non-consumable havuzun TAMAMINDAN rastgele eşya, önce tier sonra eşya seçilir (bu yüzden kart tier söylemez).",
            "dosya": "src/features/lfa/lfa.drop.ts",
            "rol": ["resolveTieredDrop", "consumable: false", "EARNED_DROP"],
            "oran": {"dosya": "src/features/lfa/lfa.config.ts", "rol": "BASE_DROP_RATES", "taban_yuzde_nonconsumable": 0.11079, "carpan": "1 + combo × 0.0001"},
            "bayrak": "YOK"
        },
        "lfa-drop-basic": {"ne": "Basic kademe (%1,00 taban) — GOLD / Boost Scroll / Copy Scroll.", "dosya": "src/features/lfa/lfa.drop.ts", "rol": ["BASIC_CONSUMABLE_CODES"], "bayrak": "YOK"},
        "siralama-dilimi-26-100": {"ne": "Rütbe 26-100 → rastgele Basic consumable.", "dosya": "src/workers/lfa-leaderboard-reward.worker.ts", "rol": ["consumableOnly: true"], "bayrak": "YOK"},
        "erken-kullanici": {
            "ne": "E-posta ile kayıt anında 3 eşya (RNG yok); kontenjan 10.000; misafir hesap ALMAZ (`if (!user?.email) return`).",
            "dosya": "src/features/reward/early-user-reward.service.ts",
            "rol": ["EARLY_USER_REWARD_ITEMS", "tryGrantEarlyUserReward", "EARNED_EVENT"],
            "kodlar": erken_kodlar,
            "kontenjan": erken_kontenjan,
            "bayrak": "YOK"
        },
        "reforge-onizleme": {
            "ne": "Blok ②'nin sayı kaynağı — eşyayı VERMEZ, merdivenin sıradaki basamağının bedelini/şansını/kurbanını OKUR. Sayı üretilmez; istek düşerse ekran susar.",
            "dosya": "src/features/refinement/refinement.route.ts",
            "rol": ["router.get('/preview/:userItemId'"],
            "mount": {"dosya": "src/app.ts", "rol": "app.use('/refinement', refinementRouter)"},
            "alanlar": ["currentTier", "nextTier", "p1xCost", "goldCost", "baseChance", "requiresSacrifice", "copyScrollAllowed", "refineFireRequired", "minSacrificeLevel", "effectiveChance", "isGuaranteed"],
            "bayrak": "YOK"
        }
    },
    "bloklar": [
        {"sira": 1, "id": "kunye.block.play", "EN": "IN PLAY", "TR": "OYUNDA",
         "kural": "Metin elle yazılmaz: cümle anahtarı `kunye.effect.<KOD>`, sayı SUNUCU motorunun uyguladığı sayı (KunyeEtkiDali.sayi). Dalsız eşya `kunye.effect.none` (dürüst sessizlik), consumable `kunye.effect.consumable`.",
         "dal_kumesi": dal_kumesi},
        {"sira": 2, "id": "kunye.block.ladder", "EN": "THE LADDER", "TR": "MERDİVEN",
         "kural": "Dört basamak SIRAYLA (STANDARD · PARAGON · ANCIENT · PRIMAL ANCIENT); kilitli basamak silinmez, şartı `kunye.ladder.state.after` ile yazılır; sıradaki basamağın sözleşmesi Reforge önizlemesinden OKUNUR.",
         "basamaklar": ["STANDARD +0→+9", "PARAGON +0→+999", "ANCIENT +0→+9999", "PRIMAL ANCIENT · MAX"]},
        {"sira": 3, "id": "kunye.block.hand", "EN": "IN HAND", "TR": "ELDE",
         "kural": "Kaç kopya serbest (ZeroLaw: ×0 basılmaz), yakılırsa ne olur (Reforge kurbanı, yalnız kendi adına), set yeri (IdentitySet.codes'tan türer), ve KANAL satırı: daha fazlası nereden gelir."}
    ],
    "kazanim_egrisi": {
        "dakika_0": "E-posta ile kayıt: 3 DOLU kart (FIRE_MASTER · KEYBOARD · REFINE_MASTER) — üçü de blok ①'de gerçek sayı basar; REFINE_MASTER sayesinde blok ② 0. günden CANLI (preview gerçek sayı döndürür). Kontenjan 10.000, 2026-09-06'da tüketilen 18. Misafir: BOŞ (LockedRelicTile silüeti).",
        "gun_1_0000_utc": "İlk sıralama dilimi: ilk 25'e garantili non-consumable eşya, seviyesi rütbeyle (blok ② basamağını da doldurur).",
        "lfa_drop_medyan_omegatsu": {"10000_combo": 313, "100000_combo": 57, "1000000_combo": 6},
        "formul": "p = 0.11079% × (1 + combo×0.0001); medyan = ln2 / p"
    },
    "hareket": {
        "durum": "PARK-OLCUM",
        "tasarlanan": "Basamak işaretinin RDLMotion.reveal (0.22 s easeOut, tek atış) ile bir kez oturması.",
        "neden_park": "Taban FPS/hitch ölçümü KIRMIZI (karne/perf-taban-2026-08-22: min 107 fps, hitch 14,5 ms/s) ve künye için 'sonra' örneği yok; ölçülmemiş maliyet eklenmez.",
        "reduce_motion": "Sevk edilen hâl = hareketsiz hâl; bant ItemStageView.bandIn tek-atış girişini miras alır (kapı sahnenindir).",
        "yasam_dongusu": "repeatForever yok ⇒ onDisappear borcu yok. Nöbet Y9: ÖLÇÜM BORCU açıkken dosyaya animasyon sembolü giremez.",
        "kare_butcesi": "Sınıf: gölge/blur/gradyan/Canvas/TimelineView YOK — düz metin + RoundedRectangle dolgu. Sayı YOK; sayı olmadan efekt girmez."
    },
    "sayilar": {"havuz_nonconsumable": len(non_cons), "dalli": len(dalli), "dalsiz": len(non_cons) - len(dalli), "consumable": len(tablo) - len(non_cons),
                "dal_yuzdesi": round(100 * len(dalli) / len(non_cons), 1)},
    "tablo": tablo,
}

CIKTI.write_text(json.dumps(icerik, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"✅ kunye-icerik.json yazıldı — {len(tablo)} kalem ({len(non_cons)} non-consumable · {len(dalli)} dallı · "
      f"{len(non_cons) - len(dalli)} dalsız · {len(tablo) - len(non_cons)} consumable) · dal kümesi {len(dal_kumesi)} · erken {erken_kodlar}")
