# Ember

A console-style Fullscreen theme for [Playnite](https://playnite.link). Big art, a quiet monochrome interface, one brass accent, a tracing focus with an RGB underglow, and a diamond-ring eclipse boot.

> **Status: v0.1, first build — untested on Windows.** It was written against Playnite's default Fullscreen theme (Theme API 2.0.0) and checked for valid XAML, but it has not been loaded in Playnite yet. Expect a round of fixes after the first run.

## What's in v0.1

| Area | What it does |
| --- | --- |
| Home screen | Full-bleed art for the selected game, dark fade for legibility, top bar, big hero title with playtime and last played, one row of games, monospace controller hints |
| Focus | Unselected games dim; the selected one gets a fine trace line drawn around it (0.6 s) and a muted RGB underglow |
| Blades (first pass) | Your Playnite filter presets show as quiet monospace tabs in the top bar; the active one turns brass |
| Boot | `Videos/boot.mp4` plays once at startup, then the screen fades from white into the menu |
| Sound | `audio/navigation.wav` (move), `audio/activation.wav` (select), `audio/background.mp3` (ambient loop) |

Not yet built: true sliding blades, the Guide panel, idle mode, the Library letter rail, theme music on rest. See the design spec for the full target.

## Install for testing

1. Install the fonts **Inter Tight** and **IBM Plex Mono** (both free on Google Fonts). The theme falls back to Inter/Segoe UI and Consolas without them.
2. Copy the `theme` folder to `%AppData%\Playnite\Themes\Fullscreen\Ember` (or run `scripts\Install-Dev.ps1`).
3. In Playnite: **Settings → Fullscreen → Theme → Ember**, then switch to Fullscreen mode.

### Recommended Playnite settings

- **Fullscreen → Layout:** Rows `1`, Columns `7`, Item spacing `24`
- **Fullscreen → Layout:** turn off *Show game titles* (the title is shown large in the hero)
- **Fullscreen → Audio:** background music around 25%
- **Filter presets:** name them like blades, e.g. `Home`, `Library`, `Collections`

### Boot into Ember (optional)

`scripts\ConsoleMode.ps1 -Mode Install` makes Windows boot straight into Playnite Fullscreen, with a Desktop Mode button and a Return to Game Mode shortcut. `-Mode Uninstall` undoes it.

### Extra sounds

`extras/playnite-sounds/` holds the launch, achievement, whoosh and back sounds for the [Playnite Sounds](https://github.com/joyrider3774/PlayniteSound) add-on. `F_GameStarting.wav` is already named for its Fullscreen "game starting" slot.

## Packaging

Playnite's Toolbox turns the folder into an installable `.pthm`:

```cmd
Toolbox.exe pack "%AppData%\Playnite\Themes\Fullscreen\Ember" "C:\some\output\folder"
```

Only files Ember changes are shipped; everything else falls back to Playnite's default theme, so new Playnite features keep working.

## Repo layout

```
theme/                   the Playnite theme folder (theme.yaml at its root)
  Constants.xaml         palette, fonts, base text styles
  Views/Main.xaml        home screen + boot overlay
  DerivedStyles/         game tile, focus trace + underglow, controller hints
  CustomControls/        filter presets as blade tabs
  audio/  Videos/  Images/
scripts/                 ConsoleMode.ps1, Install-Dev.ps1
extras/playnite-sounds/  sounds for the Playnite Sounds add-on
```

## Design references

- Design spec: https://claude.ai/artifact/S4KnHXbhL85ijutJY4S6kg
- Interactive prototype and mockups: https://claude.ai/artifact/8EN82yeD2T6HiWWsTPyecz

## Wide tiles

Ember's game row uses wide 16:9 cards showing each game's background art, falling back to the box cover. Playnite sizes the tiles from one global setting, so set it once:

1. Desktop mode → Settings → Appearance → Layout → **Cover art aspect ratio** → **16:9**. Desktop's grid view uses this setting too.
2. Fullscreen settings → Layout → **Rows: 1**.

For sharp art, install the **SteamGridDB** add-on and download backgrounds for your library.

## Setting up the blades

The blades on the right edge are Playnite **filter presets**. In Desktop mode:

1. Filter the library the way you want (for example, installed games only), then save it as a preset from the filter panel. Make one per blade: *Home*, *Library*, *Installed*, *Collections*.
2. Open each preset's settings and turn on **Show in Fullscreen mode**.
3. In Fullscreen, **LB / RB** (or F2 / F3) moves between blades.

No visible presets means no blades.

## Game music

Playnite can't play per-game music by itself. Ember uses the **Playnite Sounds** add-on:

1. Desktop mode → Add-ons → Browse → install **Playnite Sounds**, then restart.
2. Add-on settings: turn on music in Fullscreen and set the music type to **Game**.
3. Select your games → right-click → Extensions → Playnite Sounds → **Download music** (or drop an MP3 into the game's music folder).
4. Optional: copy `theme/audio/background.mp3` into Playnite Sounds' default music folder so games without a track get Ember's ambient pad.
5. Turn off Playnite's own background music (Fullscreen settings → Audio) so two tracks don't overlap.
