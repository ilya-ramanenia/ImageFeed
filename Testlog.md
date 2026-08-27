 # Testlog - performance and profiling

Start baseline: a simple, reliable system - quality can be a bit low and not every resource has to be ready. that is fine.

## Test 3 — 15 Pro

Added automatic longFingerScroll - programmatic swipe for deterministic tests (LaunchScroll.swift).

Tested several launches with longFingerScroll, and found threshold 4000 pt/s where we just start to have gray/empty cells.

2 vs 4 prefetch slots, leftover drop on, good net and 3G (network link conditioner).

4 loads images faster. it also digs a hole more often: stutter, page hitching, longer freezes. after a gray wave the app needs more time to catch up, fullscreen waits longer. 2 is slower and more even.

Keep. imagePrefetchConcurrent = 2.

Production: gather more data, then adapt slot count to the current path. slot count can follow connection quality — that needs data again, not a guess. watch backend/CDN load, not only gray cells.


## Test 2 — 15 Pro

Added automatic hardSyntheticScroll - programmatic swipe for deterministic tests (LaunchScroll.swift).
Added clear cache on launch.

Tested several launches with hardSyntheticScroll - found that leftover prefetch still queued keeps working after we arrive, and dropping it on loadMore is clearly better:

- memory 77.6 → 40.8 MB, plateau almost immediately
- queued: network and disk kept going after scroll finished - not good.

Changed:
- leftover prefetch: on loadMore drop older than the last page, then prefetch the new 30. keep. new baseline

## Test 1 — 15 Pro

Cold start + hard scroll with finger.

- gray wave on a hard scroll. JSON ahead, images ready from net
- fullscreen soft
- feed a bit soft too. left for later

Changed:
- fullscreen src.large → src.large2x. file was 487×650, screen ~1290px. bigger file
