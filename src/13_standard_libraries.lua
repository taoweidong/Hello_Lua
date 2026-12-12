--[[
================================================================================
 第 13 课：标准库速览 —— math / table / os / string 全家桶
================================================================================
 【本课目标】
   系统过一遍 Lua 四大标准库的常用函数，做到"需要时知道去哪找"。
================================================================================ ]]

--================ 1. math 数学库 ================

-- 基础运算
print("math.abs(-5) =", math.abs(-5))        -- 5   绝对值
print("math.max(3, 9, 5) =", math.max(3, 9, 5))   -- 9   最大值（可多参）
print("math.min(3, 9, 5) =", math.min(3, 9, 5))   -- 3   最小值
print("math.floor(3.7) =", math.floor(3.7))   -- 3   向下取整
print("math.ceil(3.2) =", math.ceil(3.2))     -- 4   向上取整

-- 取整方式对比
print("floor/ceil/round 对比：")
print("  floor(3.5) =", math.floor(3.5), " ceil(3.5) =", math.ceil(3.5))
-- Lua 5.4 标准库没有 math.round，这里手写一个四舍五入函数
local function my_round(x)
    return math.floor(x + 0.5)
end
print("  手写 round(3.5) =", my_round(3.5))   -- 4（注意：对负数和 0.5 边界需自行处理）

-- 取整与整除、取余
print("math.fmod(10, 3) =", math.fmod(10, 3))       -- 1   浮点取余
print("10 % 3 =", 10 % 3)                          -- 1   整数取余
print("10.5 % 3 =", 10.5 % 3)                      -- 1.5 浮点取余（5.3+ 支持）

-- 幂与开方
print("math.sqrt(16) =", math.sqrt(16))        -- 4   平方根
print("2 ^ 10 =", 2 ^ 10)                      -- 1024 乘方（Lua 5.4 用运算符 ^，math.pow 已移除）

-- 随机数
math.randomseed(os.time())                   -- 用当前时间做随机种子（否则每次运行序列相同）
print("随机整数 1~100：", math.random(100))     -- 1~100
print("随机浮点：", math.random())               -- 0~1 之间的浮点
print("随机区间 5~10：", math.random(5, 10))     -- 5~10 的整数

--================ 2. table 表库（高频函数回顾） ================

local list = { 3, 1, 4, 1, 5, 9, 2, 6 }
table.sort(list)
print("排序后：", table.concat(list, ", "))    -- 1,1,2,3,4,5,6,9

table.insert(list, 0)                       -- 末尾插入
table.remove(list, 1)                       -- 删除首元素
print("增删后：", table.concat(list, ", "))

-- table.concat：拼接（替代循环里字符串累加，性能更好，见第 17 课）
-- 注意：Lua 5.4 标准库没有 table.create（那是 LuaJIT 的扩展），
-- 预分配容量可以像下面这样先占位再赋值
local big = {}
for i = 1, 1000 do big[i] = nil end    -- 先占位，相当于预分配槽位
for i = 1, 1000 do big[i] = i end
print("预分配 1000 个元素，第 1000 个 =", big[1000])

--================ 3. os 系统与时间库 ================

print("当前时间戳：", os.time())
print("格式化时间：", os.date("%Y-%m-%d %H:%M:%S", os.time()))
print("星期：", os.date("%A"))                  -- 英文星期
print("时区名：", os.date("%Z"))

-- os.getenv 读取环境变量（不存在返回 nil）
print("用户目录（USERPROFILE/HOME）：", os.getenv("USERPROFILE") or os.getenv("HOME") or "未设置")

-- os.execute 执行系统命令，返回状态码（适合跨平台脚本场景，慎用）
-- local ok, code = os.execute("dir")   -- Windows 下列出目录
-- print("命令执行状态：", ok, code)

--================ 4. string 字符串库（高频函数速查） ================

-- 更多函数见第 04 课，这里补充模式匹配相关
local text = "Lua 5.4 真好玩，Lua 真好学"
-- gmatch：全局匹配，逐个取出匹配项
print("gmatch 匹配所有大写字母：")
for word in string.gmatch(text, "%u+") do   -- %u 匹配大写字母
    print("  ", word)
end

-- find 配合 plain 参数：按字面查找（不解释模式字符）
print(string.find(text, "5.4", 1, true))     -- 返回位置，plain=true 模式按字面

--================ 5. 库的通用约定 ================

-- 1) 所有标准库都是普通表，函数放在表里：string.format、table.sort 等；
-- 2) 面向对象风格：字符串可以用冒号语法 s:upper()，等价于 string.upper(s)；
-- 3) 本课只是速览，遇到具体需求时查官方手册最可靠。

-- 小结：
--   math   数学/随机数（记得 randomseed）
--   table  表操作（sort/insert/remove/concat/create）
--   os     时间/环境变量/系统命令
--   string 字符串与模式匹配
print("第 13 课完成：标准库是现成的工具箱，按需取用！")
