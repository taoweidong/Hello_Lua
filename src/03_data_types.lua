--[[
================================================================================
 第 03 课：基本数据类型 —— 一切皆值
================================================================================
 【本课目标】
   1. 掌握 Lua 的 8 种基本类型（重点是前 6 种）。
   2. 学会用 type() 检查任意值的类型。
   3. 理解 nil（空值）的特殊性：访问不存在的变量/表项会得到 nil。

 【类型一览】
   nil      空值，所有未赋值变量的默认值，也是"删除"一个变量的手段
   boolean  布尔值，只有 true 和 false 两个值
   number   数字，整数与浮点数统一（Lua 5.3+ 可区分整数/浮点，见下）
   string   字符串，不可变的字节序列
   function 函数（在 Lua 中函数也是一种值，第 07 课详细讲）
   table   表，Lua 唯一的数据结构，数组和字典都靠它（第 09 课详细讲）
   userdata 用户自定义数据（C 接口扩展用，入门阶段了解即可）
   thread   协程（第 15 课讲）
================================================================================ ]]

--================ 1. 用 type() 查看类型 ================

print(type(nil))            -- nil
print(type(true))           -- boolean
print(type(42))             -- number
print(type(3.14))           -- number
print(type("你好，Lua"))    -- string
print(type(print))          -- function（print 是函数，函数也是值）
print(type({}))             -- table（{} 是空表，后面课会详讲）
print(type(coroutine))      -- userdata/表（不同版本显示略有差异）

--================ 2. nil 的特殊性 ================

local var                   -- 声明但不赋值，值就是 nil
print("未赋值变量：", var)   -- 打印 nil

-- nil 是"表示不存在"的通用手段：
-- 把变量置为 nil，相当于让它"消失"
var = 100
print("置为 100 后：", var)
var = nil                    -- 删除变量
print("置为 nil 后：", var)   -- 又变回 nil

-- 注意：nil 不能参与运算
-- print(1 + nil)  -- 这一行如果执行会报错（attempt to perform arithmetic）
-- 我们用 pcall 包一层，就能安全地"看"到这个错误而不会让程序崩溃
local ok, err = pcall(function() return 1 + nil end)
print("对 nil 做加法的结果：ok =", ok, ", 错误信息 =", err)

--================ 3. 布尔值 ================

-- 只有 true / false 两个值；在 Lua 中，只有 false 和 nil 被视为"假"，
-- 其余一切值（包括数字 0、空字符串、空表）在条件判断中都视为"真"
local flag1 = false
local flag2 = nil
local flag3 = 0
print("false 是否假：", flag1 == false)
print("nil 是否假：", flag2 == nil)
print("数字 0 在条件中算真（Lua 中只有 false/nil 为假）：", not (flag3 == false or flag3 == nil))

--================ 4. 数字：整数与浮点 ================

-- Lua 5.4 中数字统一用 number 类型表示，但内部区分整数(integer)和浮点(float)
print(10)            -- 整数
print(10.0)          -- 浮点（显示为 10.0，与 10 是不同内部表示）
print(0.1 + 0.2)     -- 浮点精度问题：显示 0.30000000000000004，而非 0.3

-- math.type() 可以进一步区分：返回 "integer" 或 "float"
print(math.type(10))       -- integer
print(math.type(10.0))     -- float

--================ 5. 字符串与函数、表的快速体验 ================

-- 字符串：用一对引号包裹，单引号双引号都可以，效果一致
local s1 = "双引号字符串"
local s2 = '单引号字符串'
print(s1, s2)

-- 函数：把一段逻辑封装成可复用的"值"
local function greet(name)
    return "你好，" .. name
end
print(greet("学习者"))      -- 调用后输出

-- 表：Lua 唯一的复合数据结构，先建立直观印象
local person = { name = "小明", age = 20 }   -- 类似其他语言的字典/对象
print("示例表的地址：", tostring(person), "（第 09 课会系统讲解）")

-- 小结：
--   1. type(x) 查看类型；8 种基本类型中重点是 nil/boolean/number/string/function/table；
--   2. 只有 false 和 nil 在条件判断中为假；
--   3. nil 表示"不存在"，也是删除变量的手段。
print("第 03 课完成：掌握了 Lua 的数据类型体系！")
