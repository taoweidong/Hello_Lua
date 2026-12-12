--[[
================================================================================
 第 11 课：元表与元方法 —— Lua 面向对象的基石
================================================================================
 【本课目标】
   1. 理解元表（metatable）与元方法（metamethod）的概念。
   2. 掌握 __index、__newindex 两个最常用的元方法。
   3. 学会用元表实现运算符重载与简易类（面向对象）。
================================================================================ ]]

--================ 1. 什么是元表 ================

-- 表是普通对象，但我们可以给一张表挂一张"元表"，
-- 元表里预定义一些"元方法"（以 __ 开头的特殊字段），
-- 当对原表做某些操作时，Lua 会去元表里找对应元方法并执行。

local mt = {}
local obj = {}
setmetatable(obj, mt)          -- 把 mt 设为 obj 的元表
print("obj 的元表：", getmetatable(obj) == mt)   -- true

--================ 2. __index：访问不存在的字段时触发 ================

-- 当读取 obj.key 而 obj 里没有 key 时，Lua 会查元表的 __index
-- __index 可以是一个表（继续查），也可以是一个函数（自定义逻辑）

-- 用法一：__index 指向另一张"原型表"，实现属性查找（类继承的基础）
local prototype = { default_name = "默认名称" }
local obj1 = {}
setmetatable(obj1, { __index = prototype })

print("obj1 上没有 name：", obj1.name)            -- nil（原型表也没有）
print("obj1.default_name：", obj1.default_name)   -- 从原型表找到：默认名称

-- 用法二：__index 是函数，实现动态计算
local obj2 = {}
setmetatable(obj2, {
    __index = function(_, key)
        return "通过 __index 函数动态生成的字段：" .. tostring(key)
    end,
})
print(obj2.anything)      -- 访问不存在的 any 字段时，走函数逻辑

--================ 3. __newindex：写入不存在的字段时触发 ================

-- 当给 obj.key 赋值而 obj 里没有该 key 时，触发元表的 __newindex
-- 常用于：限制属性、自动记录、数据校验

local storage = {}
local guard = {}
setmetatable(guard, {
    __newindex = function(_, key, value)
        if type(value) ~= "number" then
            error("只允许写入数字类型！")
        end
        storage[key] = value        -- 统一转入内部表
    end,
})
guard.a = 10                       -- 触发 __newindex
guard.b = 20
print("内部存储：", storage.a, storage.b)

-- 已经存在的键不会触发 __newindex
storage.c = 30
guard.c = 40
print("已有键 c：", storage.c)      -- 40

--================ 4. 运算符重载：__add 等 ================

-- 自定义"向量"类型，重载 + 运算符
local Vector = {}
Vector.__index = Vector            -- 经典写法：类方法也放在类表里

function Vector.new(x, y)
    local self = setmetatable({ x = x, y = y }, { __index = Vector })
    return self
end

-- 元方法必须放在元表里：这里把 __add 所在的表设为向量实例的元表
Vector.__add = function(a, b)
    return Vector.new(a.x + b.x, a.y + b.y)
end

-- 注意：__add 要放在实例的元表上，而不是直接放在 Vector 上
local vec_meta = { __index = Vector, __add = Vector.__add }
local v1 = setmetatable({ x = 1, y = 2 }, vec_meta)
local v2 = setmetatable({ x = 3, y = 4 }, vec_meta)
local v3 = v1 + v2                 -- 触发 __add 元方法
print("向量相加：", v3.x, v3.y)     -- 4 6

--================ 5. 面向对象：用元表实现类与继承 ================

-- 对象 = 表（字段） + 元表（方法）
-- 方法定义在元表里，通过 self 访问对象自身

local Animal = {}
Animal.__index = Animal

function Animal.new(name)
    -- 创建实例：一张空表 + 元表指向 Animal 类
    local instance = setmetatable({ name = name }, { __index = Animal })
    return instance
end

function Animal:speak()                    -- 冒号语法 = 隐含传入 self
    return self.name .. " 发出声音"
end

function Animal:set_name(new_name)
    self.name = new_name
end

local cat = Animal.new("小猫")
print(cat:speak())              -- 小猫 发出声音（cat:speak() 等价于 cat.speak(cat)）
cat:set_name("小橘")
print(cat:speak())              -- 小橘 发出声音

-- 继承：子类的 __index 指向父类
local Cat = {}
Cat.__index = Cat
setmetatable(Cat, { __index = Animal })   -- Cat 继承 Animal

function Cat.new(name)
    local instance = setmetatable({ name = name }, { __index = Cat })
    return instance
end
function Cat:speak()
    return self.name .. " 喵喵叫"   -- 重写父类方法
end

local mycat = Cat.new("咪咪")
print(mycat:speak())            -- 咪咪 喵喵叫（子类方法优先）
print(mycat.set_name and "继承的父类方法可用")   -- 父类方法通过继承拿到
-- 注意：set_name 是用冒号语法定义的，必须用冒号语法调用，
-- 若写成 mycat.set_name("花花")，"花花" 会被当作 self 传进去而报错
mycat:set_name("花花")
print(mycat:speak())            -- 花花 喵喵叫

--================ 6. 其他常用元方法（速览） ================

-- __eq 相等比较、__lt 小于比较、__len 长度、__tostring 打印、
-- __call 让表像函数一样被调用、__gc 垃圾回收钩子（需标记 __metatable 防篡改）
local counter_obj = setmetatable({ n = 0 }, {
    __call = function(self)
        self.n = self.n + 1
        return self.n
    end,
})
print("让表像函数一样调用：", counter_obj(), counter_obj())   -- 1 2

local show = setmetatable({ name = "带元表的表" }, {
    __tostring = function(self)
        return "对象[" .. self.name .. "]"
    end,
})
print(show)                     -- 触发 __tostring：对象[带元表的表]

-- 小结：
--   setmetatable / getmetatable   设置与获取元表
--   __index       读不存在字段时触发（原型查找）
--   __newindex    写不存在字段时触发（限制/记录）
--   __add 等      运算符重载；冒号语法定义对象方法。
print("第 11 课完成：元表是 Lua 面向对象的核心，务必吃透！")
