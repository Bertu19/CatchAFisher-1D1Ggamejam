# Catch a Fisher

**Genre:** 3D / 2.5D First-Person Reverse Fishing Game  
**Engine:** Godot 4 (Compatibility Renderer)  
**Development:** Developed in **24 hours** for the **1D1G (One Day One Game)** Game Jam

Ever wondered what fishing looks like from the *other* side of the water? **Catch a Fisher** is a cozy, upside-down first-person reverse fishing game where you play as a fish beneath a pier—casting your line upward through the waves to hook unsuspecting humans, reel them in via a timing mini-game, and collect them in your underwater aquarium.

---

## Play & Controls

* **Play in Browser:** [Play on itch.io] https://qertu23.itch.io/catch-a-fisher
* **Controls:**
  * `Mouse Movement`: Look around underwater & aim toward the surface
  * `Left Mouse Click`: Cast line / Hook when the bobber dips / Hit the target zone during the reeling mini-game
  * `ESC`: Pause & return to the floating main menu

---

## Technical Features & Mechanics

* **Upside-Down 3D/2.5D Perspective:** Combines a 3D underwater environment with custom hand-drawn 2D sprites using `Y-Billboard` alignment for pier structures, swaying seaweed, and captured humans.
* **Hybrid 2D-to-3D Dynamic Fishing Line:** Uses `Camera3D` ray projection (`project_ray_origin`) to seamlessly tether a real-time 3D cylindrical line (`Misina3D`) and 3D bobber (`Mantar3D`) to dynamic `Marker2D` rod-tip anchors across `idle`, `cast`, and `reel` animation frames.
* **Custom GLSL Shaders:**
  * Procedural vertex-displaced wave surface with translucent sky visibility (`su_dalga.gdshader`).
  * Vertex-displaced 3D sandy seabed dunes (`kum_tepe.gdshader`).
  * Current-driven underwater seaweed swaying (`yosun_dalga.gdshader`).
* **Timing-Based Reeling Mini-Game:** Randomized target zone sizes, variable marker speeds, and tweened visual/audio feedback.
* **Ambient Underwater Ecosystem:** Procedural background fish AI (`balik_ai.gd`) with randomized scale, color modulation, swim speeds, and sinusoidal vertical bobbing, paired with layered underwater audio and pitch-randomized SFX.

---

## Project & Scene Structure

```text
├── assets/
│   ├── sprites/        # Hand-drawn rod animations, bobber, humans, fish, seaweed & UI
│   ├── shaders/        # Custom GLSL shaders for waves, sand dunes & swaying seaweed
│   └── audio/          # Underwater ambience, background music & fishing SFX
├── scenes/
│   ├── main.tscn       # Core 3D underwater world, shaders, 3D line/bobber & UI CanvasLayer
│   └── arka_plan_balik.tscn # Reusable procedural background fish scene
└── scripts/
    ├── main.gd         # State machine (Idle, Line Out, Bite, Mini-Game), 3D line math & UI animations
    └── balik_ai.gd     # Autonomous swimming behavior & visual randomization for ambient fish