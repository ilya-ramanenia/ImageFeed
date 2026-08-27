Decisions, considerations and todo

# Iteration 4 - Tests / tweaks

 One knob at a time. Test notes in Testlog.md

Made:
- fullscreen src.large → src.large2x. file was too small on a 3x phone
- fullscreen spinner 400ms → 800ms
- DEBUG: clearCachesOnLaunch wipes Nuke + URLSession caches on start
- DEBUG: one launch scroll, once per process, iOS 18+. hardSyntheticScroll pins to the bottom, longFingerScroll is a constant-speed drag via scrollTo(id). mutually exclusive. LaunchScroll lives in Debug/
- that harness is on debug/measure-tools, not in this tree
- loadMore drops image prefetch older than the last page, then prefetches the new page. kept, new baseline
- iOS 18 fullscreen zoom from the cell. iOS 16 is a push
- unit tests: repository mapping, two-page buffer, search leaves the feed, leftover prefetch drop
- offline: not shipped. if we did last-seen pages: URLSession URLCache for JSON, returnCacheDataElseLoad when the live request fails. images already sit on Nuke's HTTP URLCache while still fresh. not the catalog, not search. Authorization + Cache-Control have to actually store the json — check headers before calling it offline

Todo, device:

- memory peaks: cold start, hard scroll, after settle. Allocations
- main thread: scroll and decode. Time Profiler / Hitches, not Simulator
- same url again after scroll back: disk or memory, not net
- leftover prefetch drop: kept. new baseline
- search: feed list and scroll still there
- fullscreen: cell bitmap first, spinner only if large2x is slow (800ms)
- pull to refresh / reload: old prefetch gone
- stutter vs gray: gray on a hard scroll is still ok, hitch is not

# Iteration 3

Image pipeline, cache, simple fullscreen.

- thumbnail under the cell, prefetch the next batch, JSON pages in reserve
- better a gray cell on an absurd jump than warming the whole catalog
- a stutter is worse than a gray hole
- src.medium / src.large — download. ThumbnailOptions — decode size (not Resize after a full bitmap)
- after a page, ImagePrefetcher (2, .low for every batch). LazyImage is higher and coalesces. no per-page priority
- fullscreen: cell bitmap first, fade in large. spinner after 400ms, tap retries

Current caches:

Nuke default, two stores. limits still Nuke defaults - we are good with them for now.
- disk: HTTP URLCache on Nuke's own session (JPEG)
- memory: decoded thumbnails (ImageCache)

JSON (pages) uses URLSession's cache, not the image path.

Gray cells rare on current setup is expected - will tweak during testing.

# Iteration 2

Page loading and search as a second session. Fullscreen, image pipeline and cache are out of this iteration.

### Pages vs images

- pages are metadata: ids, urls, alt, size
- cheap and ordered, no reason to fetch page 5 before page 4
- do not build a scheduler around pages
- keep a buffer (at least 2 pages), request the next when about one page remains
- spinner at the bottom is a fallback for a fast fling, not the load trigger
- ForEach needs unique row ids, not unique photos. id is page-index. Pexels can repeat a photo on the same page, we show both

Images are the opposite: heavy, the useful set changes with scroll. Prefetch, cancel and priority belong there — not in this iteration.

### Search

- curated feed and search are two paging sessions
- starting search must not reset the feed list or its scroll offset
- feed grid stays mounted and hidden, search is disposable, not a tab

### Decoding / downsampling

Download size and decode size are different problems — not thought through in iteration 1.

- src.* is what we download
- decode size is what we keep in RAM
- downsample-at-decode is a candidate when the file is larger than the cell
- upsampling a smaller file only costs memory

Decisions to make:
- which src.* for grid vs fullscreen
- whether to downsample, and to what size
- measure on Instruments before locking cache limits

### Image loading (later)

- custom ImageLoader is no longer the default for this timebox
- a library is justified for decode, coalesce, memory+disk, cancel
- we still own: page buffer, search session, prefetch policy (visible vs upcoming), Instruments
- LazyImage is NukeUI, not the decoder, resize lives in ImagePipeline + processors

# Iteration 1

## Focus

- main focus: smoothness and UX
- find the balance between good UX and excessive resource usage: monitor dropped frames, time-to-image-displayed, loaded vs. displayed images
- make performance related components configurable for easily finding such balance
- find the optimal network load for concurrent requests

## Architecture

SwiftUI:
- chosen for development velocity and a state-driven UI model
- UI performance is achieved by explicit control of what we have in observable state (Display State contains only non-volatile information), stable identity, lazy rendering and careful control of main-thread work. For example, feed data contains only information about the feed, its pages and items, but no volatile image data
- UI layer stays as thin as possible and is responsible mainly for rendering a diffable collection of items

MVVM: ViewModel owns screen state and feed data, keeping UI logic separate from presentation.

Dependency Injection is used throughout the project. Dependencies are passed through init, with a simple Composition Root responsible for wiring the application.

### Data Flow

API -> Repository -> ViewModel -> SwiftUI

- Repository is responsible for pagination
- only MediaItem and page information reach SwiftUI
- image loading is a separate flow described below

Image loading:

SwiftUI Cell -> ImageLoader -> Memory Cache -> Disk Cache -> Network

- ImageLoader is responsible for loading and cancelling image requests
- caching is hidden behind the ImageLoader abstraction
- cache configuration is one of the important tasks for achieving performance goals

### Networking

- small custom URLSession layer
- GET requests, cancellation, retry and basic HTTP error handling

### Caching

- disk cache stores compressed image data
- memory cache stores decoded images
- image decoding is also a heavy part of the process we want to optimize and control
- memory and disk cache configurations are explicit performance decisions
  - cache size
  - time to live

Decisions to make:
- cache eviction policy
- memory cache lifecycle

### Prefetching

- core feature due to the application's performance focus
- visible content always has priority over prefetching
- feed pages and images should be prefetched when useful
- possible parameters to tune: number of concurrent requests, prefetch window, priority
- after a feed page is loaded, consider prefetching images that are likely to become visible soon
- if needed, page and image prefetching can be separated into independent mechanisms with shared resource management

## Performance

- performance related parameters should be configurable
- performance testing and tuning is a mandatory stage of the test
- find bottlenecks through profiling and consciously optimize based on real problems
- if we expose enough performance-related parameters and collect enough metrics, we can build an automated system to control performance and tune parameters across a matrix of different devices, network environments and other conditions. this is out of scope for the test and a future consideration for scaling the product
- performance metrics (out of scope for implementation): time to first image, frame hitches / dropped frames, time from cell display to image availability, amount of downloaded data, amount of downloaded data that turned out to be unnecessary, number of images downloaded but never needed

## Prewarming

- consider cache prewarming at application startup
- find the balance between UX, performance and mobile resource usage

## Search

- separate search state/mode in ViewModel
- SwiftUI searchable

## Initial Implementation

- create architecture skeleton and folder structure
- add simple DI and Composition Root
- add initial configuration with API key and performance-related settings
- implement basic robust networking layer
- implement minimal Repository without pagination
- build first SwiftUI grid with real API data
- commit first working iteration

## Things to keep in mind

- pagination
- search
- image loading and caching
- feed and image prefetching
- performance profiling and tuning
- cache prewarming
- keep performance-related parameters configurable
- after tests: nearer unread image page above leftover of the previous batch (one ImagePrefetcher cannot mix priorities)

## Future / Production Considerations

- start with production performance metrics, then use data from real users together with internal automated pipelines to build automated performance testing
- use these results to tune adaptive prefetching and other performance-related parameters based on device, network environment and other conditions
