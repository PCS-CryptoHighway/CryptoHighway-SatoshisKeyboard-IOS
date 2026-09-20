# -*- coding: utf-8 -*-
import io
import os
import re

IOS = str(Path.home() / "Documents/CryptoHighwayIOS/CryptoHighway")
EMOJI = re.compile("[\U0001F300-\U0001FAFF☀-➿⭐⬆↔-↪⏩-⏺]")
UI = ["View/Main/Game/LFAPlayView.swift", "Components/Tutorial/CoachmarkEngine.swift",
      "Components/Settings/GraphicsSettingsView.swift", "View/Main/Profile/ProfileSubViews/ItemStageView.swift",
      "NewComponents/Common/MultiTouchTapView.swift", "Utils/AmbientBreath.swift", "ViewModel/RiftViewModel.swift"]
for rel in UI:
    p = os.path.join(IOS, rel)
    for i, l in enumerate(io.open(p, encoding="utf-8", errors="replace").read().split("\n"), 1):
        if EMOJI.search(l) and not l.strip().startswith("//"):
            print("%s:%d  %s" % (rel, i, l.strip()[:110]))
print("════ streak tutorial ════")
for k, _, fs in os.walk(IOS):
    for f in fs:
        if "Streak" in f and "Tutorial" in f:
            p = os.path.join(k, f)
            n = len(EMOJI.findall(re.sub(r"^[^\S\n]*//.*$", "", io.open(p, encoding="utf-8").read(), flags=re.M)))
            print(os.path.relpath(p, IOS), "ham emoji:", n)
