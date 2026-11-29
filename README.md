# Daybook

A journal app interface built with Flutter, running in the browser with invented sample content.
Nothing you write is saved: the content starts fresh on every reload.

## Screenshots

<table>
  <tr>
    <td align="center"><img src="screenshots/diaries.png" width="420" alt="Diaries"/><br/><sub>Diaries</sub></td>
    <td align="center"><img src="screenshots/todos.png" width="420" alt="To-dos"/><br/><sub>To-dos</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/calendar.png" width="420" alt="Calendar"/><br/><sub>Calendar</sub></td>
    <td align="center"><img src="screenshots/explore.png" width="420" alt="Explore"/><br/><sub>Explore</sub></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="screenshots/phone-diaries.png" width="200" alt="Diaries on a phone"/><br/><sub>Diaries on a phone</sub></td>
    <td align="center"><img src="screenshots/phone-todos.png" width="200" alt="To-dos on a phone"/><br/><sub>To-dos on a phone</sub></td>
    <td align="center"><img src="screenshots/phone-calendar.png" width="200" alt="Calendar on a phone"/><br/><sub>Calendar on a phone</sub></td>
    <td align="center"><img src="screenshots/phone-explore.png" width="200" alt="Explore on a phone"/><br/><sub>Explore on a phone</sub></td>
  </tr>
</table>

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
