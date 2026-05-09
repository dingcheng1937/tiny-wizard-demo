# 诡异复苏 MVP 开发指南

## 项目概述

这是一个基于《诡异复苏:我能联系过去》设定的2D俯视角Roguelike游戏MVP原型。

**主题风格**: 中式恐怖 + 克苏鲁 + SCP

**核心特色**:
- 理智/污染系统
- 诡异事件系统
- 房间探索与战斗
- Roguelike随机性

---

## 🚀 快速开始

### 1. 在Godot编辑器中打开项目

```bash
# 项目路径: d:\projects\tiny-wizard-demo
# 分支: eerie-revival-mvp
```

### 2. 创建玩家角色场景

**路径**: `eerie_revival/player/player_character.tscn`

#### 步骤:

1. 右键 `eerie_revival/player` 文件夹 → 新建 → 场景
2. 场景名称: `player_character.tscn`
3. 选择根节点类型: **继承场景** → 选择 `top-down-shooter-core/character/character.tscn`
4. 修改根节点脚本: 附加 `player_character.gd`
5. 添加子节点:
   - `Visual` (Node2D)
     - `Shadow` (Sprite2D) - 使用原项目阴影素材
     - `Body` (AnimatedSprite2D) - 暂用原项目body素材
     - `Head` (AnimatedSprite2D) - 暂用原项目face素材
     - `DistanceWeapon` - 继承原项目武器场景
     - `AnimationPlayer` (AnimationPlayer) - 添加受伤闪烁动画
   - `Behavior` (Node) - 附加 `player_input.gd`

6. 配置角色属性:
   - Character Stats: 创建新的Resource文件 `player_stats.tres`
   - Inventory: 创建新的Resource文件 `inventory.tres` (继承QuiverInventory)
   - Physics Stats: 创建新的Resource文件 `physics_stats.tres`

### 3. 创建测试房间场景

**路径**: `eerie_revival/rooms/test_room.tscn`

#### 步骤:

1. 右键 `eerie_revival/rooms` 文件夹 → 新建 → 场景
2. 根节点类型: **Node2D**
3. 根节点名称: `TestRoom`
4. 附加脚本: `room.gd`
5. 添加子节点:
   - `TileMap` (TileMap) - 使用原项目brick tileset
   - `Doors` (Node2D)
     - `RightDoor` (Sprite2D + StaticBody2D)
     - `DownDoor` (Sprite2D + StaticBody2D)
     - `LeftDoor` (Sprite2D + StaticBody2D)
     - `UpDoor` (Sprite2D + StaticBody2D)
   - `Enemies` (Node2D)
     - 添加1-2个测试敌人
   - `Events` (Node2D)
     - 添加测试诡异事件节点
   - `RightSpawn` (Marker2D)
   - `DownSpawn` (Marker2D)
   - `LeftSpawn` (Marker2D)
   - `UpSpawn` (Marker2D)

### 4. 创建诡异事件场景

**路径**: `eerie_revival/events/test_event.tscn`

#### 步骤:

1. 右键 `eerie_revival/events` 文件夹 → 新建 → 场景
2. 根节点类型: **Area2D**
3. 根节点名称: `TestEvent`
4. 附加脚本: `eerie_event.gd`
5. 添加子节点:
   - `CollisionShape2D` - 设置碰撞形状
   - `Visual` (Sprite2D) - 诡异物品视觉表现

### 5. 配置主场景

编辑 `eerie_revival/main.tscn`:

1. 将 `Player` 节点替换为 `player_character.tscn` 实例
2. 将 `TestRoom` 节点替换为 `test_room.tscn` 实例
3. 设置玩家初始位置
4. 配置相机跟随

---

## 📂 项目结构

```
eerie_revival/
├── main.tscn                 # 主场景
├── main.gd                   # 主场景脚本
├── player/
│   ├── player_character.tscn # 玩家角色场景
│   ├── player_character.gd   # 玩家角色脚本
│   ├── player_input.gd       # 输入处理脚本
│   ├── player_stats.tres     # 角色属性
│   ├── inventory.tres        # 背包数据
│   └── physics_stats.tres    # 物理属性
├── enemies/
│   └── eerie_creature.gd     # 诡异生物AI
├── rooms/
│   ├── room.gd               # 房间系统脚本
│   └── test_room.tscn        # 测试房间
├── events/
│   ├── eerie_event.gd        # 诡异事件系统
│   └── test_event.tscn       # 测试事件
├── gui/
│   └── (待创建)
└── assets/
    └── art/
        └── (待添加新美术资源)
```

---

## 🎮 输入映射

项目已配置以下输入动作（在 `project.godot` 中）:

| 动作 | 按键 | 说明 |
|------|------|------|
| `player_up` | W | 向上移动 |
| `player_down` | S | 向下移动 |
| `player_left` | A | 向左移动 |
| `player_right` | D | 向右移动 |
| `player_shoot_up` | ↑ | 向上射击 |
| `player_shoot_down` | ↓ | 向下射击 |
| `player_shoot_left` | ← | 向左射击 |
| `player_shoot_right` | → | 向右射击 |
| `interact` | E | 交互（需添加） |

### 添加新的输入动作

在Godot编辑器中:
1. 项目 → 项目设置 → 输入映射
2. 添加新动作: `interact`
3. 绑定按键: `E`

---

## 🎨 美术资源建议

MVP阶段可暂时使用原项目素材作为占位符，后续替换为:

- **玩家**: 中式风格的调查员形象
- **敌人**: 诡异生物、幽灵、SCP实体
- **环境**: 破旧建筑、诡异符号、暗色调
- **UI**: 带有污渍和裂纹的界面

---

## 🔧 下一步开发

1. ✅ 基础项目结构
2. ⏳ 在编辑器中创建场景文件
3. ⏳ 测试基础移动和射击
4. ⏳ 添加测试房间和敌人
5. ⏳ 实现诡异事件效果
6. ⏳ 添加视觉效果（屏幕扭曲、色彩变化）

---

## 📝 注意事项

- 所有脚本使用 **class_name** 声明，便于类型检查
- 核心 `QuiverCharacter` 等类来自 `top-down-shooter-core` 子模块
- MVP阶段暂时不需要完整美术，使用占位符即可
- 测试诡异事件时建议先设置较低的伤害值

---

## 🐛 常见问题

### Q: 脚本找不到 `QuiverCharacter` 类
A: 确保 `top-down-shooter-core` 子模块已正确初始化

### Q: 场景引用路径错误
A: 检查所有 `res://` 路径是否正确指向新项目目录

### Q: 输入不生效
A: 检查 `project.godot` 中的输入映射配置
