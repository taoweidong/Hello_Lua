-- patterns.lua
-- 两个经典面向对象模式，体现 Lua 的语言特性
--
-- 1. 闭包私有字段：Lua 没有 private，但闭包可以捕获局部变量，
--    让外部无法直接访问内部状态，实现真正的数据封装（信息隐藏）。
-- 2. 单例模式：用元表的 __call 让表对象可以像函数一样被调用，
--    保证全局只有唯一实例，且天然线程安全的惰性初始化。

local M = {}

--================ 1. 闭包私有字段（封装计数器） ================

--- 创建一个计数器，内部值通过闭包私有化，外部无法直接篡改。
-- @param initial 初始值
function M.newCounter(initial)
    local value = initial or 0        -- ★ 闭包私有，外部访问不到

    local counter = {}

    function counter:get()
        return value
    end

    -- 返回布尔值 + 值，用多返回值同时表达「操作是否成功」和「结果」
    function counter:add(n)
        value = value + n
        return true, value
    end

    function counter:sub(n)
        local next = value - n
        if next < 0 then
            return false, value        -- 减爆：拒绝，返回当前值
        end
        value = next
        return true, value
    end

    -- 故意暴露一个「不安全」方法做对比：它会绕过封装逻辑直接改值
    function counter:forceSet(v)
        value = v
        return value
    end

    return counter
end

--================ 2. 单例模式（__call 惰性初始化） ================

--- 单例工厂：返回一个可调用的表，首次调用时创建唯一实例。
-- @param factory 创建实例的函数
function M.singleton(factory)
    local instance = nil
    local mt = {
        -- ★ 优化：__call 让表对象可以像函数一样被调用
        __call = function()
            if instance == nil then
                instance = factory()
            end
            return instance
        end
    }
    local s = setmetatable({}, mt)
    return s
end

return M
