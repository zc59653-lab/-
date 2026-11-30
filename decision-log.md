# Decision log

| ID | Decision | Rationale | Evidence/status |
|---|---|---|---|
| D-01 | Transform the existing `小小夢魔` Godot project into `小小快遞員` | The workspace already contains the intended Godot project and the user asks to complete the new game | User brief; confirmed |
| D-02 | Treat the delivery home as 阿嬤家; player starts and ends at their own home | Keeps the requested three delivery destinations and a separate return-home finale coherent | Assumption; revise if needed |
| D-03 | Use the existing Godot Web preset with Compatibility and the installed threaded export template; enable PWA support and serve with isolation headers | The installed template set lacks the no-thread Web templates. The local preview server adds COOP/COEP headers; the PWA service worker supports static hosts | [Godot Web export documentation](https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_web.html) |
| D-04 | Use an original low-poly courier model made in Blender and stylized diorama geometry in Godot | Meets the 3D modeling and reference-style request while avoiding copying protected content | In progress |
| D-05 | Use the balanced educational reward profile as a provisional design assumption | No L/E/M/A priorities were specified; no formal candidate ranking or research claim will be made | Provisional |
| D-06 | Bundle Noto Sans TC Variable TTF under SIL OFL 1.1 | Web screenshot showed tofu glyphs with the engine's default font; an embedded open-licensed Traditional Chinese font makes the UI portable | [Google Fonts metadata](https://github.com/google/fonts/blob/main/ofl/notosanstc/METADATA.pb); license included in `assets/fonts/OFL.txt` |
