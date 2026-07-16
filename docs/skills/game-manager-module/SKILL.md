---
name: game-manager-module
description: >
  GameManager 模块化协作开发规范。基于 main.lua + GameManager + modules/
  自动扫描架构，多开发者零冲突协作。开发者说"开发""新建模块""写功能""协作"
  "开始写代码""建一个新模块""加一个功能"时触发，也适用于询问"怎么组织代码"
  "多人协作"等架构问题。
---

# GameManager 模块化协作开发规范

## 核心架构

```
main.lua                     ← 永不动（8 行，只初始化 GameManager）
  └─ GameManager.lua          ← 几乎不动（只扫描 modules/ + 分发生命周期）
       └─ modules/            ← 每人建自己的文件夹
            ├─ player/        ← 张三
            │   └─ Controller.lua
            ├─ enemy/         ← 李四
            │   ├─ AI.lua
            │   └─ Spawner.lua
            └─ ui/            ← 王五
                └─ HUD.lua
```

**核心规则：**
| 谁 | 能改什么 | 不能改什么 |
|----|---------|-----------|
| 所有人 | 自己 `modules/{文件夹}/` 下的文件 | `main.lua`、`GameManager.lua` |
| 项目负责人 | `GameManager.lua`（极少改动） | 别人的模块文件 |
| AI | 询问用户文件夹后创建模块 | 修改 `main.lua`（除非用户明确要求） |

---

## 工作流程（AI 必须遵守）

当用户说"开发""新建模块""写一个功能"等，AI 执行以下流程：

### 步骤 1：询问文件夹
> 请问在哪个文件夹下开发你的部分？
> 可以选择现有文件夹或新建一个。
> 常见选项：player, enemy, ui, weapon, item, level, system, ui/hud, player/ai 等

等待用户回答后才进入下一步。

### 步骤 2：创建模块文件
在 `scripts/modules/{用户回答的文件夹}/` 下创建 `.lua` 文件。

如果文件夹不存在则新建。使用下面的模板块。

### 步骤 3：选择是否使用 class
询问：
> 是否需要 class.lua 的 OOP 功能（继承、构造器）？
> 是 → 文件开头 require "class"，用 class({...}) 定义
> 否 → 用纯 table 返回

### 步骤 4：引用 urhox-libs
如果用户的功能需要引用引擎库，按 AGENTS.md 的规则使用 `require`：

```lua
local UI = require "urhox-libs/UI"
local PlatformUtils = require "urhox-libs.Platform.PlatformUtils"
```

### 步骤 5：构建验证
写完代码后，调用 `maker_build_current_directory` 构建验证。

---

## 模块模板

### 纯 table 风格（基础）
```lua
-- scripts/modules/{folder}/{name}.lua
-- 功能说明：xxx

local M = {
  Start = function(self)
    print("[{name}] 启动")
  end,

  Update = function(self, dt)
    -- dt: 帧时间差（秒）
  end,

  OnClick = function(self)
    print("[{name}] 被点击")
  end,

  OnCollision = function(self, other)
    print("[{name}] 碰撞: " .. other.name)
  end,
}

GameManager:register("{name}", M)
return M
```

### class 风格（OOP）
```lua
-- scripts/modules/{folder}/{name}.lua
local class = require "class"
local GameManager = _G.GameManager

local M = class({
  constructor = function(self, ...)
    print("[{name}] 构造")
  end,

  Start = function(self)
    print("[{name}] 启动")
  end,

  Update = function(self, dt)
    -- 每帧逻辑
  end,
})

GameManager:register("{name}", M)
return M
```

### 挂载 urhox-libs/UI（需要 UI 时）
```lua
local UI = require "urhox-libs/UI"
local M = {
  Start = function(self)
    UI.Init({ theme = "default-dark" })
    -- 构建 UI 控件树
    local root = UI.Panel { ... }
    UI.SetRoot(root)
  end,
}
GameManager:register("UIModule", M)
return M
```

---

## 生命周期 API

模块的 `M` 表中可定义以下函数，GameManager 自动调用：

| 方法 | 触发时机 | 参数 |
|------|---------|------|
| `Start(self)` | 游戏启动时执行一次 | 无 |
| `Update(self, dt)` | 每帧执行 | `dt`: 帧时间差（秒） |
| `OnClick(self)` | 游戏模式下物体被点击 | 无 |
| `OnCollision(self, other)` | 碰撞触发 | `other.name`: 碰撞对方名称 |

---

## 运行环境 API

在模块代码中可用的全局变量：

| 变量 | 类型 | 说明 |
|------|------|------|
| `transform` | table | 当前物体 Transform，可读写 `x/y/width/height` |
| `gameObject` | table | `name` / `id` / `active` |
| `print(...)` | function | 输出到编辑器控制台 |
| `Input.GetKey(name)` | function | 按键检测（如 "ArrowRight", "Space", "w"） |
| `_G.GameManager` | table | GameManager 全局引用 |
| `require "class"` | function | OOP 工厂 |

---

## 多人协作公约

1. **零中央调度**：不需要改任何已有文件来"注册"新模块
2. **文件夹即边界**：`modules/{你的名字或功能}/` 是你的专属空间
3. **不碰别人文件**：即使看到 bug，也只在自己模块内修复或告知项目负责人
4. **新增即上线**：新建一个 `.lua` 文件到 `modules/` 下，GameManager 自动扫描加载
5. **移除即下线**：删除或禁用模块文件即可，无需改配置
