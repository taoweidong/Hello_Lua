--[[
================================================================================
 第 09 课：表（table）—— Lua 唯一的数据结构
================================================================================
 【本课目标】
   1. 掌握表的两种身份：数组（列表）与字典（映射）。
   2. 学会表的创建、读写、增删与遍历。
   3. 熟练使用 table 标准库的常用函数。

 【要点提示】
   Lua 没有专门的数组、字典、对象、集合，全部由 table 承担。
   表是"引用类型"：把表赋给另一个变量，两边指向同一张表。
================================================================================ ]]

--================ 1. 创建表 ================

-- 空表
local t1 = {}

-- 数组风格：下标从 1 开始（约定俗成，Lua 数组默认 1 起）
local arr = { "苹果", "香蕉", "橘子" }
print(arr[1], arr[2], arr[3])      -- 苹果 香蕉 橘子

-- 字典风格：键值对
local dict = { name = "Lua", year = 1993, kind = "language" }
print(dict["name"])                 -- Lua

-- 混合风格：数组部分 + 字典部分
local person = {
    "张三",                          -- 位置 1，等价于 person[1]
    name = "张三",                    -- 字典字段
    age = 18,
    height = 1.75,
}
print(person[1], person.name, person.age)

--================ 2. 表的读写与增删 ================

-- 读：不存在的键返回 nil（不会报错，这是 nil 的"不存在"语义）
print("不存在的键：", dict["not_exist"])      -- nil

-- 写 / 增：直接对键赋值
dict["version"] = "5.4"            -- 新增或修改
print(dict["version"])

-- 删除：赋值为 nil 即"删除"该键值
dict["kind"] = nil
print("删除后 kind 为：", dict["kind"])      -- nil

-- 注意：表是引用类型，多个变量共享同一张表
local t2 = dict
t2["version"] = "5.5"
print("t2 修改后，dict 同步变化：", dict["version"])   -- 5.5

--================ 3. 遍历表 ================

-- ipairs：只遍历"数组部分"（1, 2, 3 ... 连续整数键），顺序固定
for i, v in ipairs({ "a", "b", "c" }) do
    print("ipairs:", i, v)
end

-- pairs：遍历表的所有键，包括字典部分；顺序不固定，不要依赖顺序
for k, v in pairs(person) do
    print("pairs:", k, v)
end

-- 实用技巧：先拷贝数组，再排序遍历
local nums = { 5, 2, 8, 1, 9 }
table.sort(nums)                   -- 默认升序排序
for i, v in ipairs(nums) do
    print("排序后：", i, v)
end

--================ 4. table 标准库常用函数 ================

-- 数组相关
local list = { 10, 20, 30 }
table.insert(list, 40)            -- 末尾插入
table.insert(list, 1, 5)          -- 在位置 1 插入 5
print("插入后：", table.concat(list, ", "))     -- 5, 10, 20, 30, 40

table.remove(list)                -- 删除末尾元素
table.remove(list, 1)             -- 删除位置 1 的元素
print("删除后：", table.concat(list, ", "))     -- 10, 20, 30

-- 拼接：把数组元素连成字符串
local words = { "Lua", "is", "fun" }
print(table.concat(words, " "))    -- Lua is fun

-- 查找：手写一个在数组中查找元素的函数，返回下标，找不到返回 nil
-- （注意：Lua 标准库没有 table.search，此类需求请自行遍历实现）
local function array_search(arr, value)
    for i, v in ipairs(arr) do
        if v == value then
            return i
        end
    end
    return nil
end
print("在列表中查 20 的位置：", array_search(list, 20))     -- 2
print("查 99 的位置：", array_search(list, 99))             -- nil

-- 其他常用：table.concat / table.sort / table.remove / table.insert /
--          table.pack / table.unpack（打包/解包多值，见第 07 课）

--================ 5. 二维表：表的数组里再放表 ================

-- 用表模拟"矩阵"
local matrix = {
    { 1, 2, 3 },
    { 4, 5, 6 },
    { 7, 8, 9 },
}

-- 按行按列访问
for row = 1, #matrix do
    local line = {}
    for col = 1, #matrix[row] do
        table.insert(line, matrix[row][col])
    end
    print("第", row, "行：", table.concat(line, ", "))
end

--================ 6. 用表做简单统计（综合小练习） ================

local scores = { 88, 72, 95, 60, 88, 95, 72 }
local stat = {}                    -- 统计每个分数出现的次数
for _, s in ipairs(scores) do
    stat[s] = (stat[s] or 0) + 1   -- 经典写法：不存在则为 0，再 +1
end
for score, count in pairs(stat) do
    print("分数", score, "出现", count, "次")
end

-- 小结：
--   {} 建表；arr[i] 数组用法（下标从 1 起）；dict[key] 字典用法
--   ipairs 遍历数组部分；pairs 遍历全部；table 库提供增删排序拼接。
print("第 09 课完成：表是 Lua 的基石，后续面向对象全靠它！")
