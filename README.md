# Seaside

Seaside is an attempt at a minimalistic Garmin watch face. This is heavily
inspired by (copied form) the watch mockup by [Commissioner Of
design™](https://dribbble.com/shots/4945320-Digital-Watch-face/) since I
thought it looked so nice. The mockup exposes a
[Figma](https://www.figma.com/file/LtmMgqxkZYt072YPx3A65uyQ/Digital-Watch-face?node-id=0%3A1)
document where font and sizes can be found.

<p float="left">
    <img src="./screenshots/fr965.png" alt="yellow" width="200"/>
    <img src="./screenshots/fr965-mint.png" alt="yellow" width="200"/>
    <img src="./screenshots/fr965-red.png" alt="yellow" width="200"/>
</p>

## Font

The font used is [Oswald](https://fonts.google.com/specimen/Oswald). Fonts
are made with Glyphsmith, and every font of the face is in one project,
`seaside.toml`:

| Font           | Font id             | Used for                                    |
| -------------- | ------------------- | ------------------------------------------- |
| `hour`         | `Hour`              | Hour                                        |
| `minute`       | `Minute`            | Minute                                      |
| `date`         | `Date`              | Date                                        |
| `date_large`   | `DateLarge`         | Date with large font                        |
| `date_small`   | `Date`, `DateLarge` | Date on screens below 360                   |
| `info`         | `Info`              | Week day, bottom info and battery           |
| `info_small`   | `Info`              | Week day, bottom info and battery below 360 |
| `info_large`   | `InfoLarge`         | Week day, bottom info and battery, large    |

Each font is designed for one screen and scaled to every other screen size the
watch face supports, listed as screen presets in the project. Building writes
each size to the matching `resources-<shape>-<width>x<height>/fonts` folder,
keeping `fonts.xml` and its `filter` up to date. The size it was designed for
goes in `resources/fonts`.

Scaling straight down from 454 makes the normal text and date too small on
screens below 360, so those screens get their own date and info fonts
designed for 240. Their 240 size goes in its own `resources-round-240x240`
folder instead (`fallback = false`), and the small date is exported as both
`Date` and `DateLarge` since a larger one doesn't fit the band.

Rebuild every font with:

```sh
gsmith build seaside.toml
```

The project refers to installed fonts, so `Oswald`, `FontAwesome7Free-Solid`
([Font Awesome Free](https://fontawesome.com/download)) and `WeatherIcons`
([Weather Font](https://github.com/Weatherfonts/weather-font)) need to be
installed. A new screen size is added to a preset's `sizes`, and `gsmith` only
fills in a `fonts.xml` that already exists, so create an empty
`<fonts></fonts>` one in a new folder first. Open the project in the
Glyphsmith studio to edit the fonts on a mockup of the face.

### Icon map

The info fonts draw icons from other fonts in place of characters the watch
face doesn't otherwise use. Most weather icons are from [Weather
Font](https://github.com/Weatherfonts/weather-font). It has no plain wind, fog
or thermometer icon, so those come from [Font Awesome
Free](https://fontawesome.com/search?ic=free) along with the steps icon.

| Icon           | Character | Font                                                                                      |
| -------------- | --------- | ----------------------------------------------------------------------------------------- |
| Steps          | `!`       | Font Awesome [`shoe-prints`](https://fontawesome.com/icons/shoe-prints?s=solid)           |
| Cloudy         | `@`       | Weather Font                                                                              |
| Rain and snow  | `#`       | Weather Font                                                                              |
| Haze (unused)  | `$`       | Weather Font                                                                              |
| Clear (night)  | `[`       | Weather Font                                                                              |
| Cloudy (night) | `^`       | Weather Font                                                                              |
| Partly cloudy  | `&`       | Weather Font                                                                              |
| Rain           | `*`       | Weather Font                                                                              |
| Snow           | `(`       | Weather Font                                                                              |
| Thunderstorm   | `)`       | Weather Font                                                                              |
| Clear          | `<`       | Weather Font                                                                              |
| Sunrise        | `>`       | Weather Font                                                                              |
| Tornado        | `]`       | Weather Font                                                                              |
| Windy          | `=`       | Font Awesome [`wind`](https://fontawesome.com/icons/wind?s=solid)                         |
| Fog            | `~`       | Font Awesome [`smog`](https://fontawesome.com/icons/smog?s=solid)                         |
| Unknown        | `+`       | Font Awesome [`temperature-half`](https://fontawesome.com/icons/temperature-half?s=solid) |

## Features

- Show current time, date and name of day
- Multiple color selections
- Configure when to show battery level (including always or never)
- Option to increase font size for better readability
- Option to show step count
- Change settings on the watch itself (requires API level 3.2)

## Links and References

- [Connect IQ Programmers
  Guide](https://developer.garmin.com/connect-iq/programmers-guide/)
- [API documentation](https://developer.garmin.com/connect-iq/api-docs/)
- [Screen sizes](https://developer.garmin.com/connect-iq/compatible-devices/)

## Build and run

To build an run this code you must have the [Connect IQ
SDK](https://developer.garmin.com/connect-iq/sdk/) installed and add the `bin`
directory from the SDK to your `PATH`.

```sh
# Create an output directory
$ mkdir -p out/production/seaside

# Launch the simulator
$ connectiq

# Compile the watch face
$ monkeyc \
    -d vivoactive3 \
    -f monkey.jungle \
    -o out/production/seaside/seaside.prg \
    -y path/to/dev_key.der

# Run it in the simulator
$ monkeydo out/production/seaside/seaside.prg vivoactive3

# Package it for release
$ monkeyc \
    -e \
    -f monkey.jungle \
    -o my_app.iq \
    -y path/to/dev_key.der
```

### Neovim

With [`garmin-monkeyc.nvim`](https://github.com/bombsimon/garmin-monkeyc.nvim):

```lua
:MonkeyC run fr965
:MonkeyC export
```

### VS Code

Or just, as you probably should, install the [VS Code
Extension](https://marketplace.visualstudio.com/items?itemName=garmin.monkey-c)
and build that way.

Or, even better, install the [Prettier Extension Monkey
C](https://marketplace.visualstudio.com/items?itemName=markw65.prettier-extension-monkeyc)
which contains the [Monkey C
Optimizer](https://github.com/markw65/monkeyc-optimizer) to build an optimized
version.
