-- ExampleModule.lua — 模块示例
-- 每个人负责自己的模块文件，互不冲突
-- 所有模块文件放入 modules/ 目录，GameManager 自动扫描加载

local M = {
  Start = function(self)
    print("[Example] 模块启动！你可以把这个文件复制改名后开始开发")
  end,
  Update = function(self, dt)
    -- 每帧逻辑写这里
  end,
}

GameManager:register("Example", M)
return M
