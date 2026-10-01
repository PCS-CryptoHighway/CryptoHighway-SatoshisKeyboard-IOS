#!/usr/bin/env python3
"""BİLDİRİM KONU KORUMA NÖBETİNİN MUTASYON SINAVI (IOS-SIGNAL, 2026-10-02).

Her mutasyon KUM HAVUZUNDA koşar: `d/IOS` (nöbet + ortak araçlar + uygulamanın
bütün `.swift` dosyaları) ve `d/Server` (yalnız `prisma/schema.prisma` + `.git`
işareti; köprü `sunucu_koprusu.sh --yol` bunu kardeş klasör olarak bulur).
Gerçek ağaç ve gerçek Server'a DOKUNULMAZ.

⚠ Bu dosya keşif imzasını TAŞIMAZ — kuyruğu bilerek parçalıdır.
"""
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/bildirim_konu_koruma_guard.py"
MODEL = "CryptoHighway/ViewModel/Notifications/BildirimKonuKaydi.swift"
EKRAN = "CryptoHighway/Components/Settings/NotificationsSettingsView.swift"
TUR = "CryptoHighway/Extensions&Enums/NotificationType.swift"
RIZA = "CryptoHighway/ViewModel/MarketingConsentViewModel.swift"


def _sunucu_semasi() -> Path:
    r = subprocess.run(["bash", str(KOK / "tools/ortak/sunucu_koprusu.sh"), "--yol"],
                       capture_output=True, text=True)
    p = Path(r.stdout.strip()) / "prisma/schema.prisma"
    if r.returncode != 0 or not p.exists():
        raise SystemExit(f"🔴 ÖLÇÜLEMEDİ: Server şeması bulunamadı ({(r.stderr or r.stdout).strip()})")
    return p


SEMA = _sunucu_semasi()


def sahne() -> Path:
    d = Path(tempfile.mkdtemp(prefix="bildirim-konu-mut-"))
    ios = d / "IOS"
    (ios / "tools/numbers").mkdir(parents=True)
    shutil.copy(NOBET, ios / "tools/numbers" / NOBET.name)
    shutil.copytree(KOK / "tools/ortak", ios / "tools/ortak",
                    ignore=shutil.ignore_patterns("__pycache__", ".*"))
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        hedef = ios / p.relative_to(KOK)
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(p, hedef)
    (ios / ".git").mkdir()
    (d / "Server/prisma").mkdir(parents=True)
    (d / "Server/.git").write_text("gitdir: yok\n", encoding="utf-8")
    shutil.copy(SEMA, d / "Server/prisma/schema.prisma")
    return d


def kos(d: Path):
    env = {k: v for k, v in os.environ.items() if k not in ("SK_SUNUCU_WORKTREE", "CHW_SERVER")}
    p = subprocess.run([sys.executable, str(d / "IOS/tools/numbers" / NOBET.name)],
                       cwd=str(d / "IOS"), capture_output=True, text=True, env=env)
    return p.returncode, (p.stdout + p.stderr).strip()


def degistir(d: Path, dosya: str, eski: str, yeni: str) -> None:
    p = d / "IOS" / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        raise SystemExit(f"🔴 MUTASYON ÇAPASI {s.count(eski)} kez: {dosya} · {eski[:60]!r}")
    p.write_text(s.replace(eski, yeni), encoding="utf-8")


def sil(d: Path, yol: str) -> None:
    p = d / yol
    shutil.rmtree(p) if p.is_dir() else p.unlink()


MUTASYONLAR = [
    ("M1 · konu süzgeci geri gelir (model)", "🔴", lambda d: degistir(
        d, MODEL, "var konular = taban.konular\n",
        "var konular = taban.konular.filter { Self.ekranKonulari.contains($0.buyukHarf(.kod)) }\n")),
    ("M2 · kilit kalkar: taban yoksa boş varsayılır", "🔴", lambda d: degistir(
        d, MODEL, "guard let taban else { return nil }",
        "let taban = self.taban ?? Taban(push: false, konular: [])")),
    ("M3 · fark kapısı kalkar (açılış yazar)", "🔴", lambda d: degistir(
        d, MODEL, "guard degisti else { return nil }", "_ = degisti")),
    ("M4 · gonderildi tabanı ilerletmez (çift yazma)", "🔴", lambda d: degistir(
        d, MODEL, "taban = Taban(push: govde.pushEnabled, konular: govde.allowedTopics)", "_ = govde")),
    ("M5 · ekran: POST listesi ekrandan kurulur", "🔴", lambda d: degistir(
        d, EKRAN, "allowedTopics: govde.allowedTopics",
        "allowedTopics: ekranHali.konular.filter { $0.value }.map { $0.key }")),
    ("M6 · ekran: önbellek kilidi açar", "🔴", lambda d: degistir(
        d, EKRAN, "ekranaCiz(BildirimKonuKaydi.ekranHali(", "ekranaCiz(kayit.sunucuOkundu(")),
    ("M7 · ekran: okuma düşünce kilit kapanmaz", "🔴", lambda d: degistir(
        d, EKRAN, "            kayit.kilitle()\n            saveDebounce?.cancel()\n",
        "            saveDebounce?.cancel()\n")),
    ("M8 · ekran: debounce kapısız kurulur", "🔴", lambda d: degistir(
        d, EKRAN, "        guard kayit.kayitGovdesi(ekran: ekranHali) != nil else { return }\n", "")),
    ("M9 · ekran: yazma düşünce kilit kapanmaz", "🔴", lambda d: degistir(
        d, EKRAN, "            kayit.kilitle()\n            refreshBackendData()\n",
        "            refreshBackendData()\n")),
    ("M10 · ikinci yazıcı (kapıyı atlar)", "🔴", lambda d: degistir(
        d, RIZA, "import Foundation\n",
        "import Foundation\nfunc mutYazici(vm: NotificationsPreferencesViewModel) {\n"
        "    vm.createOrUpdateNotificationsPreferences(pushEnabled: false, locale: \"en\", timezone: \"UTC\", allowedTopics: [])\n}\n")),
    ("M11 · eski bayrak geri gelir", "🔴", lambda d: degistir(
        d, EKRAN, "    @State private var yuklemeHatasi: String?\n",
        "    @State private var yuklemeHatasi: String?\n    @State private var togglesHydrated = false\n")),
    ("M12 · NotificationType SIGNAL düşer", "🔴", lambda d: degistir(
        d, TUR, '    case signal = "SIGNAL"\n', "")),
    ("M13 · Server yedinci konu ekler", "🔴", lambda d: degistir(
        d, "../Server/prisma/schema.prisma", "  SIGNAL\n}", "  SIGNAL\n  QUEST\n}")),
    ("M14 · vakum: model dosyası yok", "🔴", lambda d: sil(d, "IOS/" + MODEL)),
    ("M15 · vakum: Server şeması yok", "🔴", lambda d: sil(d, "Server")),
    ("K1 · KONTROL: yorumda eski kod", "🟢", lambda d: degistir(
        d, EKRAN, "    // 4. Kaydetme İşlemi\n",
        "    // 4. Kaydetme İşlemi\n    // eski: selectedTopics.append(\"SYSTEM\") · togglesHydrated = true\n")),
    ("K2 · KONTROL: modelde açıklama satırı", "🟢", lambda d: degistir(
        d, MODEL, "    var hidrasyonTamam: Bool { taban != nil }\n",
        "    /// Kilit açık mı (taze okuma geldi mi).\n    var hidrasyonTamam: Bool { taban != nil }\n")),
]


def main() -> int:
    print("═══ BİLDİRİM KONU KORUMA — MUTASYON SINAVI ═══")
    d = sahne()
    kod, cikti = kos(d)
    shutil.rmtree(d)
    print(f"M0 (mutasyonsuz)                                   → çıkış {kod}  {cikti.splitlines()[0][:70]}")
    if kod != 0:
        print("🔴 M0 YEŞİL DEĞİL — sınav anlamsız.\n" + cikti[-1500:])
        return 1

    gecen = 0
    for ad, beklenen, mut in MUTASYONLAR:
        d = sahne()
        mut(d)
        kod, cikti = kos(d)
        shutil.rmtree(d)
        gercek = "🔴" if kod != 0 else "🟢"
        tuttu = gercek == beklenen
        gecen += tuttu
        satirlar = [s for s in cikti.splitlines() if s.strip().startswith(("✕", "🔴"))] or cikti.splitlines()
        ozet = satirlar[-1].strip() if satirlar else "(çıktı yok)"
        print(f"{'✓' if tuttu else '✗'} {ad:50s} beklenen {beklenen} · gerçek {gercek}  {ozet[:90]}")

    print(f"═══ {gecen}/{len(MUTASYONLAR)} ═══")
    return 0 if gecen == len(MUTASYONLAR) else 1


_kod = main()
sys.exit(_kod)
