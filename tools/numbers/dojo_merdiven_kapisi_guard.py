#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MERDİVEN KAPISI NÖBETİ — kazanılan düğüm GÖRÜNÜR mü? (2026-09-10, küme dojo-kata-clash)

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
Sunucuda merdiven GERÇEKTİ ve bedeli yalnız beceriydi (fightarena.service.ts:
kata N-1 temizlenmeden N başlatılamaz). Ama tören ekranının BİRİNCİL tuşu
`Text(result.defeated ? "ATTACK AGAIN" : "ONE MORE BOUT")` idi: kata
temizlendiğinde az önce AÇILAN düğüm adıyla HİÇBİR yerde görünmüyordu.
Oyuncu zorluğu ödüyor, kazandığı kapıyı görmüyordu — "zorluk hem sinyal hem
duvar" öğretisinin görünür yarısı eksikti.

═══ ÇİVİLENEN ŞEY ═══════════════════════════════════════════════════════════
Üç katman; her biri KENDİ kuralını korur:

  1. FİKSTÜR SINAVI (yürütülür): `dojo_merdiven_kapisi_probe.swift`
     `FightCeremonyGate.swift` ile birlikte swiftc'e verilir, derlenir ve
     KOŞTURULUR. Yasa saf bir tipte durduğu için gerçekten sınanabiliyor.
       · yenilgi merdiven açmaz  · kapı yoksa tekrar hakkı durur
       · kapı varsa etiket AD + SIRA taşır, hâl HEDEF (kataId) taşır
     Derlenmezse ya da bir iddia düşerse 🔴 (derlenmeyen kanıt kanıt değildir).

  2. BAĞLANTI: FightBoutView tören tuşunu `FightCeremonyCTA.decide(` ile
     SORAR (yasayı kendi içinde yeniden yazmaz) ve `.openGate` dalında
     `vm.advance(to:` çağırır — etiket bir SÜS değil, kapıyı gerçekten açar.
     "ONE MORE BOUT" dosyada DURUR (tekrar antrenman hakkı silinemez).

  3. TAŞIMA: `FightArenaFinishData` alanı `unlockedKata` taşır. Alan yoksa
     yasa hiçbir zaman kapı göremez; ekran sessizce eski hâline döner.

═══ VAKUM KORUMALARI (aracın başarısızlığı başarısıyla aynı şekle sahiptir) ══
 1. Dosyalardan biri yoksa "ihlal yok" DEĞİL → exit 1.
 2. Sembol (`func decide(`, `private func ceremonyActions(`) bulunamazsa
    exit 1 — yeniden adlandırma sessiz yeşil üretemez.
 3. YORUMLAR SÖKÜLÜR: bu nöbetin kendi gerekçesi ve kaynak dosyaların
    başlıkları "ONE MORE BOUT" / "ATTACK AGAIN" / `vm.advance(to:` dizelerini
    İÇERİR; yorumu okuyan bir nöbet kendi kurulumunu ölçerdi.
 4. Ölçüm "geçiyor mu" değil KONUM: `vm.advance(to:` çağrısı `.openGate`
    dalının İÇİNDE olmalı, `vm.rematch()` o dalda birincil olmamalı.
 5. Fikstür 0 iddia koşarsa (çıktıda iddia satırı yoksa) exit 1.

═══ MUTASYON REÇETESİ (her biri KENDİ kuralını kırar) ═══════════════════════
  · FightCeremonyGate: `if defeated { return .attackAgain }` silinir
      → fikstür ✕ ("YENILGI: kapi dolu gelse bile ... ATTACK AGAIN")
  · FightCeremonyGate: `gateLabel` başlığı düşürülür ("KATA \\(index) ›")
      → fikstür ✕ ("etikette dugumun ADI var")
  · FightBoutView: `.openGate` dalı `vm.advance(to:` yerine `vm.rematch()`
      → katman 2 ✕ (etiket kapıyı açmıyor — süs)
  · FightArenaService: `unlockedKata` alanı silinir → katman 3 ✕ (ve derleme)
KONTROL: ikincil tuşun `normalizeHeight(11)` dolgusu değişir → 🟢 kalır.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GATE = KOK / "CryptoHighway/View/Main/Games/FightArena/FightCeremonyGate.swift"
BOUT = KOK / "CryptoHighway/View/Main/Games/FightArena/FightBoutView.swift"
DTO = KOK / "CryptoHighway/Service/BackendService/FightArenaService.swift"
VM = KOK / "CryptoHighway/ViewModel/FightArenaViewModel.swift"
PROBE = Path(__file__).resolve().parent / "dojo_merdiven_kapisi_probe.swift"
# Büyük harf yardımcısı (sk-dil-tarama): çekirdek `buyukHarf(.kod)` çağırır; tek başına derlemede yanına alınır.
BUYUK_HARF = KOK / "CryptoHighway/Utils/BuyukHarf.swift"


def yorumsuz(s: str) -> str:
    """Blok ve satır yorumlarını söker — yorum kodu TAKLİT eder."""
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    return re.sub(r"^\s*//.*$", "", s, flags=re.M)


def dal_govdesi(kaynak: str, baslangic_deseni: str) -> str | None:
    """`case ...:` etiketinden bir SONRAKİ `case`/dal sonuna kadar olan gövde."""
    m = re.search(baslangic_deseni, kaynak)
    if not m:
        return None
    kalan = kaynak[m.end():]
    son = re.search(r"^\s*case\s", kalan, flags=re.M)
    return kalan[: son.start()] if son else kalan


def main() -> int:
    hata: list[str] = []

    for p in (GATE, BOUT, DTO, VM, PROBE):
        if not p.exists():
            print(f"🔴 dosya yok (nöbet ölçemez): {p}")
            return 1

    gate = yorumsuz(GATE.read_text(encoding="utf-8"))
    bout = yorumsuz(BOUT.read_text(encoding="utf-8"))
    dto = yorumsuz(DTO.read_text(encoding="utf-8"))
    vm = yorumsuz(VM.read_text(encoding="utf-8"))

    # ── SEMBOL VARLIĞI (vakum koruması 2) ────────────────────────────────
    if not re.search(r"func\s+decide\(\s*defeated:\s*Bool", gate):
        hata.append("FightCeremonyGate: `decide(defeated:unlocked:)` SEMBOLÜ YOK — yasa kayboldu")
    if "func ceremonyActions(" not in bout:
        hata.append("FightBoutView: `ceremonyActions(` SEMBOLÜ YOK — tören tuşu ölçülemiyor")

    # ── KATMAN 3: TAŞIMA ─────────────────────────────────────────────────
    if not re.search(r"let\s+unlockedKata:\s*FightUnlockedKataDTO\?", dto):
        hata.append(
            "FightArenaFinishData `unlockedKata: FightUnlockedKataDTO?` taşımıyor — "
            "yasa kapıyı HİÇ göremez"
        )
    if "struct FightUnlockedKataDTO" not in gate:
        hata.append("FightUnlockedKataDTO FightCeremonyGate.swift'te tanımlı değil (fikstür derlenemez)")

    # ── KATMAN 2: BAĞLANTI ───────────────────────────────────────────────
    if "FightCeremonyCTA.decide(" not in bout:
        hata.append(
            "FightBoutView yasayı SORMUYOR (`FightCeremonyCTA.decide(` yok) — "
            "tuş kararı görünümün içinde yeniden yazılmış olabilir"
        )
    if "func advance(to " not in vm and "func advance(to kataId" not in vm:
        hata.append("FightArenaViewModel `advance(to:)` YOK — açılan kapı başlatılamaz")

    govde = dal_govdesi(bout, r"case\s+let\s+\.openGate\(")
    if govde is None:
        hata.append("FightBoutView'de `.openGate` dalı YOK — kazanılan kapı birincil tuş değil")
    else:
        if "vm.advance(to:" not in govde:
            hata.append(
                "`.openGate` dalı `vm.advance(to:` ÇAĞIRMIYOR — etiket bir SÜS "
                "(kapıyı adlandırıyor ama açmıyor)"
            )
        # BİRİNCİL tuş = dalın İLK `Button {` bloğu. Kapı orada açılmalı;
        # rematch orada olursa büyük tuş yine "bir daha döv" demektir.
        bloklar = govde.split("Button {")
        if len(bloklar) < 2:
            hata.append("`.openGate` dalında hiç `Button {` yok — kapı tuşu yok")
        else:
            birincil = bloklar[1]
            if "vm.advance(to:" not in birincil:
                hata.append("`.openGate` dalının BİRİNCİL tuşu kapıyı açmıyor")
            if "vm.rematch()" in birincil:
                hata.append("`.openGate` dalının BİRİNCİL tuşu rematch'e bağlı")
        if "vm.rematch()" not in govde:
            hata.append(
                "`.openGate` dalında rematch YOK — kapı açılırken tekrar antrenman "
                "hakkı silinmiş (ikincil satır kaybolamaz)"
            )
    # sk-dil-2 (2026-09-30): iki etiket ham literalden nokta-anahtara taşındı
    # (TR'de İngilizce basıyordu). Hak, dosyada ANAHTARIYLA ve EN tablosunda
    # AYNI metinle durmalı — ikisinden biri yoksa hak kaybolmuş sayılır.
    en_tablo = (KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings").read_text(encoding="utf-8")
    for metin, anahtar, kayip in (("ONE MORE BOUT", "fight.cta.oneMore", "tekrar antrenman hakkı kayboldu"),
                                  ("ATTACK AGAIN", "fight.cta.attackAgain", "yenilgi dili kayboldu")):
        if f'"{metin}"' in bout:
            continue
        if f'"{anahtar}"' not in bout or f'"{anahtar}" = "{metin}";' not in en_tablo:
            hata.append(f'"{metin}" dosyadan SİLİNMİŞ (ne literal ne `{anahtar}`) — {kayip}')

    # ── KATMAN 1: FİKSTÜR SINAVI (derle + KOŞTUR) ────────────────────────
    dev = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
    with tempfile.TemporaryDirectory(prefix="chw-merdiven-") as d:
        cikti = Path(d) / "probe"
        derle = subprocess.run(
            ["xcrun", "swiftc", "-O", "-parse-as-library", str(GATE), str(BUYUK_HARF), str(PROBE), "-o", str(cikti)],
            capture_output=True,
            text=True,
            env={**os.environ, "DEVELOPER_DIR": dev},
            timeout=300,
        )
        if derle.returncode != 0:
            hata.append(
                "fikstür sınavı DERLENMEDİ (derlenmeyen kanıt kanıt değildir):\n"
                + (derle.stderr or derle.stdout)[-800:]
            )
        else:
            kos = subprocess.run([str(cikti)], capture_output=True, text=True, timeout=60)
            iddia_sayisi = kos.stdout.count("✓") + kos.stdout.count("✕")
            if iddia_sayisi == 0:
                hata.append("fikstür 0 iddia koştu (vakum başarı) — çıktı boş")
            if kos.returncode != 0:
                hata.append("fikstür sınavı DÜŞTÜ:\n" + kos.stdout[-800:])
            else:
                print(kos.stdout.rstrip())

    if hata:
        print("🔴 MERDİVEN KAPISI NÖBETİ — ihlal:")
        for h in hata:
            print(f"   · {h}")
        return 1

    print("🟢 MERDİVEN KAPISI NÖBETİ: üç katman da ayakta (fikstür + bağlantı + taşıma)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
