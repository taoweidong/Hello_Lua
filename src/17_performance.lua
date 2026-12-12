--[[
================================================================================
 第 17 课：性能优化要点 —— 写出高效的 Lua
================================================================================
 【本课目标】
   1. 掌握最常见的几条性能准则及其原理。
   2. 学会用 os.clock 做简单的耗时测量。
   3. 识别"看起来优雅但很慢"的常见写法并替换。
================================================================================ ]]

--================ 0. 测量工具：os.clock ================

-- os.clock() 返回程序当前占用的 CPU 时间（秒），适合做前后对比
local function bench(label, func)
    local start_cpu = os.clock()
    local result = func()
    local cost = os.clock() - start_cpu
    print(string.format("%s 耗时：%.4f 秒", label, cost))
    return result
end

--================ 1. 局部变量优先 ================

-- Lua 中局部变量通过寄存器访问，全局变量需要查环境表，
-- 大量循环中全局访问明显更慢。

local function sum_with_global()
    total_g = 0                       -- 故意用全局变量（反面教材）
    for i = 1, 1000000 do
        total_g = total_g + i
    end
    return total_g
end

local function sum_with_local()
    local total = 0
    for i = 1, 1000000 do
        total = total + i
    end
    return total
end

bench("全局变量累加 100 万次", sum_with_global)
bench("局部变量累加 100 万次", sum_with_local)

-- 推论：循环内部的临时变量也尽量在循环外 local 声明一次
-- （循环内 local 会随每轮重复创建，反而更慢）

--================ 2. 字符串拼接：避免循环里用 .. ================

-- 字符串不可变，循环里 s = s .. b 每次都会创建新字符串，O(n^2) 复杂度。
-- 正确做法：先收集到表里，最后用 table.concat 一次成型，O(n)。

local N = 200000
local BAD_N = 20000   -- 反面教材规模单独调小：它 O(n^2)，太大会拖垮演示

local function concat_in_loop()
    local s = ""
    for i = 1, BAD_N do
        s = s .. tostring(i)          -- 反面教材：每次都复制整个字符串
    end
    return s
end

local function concat_with_table()
    -- 用 {nil, nil, ...} 直接构造带预分配槽位的表，减少扩容重哈希
    local parts = {}
    for i = 1, N do
        parts[i] = nil          -- 先占位，相当于预分配
    end
    for i = 1, N do
        parts[i] = tostring(i)
    end
    return table.concat(parts)         -- 一次性拼接
end

bench("循环内 .. 拼接 " .. BAD_N .. " 次", concat_in_loop)
bench("table.concat 拼接 " .. N .. " 次", concat_with_table)

--================ 3. 表的预分配与避免频繁增删 ================

-- 已知规模时先占位再赋值（等价于预分配），避免表扩容带来的重哈希
local items = {}
for i = 1, 10000 do
    items[i] = nil              -- 先占位预分配
end
for i = 1, 10000 do
    items[i] = i * 2
end

-- 频繁在头部插入（table.insert(表, 1, 值)）是 O(n) 的，
-- 若顺序不重要，可先追加再反转，或换用双端结构思路（Lua 无内置双端队列）。

--================ 4. 避免在循环中做重复的调用 ================

-- 循环条件里反复调用的函数，提到循环外缓存（如 #表、字符串方法）
local data = {}
for i = 1, 100000 do
    data[i] = i
end

local function search_target(list, target)
    local target_str = tostring(target)   -- 提到循环外，避免每轮重复转换
    for i = 1, #list do
        if tostring(list[i]) == target_str then
            return i
        end
    end
    return nil
end

local found = bench("查找目标元素", function()
    return search_target(data, 50000)
end)
print("找到位置：", found)

--================ 5. 浅拷贝 vs 深拷贝的取舍 ================

-- 只读场景用浅拷贝即可；需要隔离修改时才用深拷贝（递归代价高）
local function shallow_copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = v
    end
    return c
end

--================ 6. 性能优化速查清单 ================

-- 1) 循环、热路径上的变量全部用 local；
-- 2) 大批量字符串拼接用 table.concat；
-- 3) 大批量建表时先占位预分配（如 for i=1,n do t[i]=nil end）；
-- 4) 表的键尽量用数字/短字符串，避免超长字符串键；
-- 5) 避免在循环中反复做相同调用（提取到循环外）；
-- 6) 先保证正确，再测量优化——不要凭感觉，用 os.clock 对比验证。

-- 小结：
--   局部变量 > 全局变量；table.concat > 循环 ..；
--   先占位预分配；用 os.clock 做数据驱动的优化。
print("第 17 课完成：性能优化的核心是「用数据说话」，而不是猜测！")
