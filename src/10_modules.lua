--[[
================================================================================
 第 10 课：模块与包 —— 组织代码的标准方式
================================================================================
 【本课目标】
   1. 理解 Lua 模块的本质：一个返回表的 .lua 文件。
   2. 学会用 require 加载模块、用 module() 定义模块（传统写法）。
   3. 理解 package.path 与模块搜索机制。
================================================================================ ]]

--================ 1. 用 require 加载标准库 / 自定义模块 ================

-- require 的工作机制：
--   1) 按 package.path 的搜索路径找到模块文件；
--   2) 执行该文件，拿到它返回的值（通常是表）；
--   3) 把返回值缓存起来，同一模块多次 require 只加载一次。

-- 加载自定义模块（本项目 src/modules/mystring.lua）
local mystring = require("mystring")

print("trim 结果：[" .. mystring.trim("   带空格   ") .. "]")
print("驼峰转换：", mystring.camel("hello_world"))      -- helloWorld
print("字符统计：", mystring.char_count("你好，Lua"))   -- 6 个字符

-- require 返回值被缓存：再次 require 拿到的是同一个对象
local again = require("mystring")
print("两次 require 是否同一个模块表：", again == mystring)   -- true

--================ 2. 模块的现代写法（return 表，推荐） ================

-- 模块文件通常长这样：
--   local M = {}
--   -- 内部实现用 local 函数，保持私有
--   function M.public_api(...) ... end
--   return M
-- 上面使用的 src/modules/mystring.lua 就是这种写法。

--================ 3. module() 传统写法（了解即可） ================

-- module(name, ...) 会创建一个表、把表注册到 package.loaded，
-- 并在当前环境里建立该表的别名。新项目更推荐直接 return 表，
-- 这里用一段运行时代码演示 module 的等价效果，便于理解其原理：
do
    -- 传统写法中 module "demo" 的效果，这里用等价方式模拟：
    local demo = {}
    demo.value = 42
    -- module() 内部等价于：package.loaded["demo"] = demo; 并返回 demo
    package.loaded["demo"] = demo
    require("demo")          -- 再次加载时直接从 package.loaded 取缓存
    print("module 式注册后取回：", require("demo").value)
end

--================ 4. 理解模块搜索路径 package.path ================

-- package.path 是一系列"模板"，? 会被替换成模块名
print("\n当前模块搜索路径：")
print(package.path)

-- main.lua 中已设置：
--   package.path = "./src/?.lua;./src/modules/?.lua;" .. package.path
-- 所以本项目自定义模块可以这样组织：
--   src/mymod.lua        -> require "mymod"
--   src/modules/mystring.lua -> require "mystring"

-- 查看已加载的模块缓存
print("\n已加载模块缓存（部分）：")
for name, _ in pairs(package.loaded) do
    if type(name) == "string" then
        print("  -", name)
    end
end

--================ 5. 模块设计要点 ================

-- 1) 模块只暴露必要的公共 API，内部实现用 local 隐藏；
-- 2) 模块返回表，表里放函数/数据，是 Lua 模块的通用形态；
-- 3) require 有缓存：修改模块后需重启解释器才能生效；
-- 4) 模块名与文件名对应，搜索路径由 package.path 控制。

-- 小结：
--   require "名字"     加载模块（只加载一次，有缓存）
--   return M           模块文件的标准写法
--   module()           传统写法（了解即可）
--   package.path       模块搜索路径，? 替换为模块名
print("\n第 10 课完成：代码已经可以分文件、分模块组织了！")
