-- benchmark.lua
-- 性能实测：用数据直观展示 Lua 语言层优化的效果
--
-- 所有测量使用 os.clock() 计时，并通过多次循环取均值，减少误差。
-- 每个对比都给出「优化前 / 优化后」的耗时，让优化效果一目了然。

local M = {}

--- 计时辅助：执行 fn 若干轮，返回平均每轮耗时（秒）。
-- @param rounds 重复轮数
function M.measure(rounds, fn)
    local t0 = os.clock()
    for _ = 1, rounds do
        fn()
    end
    local elapsed = os.clock() - t0
    return elapsed / rounds
end

--================ 1. 全局访问 vs 局部缓存 ================

function M.benchGlobalVsLocal(rounds, n)
    _G.global = 0
    -- 反例：循环内反复访问全局变量（每次都走环境表 __index 查找，较慢）
    local t_global = M.measure(rounds, function()
        for i = 1, n do
            _G.global = _G.global + 1
        end
    end)

    _G.global = 0
    local local_v = 0
    -- 正例：把要频繁使用的变量提到局部，访问走寄存器，快得多
    local t_local = M.measure(rounds, function()
        local acc = local_v          -- 局部变量
        for i = 1, n do
            acc = acc + 1
        end
        local_v = acc
    end)

    return { global = t_global, ["local"] = t_local }
end

--================ 2. 字符串 .. 拼接 vs table.concat ================

function M.benchConcat(rounds, n)
    -- 反例：循环内用 .. 反复拼接，每次产生新字符串，O(n²)
    local t_bad = M.measure(rounds, function()
        local s = ""
        for i = 1, n do
            s = s .. tostring(i) .. ","
        end
    end)

    -- 正例：先用表收集片段，最后一次 table.concat，O(n)
    local t_good = M.measure(rounds, function()
        local parts = {}
        for i = 1, n do
            parts[i] = tostring(i) .. ","
        end
        table.concat(parts)
    end)

    return { bad = t_bad, good = t_good }
end

--================ 3. 线性查找 vs 字典 O(1) 查找 ================

function M.benchLookup(rounds, n)
    -- 构造一个字典和一份线性列表
    local dict = {}
    local list = {}
    for i = 1, n do
        dict[i] = i
        list[i] = i
    end
    local target = n            -- 故意查最后一个，让线性查找跑满

    -- 反例：线性遍历
    local t_linear = M.measure(rounds, function()
        for i = 1, n do
            if list[i] == target then
                break
            end
        end
    end)

    -- 正例：字典直接索引，O(1)
    local t_dict = M.measure(rounds, function()
        local v = dict[target]
        return v
    end)

    return { linear = t_linear, dict = t_dict }
end

--================ 4. 对象池复用 vs 反复新建 ================

function M.benchPool(rounds, n)
    -- 反例：每次循环都新建对象并做完整初始化，触发频繁 GC
    local t_new = M.measure(rounds, function()
        for _ = 1, n do
            local obj = { hp = 0, x = 0, y = 0, vx = 0, vy = 0, id = 0, alive = false, data = {} }
            obj.hp = 100
            obj.x = math.random(1000)
            obj.y = math.random(1000)
            obj.vx = 0
            obj.vy = 0
            obj.id = 1
            obj.alive = true
        end
    end)

    -- 正例：用对象池预分配复用，只重置状态，不再重复分配
    local pool = require "pool"
    local p = pool.new(function()
        return { hp = 0, x = 0, y = 0, vx = 0, vy = 0, id = 0, alive = false, data = {} }
    end, n)
    local t_pool = M.measure(rounds, function()
        for _ = 1, n do
            local obj = p:acquire()
            obj.hp = 100
            obj.x = math.random(1000)
            obj.y = math.random(1000)
            obj.vx = 0
            obj.vy = 0
            obj.id = 1
            obj.alive = true
            p:release(obj)
        end
    end)

    return { new = t_new, pool = t_pool }
end

--================ 5. __index 表查找 vs __index 函数查找 ================

function M.benchIndex(rounds, n)
    -- 表做 __index：实例方法查找直接命中元表字段
    local t_table = M.measure(rounds, function()
        local mt = {
            hit = function() return 1 end,
        }
        local obj = setmetatable({}, { __index = mt })
        for _ = 1, n do
            obj.hit()
        end
    end)

    -- 函数做 __index：每次访问都要调用一次函数再查找，更慢
    local t_func = M.measure(rounds, function()
        local methods = {
            hit = function() return 1 end,
        }
        local obj = setmetatable({}, {
            __index = function(_, k)
                return methods[k]
            end
        })
        for _ = 1, n do
            obj.hit()
        end
    end)

    return { table = t_table, func = t_func }
end

return M
