#!/usr/bin/env python3
"""REALTIME KUYRUK NÖBETİ (2026-09-05, HAT ⑲ · 20.31)

Ölçüldü (simülatör, Thread Sanitizer, 31 kapanış): `RealTimeService.urlSession(didCloseWith:)` delegate
kuyruğunda `task = nil` yazarken `sendPing` workQueue'da aynı alanı okuyordu — kilitsiz güçlü-referans
yazımı (çift release = EXC_BAD_ACCESS sınıfı). Sahiplik modeli `lfaOutbox`taki gibi: alanlar YALNIZ workQueue'da.

Korunanlar (RealTimeService.swift):
  A. Alan atamaları (`task receiveTask pingTask reconnectTask isConnecting reconnectAttempt isSessionReplaced
     isUserInitiatedClose`) yalnız (i) gövdesi `kuyrukOnKosulu()` ile başlayan fonksiyonda, (ii) `workQueue.async {`
     bloğunda / `.receive(on: workQueue).sink {` kapamasında ya da (iii) `deinit` içinde. `Task {` kapaması içinde
     (iç WQ bloğu hariç) atama YASAK.
  B. Her `public func urlSession(` delegate gövdesi `workQueue.async {` içerir ve `webSocketTask === self.task`
     kimlik kapısı taşır.
  C. `Task {` kapaması içinden `connectInternal()` doğrudan çağrılmaz (hop şart).
  D. `handleFailure(` sarmalayıcıdır (gövde yalnız hop); `handleFailureLocked` `kuyrukOnKosulu()` + `failed !== task`
     kimlik kapısıyla başlar; `startReceiveLoop(task t:` soketi bir kez alır, döngüde `self.task` OKUNMAZ.
  E. `workQueue.sync` dosyada geçmez (deadlock).

Mutasyon: didClose hop'u sökülür ⇒ A/B 🔴 · handleFailureLocked ön-koşulu silinir ⇒ A 🔴 · reconnectTask doğrudan
connectInternal ⇒ C 🔴 · `===` kapısı silinir ⇒ B 🔴 · receive döngüsüne `self.task` okuması geri ⇒ D 🔴 ·
connectInternal catch cooperative yazımı ⇒ A 🔴.
"""
import re, sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
F = KOK / "CryptoHighway/Service/RealTime/RealTimeService.swift"
ALANLAR = r"(task|receiveTask|pingTask|reconnectTask|isConnecting|reconnectAttempt|isSessionReplaced|isUserInitiatedClose)"
ATAMA = re.compile(r"^\s*(self\.)?" + ALANLAR + r"\s*(=|\+=)\s")
FN = re.compile(r"^(public |private |fileprivate |internal |@\w+ |override )*func \w+")


def yorumsuz_satirlar(s: str):
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    out = []
    for ln in s.splitlines():
        ln = re.sub(r'"(?:[^"\\]|\\.)*"', '""', ln)   # dize literalleri ({ } sayılmasın, yorum kodu taklit etmesin)
        if ln.strip().startswith("//"):
            out.append("")
        elif "//" in ln and "://" not in ln:
            out.append(ln.split("//")[0])
        else:
            out.append(ln)
    return out


def guvenli_mi(yigin) -> bool:
    for g in reversed(yigin):
        if g[0] in ("WQ", "DEINIT") or (g[0] == "FN" and g[2]):
            return True
        if g[0] == "TASK" or (g[0] == "FN" and not g[2]):
            return False
    return False


def main() -> int:
    if not F.exists():
        print(f"🔴 dosya yok: {F.relative_to(KOK)}"); return 1
    ham = F.read_text(encoding="utf-8")
    satirlar = yorumsuz_satirlar(ham)
    temiz = "\n".join(satirlar)
    hata = []

    yigin = []            # [tur, brace_d, onkosullu, acilis_satiri]
    derinlik = 0
    acik_fn = None
    onceki = ["", "", ""]
    n_atama = 0
    for i, ln in enumerate(satirlar, 1):
        st = ln.strip()
        # 1) atama — satır bağlam AÇMADAN önce denetlenir (dış bağlam)
        if ATAMA.match(ln):
            n_atama += 1
            if not guvenli_mi(yigin):
                b = yigin[-1][0] if yigin else "?"
                hata.append(f"A: satır {i} alan ataması workQueue dışında: `{st[:60]}` (bağlam {b})")
        # 2) C — Task içinden doğrudan connectInternal()
        if "connectInternal()" in st and not FN.match(st) and "workQueue.async" not in st:
            icinde_task = False
            for g in reversed(yigin):
                if g[0] == "WQ": break
                if g[0] == "TASK": icinde_task = True; break
            if icinde_task:
                hata.append(f"C: satır {i} Task{{}} içinden doğrudan connectInternal() (hop şart)")
        # 3) bağlam açılışları
        if FN.match(st) or st.startswith("deinit"):
            g = ["DEINIT" if st.startswith("deinit") else "FN", None, False, None]
            yigin.append(g); acik_fn = g
        if acik_fn is not None and acik_fn[1] is None:
            if "{" in st:
                acik_fn[1] = derinlik + 1; acik_fn[3] = i
        elif acik_fn is not None and st and i > acik_fn[3]:
            if "kuyrukOnKosulu()" in st:
                acik_fn[2] = True
            acik_fn = None
        if "workQueue.async" in st and "{" in st:
            yigin.append(["WQ", derinlik + 1, True, i])
        elif ".sink {" in st and any(".receive(on: workQueue)" in o for o in onceki + [st]):
            yigin.append(["WQ", derinlik + 1, True, i])
        elif re.search(r"\bTask\s*(\.detached)?\s*\{", st) and "func " not in st:
            yigin.append(["TASK", derinlik + 1, False, i])
        # 4) brace sayımı
        derinlik += st.count("{") - st.count("}")
        while yigin and yigin[-1][1] is not None and derinlik < yigin[-1][1]:
            yigin.pop()
        onceki = onceki[1:] + [st]

    # B: delegate gövdeleri
    for m in re.finditer(r"public func urlSession\(.*?\n    \}\n", temiz, flags=re.S):
        g = m.group(0)
        if "workQueue.async" not in g:
            hata.append("B: delegate gövdesi workQueue.async içermiyor: " + g.splitlines()[0][:60])
        if "webSocketTask === self.task" not in g:
            hata.append("B: delegate gövdesinde kimlik kapısı (webSocketTask === self.task) yok")

    # D
    m = re.search(r"private func handleFailure\(_ error: Error, from failed: URLSessionWebSocketTask\? = nil\) \{\n(.*?)\n    \}\n", temiz, flags=re.S)
    if not m:
        hata.append("D: handleFailure(_:from:) sarmalayıcı yok")
    elif "workQueue.async" not in m.group(1) or "handleFailureLocked" not in m.group(1) or ATAMA.search(m.group(1)):
        hata.append("D: handleFailure gövdesi hop'tan ibaret değil")
    if not re.search(r"private func handleFailureLocked\(.*?\) \{\n\s*kuyrukOnKosulu\(\)\n\s*if let failed, failed !== task \{ return \}", temiz):
        hata.append("D: handleFailureLocked ön-koşul + kimlik kapısıyla başlamıyor")
    if "private func startReceiveLoop(task t: URLSessionWebSocketTask)" not in temiz:
        hata.append("D: startReceiveLoop soketi parametre olarak almıyor")
    else:
        g = temiz.split("private func startReceiveLoop(task t: URLSessionWebSocketTask)", 1)[1].split("private func handleText", 1)[0]
        if re.search(r"self\.task\b", g):
            hata.append("D: receive döngüsü self.task okuyor (cooperative pool'dan alan okuması)")
    # E
    if "workQueue.sync" in temiz:
        hata.append("E: workQueue.sync var (deadlock)")
    if n_atama < 10:
        hata.append(f"vakum: alan ataması yalnız {n_atama} bulundu (beklenen ≥10)")

    if hata:
        print(f"🔴 REALTIME KUYRUK NÖBETİ: {len(hata)} ihlal")
        for h in hata: print("   ✕ " + h)
        return 1
    print(f"✅ REALTIME KUYRUK NÖBETİ TEMİZ — {n_atama} alan ataması yalnız workQueue · delegate hop+kimlik · handleFailure kilitli · receive soketi bir kez")
    return 0


if __name__ == "__main__":
    sys.exit(main())
