--[[
================================================================================
 第 15 课：协程 —— 可中断、可恢复的轻量执行流
================================================================================
 【本课目标】
   1. 理解协程与线程的区别：协作式调度，非抢占。
   2. 掌握 coroutine.create / resume / yield 三件套。
   3. 学会用协程实现生产者-消费者模型。
================================================================================ ]]

--================ 1. 创建与运行协程 ================

-- coroutine.create(函数) 创建一个协程，返回协程对象
-- 协程在创建后不会立即执行，需要 resume 启动
local co = coroutine.create(function(a, b)
    print("协程开始执行，参数 a =", a, ", b =", b)
    coroutine.yield("中间暂停，稍后继续")   -- yield 暂停，把值传回给 resume
    print("协程恢复执行了")
    return "协程结束"                       -- 协程函数返回即协程结束
end)

-- resume 启动/恢复协程，并把参数传给 yield 的位置（首次调用传函数参数）
local ok1, first_result = coroutine.resume(co, 10, 20)
print("第一次 resume：ok =", ok1, ", yield 传出的值 =", first_result)

-- 再次 resume 恢复执行，yield 的返回值（这里没有传，是 nil）作为 yield 的返回
local ok2, second_result = coroutine.resume(co)
print("第二次 resume：ok =", ok2, ", 协程返回值 =", second_result)

-- 第三次 resume：协程已经结束，返回 false + 错误信息
local ok3, err = coroutine.resume(co)
print("协程结束后再 resume：ok =", ok3, ", 信息 =", err)

--================ 2. resume 与 yield 的参数传递 ================

local co2 = coroutine.create(function(...)
    local step1 = coroutine.yield("阶段1完成")
    print("阶段2收到 resume 传来的值：", step1)
    local step2 = coroutine.yield("阶段2完成")
    print("阶段3收到 resume 传来的值：", step2)
    return "全部完成"
end)

local ok, v = coroutine.resume(co2, "初始")   -- 首次参数传给函数
print("收到：", v)
ok, v = coroutine.resume(co2, "来自阶段1的回复")
print("收到：", v)
ok, v = coroutine.resume(co2, "来自阶段2的回复")
print("收到：", v)

--================ 3. 生产者-消费者模型 ================

-- 经典场景：一个协程生产数据，另一个协程消费数据，
-- 通过 yield/resume 交替执行，无需轮询，天然同步。

local channel = coroutine.create(function()
    -- 生产者：逐个产出数字，每次产出后暂停，等消费者处理完再继续
    for i = 1, 5 do
        coroutine.yield(i)
    end
end)

-- 消费者：resume 一次，生产方执行到 yield 交出一个值；再 resume 继续
print("消费者开始拉取数据：")
while coroutine.status(channel) ~= "dead" do
    local ok, value = coroutine.resume(channel)
    if ok then
        -- 关键细节：resume 后协程可能恰好运行到结尾（返回 nil 且状态变为 dead），
        -- 此时 value 为 nil，不能再参与运算，应结束循环
        if coroutine.status(channel) == "dead" then
            break
        end
        print("消费到数据：", value, "（平方 =", value * value, "）")
    else
        print("生产协程出错：", value)
        break
    end
end
print("生产方状态：", coroutine.status(channel))   -- dead（已结束）

--================ 4. 用协程实现"任务分帧"（每帧执行一步） ================

-- 在游戏/UI 等需要"分步执行、不阻塞主循环"的场景，协程非常合适
local task = coroutine.create(function()
    for step = 1, 3 do
        print("任务第", step, "步开始")
        coroutine.yield()       -- 让出执行权，等待下一帧再继续
        print("任务第", step, "步结束")
    end
    print("任务全部完成")
end)

-- 模拟主循环：帧 1 启动任务，每帧 resume 一次让它执行一步
coroutine.resume(task)   -- 帧1：执行到第一次 yield
coroutine.resume(task)   -- 帧2：恢复，执行第1步收尾，再 yield
coroutine.resume(task)   -- 帧3：第2步收尾，yield
coroutine.resume(task)   -- 帧4：第3步收尾，任务结束
print("任务最终状态：", coroutine.status(task))

--================ 5. 协程 vs 线程（重要概念辨析） ================

-- 协程：协作式调度，只有 resume 主动恢复才运行，切换开销极小；
--       适合 IO 等待、分步任务、流式处理。
-- 线程：操作系统抢占式调度，真正并行，适合 CPU 密集任务；
--       Lua 标准库不提供多线程，协程是 Lua 内实现"并发感"的官方手段。

-- 注意：协程不会"自动"并发，多个协程需要你手动安排 resume 的时机，
--       真正的并行需要宿主程序（如 C 侧）配合。

-- 小结：
--   coroutine.create 创建；resume 启动/恢复；yield 暂停并传值；
--   status 查看状态（running/suspended/dead）；
--   经典模式：生产者-消费者、任务分帧。
print("第 15 课完成：协程让「可暂停的执行流」成为可能！")
