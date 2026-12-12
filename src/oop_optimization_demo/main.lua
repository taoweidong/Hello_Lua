-- main.lua
-- 面向对象 + 语言优化 综合演示项目入口
--
-- 运行方式（在项目根目录或本目录均可）：
--     lua src/oop_optimization_demo/main.lua
--
-- 本入口会自动把当前模块目录加入 package.path，
-- 因此不依赖外部路径配置即可独立运行。

-- 确保能 require 到同目录下的模块
local here = arg and arg[0] and arg[0]:match("^(.*[/\\])")
if here then
    package.path = here .. "?.lua;" .. here .. "?/init.lua;" .. package.path
end

--================ 编码自适配：解决 Windows 控制台中文乱码 ================
-- 根因：Windows 控制台默认代码页 936(GBK)，源码与 print 输出都是 UTF-8
--       字节，按 GBK 解码就会乱码。检测到 Windows 时自动切换 UTF-8 代码页。
if os.getenv("OS") then
    os.execute("chcp 65001 >nul")
end

local class       = require "class"
local observer    = require "observer"
local pool        = require "pool"
local cache       = require "cache"
local patterns    = require "patterns"
local gameObject  = require "game_object"
local benchmark   = require "benchmark"

local function title(title_text)
    print("\n" .. string.rep("=", 64))
    print("  " .. title_text)
    print(string.rep("=", 64))
end

--================ 1. 面向对象体系：继承与多态 ================

title("1. 面向对象体系：封装 / 继承 / 多态")

local GameObject = gameObject.GameObject
local Movable    = gameObject.Movable
local Enemy      = gameObject.Enemy
local Item       = gameObject.Item

-- 三个不同类型，都通过基类接口调用，体现多态
local objs = {
    Movable.new(1, 0, 0, 2),
    Enemy.new(2, 3, 4, 3, 80),
    Item.new(3, 5, 6, "health"),
}

for _, obj in ipairs(objs) do
    obj:move(1, 1)
    print(obj:describe())
end

-- 多态验证：同样调用 move，Movable 按速度缩放，Enemy/Item 继承各自行为
print("类型判断 instanceof：")
print("  objs[1] 是 Movable ?", Movable.instanceof(objs[1], Movable))
print("  objs[2] 是 Enemy   ?", Enemy.instanceof(objs[2], Enemy))
print("  objs[2] 也是 Movable（继承）?", Movable.instanceof(objs[2], Movable))
print("  objs[3] 是 Enemy   ?", Enemy.instanceof(objs[3], Enemy))

-- 敌人受伤
local hp = objs[2]:takeDamage(30)
print("  敌人受伤后剩余 HP：", hp)

--================ 2. 模式：闭包私有字段 + 单例 ================

title("2. 设计模式：闭包私有字段 + 单例")

local counter = patterns.newCounter(10)
print("初始值：", counter:get())
local ok, val = counter:sub(30)          -- 减爆，应被拒绝
print("减 30 结果：", ok, val, "（被拒绝，保持原值）")
ok, val = counter:add(5)
print("加 5 结果：", ok, val)
print("外部直接访问内部值（应为 nil，证明封装）：", counter.value)

-- 单例：多次调用返回同一实例
local getApp = patterns.singleton(function()
    return { name = "App", version = "1.0" }
end)
local a1, a2 = getApp(), getApp()
print("单例两次获取是否同一实例：", a1 == a2)

--================ 3. 观察者：弱表防内存泄漏 ================

title("3. 观察者系统：弱表自动防内存泄漏")

local bus = observer.new()

-- 模拟一个监听者对象
local function makeListener(tag)
    return { tag = tag, alive = true }
end

local listener = makeListener("player")
bus:on("damage", listener, function(event, amount)
    print("  监听者[" .. listener.tag .. "] 收到事件 " .. event .. "，值=" .. amount)
end)

print("订阅后监听者数量：", bus:count("damage"))
bus:emit("damage", 15)

-- 监听者被外部置空，模拟对象销毁；弱表条目应自动失效
listener = nil
collectgarbage("collect")
print("监听者置空并 GC 后，监听者数量：", bus:count("damage"), "（弱表自动清理，无泄漏）")

--================ 4. LRU 缓存 ================

title("4. LRU 缓存：字典 O(1) 查找 + 淘汰最久未用")

local lr = cache.new(3)
lr:set("key1", 10)
lr:set("key2", 20)
lr:set("key3", 30)
print("写入 3 条（容量 3），当前条目数：", lr:count())
-- 访问 key1，使其变为「最近使用」；此时 key2 变为「最久未用」
lr:get("key1")
-- 写入第 4 条触发淘汰：最久未用的 key2 被淘汰
lr:set("key4", 40)
print("写入第 4 条触发淘汰，当前条目数：", lr:count())
print("淘汰后访问 key2：", lr:get("key2"), "（已被淘汰，返回 nil）")
print("淘汰后访问 key1：", lr:get("key1"), "（仍在缓存中，且被访问后变为最近使用）")
print("淘汰后访问 key3：", lr:get("key3"), "（仍在缓存中）")

--================ 5. 对象池：预分配复用 ================

title("5. 对象池：预分配复用，降低 GC 压力")

local enemyPool = pool.new(function()
    return { hp = 100, x = 0, y = 0, name = "enemy" }
end, 3)

for _ = 1, 10 do
    local e = enemyPool:acquire()
    e.x = e.x + 1
    print("  借出敌人，累计创建 " .. enemyPool._created .. " 个，空闲 " .. #enemyPool._pool)
    enemyPool:release(e)
end
local s = enemyPool:stats()
print("最终统计：累计创建 " .. s.created .. "，在借 " .. s.borrowed .. "，空闲 " .. s.free)

--================ 6. 性能实测：优化前后对比 ================

title("6. 性能实测：用数据说话（Lua 5.4）")

local rounds, n = 30, 20000
local function pct(a, b)
    -- 返回优化后相对优化前的耗时占比，数值越小说明优化幅度越大
    if a <= 0 then return "N/A" end
    return string.format("%.1f%%", b / a * 100)
end

local r1 = benchmark.benchGlobalVsLocal(rounds, n)
print(string.format("全局访问 vs 局部缓存 (%d 次循环)：", n))
print(string.format("  优化前(全局)：%.4f 秒 | 优化后(局部)：%.4f 秒（占 %s）",
    r1.global, r1["local"], pct(r1.global, r1["local"])))

local r2 = benchmark.benchConcat(rounds, n)
print(string.format("字符串拼接 (%d 个片段)：", n))
print(string.format("  优化前(..)：%.4f 秒 | 优化后(concat)：%.4f 秒（占 %s）",
    r2.bad, r2.good, pct(r2.bad, r2.good)))

local r3 = benchmark.benchLookup(rounds, n)
print(string.format("查找 (%d 个元素)：", n))
print(string.format("  优化前(线性)：%.4f 秒 | 优化后(字典)：%.4f 秒（占 %s）",
    r3.linear, r3.dict, pct(r3.linear, r3.dict)))

local r4 = benchmark.benchPool(rounds, n)
print(string.format("对象创建 (%d 次)：", n))
print(string.format("  优化前(new)：%.4f 秒 | 优化后(池)：%.4f 秒（占 %s）",
    r4.new, r4.pool, pct(r4.new, r4.pool)))

local r5 = benchmark.benchIndex(rounds, n)
print(string.format("__index 元方法 (%d 次调用)：", n))
print(string.format("  优化前(函数)：%.4f 秒 | 优化后(表)：%.4f 秒（占 %s）",
    r5.func, r5.table, pct(r5.func, r5.table)))

print("\n面向对象 + 语言优化 演示完成。")
