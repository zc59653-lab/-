# 小小快遞員

給國小六年級的 3D 距離、速率與時間數學遊戲。操作 Blender 建模的小小郵差，答對路線題後自由走到學校、阿嬤家和公園送件；最後回到自己的家，計算全程平均速率。

## 線上遊玩

開啟 [小小快遞員 Web 版](https://zc59653-lab.github.io/-/)。首次載入需要下載約 37 MB 的 WebAssembly，請稍候片刻；後續可由瀏覽器快取載入。

## 開啟專案

使用 Godot 4.7.2（Compatibility renderer）開啟本資料夾中的 `project.godot`。主要遊戲程式為 `main.gd`，3D 角色為 `assets/courier.glb`。

`C:\Godot` 目前安裝的是 Mono 編輯器；它可開啟及執行本 GDScript 專案，但不能匯出 Godot 4 Web 遊戲。要重新匯出 Web，請使用 Godot 4.7.2 標準版（非 .NET/Mono），可從[官方版本封存頁](https://godotengine.org/download/archive/4.7.2-stable/)取得。這次已用標準版更新 `build/web/`。

## 操作

- WASD 或方向鍵：移動角色。
- E：靠近郵差小站時開啟路線數學題。
- 滑鼠或觸控：輸入答案、查看提示、使用右下角方向按鈕。
- 答錯不扣分也不限次數，會顯示公式與提示。

## 學習路線

1. 學校：1,200 公尺、每分鐘 400 公尺，計算時間。
2. 阿嬤家：每分鐘 240 公尺、騎 5 分鐘，計算距離。
3. 公園：1,800 公尺、騎 6 分鐘，計算速率。
4. 回家：全程 6,600 公尺、22 分鐘，計算平均速率。

## Blender 角色模型

使用 Blender 5.3 執行建模腳本，會輸出 `assets/courier.glb`：

```powershell
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' --background --python '.\tools\create_courier_model.py'
```

繁體中文字型使用 Noto Sans TC Variable，由 Google Fonts 發佈，採 SIL Open Font License 1.1；授權文字隨附於 `assets/fonts/OFL.txt`。地點建築標籤、路線旗標與郵差小站標題均已放大。

## 網頁匯出

專案已設定 Godot Web preset，輸出到 `build/web/index.html`。匯出使用 Godot 4.7.2 的 Web 模板與 PWA service worker 支援。

Godot Web 使用 Compatibility renderer（WebGL 2.0）。本機預覽時，在 PowerShell 執行 `.\tools\serve_web.ps1`，再開啟 `http://127.0.0.1:8123/`。伺服器提供 WebAssembly MIME type 與 Web 執行緒所需的跨來源隔離標頭；不要直接用 `file://` 開啟。

## 流程驗收

使用已安裝的 Godot 4.7.2 Mono 執行下列命令，可驗收角色持續移動、三站錯答提示與正答解鎖、配送順序、返家平均速率題和通關獎勵：

```powershell
& 'C:\Godot\Godot_v4.7.2-stable_mono_win64\Godot_v4.7.2-stable_mono_win64_console.exe' --headless --path '.' --script 'res://tests/flow_smoke.gd'
```
