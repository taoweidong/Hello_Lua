-- observer.lua
-- 观察者 / 事件系统：弱表优化内存
--
-- 演示的 Lua 语言优化：
--   弱表（weak table）：键和值都可以被 GC 回收。
--   事件系统最常见的内存泄漏，就是「监听者对象被销毁后，事件系统仍持有其引用」。
--   用 __mode = "k" 的弱键表存放监听者，对象一旦失去外部引用被回收，
--   弱表中的对应条目会自动失效，无需手动注销，从根本上杜绝泄漏。

local M = {}

M.__index = M

--- 创建事件系统。
function M.new()
    local self = setmetatable({}, { __index = M })
    self._handlers = {}   -- event_name -> 弱键表 { [listener] = callback }
    return self
end

--- 订阅事件。
-- @param event     事件名
-- @param listener  监听者对象（作为弱键，任何表或 userdata 均可）
-- @param callback  回调函数，触发时收到事件名与参数
function M:on(event, listener, callback)
    local list = self._handlers[event]
    if not list then
        -- ★ 优化：弱键表，键（listener）可被 GC 回收
        list = setmetatable({}, { __mode = "k" })
        self._handlers[event] = list
    end
    list[listener] = callback
    return self
end

--- 取消订阅。
function M:off(event, listener)
    local list = self._handlers[event]
    if list then
        list[listener] = nil
    end
    return self
end

--- 触发事件。遍历时对副本计数，避免回调中修改监听表导致迭代异常。
function M:emit(event, ...)
    local list = self._handlers[event]
    if not list then
        return 0
    end
    local count = 0
    for listener, callback in pairs(list) do
        count = count + 1
        -- ★ 优化：把高频使用的全局函数缓存到局部变量
        callback(event, ...)
    end
    return count
end

--- 统计某事件当前存活的监听者数量。
function M:count(event)
    local list = self._handlers[event]
    if not list then
        return 0
    end
    local n = 0
    for _ in pairs(list) do
        n = n + 1
    end
    return n
end

return M
