--[[
================================================================================
 第 12 课：迭代器与泛型 for —— 优雅地遍历一切
================================================================================
 【本课目标】
   1. 理解泛型 for 的工作原理：迭代器工厂 + 状态 + 控制变量。
   2. 掌握 ipairs、pairs 的使用场景与区别。
   3. 学会自定义迭代器（状态机写法），实现强大的遍历逻辑。
================================================================================ ]]

--================ 1. 泛型 for 的工作原理 ================

-- 泛型 for 的标准形式：
--   for 变量1, 变量2, ... in 迭代器工厂() do ... end
--
-- Lua 内部等价于（模拟实现）：
--   local iter, state, control = 迭代器工厂()
--   while true do
--       local 变量1, 变量2, ... = iter(state, control)
--       if 变量1 == nil then break end   -- 迭代器返回 nil 表示结束
--       control = 变量1                    -- 把第一个返回值作为下次的控制变量
--       ...循环体...
--   end

--================ 2. 内置迭代器 ================

-- ipairs：遍历数组部分，返回 下标, 值；从 1 开始连续，遇到 nil 就停止
local arr = { "a", "b", "c" }
for i, v in ipairs(arr) do
    print("ipairs:", i, v)
end

-- pairs：遍历全部键值（数组 + 字典），顺序不定
local mix = { "数组项", name = "字典项", age = 30 }
for k, v in pairs(mix) do
    print("pairs:", tostring(k), v)
end

--================ 3. 自定义迭代器：数值范围 ================

-- 实现一个 range 迭代器：for n in range(1, 5) do ... end
local function range(from, to, step)
    step = step or 1
    -- 关键原理：泛型 for 中，工厂返回的"状态"是固定不变的，
    -- 逐次推进靠的是"控制变量"（迭代器每次返回的第一个值，会成为下一轮的控制变量）。
    -- 最简单的正确写法：用闭包变量持有当前值，每次推进后返回。
    local current = from - step
    return function()
        current = current + step
        if step > 0 and current > to then return nil end   -- 正向：超过终值结束
        if step < 0 and current < to then return nil end   -- 反向：低于终值结束
        return current, current   -- 第一个返回值 = 本次输出值 = 下轮控制变量
    end
end

for n in range(1, 5) do
    print("自定义 range：", n)
end

for n in range(10, 2, -2) do
    print("自定义递减 range：", n)      -- 10 8 6 4 2
end

--================ 4. 自定义迭代器：遍历文件行 ================

-- 模拟"逐行读取"：把字符串按行迭代（真实场景中是文件流）
local function lines(text)
    local pos = 1
    return function()
        -- 找到下一行的结束位置
        local start, finish = string.find(text, "\n", pos)
        if not start then
            -- 没有更多换行：返回剩余内容（若为空则返回 nil 结束）
            if pos <= #text then
                local last = string.sub(text, pos)
                pos = #text + 1
                return last
            end
            return nil               -- 迭代结束
        end
        local line = string.sub(text, pos, start - 1)
        pos = finish + 1
        return line
    end
end

local text = "第一行\n第二行\n第三行"
for line in lines(text) do
    print("逐行读取：", line)
end

--================ 5. 自定义迭代器：带状态的遍历（过滤+计数） ================

-- 实现一个过滤迭代器：只输出满足条件的元素，并附带序号
local function filtered(list, predicate)
    local index = 0
    return function()
        index = index + 1
        while index <= #list do
            local value = list[index]
            if predicate(value) then
                return value, index      -- 返回值和序号
            end
            index = index + 1
        end
        return nil                       -- 没有更多满足条件的元素
    end
end

local numbers = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }
for value, idx in filtered(numbers, function(n) return n % 2 == 0 end) do
    print("偶数：", value, "（原数组下标", idx, "）")
end

--================ 6. 迭代器与闭包的结合 ================

-- 用闭包实现"一次性遍历器"：每次调用返回下一个元素，适合流式消费
local function iterator_over(list)
    local i = 0
    local n = #list
    return function()
        i = i + 1
        if i <= n then
            return list[i]
        end
        return nil
    end
end

local next_item = iterator_over({ "一", "二", "三" })
print("手动控制迭代：", next_item(), next_item(), next_item(), next_item())
-- 注意：最后一个 next_item() 返回 nil，表示遍历结束

-- 小结：
--   泛型 for = 迭代器工厂 + 状态 + 控制变量；
--   ipairs 走数组、pairs 走全部；
--   自定义迭代器 = 返回一个函数，用返回 nil 表示结束。
print("第 12 课完成：掌握迭代器，遍历数据时拥有完全的掌控力！")
