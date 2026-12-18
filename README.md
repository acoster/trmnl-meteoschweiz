# MeteoSwiss for TRMNL

A TRMNL recipe (private plugin) showing the local forecast for a Swiss postal code, using
MeteoSwiss data:

- current temperature and weather symbol, today's high/low, sunrise/sunset
- 24-hour temperature curve with hourly precipitation bars (full layout)
- 6-day outlook
- highest active MeteoSwiss / natural-hazard warning (avalanche, forest fire, wind…), orange at level 3 and
  red at levels 4–5 on colour screens

Supported layouts: full, half horizontal, half vertical and quadrant. Labels in DE / FR / IT / EN.

### Cursed mode

Optional, off by default. Set **Cursed mode** to Rarely, Sometimes, Often or Always and, on roughly
1 screen in 20 / 8 / 3 / every screen, the forecast is replaced by one of seven eldritch scenarios: a rain of frogs,
fire and brimstone at 666°, an eternal night, the stars aligning, a meteor shower, the lake waking up, or
Cthulhu himself, risen from R'lyeh.
The title bar reads *MeteoAbyss*, the outlook climbs 111° a day to ∞, and the 24-hour curve heads off the chart.

Liquid has no random numbers, so `src/shared.liquid` hashes the 10-minute observation time to decide whether a
screen is cursed and which scenario it gets. `tests/plugin_spec.rb` repeats that hash to draw every scenario.

## Data source

`https://app-prod-ws.meteoswiss-app.ch/v1/plzDetail?plz=<PLZ>00`, the JSON endpoint behind
the official MeteoSwiss app. The `plz` parameter is the 4-digit postal code followed by `00`.
This endpoint is undocumented, so MeteoSwiss could change it at any time.

### Official open data

MeteoSwiss publishes [local forecasts as Open Data](https://opendatadocs.meteoswiss.ch/e-forecast-data/e4-local-forecast-data)
(CC BY, "Source: MeteoSwiss") for about 6,000 points, postal codes included. For now it is
bulk download only: one CSV per parameter covering every point, up to ~33 MB per hourly file.
TRMNL needs a JSON URL for a single location, so the recipe can't use it yet. A per-location
API (FSDI's OGC Features API) is on the [roadmap](https://opendatadocs.meteoswiss.ch/general/roadmap)
as a beta, targeted for around February 2027. Warnings are not part of the open data.
The migration is tracked in [#2](https://github.com/acoster/trmnl-meteoschweiz/issues/2).

### Icons

MeteoSwiss's own weather-symbol graphics are proprietary; only the symbol codes may be reused.
The recipe uses [Weather Icons](https://erikflowers.github.io/weather-icons/) instead (SIL OFL 1.1, loaded from cdnjs).
`src/shared.liquid` maps each MeteoSwiss symbol code (day 1–42, night 101–142) to a Weather Icons class.

## Install in the TRMNL web UI

1. Plugins → Private Plugin → New. Strategy: **Polling**.
2. Polling URL: `https://app-prod-ws.meteoswiss-app.ch/v1/plzDetail?plz={{ postal_code }}00`
3. Form fields: paste the `custom_fields:` list items from `src/settings.yml`.
4. Markup: paste `src/shared.liquid` into **Shared**, and each layout file into its tab.
5. Save, set your postal code, then Force Refresh.

## Install with trmnlp

```sh
trmnlp serve   # local preview at http://localhost:4567, uses .trmnlp.yml values
trmnlp login
trmnlp push    # creates/updates the private plugin
```

CI (`.github/workflows/trmnl.yml`) lints and tests every push and PR, and pushes `main` to
the TRMNL plugin when the `TRMNL_API_KEY` repository secret is set. `trmnlp push` rewrites
`src/settings.yml` without `name`, `description` and `refresh_interval`: don't commit that.

## Files

```
src/settings.yml          plugin config + form fields
src/shared.liquid         settings, translations, time helpers, warnings, chart JS
src/full.liquid           800×480
src/half_horizontal.liquid
src/half_vertical.liquid
src/quadrant.liquid
.trmnlp.yml               local dev values
```

## Tests

```sh
trmnlp test                  # every device/orientation, failing API, each language
trmnlp test --report report  # plus a page of every screen drawn (report/index.html)
```

`tests/fixtures/zurich.json` is a saved API response used as the mock.

## License

Licensed under the [Apache License 2.0](LICENSE).
