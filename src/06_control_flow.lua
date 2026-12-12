--[[
================================================================================
 第 06 课：控制流 —— 让程序学会"做选择、做重复"
================================================================================
 【本课目标】
   1. 掌握 if / elseif / else 条件分支。
   2. 掌握 while、repeat-until、数值型 for、泛型 for 四种循环。
   3. 学会 break 跳出循环与嵌套循环的用法。
================================================================================ ]]

--================ 1. 条件分支 if ================

local score = 85

if score >= 90 then
    print("优秀")
elseif score >= 80 then
    print("良好")          -- 命中这一支
elseif score >= 60 then
    print("及格")
else
    print("不及格")        -- 以上都不满足时走 else
end

-- 条件表达式的结果判定：只有 false 和 nil 为假
local flag = nil
if flag then
    print("flag 为真")
else
    print("flag 为假（nil 是假）")
end

--================ 2. while 循环 ================

-- 先判断条件，条件为假时一次都不执行
local n = 5
local total = 0
while n > 0 do
    total = total + n
    n = n - 1
end
print("1+2+3+4+5 =", total)    -- 15

--================ 3. repeat-until 循环 ================

-- 先执行一次循环体，再判断条件；条件为真时结束
-- 因此循环体至少执行一次（与 while 的最大区别）
local i = 0
repeat
    i = i + 1
    print("至少执行一次，i =", i)
until i >= 3                 -- i 到 3 时结束

--================ 4. 数值型 for ================

-- 语法：for 变量 = 初值, 终值[, 步长] do ... end
-- 步长默认为 1，适合遍历明确的数值区间
for step = 1, 5 do
    print("第", step, "步")
end

-- 指定步长：从 10 倒着数到 2，步长 -2
for v = 10, 2, -2 do
    print("v =", v)          -- 10 8 6 4 2
end

-- 注意：初值、终值、步长都会先计算一次，循环变量是局部的，循环结束后失效

--================ 5. 泛型 for（配合迭代器，第 12 课细讲） ================

-- 这里先展示最常用的两种遍历表的方式：
local fruits = { "苹果", "香蕉", "橘子" }

-- ipairs：按正整数下标遍历（数组部分），适合遍历列表
for index, value in ipairs(fruits) do
    print("序号", index, "：", value)
end

-- pairs：遍历表的所有键（数组 + 字典），顺序不固定
local info = { name = "Lua", year = 1993, stars = 1 }
for key, value in pairs(info) do
    print(key, "=", value)
end

--================ 6. break 与嵌套循环 ================

-- break 立即结束当前循环，且只能结束一层
local found = false
for i = 1, 10 do
    for j = 1, 10 do
        if i * j == 24 then
            print("找到：", i, "x", j, "= 24")
            found = true
            break            -- 跳出内层循环
        end
    end
    if found then
        break                -- 再跳出外层循环
    end
end

-- 小技巧：用 goto 实现"一次跳出多层循环"（Lua 5.2+ 提供）
local matrix = { { 1, 2 }, { 3, 4 } }
for row = 1, #matrix do
    for col = 1, #matrix[row] do
        if matrix[row][col] == 4 then
            print("在", row, "行", col, "列找到 4")
            goto outer       -- 跳到外层循环后的标签位置
        end
    end
end
::outer::                   -- 标签定义，goto 的跳转目标
print("goto 跳层完成")

-- 小结：
--   if/elseif/else 选择；while 先判后做；repeat-until 先做后判
--   数值 for 走区间；ipairs/pairs 走表；break 跳一层，goto 可跳多层。
print("第 06 课完成：程序已经可以自主做选择、做重复了！")
