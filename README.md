# ImageFeed

A two-column Pexels feed with endless scroll, search, and fullscreen. SwiftUI, iOS 16+. The goal is a large list that stays smooth on a real phone, with resources used reasonably — enough headroom, no bottlenecks.

**Setup.** Open `ImageFeed.xcodeproj`. Add a gitignored `Config/Secrets.xcconfig`:

```
PEXELS_API_KEY = your_key
```

Run on a device. The simulator is fine for checking behaviour, but it will not show you hitches. Knobs live in `AppConfig`: 30 photos per page, two pages kept ahead, two prefetch image downloads at a time - optimal value overall.

## Architecture

MVVM. The view model owns screen state: the curated feed, search, paging. The view only renders a list.

`AppContainer` is a small composition root. It wires `URLSession` → Pexels API → repository and passes dependencies through `init`.

Data flows API → Repository → ViewModel → SwiftUI. The repository turns a Pexels page into `MediaItem`s. Only that metadata reaches the UI — ids, URLs, alt, size. Image bytes are a separate path (Nuke, below).

## SwiftUI vs UIKit

For a high-volume image feed, UIKit is the safe default. A collection view would have given me cell reuse, prefetch index paths, and an explicit place to keep work off the main thread. SwiftUI is riskier here: identity churn, extra layout passes, and a `LazyVGrid` that is not `UICollectionView`.

I still used SwiftUI, because it is faster to ship a state-driven screen in a short test. The view only renders a list of rows. It does not own paging, search, or image bytes. `@Published` holds metadata — ids, URLs, alt, size. Cell height comes from the API width and height, so a row does not jump when the bitmap arrives.

## Why Nuke, and where it stops

Loading images is a well-known problem: download, decode off the main thread, coalesce the same URL, keep a file and a bitmap, cancel when the cell is gone. Nuke already does that. It is a safe dependency if it stays behind a fence — I talk to it through my own types, not from the view model.

A loader of my own would have been the same shape: a memory cache of decoded thumbs, HTTP disk for JPEGs, a small download queue, and coalescing so a visible cell and a prefetch share one request. The interesting part is still the policy: which pages to keep, which images to prefetch or drop, and the difference between file size and decode size. Nuke provides the pipeline, but we own the policy.

The fence is `Infrastructure/ImageLoading/`. The view model only talks `MediaItem`. `ImageRequests` is the shared cache key (URL + decode size) so the cell, the prefetcher, and fullscreen hit the same entry. `ImagePrefetching` hides Nuke’s `ImagePrefetcher`; tests pass in a recorder. `LazyImage` is the hook in the cell, not the decoder — thumbnail size is set on the pipeline.

JSON pages use `URLSession`, not Nuke. Image caching is two layers: HTTP `URLCache` keeps the JPEG file — the compressed download, the way a browser would. That is cheap. What costs RAM is the decoded bitmap I actually draw. That lives in Nuke’s memory cache, and I only keep it at cell size (see below).

## How scrolling stays smooth

A page of JSON is cheap and an image is not - So I treat them differently. 
I keep two pages of metadata in memory and ask for the next page when about one page of rows remains. Images are prefetched, cancelled, and prioritized. A row id is `page-index`, not the Pexels photo id, because Pexels can repeat a photo on the same page and I show both.

The grid downloads `src.medium`.Then it decodes at cell size (`ThumbnailOptions`). Download size and decode size are different problems. If I decoded the whole JPEG and shrunk it afterwards, I would have paid for a large bitmap I do not need. 
Decoding at the cell’s pixel size is why RAM stays proportional to what I show, not to the file on the network.

After a fast scroll I used to keep downloading old pages. On a 15 Pro a synthetic jump / scroll to the bottom loaded JSON through page 85 (~2550 photos). 
Memory sat at 77.6MB, and the network and disk were still busy after I had arrived. 
After optimization `loadMore` now drops prefetch older than the last page, then starts the new 30. Visible cells keep their download. 
**The same jump (page 85 ~2550 photos) then settled at 40.8MB, with CPU, disk, and network at 0.**

I also compared two prefetch slots with four, on good network and on 3G, at the scroll speed where gray cells just start to appear. Four is faster until it hitchs: page loads stall, and fullscreen waits after a gray wave. Two is slower and more even. I kept two. A gray hole on a hard fling is acceptable. A hitch is not.

## Fullscreen

Tap a cell and you should see a photo immediately. The cell bitmap is already in memory, so fullscreen shows that first. Then `src.large2x` fades in. A spinner only appears if that file is still missing after 800ms — a slow load should not flash a spinner for a frame.
I used `src.large` at first, switched to `large2x` after tests.
On iOS 18 the system zooms out of the cell (same id and namespace). On iOS 16 it is a normal push.

## Search

Search is a second paging session, not a tab. The feed stays mounted at opacity 0 so its scroll position survives.

## Offline (not shipped)

The idea is to store last-seen pages only. Those pages already go through `URLSession` and HTTP `URLCache`.
Images already sit on Nuke’s HTTP `URLCache` while they are still fresh. For images I could use a file cache instead of `URLCache` and ignore Cache-Control from the server. That is a possible solution, and it needs a product justification.
Search can be offline too: I would store the JSON collections keyed by query.

## Trade-offs and what is next

- Gray cell over a stutter.
- Decode at cell size: slightly softer image quality + a second request for fullscreen, vs low RAM with no peaks.
- Two prefetch slots: more gray cells on a fast scroll, but no dips and no clogged channel on an average or weak internet. A bit slower in theory, but stable overall — it feels more responsive. No difference on a fast link, in real use.
- Cache size: with the current pipeline, Nuke’s default 150MB disk is enough. No need to shrink it or grow it.
- Nuke: a library for a well-known problem, against one more dependency. I fenced it so it does not become the product.
- SwiftUI vs UIKit: faster to ship a state-driven screen, against less explicit control of reuse and main-thread work.

Next: pick the prefetch slot count from the network I am on — 2 on a weak path, 4 on a strong one — so a bad link stays even and a good link fills cells faster. 
Device tests show that approach can work. My recommendation is still to wait for analytics from real devices, and for a real product reason that we cannot live with empty cells for a while.
