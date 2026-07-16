-- main.lua — TapTap Maker 游戏入口
-- 此文件仅在项目结构变化时需修改，模块功能不碰此文件
-- 职责：初始化 GameManager → 扫描 modules/ → 生命周期分发

local GM = require "GameManager"

function Start()
  GM:init()
  SubscribeToEvent("Update", "HandleUpdate")
end

function HandleUpdate(eventType, eventData)
  local dt = eventData["TimeStep"]:GetFloat()
  GM:update(dt)
end
