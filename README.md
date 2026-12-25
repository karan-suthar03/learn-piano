# Learn Piano

A calm piano and music course for Android and the web that takes you from
your very first note toward advanced playing. Short lessons on an on-screen
keyboard, reading music on the staff, ear training, rhythm, and spaced review
so you never forget what you learned. A sister app of
[Learn Chess](https://github.com/karan-suthar03/learn-chess).

Built with Flutter.

- **Web:** https://karan-suthar03.github.io/learn-piano/
- **Android:** download the `.apk` from the
  [latest release](https://github.com/karan-suthar03/learn-piano/releases/latest)

Everything stays on your device; there are no accounts and no server.

## Running

```sh
flutter pub get
flutter run -d chrome     # web
flutter run               # Android device or emulator
flutter test              # unit tests, including checks on every lesson file
```

The course lives in `assets/course/` (format: [docs/CONTENT_FORMAT.md](docs/CONTENT_FORMAT.md)).
After adding or reordering units, rebuild the index:

```sh
python3 tool/build_index.py
```

## Releasing

1. Raise `version` in `pubspec.yaml`, including the number after the `+`
   (for example `0.2.1+3`), and push it to `main`.
2. Tag that commit and push the tag: `git tag v0.2.1 && git push origin v0.2.1`.

GitHub Actions runs the tests on every push. A push to `main` deploys the web
app to GitHub Pages; a version tag attaches the signed APK to a GitHub
release. Signing uses the `ANDROID_KEYSTORE_BASE64` and
`ANDROID_KEYSTORE_PASSWORD` secrets (key alias `learn-piano`); locally,
release builds read `android/key.properties` if present and otherwise use the
debug key.

## License

GPL-3.0. See [LICENSE](LICENSE).

## Credits

- Music font: [Bravura](https://github.com/steinbergmedia/bravura) by
  Steinberg Media Technologies (SIL Open Font License 1.1).
- Piano: Salamander Grand Piano by Alexander Holm, CC-BY 3.0
  ([source](https://freepats.zenvoid.org/Piano/acoustic-grand-piano.html),
  [license](https://creativecommons.org/licenses/by/3.0/)); trimmed,
  normalised and re-encoded by `tool/prepare_salamander.py`.
- Organ, bell and pure tones, the fallback piano, metronome and feedback
  sounds: synthesised for this project by `tool/make_piano.py`.
- Spaced repetition: [FSRS](https://github.com/open-spaced-repetition) (MIT).
