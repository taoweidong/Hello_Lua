--[[
================================================================================
 第 08 课：闭包 —— Lua 最强大的特性
================================================================================
 【本课目标】
   1. 理解什么是闭包：函数 + 它能访问的外层局部变量。
   2. 学会用闭包实现计数器、缓存（记忆化）、私有化数据。
   3. 理解闭包为什么能"记住"环境，以及它带来的封装能力。
================================================================================ ]]

--================ 1. 什么是闭包：先从一个计数器说起 ================

-- 一个普通的函数工厂：返回一个"新函数"，新函数能访问工厂内的局部变量
local function create_counter(start)
    local count = start          -- 局部变量，被内部函数"捕获"
    return function()             -- 返回的匿名函数就是闭包
        count = count + 1         -- 修改的是被捕获的那个局部变量
        return count
    end
end

local next_count = create_counter(100)
print("第一次调用：", next_count())   -- 101
print("第二次调用：", next_count())   -- 102
print("第三次调用：", next_count())   -- 103

-- 再创建一个计数器，两个计数器的状态互不干扰（各自捕获了独立的 count）
local counter_a = create_counter(0)
local counter_b = create_counter(0)
print("A 计数：", counter_a(), counter_a())   -- 1 2
print("B 计数：", counter_b())                -- 1（不受影响）

-- 要点：闭包 = 函数 + 定义它时所在的词法环境。
-- 即使 create_counter 已经执行完毕，只要闭包还活着，
-- 被捕获的局部变量 count 就不会被销毁。

--================ 2. 用闭包实现"私有数据" ================

-- 外部无法直接访问 table 的字段，只能通过暴露的方法操作
-- 这是 Lua 面向对象与封装的基础（第 11 课会系统讲）
local function create_account(balance)
    -- balance 是局部变量，外部访问不到，形成"私有"
    local function deposit(amount)
        balance = balance + amount
        return balance
    end
    local function withdraw(amount)
        if amount > balance then
            return false, "余额不足"       -- 多返回值：成功标志 + 错误信息
        end
        balance = balance - amount
        return true, balance
    end
    local function get_balance()
        return balance
    end
    -- 返回一张"接口表"：外部只能看到这三个方法
    return { deposit = deposit, withdraw = withdraw, get_balance = get_balance }
end

local account = create_account(100)
print("初始余额：", account.get_balance())
print("存款 50 后：", account.deposit(50))
local ok, result = account.withdraw(200)
print("取款 200：", ok, result)             -- false 余额不足
print("取款 50 后：", account.withdraw(50))
print("当前余额：", account.get_balance())   -- 100

--================ 3. 闭包实现缓存（记忆化） ================

-- 计算开销大的函数，把"输入 -> 结果"缓存起来，下次直接查表
local function memoize(func)
    local cache = {}               -- 缓存表，对调用者不可见
    return function(...)
        local key = table.concat({ ... }, ",")   -- 把参数拼成缓存键
        if cache[key] == nil then
            cache[key] = func(...)  -- 首次调用：真实计算并缓存
        end
        return cache[key]           -- 之后调用：直接返回缓存
    end
end

-- 一个"假装很耗时"的斐波那契函数（用闭包缓存优化）
local function slow_fib(n)
    if n < 2 then return n end
    return slow_fib(n - 1) + slow_fib(n - 2)
end

local fast_fib = memoize(slow_fib)
print("不缓存 fib(20)：", slow_fib(20))   -- 需要大量重复计算
print("缓存后 fib(20)：", fast_fib(20))   -- 第二次直接命中缓存，秒出

--================ 4. 闭包的常见陷阱 ================

-- 陷阱：在循环中创建闭包，所有闭包共享了同一个循环变量
-- 先看"错误"示范（理解机制用）：
local funcs = {}
for i = 1, 3 do
    funcs[i] = function() return i end    -- 都捕获同一个 i
end
-- 循环结束后 i = 4，所以三个闭包都返回 4
print("共享变量陷阱（都返回）：", funcs[1](), funcs[2](), funcs[3]())

-- 修正：把循环变量传入局部作用域，让每个闭包捕获独立的副本
local funcs2 = {}
for i = 1, 3 do
    do
        local j = i                       -- 每轮一个独立的局部变量 j
        funcs2[i] = function() return j end
    end
end
print("修复后（各自返回）：", funcs2[1](), funcs2[2](), funcs2[3]())   -- 1 2 3

-- 小结：
--   闭包 = 函数 + 捕获的外层局部变量；
--   用途：计数器、私有数据封装、缓存/记忆化、回调状态保持；
--   陷阱：循环中创建闭包要为每轮复制变量。
print("第 08 课完成：闭包是 Lua 函数式风格的核心，务必多练！")
