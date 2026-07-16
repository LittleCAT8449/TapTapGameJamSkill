# TapTap GameJam Skill — 多人协作模块化开发框架

用于 TapTap Maker 项目的零冲突多人协作开发方案。

## 它解决什么问题

多人同时开发 TapTap Maker 项目时，`main.lua` 被所有人来回修改，Git 冲突不断。
这个框架把游戏逻辑拆成独立的**模块文件**，每人只写自己的模块，互不干扰。

## 一分钟安装

### 1. 复制文件到你的 Maker 项目

```
你的项目/
├── scripts/
│   ├── main.lua           ✅ 复制
│   ├── class.lua          ✅ 复制（OOP 工厂，可选）
│   ├── GameManager.lua    ✅ 复制（模块扫描器）
│   └── modules/           ✅ 新建，里面放你的模块
└── docs/                  ✅ 如果已有 docs/ 就合并，没有就新建
    └── skills/game-manager-module/SKILL.md
```

### 2. 把 Skill 安装到 AI 访问路径

```bash
# Claude / Codex / Cursor 可用
mkdir -p .claude/skills/game-manager-module/
cp docs/skills/game-manager-module/SKILL.md .claude/skills/game-manager-module/SKILL.md
```

### 3. 构建验证

```bash
npx -y @taptap/maker build
```

预览游戏 → 控制台会打印 `[GameManager] modules/ 目录为空，跳过扫描`，说明框架已就绪。

## 开始开发

### 新建模块

在 `scripts/modules/` 下新建一个 `.lua` 文件，模板如下：

```lua
-- scripts/modules/player/Controller.lua
local M = {
  Start = function(self)
    print("玩家模块启动")
  end,
  Update = function(self, dt)
    -- 每帧逻辑
  end,
}
GameManager:register("PlayerController", M)
return M
```

### 配合 AI 使用

告诉 AI 你要开发，它会自动：
1. 问你"在哪个文件夹下开发"
2. 在 `scripts/modules/` 下创建文件
3. 选择是否用 `class.lua` OOP
4. 构建验证

### 多人协作公约

| 角色 | 能改什么 | 不能改什么 |
|------|---------|-----------|
| 所有人 | 自己 `modules/{文件夹}/` 下的文件 | `main.lua`、`GameManager.lua` |
| 项目负责人 | `GameManager.lua`（极少改动） | 别人的模块文件 |
| AI | 询问文件夹后创建模块 | 修改 `main.lua` |

## 文件说明

| 文件 | 用途 |
|------|------|
| `scripts/main.lua` | 游戏入口（8 行，只初始化 GameManager） |
| `scripts/class.lua` | 轻量 OOP 工厂（类似 Java class，可选） |
| `scripts/GameManager.lua` | 自动扫描 modules/ + 分发 Start/Update 生命周期 |
| `scripts/modules/ExampleModule.lua` | 示例模块 |
| `docs/skills/game-manager-module/SKILL.md` | AI Skill（告知 AI 协作规范） |

## 生命周期 API

在模块中可用：

```lua
-- 生命周期
function M:Start()             -- 启动时执行一次
function M:Update(self, dt)    -- 每帧执行，dt = 帧时间差
function M:OnClick(self)       -- 游戏中被点击
function M:OnCollision(self, other) -- 碰撞触发

-- 运行环境
transform.x / y / width / height  -- 读写
gameObject.name / id / active      -- 只读
print(...)                         -- 控制台输出
Input.GetKey("ArrowRight")         -- 按键检测
require "class"                    -- OOP 工厂
```
