-- class.lua
-- 面向对象基石：class 工厂（封装 / 继承 / 多态）
--
-- 本模块集中演示 Lua 的「语言优化」：
--   1. 用「表」做 __index，而不是「函数」：实例方法查找走哈希表，
--      是 O(1) 查找且没有函数调用开销，是 Lua 官方推荐的 OO 写法。
--   2. 类表本身直接充当实例的元表：同一类的所有实例天然共享同一个
--      元表（即类表本身），无需为每个类额外创建独立元表，内存更省。
--
-- 说明：Lua 官方标准 OO 写法是 `cls.__index = cls` 且实例用
--       `setmetatable({}, cls)`。本工厂严格遵循该写法，保证方法查找可靠。

local M = {}

--- 创建一个类。
-- @param name   类名，用于调试与 instanceof 判断
-- @param super  父类（可选），实现单继承
-- @return 类对象（本身是一个表，实例方法即存放在它上面）
function M.class(name, super)
    local cls = { name = name }
    cls._super = super or nil        -- 父类，供继承链与 instanceof 使用
    cls.__init = nil                 -- 构造函数，实例化时自动调用

    -- ★ 优化 1：用表做 __index，方法查找是 O(1) 哈希，避免函数调用开销
    -- ★ 优化 2：类表自身就是实例元表，所有实例共享同一个元表
    cls.__index = cls

    -- 类的元表：让子类可以继承父类的类方法（静态方法）
    setmetatable(cls, {
        __index = function(_, key)
            if super then
                return rawget(super, key)
            end
            return nil
        end
    })

    --- 类方法：创建实例
    function cls.new(...)
        local instance = setmetatable({}, cls)   -- 共享元表（即类表本身）
        if cls.__init then
            cls.__init(instance, ...)
        end
        return instance
    end

    --- 类方法：派生新类（继承）
    function cls.extend(self, class_name)
        return M.class(class_name, self)
    end

    --- 类方法：判断对象是否属于某类（沿继承链查找）
    function cls.instanceof(obj, class_ref)
        local mt = getmetatable(obj)
        local t = mt and rawget(mt, "__index")
        while t do
            if t == class_ref then
                return true
            end
            t = rawget(t, "_super")
        end
        return false
    end

    return cls
end

return M
