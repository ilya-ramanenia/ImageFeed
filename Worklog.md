# Decisions, considerations and todo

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
- if we expose enough performance-related parameters and collect enough metrics, we can build an automated system to control performance and tune parameters across a matrix of different devices, network environments and other conditions; this is out of scope for the test and a future consideration for scaling the product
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


## Future / Production Considerations

- start with production performance metrics, then use data from real users together with internal automated pipelines to build automated performance testing
- use these results to tune adaptive prefetching and other performance-related parameters based on device, network environment and other conditions
