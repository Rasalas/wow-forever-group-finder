# Auto Group Finder

A World of Warcraft **Forever** add-on that finds tanks, healers and damage dealers for your group automatically – a bit like the Dungeon Finder in Retail, but built on Blizzard's own group finder.

You pick your role, the dungeons and a play style and click **Find Group**. The add-on lists your group, searches, and invites fitting players on its own: rare roles first, players already standing at the dungeon first, and nobody twice who just declined.

| | |
|---|---|
| ![Pick roles, dungeons and play style](media/screenshots/finder.png) | ![Players found, sorted by role](media/screenshots/players-found.png) |
| ![Who invites you and for what](media/screenshots/invite-card.png) | ![Invites, declines and joins in the chat](media/screenshots/invite-log.png) |

## Features

- **Automatic invites** for exactly the open spots; declines, busy and unreachable players are skipped for a while
- **Rare roles first** – plentiful roles (usually damage) wait until tanks and healers have joined
- **Invited someone yourself?** A small window asks which role they take, with the missing role preselected; a full group with the wrong roles is reported as such, not as complete
- **Mixed classes** – within a role, classes and armor types the group lacks come first (less fighting over loot); armor types by level, no waiting
- **Players at the dungeon first**, based on the zone Blizzard reports for each listing
- **Quick start at the dungeon** – stand in front of it and search for exactly that dungeon with one click
- **Wait-time estimate** from real finished groups (same dungeon, size and missing roles), corrected against its own past errors; optionally shared anonymously with other users
- **Invite info** under Blizzard's invite popup: dungeon, picture, which roles are filled and which spot is yours
- **Players Found** page with role, level, zone and a context menu; click the role icon to target
- **Groups that need you** – alone as a tank or healer, see groups missing exactly your role and ask the leader with a prefilled whisper (you press Enter; each leader at most every 15 minutes)
- **All group listings** – every group Blizzard lists for your activities, in a collapsible section below the players (collapsed by default), with a prefilled whisper to the leader like Blizzard's "Send Message"
- **Group size outside dungeons** – Quests & Zones and Custom default to the activity's size (5 if it has none, marked "Auto"); pick another size at the top, it's remembered. If your group already has that many players, the window says so next to the size
- **Your group** page: who is at the dungeon, waypoint to the entrance, level warnings, and rate players (play again / never again)
- **Group history** per character, **backfill** with one click when someone leaves, raid conversion, ready check
- Shows up in Titan Panel, ElvUI and other LibDataBroker displays
- Blizzard look and feel: side tabs, a tab inside Blizzard's group finder; a meeting stone as the window portrait and minimap icon that glows while searching
- English, Deutsch, Français, Español, Italiano, Português, Русский

## Installation

From [CurseForge](https://www.curseforge.com/wow/addons/auto-group-finder) (CurseForge app or WowUp, game version WoW Forever), or by hand: copy the `AutoGroupFinder` folder into `World of Warcraft/_forever_/Interface/AddOns/` and restart the game.

## Usage

`/gf` opens the window. The first time, a small card asks about automatic invites and sharing wait times. Everything else is in the gear menu.

Blizzard only lets add-ons search the group finder right after a click or key press. While a search is running, right-click the minimap icon, press your key binding (Key Bindings > Auto Group Finder) or click into the game world to search again. With a controller, clicks into the world don't count as clicks for Blizzard; use the key binding, the button at the top of the screen or the minimap icon instead.

| Command | |
|---|---|
| `/gf` | Open or close the window |
| `/gf config` | Where to find the options |
| `/gf start`, `/gf stop` | Start or stop the search |
| `/gf whisper <text>` | Whisper text sent with invites (`{dungeon}` and `{role}` are filled in) |
| `/gf minimap [reset]` | Show/hide the minimap icon, or move it back |
| `/gf test` | List the test commands – nothing real happens in them |
| `/gf diag` | Client info and Lua errors the add-on caught |

## Privacy

The add-on has no server of its own and collects no usage data.

- **Stored on your computer only** (WoW SavedVariables): settings, your group history and blocked players (these contain character names), wait times, and for 30 minutes the names seen in the group finder (for the popularity display).
- **Sent to other players** as invisible add-on messages: what you invite someone for (to the invited player), and – unless you turn it off – wait times of finished groups without names, via your guild, your group and the hidden channel `AutoGroupFinderStats`. WoW shows the receiving add-ons which character a message came from; the add-on does not store it.

## Support

Bugs and ideas: [open an issue](https://github.com/Rasalas/wow-forever-group-finder/issues). Please include the output of `/gf diag`.

If the add-on saves you some waiting time and you'd like to say thanks: [buy me a coffee](https://buymeacoffee.com/tbuck91j). (Blizzard's add-on policy doesn't allow donation requests inside the game, so you'll only find this link here.)

## Development

Everything in `AutoGroupFinder/` is plain Lua 5.1 for the WoW client. `tests/` contains simulators with a mocked WoW API that run under LuaJIT.

```sh
cp config.mk.example config.mk   # set your paths once
make test      # syntax check (Lua 5.1) and all simulator tests
make install   # tests, then copy into LOCAL_ADDONS
make deploy    # tests, then copy to a game PC via SSH
make zip       # tests, then dist/AutoGroupFinder-<version>.zip
make pdf       # printable in-game test checklist (German) from docs/checklist.html
make release   # bump the version, tag and push; GitHub Actions builds the zip and uploads to CurseForge
               # (version from Conventional Commits; V=0.7.0, BUMP=minor or DRY=1 to override/preview)
```

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/): `feat:` raises the minor version, `fix:` the patch version, `feat!:` or a `BREAKING CHANGE:` footer the major version (minor before 1.0). `chore:`, `ci:`, `docs:`, `test:` and `refactor:` stay out of the release notes.

## License

[MIT](LICENSE). Bundled libraries in `AutoGroupFinder/Libs`: LibStub (public domain), CallbackHandler-1.0 (Ace3 license), LibDataBroker-1.1 (public domain).
