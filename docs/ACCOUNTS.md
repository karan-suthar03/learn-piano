# Accounts and sync

Anyone can create an account with an email and a password, on the web or on
Android, and their progress follows them between devices. When the app is
built with a server address (`SYNC_URL`), signing up or logging in is the
first screen, on the web and on Android. A saved session goes straight in,
also offline, and lasts across reloads on the web. Builds without `SYNC_URL`
(tests, local runs) have no accounts and open straight into the app.

## How it works

- **Server:** `server/` is [PocketBase](https://pocketbase.io) (one Go binary,
  SQLite inside) with this app's collection, rules and settings built in. It
  runs on the personal server and is published through a Cloudflare Tunnel.
- **What is stored:** one `progress` record per account, holding the same JSON
  the app saves on the device (`Progress.toJson`): lessons and stars, FSRS
  review cards, stages tested out of, practice days and minutes, and settings. Passwords are
  stored hashed by PocketBase.
- **Offline first:** the device copy is the one the app uses. A few seconds
  after each save, when the app comes back to the foreground, and every few
  minutes, it downloads the account copy, merges (`lib/sync/merge.dart`),
  keeps the result and uploads it.
- **Merging** keeps everything either device learned: lessons finished
  anywhere stay finished with their best stars and accuracy, practice days and
  stages tested out of from both are kept, a day's practice time is the larger
  of the two, a review card keeps the copy with more reviews, and settings
  come from the copy saved last. The merge gives
  the same result in any order, so devices always agree in the end.
- **No lost saves:** each upload carries `rev`, one more than the version it
  was merged from. The server refuses a stale one (409) inside the write
  transaction (`server/hooks.go`), and the app downloads, merges and tries
  again.
- **Device progress to account:** creating an account or logging in adds
  whatever is on the device to the account (for example progress made before
  accounts were required).
- **Start over / restore a backup** replace the account's progress too (the
  copy's `epoch` goes up, and a higher epoch wins whole).
- **Log out** uploads, then clears the device so the next person starts fresh.
  If the server can't be reached the app asks first.
- **Delete account** removes the account and its progress from the server
  (progress on the device stays).

## Server rules

- Sign-up is open; passwords need 8+ characters.
- Each account can read and change only its own progress record.
- Rate limits are on (logins: 2 per 3 seconds per address).
- Sessions last 90 days and are refreshed when the app opens.
- The database is backed up every night at 03:00 into
  `/var/lib/learn-piano-server/backups` (7 kept).
- The admin dashboard (`/_/`) is blocked on the public address.

## Setting it up

1. **Build the server.** Merge this work and tag a release (see README).
   GitHub Actions attaches `learn-piano-server-linux-arm64` and `-amd64` to
   the release.
2. **Run the setup script once on the server:**

   ```sh
   curl -fsSLO https://raw.githubusercontent.com/karan-suthar03/learn-piano/main/server/deploy/setup.sh
   sudo bash setup.sh --host piano-api.karansuthar.me
   ```

   It installs the binary in `/opt/learn-piano-server`, keeps data in
   `/var/lib/learn-piano-server`, runs it as the `learn-piano-server` systemd
   service on `127.0.0.1:8091`, installs `cloudflared`, and creates a
   tunnel of its own, `learn-piano`, with a DNS record for the host. It
   lives next to Learn Chess on the same machine (`learn-chess-server` on
   port 8090, tunnel `learn-chess`) and never touches it. The web app at
   `https://karan-suthar03.github.io/learn-piano/` is the allowed origin
   (change it with `--web-origin`). If Learn Chess was set up first, the
   Cloudflare login is already there and is skipped. The one
   interactive step is `cloudflared tunnel login`: it prints a link; open it,
   pick `karansuthar.me` and authorize.

   The tunnel never touches other sites on the machine: its config is
   `/etc/cloudflared/learn-piano.yml` and it runs as the
   `cloudflared-learn-piano` service. Another tunnel, such as
   `/etc/cloudflared/config.yml` with the `cloudflared` service, is never
   changed or restarted. On a re-run the script also leaves the tunnel alone
   when any other cloudflared config on the machine (in `/etc/cloudflared`,
   `/root/.cloudflared` or given to a service with `--config`) already
   publishes the host, or when `https://<host>/api/health` already answers
   through a tunnel it didn't set up; it then only updates the server binary.
   It never overwrites a DNS record: if one exists for the host, it stops
   and says so. `bash server/deploy/setup_test.sh` checks all of this with
   stand-ins for `cloudflared` and `systemctl`.
3. **Make an admin login** (optional, for the dashboard):

   ```sh
   sudo -u learn-piano /opt/learn-piano-server/learn-piano-server superuser upsert you@example.com 'a long password' --dir /var/lib/learn-piano-server
   ssh -L 8091:127.0.0.1:8091 <server>   # then open http://127.0.0.1:8091/_/
   ```
4. **Turn accounts on in the app:** in the GitHub repository, Settings,
   Secrets and variables, Actions, Variables, add `SYNC_URL` =
   `https://piano-api.karansuthar.me`. The next build (and release) of the
   web app and APK has accounts. Without it they're built without.
5. **Password reset emails** need a mail account: in the dashboard, Settings,
   Mail settings. Until then "Forgot password?" sends nothing.

Updating the server later: run the same command again (add `--version vX.Y.Z`
for a specific release). Data is kept.

## Developing

```sh
cd server && go test ./...                      # server end-to-end tests
go build -o /tmp/lps . && /tmp/lps serve --http 127.0.0.1:8091 --dir /tmp/lps-data
cd .. && flutter run -d chrome --dart-define=SYNC_URL=http://127.0.0.1:8091
LEARN_PIANO_SERVER=http://127.0.0.1:8091 flutter test test/sync/server_integration_test.dart
```
