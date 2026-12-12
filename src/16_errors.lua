--[[
================================================================================
 第 16 课：错误处理 —— pcall、xpcall 与 assert
================================================================================
 【本课目标】
   1. 理解 Lua 的错误传播机制：错误会沿调用栈上抛。
   2. 掌握 pcall / xpcall 捕获错误，避免程序崩溃。
   3. 掌握 assert 做参数校验，学会自定义错误信息。
================================================================================ ]]

--================ 1. 错误与 error ================

-- error("消息") 主动抛出错误，错误会沿调用栈向上传播，
-- 直到被 pcall/xpcall 捕获，或到达最外层导致程序终止。
local function divide(a, b)
    if b == 0 then
        error("除数不能为 0")    -- 主动抛出错误
    end
    return a / b
end

-- 不捕获时：直接运行会崩溃并打印错误
-- print(divide(1, 0))   -- 若取消注释，程序在此终止

--================ 2. pcall：保护调用 ================

-- pcall(func, ...) 以"保护模式"执行函数：
--   成功：返回 true + 函数返回值
--   失败：返回 false + 错误信息
local ok, result = pcall(divide, 10, 2)
print("pcall 成功：", ok, ", 结果 =", result)

local ok2, err2 = pcall(divide, 10, 0)
print("pcall 捕获错误：", ok2, ", 错误信息 =", err2)   -- false 除数不能为 0

-- pcall 常用于：
--   1) 不确定是否会出错的代码（如网络、文件操作）；
--   2) 顶层入口兜底，保证程序给用户一个友好提示而不是崩溃。

--================ 3. xpcall：带堆栈跟踪的保护调用 ================

-- xpcall(func, handler, ...)：出错时先调用 handler(err) 处理，
-- 通常用 handler 加上 debug.traceback 打印完整调用栈，方便定位问题
local function risky_task(x)
    local list = {}
    local y = list[x]        -- 故意访问不存在的键并做运算，触发错误
    return y * 2
end

local ok3, err3 = xpcall(risky_task, debug.traceback, 5)
print("xpcall 捕获错误：", ok3)
local first_line_end = string.find(err3, "\n", 1, true)
print("附带调用栈的错误信息（首行）：")
print(first_line_end and string.sub(err3, 1, first_line_end - 1) or err3)

-- 实战写法：顶层入口统一兜底
local function main()
    -- 模拟主流程中的某个易错步骤
    local file = io.open("可能不存在的文件.txt", "r")
    file:close()
end

local ok4, err4 = xpcall(main, debug.traceback)
if not ok4 then
    print("程序出现未预期的错误，已记录调用栈：")
    print(err4)
end

--================ 4. assert：断言式校验 ================

-- assert(value[, message])：value 为假（false/nil）时抛错；
-- 第二个参数是自定义错误信息，也可以返回多个值
local function set_age(age)
    assert(type(age) == "number", "年龄必须是数字，收到：" .. tostring(age))
    assert(age >= 0 and age <= 150, "年龄必须在 0~150 之间")
    return age
end

print(set_age(20))                       -- 正常通过，返回 20
local ok5, err5 = pcall(set_age, "abc")
print("校验失败：", ok5, ", 错误 =", err5)

-- assert 的第二个参数可以是多值，配合 pcall 能返回更丰富信息
local function safe_div(a, b)
    local ok, err = pcall(function()
        assert(b ~= 0, "除数必须非 0", b)   -- 多返回值：错误信息 + 实际除数
    end)
    if not ok then
        return nil, err
    end
    return a / b
end
local result2, reason = safe_div(10, 0)
print("safe_div 失败时返回：", tostring(result2), "原因：", reason)

--================ 5. 错误处理的工程惯例 ================

-- 1) 尽量在"最外层"用 pcall/xpcall 兜底，内部函数直接 error 上抛；
-- 2) error 信息要具体：说明"哪里、什么条件、什么值"触发了错误；
-- 3) 关键操作（文件、网络、外部输入）先校验再执行，校验用 assert 或条件+error；
-- 4) 不要滥用 pcall 包住所有代码——它会掩盖本该暴露的编程错误。

-- 小结：
--   error 抛错；pcall 捕获；xpcall 附带堆栈跟踪；assert 做断言校验。
print("第 16 课完成：让程序「出错也不慌」，优雅地处理异常！")
