#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SES HAVUZU AŞAMALI KURULUM NÖBETİ — #478 (sk-478-dil-onbellek, 2026-11-23)

Açılışta 112 AVAudioPlayer'ın hepsi `prepareToPlay` ediliyordu; SK Terminal
izinde (Debug, sim) açılıştan ≈17 sn boyunca 3,7 sn arka plan CPU'su,
maliyetin %99,6'sı `prepareToPlay` (IOS-xcode `donusum-kanit/perf/OLCUM.md`).
Bu nöbet `Service/SFXManager.swift`in aşamalı kuruluşunu kaynaktan okur:

  S1  havuz kurulurken YALNIZ ilk ses hazırlanır (döngü yok, `players = [p]`);
      hedef ses sayısı miks tablosundan gelir (eksiltme yok: `hedef = max(1, voices)`)
  S2  kalan sesler ilk çalışta büyür ve büyütme kurucu kuyruktadır
      (`play` → `buyut(pool)` → `kurucu.async`), ana iş parçacığında hazırlık yok
  S3  havuzu kurulmamış ses SESSİZ DÜŞMEZ: istek üzerine `.userInitiated`
      işte kurulur ve çalar
  S4  açılış kurulumu ana iş parçacığında değil: `buildPools` içindeki her
      havuz kurulumu `kurucu.async` bloğunda; kurucu kuyruk `.utility`
  S5  açılış BÜTÜN sesleri kurar (öncelik + kalan `allCases`); çağrı noktası
      ≥ 3 olan her `ActionSound` öncelik listesinde
  S6  `mediaServicesWereReset` yeniden kurar (kuşak sayacı eski işleri düşürür)
  S7  çalma ana iş parçacığında değil: `PlayerPool.play` gövdesi `calici` seri
      kuyruğunda (`.userInteractive`); `currentTime = 0` (AudioQueuePrime, 4a5b
      izinde ana iş parçacığında çağrı başına 80–400 ms) yalnız çalan/yarım
      kalan oynatıcıda yazılır

Çıkış: kırmızı yasa varsa 1.
"""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SFX = KOK / "CryptoHighway/Service/SFXManager.swift"


def govde(metin: str, bas: str) -> str:
    """`bas` ile başlayan bildirimin { } gövdesi (süslü parantez sayımıyla)."""
    i = metin.find(bas)
    if i < 0:
        return ""
    j = metin.index("{", i)
    d = 0
    for k in range(j, len(metin)):
        if metin[k] == "{":
            d += 1
        elif metin[k] == "}":
            d -= 1
            if d == 0:
                return metin[j:k + 1]
    return ""


def cagri_sayilari() -> dict[str, int]:
    r = subprocess.run(["git", "grep", "-h", "-o", "-E",
                        r"(playEnhanced|playAttackThrottled)\((ActionSound)?\.[a-zA-Z]+", "--", "CryptoHighway"],
                       capture_output=True, text=True, cwd=KOK, timeout=60)
    say: dict[str, int] = {}
    for l in r.stdout.splitlines():
        ad = l.rsplit(".", 1)[-1]
        say[ad] = say.get(ad, 0) + 1
    return say


def main() -> int:
    m = SFX.read_text(encoding="utf-8")
    sonuc = []

    init = govde(m, "        init?(url: URL, voices: Int, volume: Float = 1.0)")
    s1 = bool(init) and "for _ in" not in init and "players = [p]" in init and "hedef = max(1, voices)" in init \
        and "prepareToPlay" not in init
    sonuc.append(("S1", s1, "PlayerPool.init yalnız ilk sesi hazırlar" if s1 else f"init gövdesi: {init[:160]!r}"))

    play = govde(m, "        func play(scale: Float = 1.0) -> Bool")
    buyutF = govde(m, "    private func buyut(_ pool: PlayerPool)")
    cagri = len(re.findall(r"if (pool|self\.pool)?\.?play\((scale: scale)?\) \{ (self\.)?buyut\(pool\) \}", m))
    s2 = ("players.count < hedef" in play and "kurucu.async" in buyutF and "pool.buyut()" in buyutF
          and cagri >= 3 and "prepareToPlay" not in play)
    sonuc.append(("S2", s2, f"büyütme kurucu kuyrukta · çağrı noktası {cagri}"))

    pe = govde(m, "    func playEnhanced(_ sound: ActionSound) {")
    s3 = re.search(r"DispatchQueue\.global\(qos: \.userInitiated\)\.async \{ \[weak self\] in\s*"
                   r"guard let self, let pool = self\.aksiyonKur\(sound, kusak: k\) else \{ return \}\s*"
                   r"if pool\.play\(scale: scale\) \{ self\.buyut\(pool\) \}", pe) is not None
    sonuc.append(("S3", s3, "kurulmamış ses istek üzerine kurulup çalar" if s3 else "sessiz düşüş yolu var"))

    bp = govde(m, "    private func buildPools() {")
    havuz = bp.count("PlayerPool(") + bp.count("aksiyonKur(")
    ici = sum(len(re.findall(r"PlayerPool\(|aksiyonKur\(", govde(bp[i:], "kurucu.async")))
              for i in [x.start() for x in re.finditer(r"kurucu\.async", bp)])
    s4 = (havuz >= 2 and ici == havuz
          and 'DispatchQueue(label: "cryptohighway.sfx.havuz", qos: .utility)' in m)
    sonuc.append(("S4", s4, f"buildPools kurulum {havuz} · kurucu kuyrukta {ici}"))

    ol = re.search(r"static let oncelik: \[ActionSound\] = \[(.*?)\]", m, re.S)
    oncelik = set(re.findall(r"\.([a-zA-Z]+)", ol.group(1))) if ol else set()
    sik = {a for a, n in cagri_sayilari().items() if n >= 3}
    cases = set(re.findall(r"^\s*case (\w+) = \"sfx_", m, re.M))
    sik &= cases
    eksik = sorted(sik - oncelik)
    s5 = bool(ol) and not eksik and "ActionSound.allCases.filter { !Self.oncelik.contains($0) }" in bp
    sonuc.append(("S5", s5, f"öncelik {len(oncelik)} ses · sık kullanılan eksik: {eksik or 'yok'}"))

    s6 = ("mediaServicesWereResetNotification" in m and "self?.buildPools()" in m and "kusak += 1" in bp)
    sonuc.append(("S6", s6, "medya sıfırlaması yeniden kurar"))

    cal = govde(play, "Self.calici.async")
    s7 = (bool(cal) and "p.play()" in cal and "p.currentTime = 0" in cal
          and "if p.isPlaying || p.currentTime != 0 { p.currentTime = 0 }" in cal
          and play.count("p.play()") == 1 and play.count("p.currentTime = 0") == 1
          and 'DispatchQueue(label: "cryptohighway.sfx.cal", qos: .userInteractive)' in m)
    sonuc.append(("S7", s7, "çalma `calici` kuyruğunda, boşta oynatıcı yeniden hazırlanmaz" if s7
                  else "çalma ana iş parçacığında ya da koşulsuz yeniden hazırlık"))

    kirmizi = 0
    for yasa, ok, ayr in sonuc:
        print(f"{'✅' if ok else '🔴'} {yasa} {ayr}")
        kirmizi += 0 if ok else 1
    print(f"── SES HAVUZU 478: {len(sonuc) - kirmizi}/{len(sonuc)} yasa yeşil")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
