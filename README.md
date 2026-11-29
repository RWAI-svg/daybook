# Daybook

A journal app interface built with Flutter, running in the browser with invented sample content.
Nothing you write is saved: the content starts fresh on every reload.

## Run

Needs Flutter 3.44 or newer.

```sh
flutter pub get
flutter build web --release --no-web-resources-cdn --no-tree-shake-icons
python -m http.server 8081 --bind 127.0.0.1 --directory build/web
```

Then open http://localhost:8081.

## License

GPL-3.0. See `LICENSE` and `NOTICE`.
