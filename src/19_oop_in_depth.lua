--[[
================================================================================
 第 19 课：面向对象专题 —— 类、继承、封装的完整示例
================================================================================
 【本课目标】
   1. 用元表实现一个完整的 class 工厂（构造器、方法、self）。
   2. 实现真正的类继承，理解子类方法查找链。
   3. 用闭包实现私有字段，体现封装。
   4. 完整实战：图形基类 -> 矩形/圆形子类，多态调用。

 【与第 11 课的关系】
   第 11 课讲了元表和 __index 的入门用法；本课把这些机制
   组合成一套可复用的"面向对象框架"，是实际项目中的标准写法。
================================================================================ ]]

--================ 1. 通用类工厂：class() ================

-- class(基类) 返回一个"类构造器"：
--   1) 新类把基类设为元表，实现继承（__index 指向基类）；
--   2) 新类的 __index 指向自身，使方法通过"实例的元表 -> 类"找到；
--   3) 提供 new() 统一创建实例。
local function class(base_class)
    local cls = {}
    cls.__index = cls                    -- 实例通过元表找到类的方法

    if base_class then
        -- 继承：类的元表 __index 指向父类，方法查找时能沿链向上
        setmetatable(cls, { __index = base_class })
    end
    -- new 是"类方法"，调用时不传 self（如 Dog.new("旺财", "金毛")），
    -- 因此参数列表不能写 self，否则第一个实参会被错当成 self 吞掉
    cls.new = function(...)
        local instance = setmetatable({}, { __index = cls })
        if cls.__init then
            cls.__init(instance, ...)   -- 调用子类/父类定义的构造器
        end
        return instance
    end

    return cls
end

--================ 2. 定义基类 Animal ================

local Animal = class()

-- __init 是构造器：冒号语法定义，第一个参数自动是实例 self
function Animal.__init(self, name)
    self.name = name          -- 公开字段
end

-- 普通方法：冒号语法，self 由调用方自动传入
function Animal:speak()
    return self.name .. " 发出声音"
end

-- 静态方法：属于类本身，不接收 self（用点语法调用）
function Animal.species()
    return "动物界"
end

--================ 3. 继承：Dog 子类 ================

local Dog = class(Animal)      -- 继承 Animal

-- 构造器：先调用父类构造器，再做子类特有的初始化
function Dog.__init(self, name, breed)
    Animal.__init(self, name)   -- 显式调用父类构造器（注意用点语法传 self）
    self.breed = breed           -- 子类扩展字段
end

-- 重写父类方法
function Dog:speak()
    return self.name .. "（" .. self.breed .. "）汪汪叫"
end

-- 子类扩展新方法：方法查找会沿"子类 -> 父类"的链找到
function Dog:fetch()
    return self.name .. " 接住了飞盘"
end

--================ 4. 验证继承与多态 ================

local dog = Dog.new("旺财", "金毛")

print("实例字段：", dog.name, "/", dog.breed)
print("重写后的方法：", dog:speak())              -- 走子类重写的 speak
-- 注意：fetch 用冒号定义，实例调用必须用冒号语法；
-- 若写成实例.fetch()，self 会为 nil，方法内访问 self.xxx 将报错
print("继承来的方法：", Dog.new("来福", "柴犬"):fetch())   -- 子类新方法
print("父类方法（子类没有重写时仍可用）：")

-- 构造一个没有重写 speak 的"纯"子类实例来验证链式查找：
local BaseDog = class(Animal)
local base_dog = BaseDog.new("大黄")
print("  ", base_dog:speak())                   -- 找不到 BaseDog.speak，沿链找到 Animal.speak
print("静态方法：", Dog.species())               -- 子类未定义，沿链找到 Animal.species

--================ 5. 封装：用闭包实现私有字段 ================

-- 面向对象不只有公开字段。把内部状态藏在闭包里，
-- 只通过公开方法读写，才能真正实现"封装"。
local function new_counter(initial)
    -- count 是闭包捕获的局部变量，外部无法直接访问
    local count = initial or 0

    -- 返回"接口表"，外部只能通过表里的方法操作内部状态
    return {
        -- 以下三个方法都通过闭包访问同一个 count
        get = function()
            return count
        end,
        inc = function(step)
            step = step or 1
            count = count + step
            return count
        end,
        dec = function(step)
            step = step or 1
            if count - step < 0 then
                return false, "不能减到负数"
            end
            count = count - step
            return true, count
        end,
    }
end

local c = new_counter(10)
print("\n封装计数器：")
print("  初始值：", c.get())
print("  +5 后：", c.inc(5))
local ok, val = c.dec(3)
print("  -3 后：", ok, val)
local ok2, reason = c.dec(100)
print("  减爆后：", ok2, reason)
print("  尝试直接访问内部状态（不存在）：", c.count)   -- nil，外部拿不到

--================ 6. 完整实战：图形继承体系 ================

-- 基类 Shape：定义统一接口 area()，子类各自实现（多态）
local Shape = class()

function Shape.__init(self, name)
    self.name = name
end

-- 抽象方法：基类里只报错，强制子类实现
function Shape:area()
    error("子类必须实现 area() 方法", 2)
end

function Shape:describe()
    return string.format("%s 的面积是 %.2f", self.name, self:area())
end

-- 矩形子类
local Rectangle = class(Shape)
function Rectangle.__init(self, width, height)
    Shape.__init(self, "矩形")
    self.width = width
    self.height = height
end
function Rectangle:area()
    return self.width * self.height
end

-- 圆形子类
local Circle = class(Shape)
function Circle.__init(self, radius)
    Shape.__init(self, "圆形")
    self.radius = radius
end
function Circle:area()
    return math.pi * self.radius * self.radius
end

-- 多态演示：统一接口，不同子类实现
print("\n图形体系（多态）：")
local shapes = {
    Rectangle.new(4, 5),
    Circle.new(3),
}
for _, shape in ipairs(shapes) do
    -- describe 在基类定义，内部调用 self:area() 时会动态分派到子类实现
    print("  ", shape:describe())
end

--================ 7. 设计要点回顾 ================

-- 1) 对象 = 表（数据） + 元表（方法），__index 实现方法查找；
-- 2) 继承 = 子类元表的 __index 指向父类，方法查找沿链向上；
-- 3) 多态 = 统一接口 + 子类各自实现，基类方法调用 self:xxx 动态分派；
-- 4) 封装 = 闭包捕获私有状态，只暴露方法表；
-- 5) 冒号语法 : 等价于点语法加显式 self，读起来更接近面向对象习惯。

-- 小结：
--   class()   统一类工厂；继承靠 __index 链；
--   __init    构造器；__index 方法查找；闭包实现私有字段。
print("第 19 课完成：一套完整的 Lua 面向对象模式已经成型！")
