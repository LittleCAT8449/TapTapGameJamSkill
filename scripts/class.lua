-- class.lua — 轻量 OOP 工厂，对标 Java class 语法
-- 用法：local Animal = class({ constructor = function(self, name) ... end, ... })
--       local Dog = class(Animal, { ... })
--       local d = Dog("Buddy")
-- 依赖：无（纯 Lua 5.4）

return function(parent, body)
  if type(parent) == "table" and not body then
    body, parent = parent, nil
  end

  local cls = body or {}
  cls.__index = cls

  if parent then
    setmetatable(cls, { __index = parent })
  end

  setmetatable(cls, {
    __index = parent,
    __call = function(_, ...)
      local obj = setmetatable({}, cls)
      if obj.constructor then obj:constructor(...) end
      return obj
    end,
  })

  return cls
end
