--[[
================================================================================
 第 04 课：字符串 —— 最常用的文本类型
================================================================================
 【本课目标】
   1. 掌握字符串的创建、长度与拼接。
   2. 熟练使用字符串标准库 string 的常用函数。
   3. 学会用 string.format 做格式化输出。

 【要点提示】
   Lua 中字符串是不可变的：对字符串做"修改"操作都会返回新字符串，
   原字符串不变。所有字符串操作函数都在标准库 string 中。
================================================================================ ]]

--================ 1. 创建字符串与长度 ================

local s1 = "Hello, Lua"          -- 双引号
local s2 = 'Hello, Lua'          -- 单引号，效果相同
local s3 = [[多行
字符串]]                          -- 长括号 [[ ]]：可跨行，无需转义
print(s1, s2)
print("多行字符串：\n" .. s3)

-- # 运算符求字符串长度（字节数，中文一个字符占 3 个字节）
print("长度(英文)：", #s1)                 -- 10
print("长度(中文)：", #"你好")              -- 6（UTF-8 编码下）

--================ 2. 拼接与重复 ================

-- 拼接：.. 运算符
local name, action = "Lua", "学习"
print(name .. "正在" .. action)

-- 重复：string.rep(字符串, 次数[, 分隔符])
print(string.rep("-=", 5))                  -- -=-=-=-=-=-=-=
print(string.rep("ab", 3, ", "))            -- ab, ab, ab

--================ 3. 大小写与裁剪 ================

print(string.upper("hello"))   -- HELLO
print(string.lower("Hello"))   -- hello
print(string.reverse("lua"))   -- aul

-- 去除首尾空白：string.match 配合模式也可以，但更常用的是 trim 的库函数
-- 标准库没有 trim，这里手写一个（经典写法，顺便复习字符串操作）
local function trim(str)
    return (str:gsub("^%s+", ""):gsub("%s+$", ""))
end
print("[" .. trim("   前后有空格   ") .. "]")   -- [前后有空格]

--================ 4. 截取与查找 ================

-- 截取：string.sub(字符串, 起始下标, 结束下标)，下标从 1 开始！
print(string.sub("Hello", 1, 3))     -- Hel（下标 1..3）
print(string.sub("Hello", -2))       -- lo（倒数第 2 个到末尾）

-- 查找：string.find(字符串, 模式) 返回起止下标，找不到返回 nil
local from, to = string.find("hello world", "world")
print("找到位置：", from, to)          -- 7 11
print(string.find("hello world", "xyz"))  -- nil（找不到）

--================ 5. 替换与分割 ================

-- 替换：string.gsub(字符串, 模式, 替换内容[, 最大替换次数])
print(string.gsub("I like apples", "apples", "oranges"))      -- 全部替换
print(string.gsub("a b c", "%s+", "-", 1))                    -- 只替换第 1 处

-- 简单分割：借助 string.find + string.sub 手写（标准库无直接 split）
local function split(str, sep)
    local result = {}
    local pattern = "([^" .. sep .. "]+)"   -- 按分隔符切分的捕获模式
    for word in string.gmatch(str, pattern) do
        result[#result + 1] = word          -- 以数组方式追加
    end
    return result
end

local words = split("Lua,is,fun", ",")
for i, w in ipairs(words) do
    print(i, w)                          -- 1 Lua / 2 is / 3 fun
end

--================ 6. 格式化输出 string.format ================

-- 类似 C 语言的 printf：%d 整数、%f 浮点、%.2f 保留两位小数、%s 字符串、%x 十六进制
print(string.format("%d + %d = %d", 3, 4, 3 + 4))
print(string.format("圆周率保留两位：%.2f", 3.14159))
print(string.format("十六进制：%x", 255))                     -- ff
print(string.format("编号 %03d", 7))                          -- 007（补零）

-- 常用小技巧：用 %s 安全地打印任意值（nil 会显示 (nil) 而不是报错）
print(string.format("值 = %s", nil))

-- 小结：
--   #s        长度；..       拼接
--   string.sub 截取（下标从 1 开始）；string.find 查找
--   string.gsub 替换；string.format 格式化；[[ ]] 多行字符串
print("第 04 课完成：字符串操作已经够用了！")
