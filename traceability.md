# Requirements traceability

| ID | Requirement | Implementation | Verification evidence | Status |
|---|---|---|---|---|
| FR-01 | Title, story, controls, route | `main.gd` title/game HUD | Title and first route question opened in Chrome at `http://127.0.0.1:8123/` | implemented; visually reviewed |
| FR-02 | Controllable 3D courier; keyboard and touch | `main.gd`, `assets/courier.glb` | Automated Godot flow confirmed held forward input moves the player; touch handlers remain available | verified |
| FR-03 | Three sequential delivery tasks | `main.gd` route data; `設計規劃.md` | Automated flow simulated school, grandmother's home, and park in sequence | verified |
| FR-04 | Correct answer gates travel; retry and hint | `main.gd` answer handlers | Browser: wrong answer showed formula/hint; correct answer unlocked route. Automated flow checked all three questions and retries | verified |
| FR-05 | Destination arrival confirms and unlocks next stop | `main.gd` arrival flow | Automated flow checked arrival, delivery count, and next-stop progression at each destination | verified |
| FR-06 | Return-home average speed challenge | `main.gd` final challenge | Automated flow returned home, rejected a wrong answer, and accepted 6,600 m ÷ 22 min = 300 m/min | verified |
| FR-07 | Completion/reward screen | `main.gd` ending flow | Automated flow reached completion and checked the drinks/dessert reward | verified |
| FR-08 | Traditional Chinese and deterministic math | `main.gd`, `assets/fonts/` | Noto Sans TC displayed in Chrome; exact route values in source | implemented; visually reviewed |
| NFR-01 | Godot Web export | `export_presets.cfg`, `build/web/` | Godot 4.7.2 standard editor exported `index.html`, `.wasm`, `.pck`, and PWA files | built |
| NFR-02 | Readable, forgiving, no timer | `main.gd` HUD/quiz and world labels | Browser view inspected; place labels 64px, route/station labels 48px | implemented; final Web export rebuilt |
| NFR-03 | Blender-authored model | `tools/create_courier_model.py`, `assets/courier.glb` | Blender 5.3 generated 214,720-byte GLB; Godot imported it | completed |
| NFR-04 | Embedded Traditional Chinese typeface | `assets/fonts/NotoSansTC-VF.ttf`, UI Theme | Chinese title and body text rendered in Chrome | completed |
| NFR-05 | Godot 4.7 project, no runtime dependencies | Existing project and GDScript | Godot 4.7.2 headless flow run passed; Web export loaded in Chrome | completed |
