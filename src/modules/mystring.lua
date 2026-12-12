--[[
================================================================================
 模块名：mystring —— 自定义模块示例（被第 10 课 require 使用）
--------------------------------------------------------------------------------
 作用：演示 Lua 模块的标准写法。
   1. 模块本质上是一个返回表的 .lua 文件；
   2. 用 local 定义内部函数，只把需要对外暴露的函数放进返回的表里。

 【约定】
   文件路径：src/modules/mystring.lua
   模块名：  mystring（由文件名决定，require "mystring" 即可加载）
================================================================================ ]]

-- 模块内部实现细节：用 local 隐藏，外部访问不到
local function trim_left(s)
    return (s:gsub("^%s+", ""))
end

local function trim_right(s)
    return (s:gsub("%s+$", ""))
end

-- 对外暴露的"公共 API"表
local M = {}

-- 去除字符串首尾空白
function M.trim(s)
    return trim_right(trim_left(s))
end

-- 驼峰转换：hello_world -> helloWorld
function M.camel(s)
    local result = s:gsub("_%a", function(ch)
        return string.upper(ch:sub(2))      -- 只把 "_x" 的 x 转大写并去掉下划线
    end)
    return result
end

-- 统计字符串中的字符个数（按字符而非字节）
function M.char_count(s)
    -- 按 UTF-8 字符模式匹配，统计个数
    local count = 0
    for _ in s:gmatch(".") do
        count = count + 1
    end
    return count
end

return M          -- 模块必须返回这个表，require 的调用方拿到的就是它
