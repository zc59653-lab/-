# 小小快遞員 — Requirements v1.0

## Purpose and users

Build a browser-playable 3D math adventure for Grade 6 students to practice distance, speed, and time through parcel deliveries.

## Functional requirements

- FR-01: Show a Chinese title screen, story, controls, and three-stop route.
- FR-02: Provide an original controllable 3D courier character and free movement using WASD/arrow keys; also provide touch movement controls.
- FR-03: Present exactly three sequential deliveries: school, a relative's home, and park. Each has a different distance and speed, and asks for a missing time, distance, or speed respectively.
- FR-04: Require a correct numeric answer before enabling travel to the destination. Wrong answers explain the relevant formula and allow retry without penalty.
- FR-05: Detect arrival, show delivery confirmation and the solved trip values, then unlock the next destination.
- FR-06: After all deliveries, return the player to their own home and calculate average speed using total distance divided by total time.
- FR-07: Show a completion screen with the trip record and reward scene (drink and dessert).
- FR-08: Keep learning instructions, values, formulas, units, and answer checking deterministic and visible in Traditional Chinese.

## Non-functional requirements

- NFR-01: Export for Godot Web, using the Compatibility renderer and the available 4.7.2 threaded template with PWA support.
- NFR-02: Use readable high-contrast text, large controls, forgiving retry behavior, and no timed failure state.
- NFR-03: Use original Blender-built 3D character assets; do not reuse protected art or branding from the reference game.
- NFR-04: Bundle an open-licensed Traditional Chinese font so Web users do not see missing glyph boxes.
- NFR-05: Fit the existing Godot 4.7 project and avoid external runtime dependencies.

## Math content

1. School: 1,200 m at 400 m/min; solve time = distance ÷ speed = 3 min.
2. Relative's home (阿嬤家): 5 min at 240 m/min; solve distance = speed × time = 1,200 m.
3. Park: 1,800 m in 6 min; solve speed = distance ÷ time = 300 m/min.
4. Return: 2,400 m in 8 min. Whole journey: 6,600 m in 22 min; average speed = 300 m/min.

## Delivery and visual direction

Deliver the Godot project and its Web export under `build/web/`. Use a warm, playful miniature/isometric diorama with an original courier, colorful school, relative's home, park, parcels, and readable route markers.

## Error and recovery behavior

Numeric answers may be entered with or without comma separators and may include a trailing zero after the decimal point. Show a formula hint after a wrong answer; retain the prompt and allow unlimited retry.

## Acceptance criteria

- The Web export contains a loadable `index.html` and all resources Godot generates for the Web preset.
- The player can move the character and reach all three destinations in order.
- No destination is marked delivered before its numeric answer is correct.
- The final average-speed task accepts 300 m/min and reports 6,600 m / 22 min = 300 m/min.
- The reward/ending is reachable only after all deliveries and the final answer.
- The project contains a Blender-authored, imported 3D courier model.

## Risks and assumptions

- "家裡" means a relative's home destination; the courier's own home is a separate start and end location.
- Godot Web is limited to the Compatibility renderer and WebGL 2.0. The installed template set includes threaded Web templates but not the no-thread template files, so the PWA service worker is enabled to support the isolation headers required by threaded Web export.
