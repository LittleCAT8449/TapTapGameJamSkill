-- GameManager.lua — 模块注册器 + 生命周期分发
-- 核心机制：
--   1. init() 时自动扫描 modules/ 目录加载所有 .lua 文件
--   2. 模块通过 GameManager:register(name, module) 自注册
--   3. Start / Update 遍历已注册模块自动调用
-- 优势：多人协作零冲突，每人只写自己的 modules/*.lua
-- 依赖：无（纯 Lua 5.4，不需要 class.lua）

---@class GameManager
local GameManager = {}

-- 已注册模块表：{ name = module, ... }
local modules = {}

--- 注册一个模块
---@param name string  模块名称（用于调试定位）
---@param module table  模块表，可包含 Start / Update 等生命周期方法
function GameManager:register(name, module)
  if modules[name] then
    print("[GameManager] 模块已存在，跳过注册: " .. name)
    return
  end
  modules[name] = module
  print("[GameManager] 已注册模块: " .. name)
end

--- 启动：递归扫描 modules/ 目录下所有 .lua 文件
--- 支持子目录：modules/player/controller.lua → require "modules.player.controller"
function GameManager:init()
  print("[GameManager] 正在扫描 modules/ ...")

  local files = fileSystem:ScanDir("modules/", "*.lua", SCAN_FILES, true)
  if not files or #files == 0 then
    print("[GameManager] modules/ 目录为空，跳过扫描")
    return
  end

  for _, fpath in ipairs(files) do
    -- fpath 格式示例："player/controller.lua"
    -- 转为 require 路径："modules.player.controller"
    local modPath = fpath:gsub("/", "."):gsub("%.lua$", "")
    local ok, err = pcall(require, "modules." .. modPath)
    if not ok then
      print("[GameManager] 加载模块失败: " .. modPath .. " - " .. tostring(err))
    end
  end

  -- 调用所有已注册模块的 Start
  for name, m in pairs(modules) do
    if type(m.Start) == "function" then
      local ok, err = pcall(m.Start, m)
      if not ok then
        print("[GameManager] " .. name .. ".Start 失败: " .. tostring(err))
      end
    end
  end

  print("[GameManager] 初始化完成，已加载 " .. #files .. " 个模块")
end

--- 每帧更新：分发到所有已注册模块的 Update
---@param dt number  帧时间差（秒）
function GameManager:update(dt)
  for name, m in pairs(modules) do
    if type(m.Update) == "function" then
      local ok, err = pcall(m.Update, m, dt)
      if not ok then
        print("[GameManager] " .. name .. ".Update 异常: " .. tostring(err))
        -- 出错的模块停掉，防止刷屏
        modules[name] = nil
      end
    end
  end
end

-- 导出全局（方便 modules 中直接 GameManager:register(...)）
_G.GameManager = GameManager

return GameManager
