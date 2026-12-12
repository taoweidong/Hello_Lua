--[[
================================================================================
 第 07 课：函数 —— 把逻辑封装成可复用的值
================================================================================
 【本课目标】
   1. 学会定义和调用函数（含多参数、多返回值）。
   2. 理解"函数也是值"：可以赋值、传参、返回。
   3. 掌握可变参数（...）与多赋值的配合。
================================================================================ ]]

--================ 1. 定义函数的两种语法 ================

-- 写法一：local function 名字(参数) ... end（推荐，作用域受控）
local function add(a, b)
    print("计算 ", a, "+", b)
    return a + b            -- return 返回结果，函数就此结束
end

-- 写法二：把匿名函数赋给变量
local multiply = function(a, b)
    return a * b
end

print(add(3, 4))            -- 7
print(multiply(3, 4))       -- 12

-- 注意：return 是函数结束的标志，return 之后的语句不会执行

--================ 2. 多参数与多返回值 ================

-- 函数可以返回多个值，用逗号分隔
local function min_max(list)
    local minv, maxv = list[1], list[1]
    for i = 2, #list do
        if list[i] < minv then minv = list[i] end
        if list[i] > maxv then maxv = list[i] end
    end
    return minv, maxv        -- 一次返回两个值
end

-- 多返回值的三种消费方式：
local lo, hi = min_max({ 5, 3, 9, 1 })     -- 1) 多值分别赋值
print("最小 =", lo, ", 最大 =", hi)

print(min_max({ 5, 3, 9, 1 }))             -- 2) 作为 print 参数：全部展开

local first = min_max({ 5, 3, 9, 1 })      -- 3) 只取第一个返回值（截断）
print("只取第一个返回值：", first)

-- 注意：函数返回值放到"最后一个参数位置"时会被截断为 1 个，
-- 只有直接调用或多值赋值时才会展开全部。

--================ 3. 可变参数 ... ================

-- ... 表示"收集所有传入的参数"，只在函数内部使用
local function sum_all(...)
    local total = 0
    -- select(n, ...) 从第 n 个参数开始取；select("#", ...) 得到参数个数
    for i = 1, select("#", ...) do
        total = total + select(i, ...)
    end
    return total
end
print("1+2+3+4+5 =", sum_all(1, 2, 3, 4, 5))     -- 15

-- 可变参数也可以配合多返回值返回
local function stats(...)
    local n = select("#", ...)
    local total = 0
    for i = 1, n do total = total + select(i, ...) end
    return total, n
end
local t, cnt = stats(10, 20, 30)
print("总和 =", t, ", 个数 =", cnt)

--================ 4. 函数作为值（高阶函数的雏形） ================

-- 函数可以被赋给变量、放入表中、作为参数传递、作为返回值
local function apply(func, a, b)
    return func(a, b)        -- 把函数当普通值传来，再调用
end
print("用 apply 做加法：", apply(add, 10, 20))     -- 30
print("用 apply 做乘法：", apply(multiply, 6, 7))  -- 42

-- 匿名函数（lambda）直接当参数传，常用于一次性回调
local function twice(x, f)
    return f(f(x))
end
print("twice(5, x*2) =", twice(5, function(x) return x * 2 end))   -- 20

--================ 5. 参数默认值的经典写法 ================

-- Lua 没有语法级默认参数，用 nil 或 ... 实现
local function greet(name, prefix)
    prefix = prefix or "你好，"    -- 第二个参数未传时给默认值
    return prefix .. name
end
print(greet("小明"))                 -- 你好，小明
print(greet("小明", "早上好，"))     -- 早上好，小明

-- 小结：
--   local function 定义；return 返回（可多值）
--   ... 收集可变参数；select 取第 n 个/个数
--   函数也是值：可赋值、可传参、可返回。
print("第 07 课完成：函数的封装与多值交互已经掌握！")
