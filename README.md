# Kaiser Shuttle (Godot 4.7.2)

2D Badminton Arcade & Competitive PvP Game built with **Godot Engine 4.7.2**.

- **Play Online (GitHub Pages)**: https://lurz0205.github.io/kaiser-shuttle/
- **Repository**: https://github.com/Lurz0205/kaiser-shuttle

## Project Structure
- `scenes/` — Main court, player, shuttlecock, and BWF scoreboard scenes
- `scripts/` — Core gameplay, AI, character stats, progression, PvP netcode, and UI
- `tests/` — Automated Godot headless verification suites
- `assets/` — Sprites, character standees/icons, particle atlases, and audio
- `TAI NGUYEN/` — Original source artwork and standees
- `server/` — PvP WebSocket relay server
- `docs/` — Architecture, gameplay, optimization, and attribute system guides
- `.github/` — GitHub Actions Web export & Pages deployment workflow

## Running & Testing (Godot 4.7.2+)
- Open `project.godot` in Godot Engine 4.7.2+.
- Run headless tests:
  - `godot --headless -s scripts/test_characters_and_skills.gd`
  - `godot --headless -s scripts/test_all_features.gd`
- Export Web build: `godot --headless --export-pack "Web" "KaiserShuttle.pck"` (or push to `main` to trigger GitHub Actions).
