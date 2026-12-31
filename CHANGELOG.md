# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[Semantic Versioning](https://semver.org/).

## [3.0.3] - 2026-12-31

Tested on Poste.io **2.5.31** (open source built and tested end to end;
Pro tested locally). 2.5.30 and 2.5.31 came out on the same day: 2.5.31
includes everything in 2.5.30, so the base goes straight to 2.5.31.

### Changed
- Default and documented base version is 2.5.31 (2.5.30: security updates,
  Haraka 3.6.0, twig 3.32.1, SMTP hardening, quarantine bulk actions,
  permanent delete with a namespace prefix; 2.5.31: Haraka 3.6.1, STARTTLS
  and AUTH fixes, outbound delivery fixes). The SPF temperror workaround of
  the private build is still needed on 2.5.31.

## [3.0.2] - 2026-12-21

Tested on Poste.io **2.5.29** (Pro in production; open source built and
tested end to end in CI). 2.5.30 is in Poste.io's changelog but no image
of it is published: its only change (deleting for good on servers with a
Dovecot namespace prefix) does not touch the add-ons.

### Changed
- Default and documented base version is 2.5.29 (security updates, PHP
  8.4.29, Symfony 7.4.27, Haraka 3.5.4, undelete of deleted mail). The SPF
  temperror workaround of the private build is still needed on 2.5.29.

### Fixed
- **Backup: on 2.5.29 a deleted message stayed in the list of the
  messages.** 2.5.29 keeps deleted mail for 30 days in a hidden folder
  (`.EXPUNGED`, Dovecot's lazy_expunge) for an undelete. The list of the
  messages read it as any other folder, so a deleted message was never
  marked as gone, and never cleaned. That folder is now left out: for the
  list the message is gone, as it is for its owner.

## [3.0.1] - 2026-12-07

Tested on Poste.io **2.5.28** (Pro #601 in production; open source #601 built
and tested end to end in CI).

### Changed
- Default and documented base version is 2.5.28. It follows 2.5.26, the
  security update of Poste.io (PHP 8.2.35 → **8.4.28**), and 2.5.27. 2.5.26
  and 2.5.27 were the default base on `main` and were not released on their
  own: by the time the tests were green, Docker Hub had already replaced
  their open source images with the next version. The add-ons apply unchanged: same
  Symfony 7.4 admin, same Z-Push configuration, same spam-learning scripts as
  2.5.24, and nothing in the add-ons depends on the PHP version. The SPF
  temperror workaround of the private build is still needed on 2.5.26.
- 2.5.26 also moves the base image from Debian 12 to **Debian 13**, so the
  backup add-on gets restic **0.18** (was 0.14) from Debian.

### Fixed
- **Backup: the progress of a short backup was not shown.** restic 0.17 and
  later write the first progress line only after 1/`RESTIC_PROGRESS_FPS`
  seconds: with 1 a second, a backup shorter than a second (or the first
  second of any backup) showed no percent at all. The engine now asks for 4
  progress lines a second; the state is still saved at most every 3 seconds.
- **Backup: on 2.5.28 the webmail's database and the phones' states were
  left out.** 2.5.28 runs the webmail and Z-Push as their own users and makes
  `/data/roundcube` and `/data/zpush` readable by them only, at every start.
  The backups run as the user mail, could not get in, and skipped the
  webmail's database without a word. The add-on's start script now gives
  these two folders the group mail, read and enter only (the owners keep
  writing, nobody else gets in). If such a folder is closed anyway, the
  backup now stops with an error instead of going out without the database.
- **ActiveSync Logs: on 2.5.28 the page showed no logs.** Z-Push now runs as
  the user `zpush`, and `/data/log/z-push` became `zpush:zpush 0750`. The
  add-on's start script gives the folder the group mail (read only), and the
  log rotation follows the owner of the folder (`zpush`, or `www-data` on
  older versions).

### Tests
- **2.5.27 turns Symfony's form CSRF protection back on** (its `fos_rest`
  configuration no longer disables it for logged-in users). The add-ons'
  forms keep working (they already carried their own tokens). But the
  ActiveSync test deleted an address book by opening its delete link and
  then posting "the first form" of the page it landed on: the mailbox's own
  delete form, now valid, so bob's mailbox was deleted and the backup tests
  that came after failed with it. The test now only opens the link, which
  deletes on GET with its own token.
- **2.5.26 turns on Dovecot's full-text search (fts_flatcurve)**: the sender
  and subject filters of a restore now match words or the start of a word,
  not any piece of text, so a subject "-s" matched "sent by alice". The test
  of a filter starting with "-" (never taken as an option) uses a text no
  word starts with; the backup page documents the new matching.
- The full-text index of 2.5.26 lives in the Maildir and holds the words of
  the messages: the backup test that looked for its test message by text
  could pick an index file, which changes after the backup, and then find
  the restored copy "not identical". It now takes message files only.

## [3.0.0] - 2026-11-16

Tested on Poste.io **2.5.24** (Pro #425 in production; open source #425 built
and tested end to end in CI). **Requires Poste.io 2.5.24 or later**: for an
older base, use release [2.0.1](https://github.com/atsanna/poste.io-addons/releases/tag/v2.0.1).

### Changed
- **The admin pages work on the Symfony 7 admin of Poste.io 2.5.24.** 2.5.24
  moved its admin from Symfony 5.4 to 7.4, which no longer reads Doctrine
  annotations and no longer ships SensioFrameworkExtraBundle: the pages of
  External Mailboxes, ActiveSync Logs and Backup were not registered at all
  (404). Their four controllers now use PHP attributes (`#[Route]`,
  `#[Template]`, `#[IsGranted]`), as the admin of Poste.io itself does. This
  is why the major version changes: these controllers no longer load on
  Poste.io 2.5.23 or earlier.
- **Calendars and contacts over ActiveSync, on top of what Poste.io now does
  itself.** Since 2.5.24 Poste.io serves calendars and contacts over
  ActiveSync with the stock CalDAV/CardDAV backends of Z-Push. Tested against
  them, they still report to the phone as saved an event the server refused
  (read-only shared calendar: lost without a word). The add-on now keeps
  Poste.io's layout and swaps only those two backends for its own:
  `activesync-dav-install.sh` changes 3 lines in 2 files instead of 19 in 4.
  As Poste.io decides, the ActiveSync backend is chosen when the container
  starts: **after switching DAV on or off, restart the container**. Also new
  in 2.5.24, and not up to the add-on: Poste.io's DAV server gives every
  mailbox without one an empty "Calendar" and "Contacts" at its first DAV
  access, so a mailbox with nothing created in the admin no longer has mail
  only on the phone.
- Default and documented base version is 2.5.24 everywhere.
- 2.5.22 was the default base on `main` from 2026-11-09 and was never
  released: by the time of the release its open source image had already left
  Docker Hub, so a tag on it could no longer be built.

### Documentation
- **Older versions of the open source edition cannot be rebuilt from Docker
  Hub**: it keeps only the latest `analogic/poste.io` tag. The installation
  page says so; the Pro registry keeps every version. (This is also why the
  tests of the `v2.0.1` tag failed in a few seconds: `analogic/poste.io:2.5.21`
  was already gone.)

### Tests
- `tests/run.sh` switches DAV on and restarts the container before the
  ActiveSync tests, as an administrator does on 2.5.24. The ActiveSync checks
  follow 2.5.24: the "Calendar" and "Contacts" Poste.io creates, the address
  book it recreates after a deletion, calendar and card data stored as BLOB.

## [2.0.1] - 2026-10-31

Tested on Poste.io **2.5.21** (Pro #303 in production; open source #303 built
and tested end to end in CI).

### Changed
- Default and documented base version is 2.5.21 (Dockerfiles,
  `select-addons.sh`, compose example, docs in both languages). Nothing else
  changes: on 2.5.21 the spam-learning scripts are the same as on 2.5.20 and
  the add-ons apply unchanged.
- The open source admin of 2.5.21 went back to a plain (not
  classmap-authoritative) Composer autoloader. The Dockerfile still rebuilds
  the classmap after the sections that add classes: harmless on 2.5.21, and
  the guard against the 500 seen on 2.5.20 if it comes back. Comments and the
  installation page now say so.

## [2.0.0] - 2026-10-23

Tested on Poste.io **2.5.20** (Pro in production; open source image built and
tested end to end in CI). 2.5.20 brings the PHP 8.2.35 security upgrade.

### Removed
- **The `upstream-fixes` add-on.** Poste.io 2.5.20 ships all three fixes the
  add-on carried — the Junk learning scripts call `rspamc --rcpt` (learning
  lands in the domain's Bayes bucket), remove their temporary file, and are no
  longer world-writable — so the add-on's guards would correctly fail the
  build on the new base. **On a base older than 2.5.20, build from release
  [1.2.0](https://github.com/atsanna/poste.io-addons/releases/tag/v1.2.0)**: this is why the major version changes. The
  [upstream fixes page](docs/en/docs/upstream-fixes.md) stays as the record of
  the three problems.

### Fixed
- **Open source on 2.5.20: the admin was a fatal error on every page.** Since
  2.5.20 the open source admin too ships a classmap-authoritative Composer
  autoloader (before, only the Pro did): classes added by the add-ons were
  invisible. The open source Dockerfile now rebuilds the classmap after every
  section that adds classes, exactly like the Pro one.

### Changed
- Default and documented base version is 2.5.20 everywhere (Dockerfiles,
  `select-addons.sh`, compose example, docs in both languages).
- **Tests**: the spam-learning checks (move to Junk → rspamd learns in the
  domain bucket, no copy left in `/tmp`) are kept and now verify the **base
  image's own behaviour** on every build, instead of the add-on; the
  permissions check accepts anything not world-writable (2.5.20 ships 775).
  The CI matrix loses the `upstream-fixes` entry.

## [1.2.0] - 2026-10-12

Tested on Poste.io 2.5.17 (Pro #230 in production; open source image built and
started in a test container).

### Added
- **Documentation site, in English and Czech, HTML and PDF**, published on
  GitHub Pages (<https://atsanna.github.io/poste.io-addons/>) by a new `docs`
  workflow from `main`; built and checked on every push. MkDocs with the
  Material theme, one site per language, a PDF of each with its own design.
  The English pages moved to `docs/en/docs/` (they are the source); a strict
  build stops on a broken link or anchor, and on a translation that lost a
  heading, a code block, a link or an image ([docs/README.md](docs/README.md)).
- **External Mailboxes: getmail errors in the admin.** `cron.sh` writes what
  getmail reports (errors and warnings) to `/data/log/getmail/errors.log`,
  with the time and the mailbox, shown as the new **Getmail Errors** log type
  (with its own **Clear**). The default getmail view shows a red line on top
  when there are such lines from the last 24 hours. Until now these lines
  went only to `/data/log/mail.log`, which the admin cannot read: a
  configuration getmail rejected, for example, was visible nowhere in the
  admin. **Existing installations**: `cron.sh` lives on the `/data` volume,
  copy the new one there (see
  [installation](docs/en/docs/installation.md#3-existing-installations-the-data-volume)).
- **External Mailboxes: fetched mail is checked by rspamd.** Until now it was
  not scanned at all: getmail delivers through Haraka's local submission
  socket, where the rspamd plugin skips local connections. A getmail filter
  (`getmail-rspamd`) now scans every fetched message before delivery: same
  `X-Rspamd-*` headers as SMTP mail, spam subject prefix from Poste.io's own
  threshold (filed into Junk by the mailbox's sieve rule), Bayes per domain of
  the recipient. If rspamd does not answer, the message is delivered unchanged
  and the reason goes to the Getmail Errors log. The connection-based checks do
  not apply (no SMTP client): see [docs](docs/en/docs/external-mailboxes.md).
  **Existing mailboxes** get the filter when they are saved again from the
  admin (the password field can stay empty; see
  [installation](docs/en/docs/installation.md#3-existing-installations-the-data-volume)).
- **External Mailboxes: log rotation, configurable.** `getmail.log` and
  `errors.log` were never rotated. They now are, by Poste.io's nightly
  logrotate, with settings in the logs page (**Rotation**): on/off, getmail
  log every day/week/month, errors above 512 KB to 10 MB, 1 to 12 old copies
  kept compressed (defaults: weekly, 1 MB, 4). The admin saves the settings in
  `/data/var/getmail/log-rotation.ini`; a root script writes the logrotate rule
  from them every night at 00:00, accepting only the allowed values (see
  [docs](docs/en/docs/external-mailboxes.md#log-rotation)).
- **New add-on: ActiveSync logs in the admin** (`activesync-logs`). A page
  right after *User logs* shows the Z-Push logs (`z-push.log`,
  `z-push-error.log`), newest first, with filters by level, account and text.
  Poste.io never rotates these logs; the page sets their rotation (on/off,
  each log every day/week/month, 1 to 12 old copies; defaults: weekly, 4), with
  the same design as the External Mailboxes rotation: the admin saves the
  settings, a root script writes the logrotate rule at 00:00 and at every
  start. No Clear button: the logs belong to Z-Push (`www-data`) and stay so.
  Independent of the other add-ons; nothing to do by hand on an existing
  installation (see [docs](docs/en/docs/activesync-logs.md)).
- **New add-on: Backup** (`backup`). Encrypted, scheduled backups of the
  server, set up and watched from the admin (*Mailserver backup*, super administrators
  only): the configuration (accounts, domains, settings, certificates, DKIM
  keys, calendars and address books, webmail settings, spam filter training,
  the other add-ons' settings) and all the mail or chosen mailboxes, to one or
  more destinations at once: SMB/Samba, SFTP (server key confirmed in the
  admin, password or a key pair made by the admin), S3, a volume mounted
  by the host (NFS, a second disk), or restic's **REST server in append-only
  mode** (HTTPS, its certificate confirmed in the admin, and confirmed again
  when the server presents a new one): the mail server can
  only add there, so someone who takes it over cannot delete the backups; the
  old ones are removed on the server's side (documented). Made with restic (deduplicated,
  compressed, checked) and rclone from the image's Debian packages; the
  databases are copied consistently while in use. Jobs every hour, day, week
  or month in a time zone of their own, with keep rules per job; a **Test**
  of each destination before saving (reachability, empty folder or existing
  repository, free space, a write); live progress, the logs of every run,
  the space on each destination (yellow and red from limits set in the admin, 80% and 90% by default); a
  scheduled **verification** of each destination (restic check and a part of
  the data read again, a different part each time: every Sunday, a quarter,
  by default; *Verify now*); **statistics** on the dashboard (space used on
  each destination and on the server, data added and duration of the runs,
  per day over 30 days, 90 days or a year); logs kept for a number of days; pages and
  messages in English and Czech. The
  encryption key is made at the first start and downloaded from the admin.
  The engine runs as `mail`, never as root, and validates the settings again
  before using them. **Snapshots and restore** in the admin: the snapshots
  of each destination, a mailbox restored into a new folder of the same or
  another mailbox (named *Restored <time>* or as you choose, at the top or
  inside an existing folder): the whole mailbox, some of its folders, the
  messages of a filter (dates received, sender, subject), or single messages
  chosen from a list of the snapshot's messages (sender, subject, date;
  searchable; up to 1,000 at a time; the list is kept by the engine and is
  part of the backup of the configuration); nothing already
  there is changed, and it is refused if `/data` has no room for it; the backups of a job removed (also of a
  deleted job), and the commands to rebuild the whole server filled in for a
  snapshot. The backups can also be read from another machine with only the
  key file, and a whole server is rebuilt on a new installation: both
  procedures are run by the tests as written in the [docs](docs/en/docs/backup.md).
  The pages that read a snapshot from the destination (which takes a while
  on a large backup) show a spinner and a note while they wait, with the
  command clicked held; no percentage, as restic does not say how far it is.
  Their spinners turn: the admin's Font Awesome 4.3.0 has a broken `fa-spin`
  animation ("0{" for "0%{" in its minified CSS), defined again here.

### Changed
- **External Mailboxes: "Read all" only with "Delete message".** With "Read
  all" on and the messages left on the server, getmail warns at every run that
  "all messages will be retrieved each time getmail is run" (a warning that so
  far went only to `mail.log`). The form now switches "Read all" off while
  "Delete message" is off, the admin refuses the combination, and a new
  mailbox starts with "Read all" off (it was on). The comment written above `read_all` in the
  configuration file said the opposite of what the option does: fixed.
  Existing mailboxes keep their settings; one saved again from the admin with
  this combination gets "Read all" off.

### Fixed
- **External Mailboxes: the English protocol labels** said "POP3" and "POP3
  with SSL" but "Simple IMAP Retriever" and "Simple IMAP SSL Retriever"; now
  "IMAP" and "IMAP with SSL", like the Czech ones.
- **Upstream fixes: the spam learning scripts no longer leave every message in
  `/tmp`.** Poste.io's `spam` / `ham` scripts copy the message to a temporary
  file for `rspamc` and never remove it, so each message moved into or out of
  Junk stayed in the container's `/tmp` until the container was recreated. A
  third fix removes the file when the script ends, also when it is stopped
  ([upstream fixes](docs/en/docs/upstream-fixes.md#3-every-learned-message-stays-in-tmp)).

## [1.1.0] - 2026-10-11

Tested on Poste.io 2.5.17 (Pro #230 in production; open source image built and
started in a test container).

### Added
- **Calendars and contacts over ActiveSync** (`activesync-dav`): Z-Push goes
  from mail only to mail, calendars, tasks and contacts of Poste.io's
  CalDAV/CardDAV server; enabled per mailbox from the admin; the default
  calendar is the one the server names (RFC 6638); calendars shared read-only
  appear as additional calendars; mail keeps working if the DAV server is
  switched off or broken. Existing installations: devices must resync once.
- **Choosing the add-ons**: one Dockerfile section per add-on, files in one
  folder per add-on, and `select-addons.sh` to build only the ones you want.
- **End-to-end tests** (`tests/`) and a GitHub Actions workflow: the open
  source image is built with all the add-ons and with each one alone, and
  tested against a real Poste.io container (admin driven like a browser, real
  IMAP and ActiveSync requests). Badge in the README.

### Fixed
- **External Mailboxes**: an IMAP account with a single folder (the default,
  `INBOX`) was written as `mailboxes = ("INBOX")`, which getmail rejects as
  "not a tuple": such accounts never fetched anything. Now `("INBOX",)`.
  Accounts with two or more folders were not affected. Found by the new
  tests; existing single-folder accounts start working when they are saved
  again from the admin.
- Z-Push issues worked around in the ActiveSync backends: an event refused by
  the DAV server (read-only calendar) was confirmed to the phone as saved; a
  contact added by a user without an address book crashed Z-Push (HTTP 500,
  mail included).

### Changed
- Repository layout: the admin files moved from `admin/` to
  `external-mailboxes/admin/` and `dark-theme/admin/`.

## [1.0.0] - 2026-10-10

First public release, tested on Poste.io 2.5.17 (Pro #230 in production; open
source image built and started in a test container).

### Added
- **External Mailboxes**: fetch POP3/IMAP (SSL) accounts with getmail6 on a
  schedule; delivery to mailboxes or redirects; IMAP folder picker; remote
  Trash/Spam cleanup with retention; *Test connection* from the form and from
  the list; logs page with status view; English and Czech translations.
- **Dark theme** for the admin: automatic (`prefers-color-scheme`) plus a
  switch in the top bar, charts recoloured live.
- **Upstream fixes** for spam learning from Junk (script permissions, Bayes
  bucket), with build-time checks.

### Security
- getmail runs as `mail`, never root; configuration files `0600`, folders
  `0750`.
- TLS certificate and host name verification for SSL accounts.
- Passwords are never sent back to the browser; the saved password is reused
  by the test buttons only for the same server, port, protocol and username.
- Explicit CSRF tokens on every form and AJAX endpoint.
- Strict validation of every value written to the getmail configuration.
