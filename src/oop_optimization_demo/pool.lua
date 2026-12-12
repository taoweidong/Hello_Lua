-- pool.lua
-- 对象池（Object Pool）：预分配复用，降低 GC 压力
--
-- 演示的 Lua 语言优化：
--   在游戏、高频创建/销毁对象的场景，反复 new 出大量临时对象会触发频繁 GC，
--   造成卡顿。对象池预先创建一批对象，用「借出 / 归还」代替「创建 / 销毁」，
--   把分配成本从每次的 GC 压力，摊薄为一次性的预分配。

local M = {}

M.__index = M

--- 创建对象池。
-- @param factory    创建新对象的工厂函数，需要新对象时调用
-- @param capacity   初始预分配数量
function M.new(factory, capacity)
    local self = setmetatable({}, { __index = M })
    self._factory = factory
    self._capacity = capacity or 0
    self._pool = {}          -- 空闲对象列表
    self._borrowed = 0       -- 当前借出数量
    self._created = 0        -- 累计创建数量（含扩容）

    -- 预分配
    for _ = 1, self._capacity do
        local obj = factory()
        self._created = self._created + 1
        self._pool[#self._pool + 1] = obj
    end
    return self
end

--- 借出一个对象；空闲池为空时才调用工厂新建（按需扩容）。
function M:acquire()
    local obj = table.remove(self._pool)
    if obj == nil then
        obj = self._factory()
        self._created = self._created + 1
    end
    self._borrowed = self._borrowed + 1
    return obj
end

--- 归还对象到池中。
function M:release(obj)
    -- ★ 优化：用 table.insert 而不是 #pool + 1 拼接，避免触发取长操作
    table.insert(self._pool, obj)
    self._borrowed = self._borrowed - 1
end

--- 释放池中所有空闲对象，交给 GC 回收。
function M:releaseAll()
    self._pool = nil
    self._borrowed = 0
end

--- 统计信息。
function M:stats()
    return {
        created  = self._created,
        borrowed = self._borrowed,
        free     = self._pool and #self._pool or 0,
    }
end

return M
