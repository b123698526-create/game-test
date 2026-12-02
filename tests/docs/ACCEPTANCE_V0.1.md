# Game Sandbox V0.1｜驗收與交付狀態

日期：2026-12-03
Godot：4.5 Stable
分支：fix/full-project-audit

## 已驗收
STEP 01–09 依操作者回報通過人工驗收；tests 分類重構亦通過人工驗收。
STEP 09 骨骼警告已修正，八骨骼使用正確 auto_calculate_length_and_angle 屬性。

## 最終自動驗證
使用 Godot_v4.5-stable_win64_console.exe --headless --path <project> res://tests/scenes/<scene>.tscn --quit-after 120。
spell_test、mage_test、skeleton_test 均 Exit 0，輸出未見 ERROR 或 WARNING。
此測試確認啟動與短時間運行，不代表自動覆蓋所有互動、碰撞邊界或動畫切換。

## 尚未完成
燃燒、MP、其他法術機制、正式美術、骨架戰鬥整合、正式遊戲平衡、獨立可執行匯出均不在本次完成範圍。正式遊戲的既有修整不因 Sandbox 驗收而視為通過。

## 交付限制
目前工作樹含既有未提交修整及測試檔案；tests 尚未提交。此次僅準備文件與驗證，未發布、未 Push、未合併 main。團隊取得版本前需確認交付分支與提交範圍，避免混入其他修整。
## 獨立 GitHub 交付分支
基於 main b443075，僅提交 tests。戰士場景使用 main 原有 player.tscn；假人使用 main 的 HitBox 接收傷害，炎球繼承 HurtBox 提供傷害。未修改正式共用程式。
三場景各 120 幀啟動無錯誤；實際炎球碰撞 30→25 HP，模擬近戰碰撞 30→27 HP，重置 30 HP。完整戰士操作尚需在交付分支人工確認。首次 editor import 曾出現 changed signal 錯誤，來源未確認。
