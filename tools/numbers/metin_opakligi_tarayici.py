"""METİN OPAKLIĞI TARAYICISI — 2224 ham çağrının kaçı GERÇEKTEN metin?

⚠ Bu bir NÖBET DEĞİL bir OKUYUCUDUR. Keşif deseni kasten taşınmaz.

🔴 NİYE VAR (hüküm 21.235'in açık borcu + "ham sayı yanıltır")
`.opacity(0.x)` çağrısı oyunda 2224 kez geçiyor. (İlk elle sayımım 1548
demişti; o da satır-temelliydi ve bir satırdaki İKİNCİ çağrıyı saymıyordu —
ham sayı bile ölçülmeden yazılamıyor.) Ama bu sayı TEK BAŞINA
hiçbir şey söylemez: opaklık bir gölgeye, bir zemine, bir çizgiye ya da bir
gradyana uygulanmışsa OKUNURLUK sorunu DEĞİLDİR. Yalnız GLİFE uygulananlar
okunurluğu etkiler.

Mevcut `uyum_okunurlugu_guard` bu alanın ÜÇ noktasını tutuyor (rozet · dip
notu · filigran). Yeşili doğru ama KAPSAMI üç. Genel bir yasa yazmadan önce
kapsamın gerçek büyüklüğü ÖLÇÜLMELİ — yoksa yazacağım nöbet de kendi
kapsamı kadar yanıltıcı olur.

İKİ ŞEKİL AYRI SAYILIR:
  ① GÖRÜNÜM opaklığı   `Text("x").opacity(0.4)` — tüm görünümü soldurur
  ② RENK opaklığı      `.foregroundStyle(.white.opacity(0.4))` — yalnız glif

⚠ Bu araç KUSUR İDDİA ETMEZ. Düşük opaklık bir kusur DEĞİLDİR; ölçülmemiş
  olması kusurdur. Çıktı bir suçlama değil bir ADRES LİSTESİDİR.
"""
import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2] / "CryptoHighway"

# Opaklığın GLİFE gittiği kesin olan kaplar
METIN_RENK_KABI = re.compile(
    r'\.(?:foregroundStyle|foregroundColor|tint)\s*\(\s*([^)]*?\.opacity\(\s*(0?\.\d+)\s*\)[^)]*)\)'
)
# Opaklığın GÖRÜNÜME gittiği hâl: aynı satırda Text/Label varsa metin sayılır
GORUNUM_OPAK = re.compile(r'\.opacity\(\s*(0?\.\d+)\s*\)')
METIN_ISARETI = re.compile(r'\b(?:Text|Label|SecureField|TextField|TextEditor)\s*\(')

# Opaklığın METİN OLMADIĞI kesin olan kaplar — sayılır ama ayrı hanede
METIN_DISI = re.compile(
    r'\.(?:background|fill|stroke|shadow|border|overlay|blur|strokeBorder)\s*\('
)

YORUM = ("//", "///", "*")


def temiz(p: Path) -> list[str]:
    ham = p.read_text(encoding="utf-8", errors="ignore").split("\n")
    return ["" if s.strip().startswith(YORUM) else s for s in ham]


def main() -> int:
    dosyalar = sorted(KOK.rglob("*.swift"))
    if len(dosyalar) < 100:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} Swift dosyası bulundu — ağaç yanlış.")
        return 1

    ham_toplam = 0
    renk = []        # (dosya, satır, opaklık, parça)
    gorunum = []     # (dosya, satır, opaklık)
    disi = 0
    belirsiz = []

    # 🔴 SINIFLANDIRMA SATIR BAŞINA DEĞİL ÇAĞRI BAŞINA YAPILIR.
    #    İlk hâli satırı ilk eşleşmede bırakıyordu; bir satırda birden fazla
    #    `.opacity(` varsa gerisi SESSİZCE kayboluyordu. Vakum kapısı yakaladı
    #    (sınıf toplamı 2219 ≠ ham 2224) ve "METİN GÖRÜNÜMÜNE 0" gibi sahte bir
    #    sıfır üretmişti — bir sınıfın boş çıkması körlük işaretidir.
    for p in dosyalar:
        satirlar = temiz(p)
        yol = str(p.relative_to(KOK.parent))
        for i, s in enumerate(satirlar, 1):
            if ".opacity(" not in s:
                continue
            # Renk kabının İÇİNDEKİ opaklıkların konumlarını önce işaretle
            renk_konumlari = {}
            for m in METIN_RENK_KABI.finditer(s):
                ic = m.group(1)
                for om in re.finditer(r'\.opacity\(\s*(0?\.\d+)\s*\)', ic):
                    renk_konumlari[m.start(1) + om.start()] = (
                        float(om.group(1)), ic.strip()[:48]
                    )
            for om in GORUNUM_OPAK.finditer(s):
                ham_toplam += 1
                deger = float(om.group(1))
                if om.start() in renk_konumlari:
                    d, parca = renk_konumlari[om.start()]
                    renk.append((yol, i, d, parca))
                elif METIN_ISARETI.search(s):
                    gorunum.append((yol, i, deger))
                elif METIN_DISI.search(s):
                    disi += 1
                else:
                    belirsiz.append((yol, i, deger))

    # ─────────────────────────────────────────────────────────────────────────
    # 🔴 ÇOK SATIRLI GEÇİŞ — satır-temelli okuma bu projede DÖRDÜNCÜ kez kör
    #    çıktı. `Text("x")` ile `.opacity(0.6)` ayrı satırlardaysa yukarıdaki
    #    tarama onu HİÇ görmez ve "görünüm opaklığı 0" diye sahte bir sıfır
    #    basar. İlk koşuda 3 yer bulundu ve İKİSİ bilinen ikiz ekran çiftiydi
    #    (VerifyEmail ↔ ForgotPasswordVerify) — ikiz ekran kuralı yine tuttu.
    # ─────────────────────────────────────────────────────────────────────────
    COK_SATIR = re.compile(
        r'\b(?:Text|Label|TextField|SecureField)\s*\([^\n]*\n'
        r'(?:[^\n]*\n){0,2}?\s*\.opacity\(\s*(0?\.\d+)\s*\)'
    )
    cok_satirli = []
    for p in dosyalar:
        govde = "\n".join(temiz(p))
        yol = str(p.relative_to(KOK.parent))
        for m in COK_SATIR.finditer(govde):
            # 🔴 SATIR NUMARASI `.opacity(`ın SATIRI olmalı, `Text(`ın değil —
            #    ilk hâli eşleşmenin BAŞINI yazıyordu ve "sınıflandırılamadı"
            #    hanesinden düşme eşleşmiyordu (vakum kapısı yakaladı).
            satir = govde[:m.start(1)].count("\n") + 1
            cok_satirli.append((yol, satir, float(m.group(1))))
    gorunum.extend(cok_satirli)

    # VAKUM KAPISI: sınıflar toplamı hamı vermeli, yoksa sessizce kayıp var
    # (çok satırlılar ham sayımda ZATEN vardı — orada "sınıflandırılamadı"
    #  hanesine düşmüşlerdi; şimdi doğru haneye taşındıkları için o haneden
    #  düşülür, toplam korunur.)
    for kayit in cok_satirli:
        for j, b in enumerate(belirsiz):
            if b[0] == kayit[0] and b[1] == kayit[1] and b[2] == kayit[2]:
                belirsiz.pop(j)
                break
    sinif_toplam = len(renk) + len(gorunum) + disi + len(belirsiz)
    print(f"ⓘ METİN OPAKLIĞI — {len(dosyalar)} Swift dosyası tarandı\n")
    print(f"   ham `.opacity(0.x)` çağrısı        {ham_toplam:>5}")
    print(f"   ├─ METİN RENGİNE (glif)            {len(renk):>5}  🔴 okunurluk konusu")
    print(f"   ├─ METİN GÖRÜNÜMÜNE (çok satır dâhil) {len(gorunum):>3}  🔴 okunurluk konusu")
    print(f"   ├─ metin DIŞI (zemin/gölge/çizgi)  {disi:>5}  ✓ okunurluk konusu değil")
    print(f"   └─ SINIFLANDIRILAMADI              {len(belirsiz):>5}  ⚠ elle bakılacak")
    if sinif_toplam != ham_toplam:
        print(f"\n🔴 VAKUM: sınıf toplamı {sinif_toplam} ≠ ham {ham_toplam} — "
              f"{abs(ham_toplam - sinif_toplam)} çağrı sessizce kayboldu.")
        return 1
    print(f"\n   ✓ sınıf toplamı = ham toplam ({sinif_toplam}) — sessiz kayıp yok")

    metin = len(renk) + len(gorunum)
    if metin == 0:
        print("\n🔴 VAKUM: hiç metin opaklığı bulunamadı — desen bozuk olabilir.")
        return 1

    # Okunurluk açısından kritik eşik: 0.58 altı (hüküm 21.237'de ölçüldü)
    kritik = [r for r in renk if r[2] < 0.58] + [g for g in gorunum if g[2] < 0.58]
    print(f"\n   METİN opaklığı toplam             {metin:>5}")
    print(f"   bunlardan α < 0.58                {len(kritik):>5}  ← ÖLÇÜLMEMİŞ BORÇ")
    print("   (0.58 eşiği hüküm 21.237'de ölçüldü: rozet o değerde 4.80:1 verdi)")

    dagilim = Counter(round(x[2], 2) for x in kritik)
    print("\n   α dağılımı (düşükten yükseğe):")
    for a in sorted(dagilim):
        print(f"      {a:<6} {dagilim[a]:>4} yer")

    dosya_sayaci = Counter(x[0] for x in kritik)
    print(f"\n   en yoğun 12 dosya ({len(dosya_sayaci)} dosyaya yayılmış):")
    for d, n in dosya_sayaci.most_common(12):
        print(f"      {n:>3}  {d}")

    if belirsiz:
        print(f"\n   ⚠ SINIFLANDIRILAMAYAN {len(belirsiz)} çağrıdan ilk 8:")
        for d, i, o in belirsiz[:8]:
            print(f"      {o:<6} {d}:{i}")
        print("      (bunlar 'metin değil' SAYILMADI — bilinmiyor diye ayrı duruyor)")

    print("\n⚠ Bu liste bir SUÇLAMA DEĞİLDİR. Düşük opaklık kusur değil;")
    print("  ÖLÇÜLMEMİŞ olması borçtur. Her biri kendi zemininde ölçülmeli.")
    return 0


_kod = main()
sys.exit(_kod)
