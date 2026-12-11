<p align="center"><img src="logo.png" alt="LobbyPlus" width="400"></p>

# LobbyPlus

A Zeepkist lobby script for hosts. It runs your lobby for you: lobby names, round timers, chat messages, a server message, leaderboard extras and a few chat commands. Everything is set up in an in-game config window.

## Features

- **Lobby**: random lobby name from your list, voteskip, championship points, and round time based on the track's author time (or a fixed time).
- **Server Message**: message at the top of the screen with placeholders (author time, playlist position, stream links) and rotating tips.
- **Messages**: welcome message, round end, end warning, last chance to reset, and reminders every few rounds (including a stream reminder).
- **Leaderboard**: colored usernames, medal colored times and position change arrows.
- **Streamer**: your stream links in messages and the lobby name, plus collab streamers with `!collab`.
- **Time Vote** (off by default): near the end of a round players vote for more time or to reset the round time.
- **Config window**: every setting, module and command in one window, saved between sessions, with presets you can save and load.

## Requirements

- ZeepSDK (runs the script)
- RoomService (lobby, leaderboard and saving settings)
- SOAP (the config window)

## Install

1. Install the mods above.
2. Put `LobbyPlus.lua` in `Zeepkist\BepInEx\plugins\`.
3. Host a lobby and type `/zua load LobbyPlus` in chat.

Use `/zua reload LobbyPlus` after updating and `/zua unload LobbyPlus` to stop it.

## Config window

Type `!lpconfig` in chat (host only) to open it. Changes apply right away and are saved.

- **Core**: bot name, admin list and presets.
- **Commands**: turn each chat command on or off.
- **One tab per module** (Leaderboard, Lobby, Messages, Server Message, Streamer, Time Vote): an Enabled toggle at the top, then that module's settings. Text settings list the placeholders they support, and messages have a Preview button.

The host is always an admin. Add other players by SteamID64 in the Core tab.

## Commands

| Command | Who | What it does |
|---|---|---|
| `!help [command]` | Everyone | Lists commands, or shows help for one |
| `!coin` / `coin?` | Everyone | Flips a coin |
| `!reset` | Everyone | Removes your time from the leaderboard |
| `!version` | Everyone | Shows the script version |
| `!vr1` `!vr2` `!vr3` | Everyone | Time Vote: short extra time, long extra time, reset round time |
| `!lpconfig` | Host | Opens the config window |
| `!collab <add\|remove> "name" [link]`, `!collab <clear\|list>` | Admin | Collab streamers, shown until cleared or reload |
| `!setlobby <"name"\|random>` | Admin | Sets the lobby name |
| `!settime <dynamic\|static> [seconds]` | Admin | Dynamic or fixed round time |
| `!setvs <true\|false> [percent]` | Admin | Voteskip on/off and percentage |
| `!setserver <true\|false> ["message"]` | Admin | Server message on/off and text |
| `!setreminder <normal\|stream> <true\|false>` | Admin | Turns reminders on or off |
| `!setcommand <command> <true\|false>` | Admin | Turns a command on or off |

## Credits

Created by Kilandor. Special thanks to Metalted.
