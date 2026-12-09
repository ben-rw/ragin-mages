# Ragin' Mages

<img src="https://raw.githubusercontent.com/ben-rw/ragin-mages-assets/main/demos/gameplay.gif" width="960" alt="Ragin' Mages gameplay">

Ragin' Mages is a multiplayer webgame inspired by the flash games of the early 2000s. Up to 8 players can play together in one room. Ragin' Mages is much more fun with friends, but you can play solo too!

## How It Works

- Language: Written in Go end-to-end. Using Go's provided `wasm_exec.js` file and the `syscall/js` package meant almost no custom JavaScript was needed.
- Networking: Up to 8 players per room communicate over WebSockets using typed JSON messages. Player ID cookies allow reconnection and score preservation.
- Server: Each active game runs an independent 60 Hz tick loop in a goroutine on the server, managing enemy AI, collisions, round progression, and state broadcasts. Mutexes protect shared data across concurrent operations.
- Game state: The server manages rooms, rounds, scores, and enemies, while clients simulate their own movement and projectile hits for responsive controls. Server-authoritative simulation with client-side prediction and interpolation is planned.
- Game client: The client is built using Ebitengine and compiled to WebAssembly. Each scene handles its own updating and drawing. The client and server load the same tilemap, so server-side enemy collisions use the same geometry players see.
- Tilemap parsing: I rolled my own tilemap parser, which reads a Tiled JSON file(representing the map) and the associated tileset JSON files, mapping each tile ID to the correct tileset image and its position within that image. It then determines where that tile belongs on the map based on the Tiled layer data. It uses bitwise masks to identify flip flags encoded in tile IDs and apply the appropriate transformations when rendering tiles.
- Performance: Garbage collection pauses were causing audio stuttering. Pre-rendering static map layers, text, and animation frames reduced per-frame draw calls and allocations, resulting in a 63x speedup in client benchmarks (44s to 0.7s).
- Benchmarking & profiling: `go test -bench` and `pprof` are used to analyze client CPU usage and allocations natively, while browser profiling is used to examine garbage collection in the WebAssembly build.
- Deployment: The server binary embeds the compiled client and assets. It's containerized with Docker, deployed with [Render](https://www.render.com), and monitored with [UptimeRobot](https://www.uptimerobot.com). It was previously self-hosted and deployed with Docker Compose, with Caddy handling automatic HTTPS and reverse proxying.

## How to Play

1. Go to [raginmages.xyz](https://raginmages.xyz/) in your browser.
2. Create a room, or join a room created by another player with their room code.
3. When everyone is ready, the host can start the game by pressing Enter.
4. Have fun! :)

### Controls

| Input | Action |
| --- | --- |
| WASD / arrow keys | Move |
| Left click | Shoot fireball |
| Right click | Reflect fireball (short cooldown on failure, no cooldown on success) |
| F3 | Toggle hitbox debug overlay |
| F4 | Toggle FPS/TPS |

### Mechanics

- Enemies chase players and use a melee attack at close range, which deals damage and applies a small amount of knockback
- Player projectiles deal damage and apply knockback scaling with their knockback stat
- Getting knocked into a hole results in INSTANT DEATH, regardless of remaining health
- Players can reflect projectiles by right clicking right as the projectile is about to hit them; the projectile is reflected in the direction of the reflector's cursor with increased stats
- Stat increases are gained by killing skeletons, opening chests, killing other players, and winning rounds
- Killing another player always gives a flat stat point reward. However, if the victim had higher stats than the shooter, the shooter also STEALS a percentage of the victim's stats
- Win rounds by being the last player standing. If two players are alive at the end of the round, or if the last two players die on the same tick, no stats points are awarded
- Win the game by having the highest stat total at the end of the third round

## Dependencies

- [Go](https://go.dev/dl/) 1.25.1 or newer
- [Ebitengine](https://github.com/hajimehoshi/ebiten/) for the game client
- [coder/websocket](https://github.com/coder/websocket) for multiplayer networking
- [google/uuid](https://github.com/google/uuid) for generating unique IDs
- [godotenv](https://github.com/joho/godotenv) for loading `.env`

## Roadmap

- add more robust disconnection logic
- move movement and projectile logic to server, which will necessitate client-side prediction and interpolation
- add sound effects
- optional bot players
- WizArena:
  - investigate potential performance improvements
  - briefly stun enemies hit by projectiles
  - add a minimap
  - add an overhead bar to indicate when the player can attack again
  - give players a visual indication of their stats increasing
  - add walls to the map
  - add new mechanics i.e. invisibility, bouncing projectiles, spell ammo
- more games! The original idea was to have many mini/micro games à la Mario Party or WarioWare

## Attributions

- Lobby Music - Amalfi Coast by [Albert Behar](https://albertbehar.com/)
- WizArena Music - Void Construct by [Alex Grohl](https://pixabay.com/users/alexgrohl-25289918/)
- Character, Map, and UI Assets - [Ninja Adventure Asset Pack](https://pixel-boy.itch.io/ninja-adventure-asset-pack) by 
[pixel-boy](https://itch.io/profile/pixel-boy)
- Projectile & Reflection Assets - [Warped Shooting Fx Asset Pack](https://ansimuz.itch.io/warped-shooting-fx) by [ansimuz](https://itch.io/profile/ansimuz)
- Game engine - [Ebitengine](https://ebitengine.org/)
- Ebitengine tutorials - [RPG in Go](https://www.youtube.com/playlist?list=PLvN4CrYN-8i7xnODFyCMty6ossz4eW0Cn) by [Coding with Sphere](https://www.youtube.com/@codingwithsphere)
- Ebitengine tutorials - [Trevor's Tutorials](https://trevors-tutorials.com/0000-introduction/)
- Tilemap - [Tiled map editor](https://www.mapeditor.org/)
- Landing page font - [PressStart2p](https://github.com/codeman38/PressStart2P/tree/master) by [codeman38](https://github.com/codeman38)
- CSS Framework - [Pico CSS](https://picocss.com/)
- In-game font - PICO-8 mono by [lexaloffle and RhythmLynx](https://www.lexaloffle.com/bbs/?tid=3760)
- Go performance tips(most of which have not yet been applied!) - [goperf.dev](goperf.dev)
- Programming knowledge and experience - [boot.dev](boot.dev)

## Contributing

Contributions are welcome! If you'd like to contribute:

- Open an issue to discuss your idea or change.
- Fork the repository and open a pull request to the `main` branch.
- Please make sure the game works before sending the PR. Thanks!

Create a `.env` file:

```text
PORT="8080"
FILEPATH_ROOT="."
URL_ROOT="http://localhost"
```

To compile both binaries and start the server:

```bash
GOOS=js GOARCH=wasm go build -o frontend/static/ragin-mages.wasm ./cmd/game && go build -o ragin-mages-server ./cmd/server/ && ./ragin-mages-server
```

Alternatively, you can use the `hot-recompile` function found in `tasks.sh` to have the binaries recompiled every time you save a go, html, css, or javascript file. Requires [watchexec](https://github.com/watchexec/watchexec).

```bash
source tasks.sh
hot-recompile
```
