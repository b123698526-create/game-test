# Game Sandbox V0.1｜團隊操作教學

## 開始使用
使用 Godot 4.5 Stable 開啟既有 project.godot。從 FileSystem 選取 tests/scenes 下的場景，按 F6 執行目前場景，F8 停止；F5 是正式專案入口，不等同測試場景。

| 場景 | 用途 | 操作 |
|---|---|---|
| spell_test.tscn | 戰士與假人 | WASD、攻擊 Z/J/左鍵、F7 重置假人 |
| mage_test.tscn | 法師與炎球 | WASD、滑鼠瞄準、左鍵施法、F7 重置 |
| skeleton_test.tscn | 骨架動畫 | 1 待機、2 走路、3 施法後回待機 |

## 企劃
在 tests/spells/fireball 點選 .tres，於 Inspector 調整參數，儲存後重新執行 mage_test。切換版本：開啟 tests/characters/mage/mage.tscn，選 SpellController，把目標 .tres 拖至 Spell 欄位並儲存。
| 欄位 | 原始炎球 | 高速測試 |
|---|---:|---:|
| Damage | 20 | 5 |
| Cooldown (秒) | 0.8 | 0.3 |
| Projectile Speed (px/s) | 180 | 260 |
| Projectile Lifetime (秒) | 2 | 2 |

目前 Mage 使用高速版本；假人最大 HP 為 30。數值均為測試值。傷害顯示為實際扣除的 HP，歸零後不再扣血，F7 恢復。Resource 目前只調整炎球，不會自動產生其他技能機制。

## 美術
開啟 skeleton_test，選 AnimationPlayer 查看 idle、walk、cast。Skeleton2D 有 Torso、Head、ArmL/R、ForearmL/R、LegL/R 共八骨骼。每個骨骼的 Part 是 Polygon2D 色塊，可在獨立副本換成 Sprite2D。保留關節位置與父子關係；末端骨骼關閉 auto_calculate_length_and_angle。先交付一方向的透明 PNG 拆件及分層原稿，統一像素密度、關節重疊與命名，武器獨立。正式尺寸與方向數需團隊確認。此測試是剛性拆件，未實作權重變形或接入戰鬥。

## 程式
共用法術資料與控制器在 spells/core；投射物在 spells/fireball；角色在 characters/mage；假人在 targets。現有 HitBox/HurtBox 位於 GeneralNods，交付分支炎球繼承 HurtBox，假人以 HitBox 的 damaged 訊號接收傷害。不要直接改共用碰撞規則以迎合單一測試。先在 F6 獨立驗證，再評估正式整合。

## 世界觀與敘事
可先使用測試場景理解技能呈現與節奏；正式技能規則、故事、名稱與效果由相關設計負責人確認，不以測試數值取代正式設定。