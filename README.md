<p align="center">
  <img src="docs/icon.png" width="128" height="128" alt="GameOver icon: a pixelated invader with X eyes">
</p>

# GameOver

A tiny macOS menu bar timer that ends the gaming session for you:

- Set a timer in minutes (the last used duration is remembered).
- Five minutes before the end, it plays a Space Invaders–style warning sound.
- When the time is up, it turns off the display and locks the screen.

While no timer runs, the menu bar shows a pixelated invader with X eyes. While a timer runs, it shows the remaining time (`42:17`), or `⏸ 42:17` when paused. Click it to start, pause, resume or stop (cancel) the timer.

<p align="center">
  <img src="docs/screenshot.avif" width="368" alt="GameOver panel opened from the menu bar, with a 45 minute duration and Start, Settings and Quit buttons">
</p>

## Install

GameOver requires a Mac with Apple Silicon and macOS 14 (Sonoma) or later.

1. Download `GameOver-<version>.zip` from the [releases page](https://github.com/hupf/gameover/releases).
2. Unzip it and move `GameOver.app` to your Applications folder.
3. Open it. The app isn't notarized by Apple, so macOS blocks the first launch: go to System Settings › Privacy & Security, scroll down and click **Open Anyway**. Alternatively, run:

   ```sh
   xattr -dr com.apple.quarantine /Applications/GameOver.app
   ```

To verify the download, put the `.sha256` file next to the zip and run `shasum -a 256 -c GameOver-<version>.zip.sha256`.

## ⚠️ Lock screen setting

GameOver locks the screen by running `pmset displaysleepnow`, which only turns the display off. macOS only asks for the password afterwards if this is set:

**System Settings › Lock Screen › "Require password after screen saver begins or display is turned off" → Immediately**

With any other value, the display just goes dark and wakes up again without a password.

## Build from source

Requires the Apple Command Line Tools (`xcode-select --install`). Xcode is not needed.

The app is built with Swift Package Manager (`swift build`). SwiftPM compiles the binary but can't create a `.app` bundle, so a `Makefile` does the bundling (binary, `Info.plist`, icon and sound) and signs the app ad hoc for local use.

| Command        | What it does                                                                    |
| -------------- | ------------------------------------------------------------------------------- |
| `make`         | Builds `build/GameOver.app`                                                     |
| `make run`     | Builds and launches the app                                                     |
| `make install` | Builds and copies the app to `~/Applications` (quits a running instance first)  |
| `make debug`   | Builds a test version: minutes count as seconds, the warning comes at 10 s      |
| `make run-debug` | Builds and launches the test version                                          |
| `make release` | Builds `build/GameOver-<version>.zip` and a `.sha256` checksum                  |
| `make assets`  | Regenerates the app icon, the warning sound and `docs/icon.png`                 |
| `make clean`   | Removes all build output                                                        |

To start GameOver automatically, open **Settings…** in the GameOver panel and turn on "Start GameOver at login". The login item points to the app's current location, so run `make install` first and enable it from `~/Applications/GameOver.app`.

## Testing the full cycle quickly

```sh
make run-debug
```

Enter `20` and start: the timer runs 20 seconds, plays the sound at 10 seconds left, and locks the screen at 0. The panel shows a red "DEBUG build" note so you can tell it apart. Run `make install` (or `make`) afterwards to get the normal build back.

## Releasing

Versions come from git tags. To publish version 1.2.0:

```sh
git tag v1.2.0
git push origin v1.2.0
```

The [Build workflow](.github/workflows/build.yml) then runs `make release` on GitHub Actions and creates a GitHub release with the zip and its checksum. It also builds every push to `main` and every pull request, without publishing anything.

For reproducible builds, the workflow pins the runner image (`macos-15`) and the Xcode version. Change them on purpose, in one commit. Local builds get their version from `git describe` too: a build between tags shows up as e.g. `1.2.0-3-gabc1234` in Settings, with `-dirty` if there were uncommitted changes.

## Customizing

- **Sound:** replace `Resources/invader.wav` with any WAV file (keep the name) and rebuild. The default sound is synthesized by `Scripts/MakeAssets/main.swift`; it's an homage to the arcade sounds, not the original samples.
- **Invader:** the pixel art lives in `Sources/GameOver/InvaderPixels.swift`. After editing it, run `make assets` to update the app icon too.

## Fullscreen games

In fullscreen games (including Windows games in CrossOver), the menu bar is hidden, but the timer keeps running. The warning sound plays over the game audio, and the lock works as usual. The game itself keeps running behind the lock screen.

## License

Copyright 2026 Mathis Hofer. Licensed under the [Apache License 2.0](LICENSE).
