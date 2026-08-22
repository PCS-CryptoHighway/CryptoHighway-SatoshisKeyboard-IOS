#!/usr/bin/env python3
"""
ÖLÜ ROTA NÖBETİ — çağıranı olmayan `push*` sarmalayıcısı kalmaz (2026-08-22)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`MainFlowRouter` 47 rota sarmalayıcısı taşıyordu ve BİRİNİN hiçbir çağıranı
yoktu: `func pushMaintenance(title:description:)`. Ekran ölü değildi —
`AppCoordinator` SEMBOL `showForceUpdateGate()` ve SEMBOL `showMaintenance`
yolu `MaintenanceView(...)` kökü DEĞİŞTİREREK açıyor. Ölü olan ROTAYDI.

Ve ölü kalması TESADÜF DEĞİLDİ: `AppCoordinator` içindeki gerekçe yorumu
push yolunu bilerek reddediyor ("itilen bakım ekranının 'Try again' düğmesi
`pop()` çağırır ... zorla-güncelleme duvarı tek dokunuşla aşılırdı").
Yani sarmalayıcı, VAR OLAN ama ANLAM TAŞIMAYAN bir kapıydı.

Böyle bir sarmalayıcı derleyiciden ses çıkarmaz: Swift `internal` bir
metodun kullanılmadığını UYARMAZ. Sessizce durur, sonraki okuyucuya
"demek ki bu ekrana push ile gidiliyor" dedirtir ve YANLIŞ emsal olur.

═══ 🔴 BU NÖBETİN NAİF HÂLİ VAKUM OLURDU ════════════════════════════════════
İlk akla gelen kapı şudur: *"her `pushX` adı için depoda `pushX(` ara."*
ÖLÇÜLDÜ — bu kapı YALAN söylerdi. Depodaki yorumların içinde 18 AYRI
`push*` adı geçiyor:

    pushMineRift(8)  pushMergeFall(8)  pushFightArenaGate(8)  pushPurchase(7)
    pushActivity(7)  pushProfile(3)    ...  pushMaintenance(1)

`pushMaintenance` ADI `AppCoordinator.swift` içinde GEÇİYOR — ama bir
YORUMUN içinde, üstelik onu REDDEDEN bir cümlede. Yorumları ayıklamayan bir
dedektör bu rotayı "canlı" ilan eder ve kusurun üstünü örterdi
([[feedback-vakum-basari]] · "BİR YORUM KODU TAKLİT EDEBİLİR").

Bu yüzden nöbet, arama yapmadan önce yorumları VE dize gövdelerini düşürür.

═══ 🔴 KAPI DURUMA DEĞİL, SENTETİĞE ÇAPALANIR ═══════════════════════════════
`main()` gerçek depoya bakmadan ÖNCE `oz_sinama()` koşar: elde yazılmış
sentetik bir kaynak üzerinde dedektörün İKİ YÖNÜ de doğrulanır —

  · yalnız YORUMDA/DİZEDE geçen bir ad  → ÖLÜ sayılmalı
  · gerçek çağrısı olan bir ad          → CANLI sayılmalı
  · yalnız `router.pushX` (parantezsiz) → CANLI sayılmalı (fonksiyon değeri)

Öz-sınama düşerse nöbet ihlal saymadan ÖNCE 1 döner: bozuk bir dedektörün
"temiz" demesi, kusurun kendisinden daha tehlikelidir. Bu çapa BUGÜNÜN
depo durumunu değil, dedektörün DAVRANIŞINI ölçer — düzeltme indiğinde
kırılmaz ([[feedback-kapi-duruma-capalanmaz]]).

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
1. 🔴 `MainFlowRouter.swift`teki her `func push*` için, tanım dosyası
      DIŞINDA en az bir KOD (yorum/dize değil) göndermesi olmalı.
2. 🔴 VAKUM: taranan dosya sayısı 0 ise ya da bulunan rota sayısı
      TABAN_ROTA'nın altına düşerse → 1. "Boş küme" temiz sayılmaz.
3. 🔴 Öz-sınama geçmeden hüküm verilmez.

⚠ KAPSAM: yalnız `MainFlowRouter.swift`in `push*` sarmalayıcıları. Bir rota
   `Screen` enum'unda case olarak DURUP hiç inşa edilmiyorsa bu nöbet onu
   GÖRMEZ — kapsam notu mazeret değil, kapatılacak borçtur.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
ROUTER = IOS_KOK / "CryptoHighway" / "Routing" / "MainFlowRouter.swift"
TARAMA_KOKU = IOS_KOK / "CryptoHighway"

# Rota sayısı bu tabanın altına düşerse dosya taşınmış/parçalanmıştır ve
# "ölü rota yok" hükmü ölçüme değil BOŞLUĞA dayanır.
TABAN_ROTA = 40

# ── build/ altında ~20.900 TÜRETİLMİŞ .swift kopyası olabilir; oraya bakmak
#    hem yavaş hem YANILTICIDIR (silinmiş kod hâlâ "çağıran" gibi görünür).
DISLANAN_PARCA = {"build", ".build", "DerivedData", "Pods", ".git"}

FUNC_DESENI = re.compile(r"\bfunc\s+(push[A-Za-z0-9_]*)\s*\(")

# Yorum ve dize gövdelerini TEK geçişte ayıklar. Alternatifler soldan sağa
# denenir; hangisi ÖNCE başlıyorsa o kazanır — bu sayede `// "x"` yorum,
# `"// x"` ise dize olarak doğru sınıflanır.
AYIKLA_DESENI = re.compile(
    r'"""[\s\S]*?"""'          # çok satırlı dize
    r'|"(?:\\.|[^"\\\n])*"'    # tek satırlık dize (satır sonunda kendiliğinden biter)
    r"|//[^\n]*"               # satır yorumu (/// dahil)
    r"|/\*[\s\S]*?\*/",        # blok yorumu
)


def kodu_ayikla(src: str) -> str:
    """Yorum + dize gövdelerini düşürür; satır yapısını KORUR.

    Satır sayısını korumak şart: ihlal raporunda basılan satır numarası
    ayıklamadan sonra da gerçek dosyayla aynı yeri göstermeli
    ([[feedback-satir-referansi-curur]] — yine de bulgular SEMBOLLE anılır).
    """
    return AYIKLA_DESENI.sub(lambda m: "\n" * m.group(0).count("\n"), src)


def swift_dosyalari(kok: Path) -> list[Path]:
    return [
        p
        for p in kok.rglob("*.swift")
        if not DISLANAN_PARCA.intersection(p.parts)
    ]


def gondermeleri_bul(adlar: list[str], kaynaklar: dict[Path, str]) -> dict[str, list[str]]:
    """Her ad için KOD içindeki göndermeleri toplar (yorum/dize AYIKLANMIŞ)."""
    bulgu: dict[str, list[str]] = {ad: [] for ad in adlar}
    if not adlar:
        return bulgu
    # TEK birleşik desen — ad başına ayrı tarama 46×573 ≈ 26.000 geçiş demekti
    # ve nöbet 1,6sn sürüyordu. Koşucu 30sn bütçeyle 72 nöbet koşuyor:
    # "yavaş kapı, atlanan kapıya dönüşür". Uzun adlar önce denenir.
    #
    # `pushX(` → çağrı.  `router.pushX` (parantezsiz) → fonksiyon DEĞERİ;
    # Swift'te `onTap: router.pushWallet` geçerli bir bağlamadır, bu yüzden
    # parantezsiz gönderme de CANLI sayılır — aksi hâlde nöbet YALANCI KIRMIZI
    # üretir ve kararsız kapı, kapatılan kapıya dönüşür.
    birlesik = re.compile(
        r"\b(" + "|".join(re.escape(a) for a in sorted(adlar, key=len, reverse=True)) + r")\b"
    )
    for yol, kod in kaynaklar.items():
        for ad in set(birlesik.findall(kod)):
            bulgu[ad].append(yol.name)
    return bulgu


# ═══════════════════════════════════════════════════════════════════════════
# SENTETİK ÖZ-SINAMA — dedektörün DAVRANIŞINI ölçer, deponun durumunu DEĞİL.
# ═══════════════════════════════════════════════════════════════════════════
_SENTETIK_ROUTER = """
final class SahteRouter {
    func pushCanli() { activePath.append(.a) }
    func pushYalnizYorumda() { activePath.append(.b) }
    func pushDizede() { activePath.append(.c) }
    func pushParantezsiz() { activePath.append(.d) }
}
"""

_SENTETIK_CAGIRAN = '''
struct SahteView {
    // Bu yorum `pushYalnizYorumda()` adini TAM bir cagri gibi yaziyor.
    /// Ve `pushYalnizYorumda` dokuman yorumunda da geciyor.
    let iz = "pushDizede() bir dize govdesinde"
    func govde() {
        router.pushCanli()
        let bagla = router.pushParantezsiz
        /* blok yorumu icinde de pushYalnizYorumda() */
    }
}
'''


def oz_sinama() -> list[str]:
    """Dedektör iki yönde de doğru mu? Değilse hüküm verilmez."""
    hatalar: list[str] = []

    adlar = FUNC_DESENI.findall(kodu_ayikla(_SENTETIK_ROUTER))
    beklenen = ["pushCanli", "pushYalnizYorumda", "pushDizede", "pushParantezsiz"]
    if adlar != beklenen:
        hatalar.append(f"func ayıklayıcı bozuk: {adlar} != {beklenen}")
        return hatalar

    kaynak = {Path("SahteView.swift"): kodu_ayikla(_SENTETIK_CAGIRAN)}
    bulgu = gondermeleri_bul(adlar, kaynak)

    if not bulgu["pushCanli"]:
        hatalar.append("gerçek çağrı GÖRÜLMEDİ → nöbet canlı rotayı ölü sanır (yalancı kırmızı)")
    if not bulgu["pushParantezsiz"]:
        hatalar.append("parantezsiz fonksiyon değeri GÖRÜLMEDİ → yalancı kırmızı")
    if bulgu["pushYalnizYorumda"]:
        hatalar.append(
            "YORUMDAKİ ad çağrı sayıldı → ayıklayıcı çalışmıyor; "
            "ölü rota 'canlı' görünür ([[feedback-vakum-basari]])"
        )
    if bulgu["pushDizede"]:
        hatalar.append("DİZEDEKİ ad çağrı sayıldı → ayıklayıcı çalışmıyor")
    return hatalar


def main() -> int:
    ap = argparse.ArgumentParser(description="Ölü rota nöbeti")
    ap.add_argument("--strict", action="store_true", help="(nöbet zaten katıdır; koşucu uyumu)")
    ap.parse_args()

    # ── 0. Dedektör kendini kanıtlamadan depoya bakmaz.
    if hatalar := oz_sinama():
        print(f"🔴 ÖLÜ ROTA NÖBETİ KENDİ ÖZ-SINAMASINDA DÜŞTÜ: {len(hatalar)}\n")
        for h in hatalar:
            print(f"   ✕ {h}")
        print("\n   ⚠ Bu hâlde 'temiz' demek YALAN olurdu — hüküm verilmedi.")
        return 1

    if not ROUTER.exists():
        print(f"🔴 VAKUM: router bulunamadı → {ROUTER}")
        print("   Dosya taşındıysa bu nöbetin yolu güncellenmeli; 'ölü rota yok' hükmü")
        print("   burada ÖLÇÜME değil BOŞLUĞA dayanırdı.")
        return 1

    router_src = ROUTER.read_text(encoding="utf-8")
    rotalar = sorted(set(FUNC_DESENI.findall(kodu_ayikla(router_src))))

    dosyalar = [p for p in swift_dosyalari(TARAMA_KOKU) if p.resolve() != ROUTER.resolve()]

    # UCUZ ÖN ELEME: "push" alt dizesini hiç taşımayan dosya hiçbir rotayı
    # gönderemez, ayıklamaya sokmaya gerek yok. Eleme SADECE ham metne bakar,
    # yani bir göndermeyi asla ELEYEMEZ (yalancı kırmızı riski yok).
    kaynaklar: dict[Path, str] = {}
    for p in dosyalar:
        ham = p.read_text(encoding="utf-8", errors="replace")
        if "push" in ham:
            kaynaklar[p] = kodu_ayikla(ham)

    # ── 1. VAKUM KAPILARI — boş küme "temiz" sayılmaz.
    if not dosyalar:
        print(f"🔴 VAKUM: taranan .swift dosyası 0 → {TARAMA_KOKU}")
        return 1
    if len(rotalar) < TABAN_ROTA:
        print(f"🔴 VAKUM: yalnız {len(rotalar)} rota bulundu (taban {TABAN_ROTA}).")
        print("   Router parçalandıysa/yeniden adlandırıldıysa bu nöbet ölçmüyor demektir;")
        print("   'ölü rota yok' hükmü sıfır rotanın üzerine kurulamaz.")
        return 1

    bulgu = gondermeleri_bul(rotalar, kaynaklar)
    olu = [ad for ad in rotalar if not bulgu[ad]]

    if olu:
        print(f"🔴 ÖLÜ ROTA: {len(olu)}/{len(rotalar)} sarmalayıcının hiçbir çağıranı yok\n")
        for ad in olu:
            print(f"   ✕ {ad} — `MainFlowRouter.swift` SEMBOL `func {ad}(`")
            # Yorum/dize içindeki geçişleri AYRICA bildir: "ama adı geçiyordu"
            # itirazının nereden geldiğini okuyucu görsün.
            ham = [
                p.name
                for p, s in ((q, q.read_text(encoding="utf-8", errors="replace")) for q in dosyalar)
                if re.search(r"\b" + re.escape(ad) + r"\b", s)
            ]
            if ham:
                print(f"       ⚠ adı YALNIZ yorum/dize içinde geçiyor: {', '.join(sorted(set(ham)))}")
        print(f"\n   Taranan dosya: {len(dosyalar)} · Rota: {len(rotalar)}")
        print("   Sarmalayıcı ya bir çağırana bağlanmalı ya da SİLİNMELİ.")
        return 1

    print(f"✅ ÖLÜ ROTA YOK — {len(rotalar)} rotanın hepsinin çağıranı var")
    print(
        f"   · taranan .swift: {len(dosyalar)} (build/ hariç, tanım dosyası hariç) → "
        f"{len(kaynaklar)} tanesi 'push' taşıyor ve ayrıştırıldı"
    )
    print(f"   · rota tabanı: {len(rotalar)} ≥ {TABAN_ROTA}")
    print("   · yorum + dize gövdeleri AYIKLANDI (18 `push*` adı yorumlarda geçiyor)")
    print("   ⚠ KAPSAM: `Screen` enum'unda durup hiç inşa edilmeyen case bu nöbete GÖRÜNMEZ.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
