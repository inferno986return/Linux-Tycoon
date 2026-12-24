# Linux Tycoon Classic (Redot Engine Port)

[![Engine](https://img.shields.io/badge/Engine-Redot%20v26.3-blue.svg)](https://www.redotengine.org/)
[![License: GPL v2](https://img.shields.io/badge/License-GPL%20v2-green.svg)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)
[![Target Resolution](https://img.shields.io/badge/Target%20Resolution-850x500-orange.svg)]()

A complete modern port of **Linux Tycoon Classic v1.1.2** (originally released in 2012 by Bryan Lunduke), rebuilt from the ground up in **GDScript** using the community-driven **Redot Engine v26.3** (Compatibility Renderer). 

Originally authored in proprietary Xojo (REALbasic), this open-source revival brings the premier Linux distribution simulation into the modern era—running natively across **GNU/Linux, Windows, and macOS**, with mobile and Web export targets on the horizon.

Developed with collaborative programming and architectural assistance from Google Gemini.

![Main Menu](menu.png)

---

## What's New & Modernized

![In-game](in-game.png)

While preserving the core mechanics, classic pixel aesthetic, and dry satirical wit of Lunduke's original release, this version incorporates substantial quality-of-life additions—many inspired by open-source classics like the [*CorsixTH*](https://corsixth.com/) project:

### 🎵 In-Game MP3 Jukebox

![MP3 Player](mp3-player.png)

* **Top Bar Mini-Player:** Displays the current track ticker with an authentic music note icon alongside quick Skip and Mute controls.
* **Full CorsixTH-Inspired Jukebox Window:** Click the list icon to open the dedicated MP3 Player window featuring:
  * Individual track checkboxes to include or exclude songs from playback.
  * Dedicated mechanical-style controls: **Play**, **Pause**, **Stop**, **Skip Previous/Next**, and **Shuffle**, plus live elapsed/total track time, per-track durations, and hardware media keyboard key support.
  * Quick **Enable All** and **Disable All** playlist buttons.
  * Active track row highlighting with crisp white text contrast.
  * Includes 10 royalty-free downtempo and acid-jazz tracks from Pixabay artists.

### 🖥️ Modernized UI, Scaling & Controls
* **HiDPI & 4K-Ready Crisp Text:** Pixel-art window borders remain sharp nearest-neighbor while text and UI controls use linear oversampling with full HiDPI support from 850×500 up through 1080p, 1440p, and 4K.
* **Game Speeds & Rebindable Hotkeys:** Cycle between **Paused (`0`)**, **Normal (`1`)**, **Fast 2× (`2`)**, and **Extreme 3× (`3`)** via the top-bar speed button or keyboard. Includes full rebindable hotkeys in **Settings > Hotkeys** (`Space`, `0`–`3`, `P` Packages, `A` Workers, `S` Save, `F5` Quicksave, `M` MP3 Player, `Esc` Back/Quit).
* **Click-to-Inspect DistroRank:** Click any distro in DistroRank to view its 30-day user trend line graph, current package lineup, AI archetype, bugs, and size.
* **System Clock & Calendar Tooltip:** Customizable real-world clock at the top-left (12-hour, 24-hour, optional seconds, or disabled) plus an elapsed in-game days/seconds tooltip on the calendar.
* **Medals & Playtime Tracking:** Unlock 12 Newgrounds-style Medals (Top 10, #1 Dynasty, 100k/150k users, Zero Bugs, Got a Flash Drive?, 10/20/50/100-year milestones) and track save playtime under **Settings > Medals**.
* **Z-Index Layer Management:** Modal dialogs (*Save Overwrite*, *Release Version*, and *Quit Confirmation*) always lock to the top layer (`z_index = 100`) so they never get hidden behind draggable windows.

### 📦 Enhanced Package, Rival AI & Worker Management
* **91 Packages Across Three Media Eras:** Expanded from 33 to **91 packages** spanning all 9 categories—from compact early CD-era tools to massive late-game suites designed for the **4.7 GB DVD Era (Year 10)** and **8 GB USB Flash Drive Era (Year 20)**.
* **Dynamic Rival Distro AI:** All 24 competing distros (including newly active underdogs *nadrimajstorux*, *Tauser Linux*, and *Mattian*) have distinct personalities (*Mainstream*, *Nerd*, *Gaming*, *Minimalist*, *Balanced*), perform background bug maintenance, ship periodic releases, swap out weak/abandoned packages, and expand their lineups as DVD and USB eras unlock.
* **Robust Package & Worker Sorting:** Package Selection supports Default, Selected First, Unselected First, Alphabetical, Category, Bug Count, Nerd Cred, Open Source status, Popularity, and Size (MB); Worker Assignment sorts by Default, Alphabetical, Bug Count, Paid Workers, or Volunteers.
* **Balanced Progression:** Features a progressive 180+ day stale-release penalty, logarithmic worker recruitment caps, and a negative-logarithm volunteer recruitment tradeoff when sacrificing workers.
* **Compact Distro Stats Reference:** A compact Distro Stats panel remains visible beside Edit Packages, Assign Workers, and Sacrifice Worker for live feedback.

### 🐐 Bryan's Guidance & 80 Real-Life Inspired Events
* **Expanded 80-Event Deck & Storyteller Event Director:** More than tripled the original 23 random events to **80**, driven by a shuffle-bag director with an 18-event repeat cooldown, automatic redraws on inapplicable conditional cards, anti-streak pacing, contender-weighted rival events, and gentle mean reversion on daily Linux user adoption. Packed with Linux-world satire (including Windews security outages, WSL & locked firmware setbacks, stealthy backdoor catches, open-sourced GPU drivers, ISS space-station Linux migrations, telemetry backlashes, package open/closed-source license flips, upstream abandonment & community forks, and a ReiserFS-inspired headline).
* **Media Size Warnings & Three Eras:** Bryan warns you if your ISO exceeds the current media cap (`700 MB` CD → `4,700 MB` DVD at Year 10 → `8,192 MB` USB flash drive at Year 20, with realistic software bloat at each transition).
* **Varied Community Notifications:** New volunteers, hires, and save confirmations cycle through randomized notification dialogs rather than repetitive static text.

### 🐣 Easter Eggs
* ***Linux is Badass - The Adventure*:** A functionally complete Choose Your Own Adventure (CHOA) game within Bryan Lunduke's book *Linux is Badass* inspired by his love for text adventure games like *Zork*. You just need to find it first!

---

## Legacy Upstream Bug Fixes

This Redot port resolves several longstanding issues and unmerged pull requests from the original 2012–2014 upstream repository:

1. **Grocer's Apostrophe Fix ([PR #3 / Tea23](https://github.com/BryanLunduke/Linux-Tycoon/pull/3)):** Corrected erratic punctuation and apostrophe usage across dialog strings.
2. **Worker/Volunteer "Deja Vu" Bug ([Issue #5 / Ala-lala](https://github.com/BryanLunduke/Linux-Tycoon/issues/5)):** Resuming a saved game that already had volunteers or paid workers previously caused Bryan to re-trigger the *"You got your first volunteer/paid worker!"* tutorial message on the next hire. Save-state parsing now correctly tracks prior workforce history.
3. **Modal Dialog Pause Enforcement ([Issue #2 / mechanical-snail](https://github.com/BryanLunduke/Linux-Tycoon/issues/2)):** Opening modal confirmations (such as *Release Version*, *Save*, or *Quit*) now immediately pauses simulation time so the game state does not advance underneath confirmation dialogs.

---

## Getting Started

### Prerequisites
* A copy of the **Redot Engine v26.3** (or compatible Godot 4.x build using the Compatibility / OpenGL3 backend):  
  👉 [Download Redot Engine](https://www.redotengine.org/download/)

### Running from Source
1. Clone this repository: `git clone https://github.com/YOUR_USERNAME/linux-tycoon-redot.git`
2. Launch the Redot Engine editor.
3. Click **Import**, navigate to the cloned folder, and select `project.godot`.
4. Click **Run Project** (or press `F5`).

---

## Planned Features & Roadmap

- [ ] **Scenario Architecture:** Document and extend the XML scenario specification (`*.ltx`) to allow community custom scenario authoring.
- [ ] **Online Mode Investigation:** Research the protocol behind the legacy *Linux Tycoon Server* for potential headless server recreation.
- [ ] **Android / Mobile Touch Support:** Implement a responsive touch layout alternative to right-click dragging and small steppers.
- [ ] **Extended Localization:** Expand beyond the English base strings with community translations.
- [ ] **Distro ISO Targets:** Option to configure media format targets beyond CD-ROM (e.g., Floppy sets, DVD, USB Flash drive).

---

## Music Soundtrack

All background music is provided royalty-free via Pixabay licenses:

1. **Alex Morgan** — *Downtempo Chill Electronic*
2. **Amplify Music** — *Jazz Cafe Music - Electric Velvet Groove*
3. **Kulakovka** — *Inspiring Downtempo*
4. **Soundsurfer** — *Downtempo*
5. **Turning Pages** — *Kindling The Flame*
6. **Alex Morgan** — *Acid Jazz Cafe*
7. **Tunetank** — *Inspiring Downtempo*
8. **Pavetraxx** — *Digital Beauty*
9. **Serge Pavkin** — *Looking at the Horizon*
10. **Tunetank** — *Downtempo Beat*

---

## Support Bryan Lunduke & Original Releases

If you enjoy *Linux Tycoon*, consider supporting the original creator, **Bryan Lunduke**, by picking up his commercial releases and collections on itch.io:

* 🐧 [Linux Tycoon Mega Collection on itch.io](https://lunduke.itch.io/linux-tycoon-mega-collection) ($12 for the full bundle, including classic DOS, Game Boy, and Android editions)
* 🐧 [Linux Tycoon 3](https://lunduke.itch.io/linux-tycoon-3)
* 🐧 [Lunduke Computer Operating System (LCOS)](https://lunduke.com/lcos.html)
* 🌐 Official Website: [lunduke.com](https://lunduke.com/)

I would love to see more of his legacy projects become open-sourced in a similar manner!

---

## License

*Linux Tycoon Classic (Redot)* is licensed under the **GNU General Public License v2 (GPLv2)**, in accordance with the licensing of the original upstream project. You are free to inspect, modify, and redistribute this software under the terms of GPLv2.

See the full license text in the game's **Credits > License** menu or consult [gnu.org/licenses/old-licenses/gpl-2.0.html](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html).