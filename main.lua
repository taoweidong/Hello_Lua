--[[
================================================================================
 main.lua —— 项目总入口
--------------------------------------------------------------------------------
 作用：按顺序运行 src/ 目录下的全部课程示例（第01课 ~ 第18课），
       方便一次性走完"入门 → 进阶 → 应用"完整学习路线。

 运行方式（在项目根目录 Hello_Lua 下执行）：
     lua main.lua

 说明：
   1. 部分示例（如第10课自定义模块、第14课文件读写）依赖项目目录结构，
      请务必在项目根目录运行本文件。
   2. 第14课会生成 output/ 目录和示例文件，运行后可直接查看。
   3. 也可以单独运行某一课，例如：  lua src/03_data_types.lua
================================================================================ ]]

--================ 编码自适配：解决 Windows 控制台中文乱码 ================
-- 根因：Windows 控制台默认代码页是 936(GBK)，而本项目源码与 print 输出
--       都是 UTF-8 字节，控制台按 GBK 解码 UTF-8 字节就会显示乱码。
-- 对策：检测到 Windows 时，自动把控制台切换到 UTF-8 代码页(65001)，
--       之后中文即可正常显示，无需用户手动执行 chcp。
-- os.getenv("OS") 在 Windows 下返回 "Windows_NT"，是可靠的平台判据。
if os.getenv("OS") then
    os.execute("chcp 65001 >nul")
end

-- 让 require 能找到 src/ 和 src/modules/ 下的自定义模块（第10课使用）
-- package.path 是 Lua 的模块搜索路径，"?" 会被替换成模块名
package.path = "./src/?.lua;./src/modules/?.lua;" .. package.path

-- 逐课运行：每行一个文件，按编号顺序
local lessons = {
    "src/01_first_program.lua",
    "src/02_variables_and_scope.lua",
    "src/03_data_types.lua",
    "src/04_strings.lua",
    "src/05_operators.lua",
    "src/06_control_flow.lua",
    "src/07_functions.lua",
    "src/08_closures.lua",
    "src/09_tables.lua",
    "src/10_modules.lua",
    "src/11_metatables_oop.lua",
    "src/12_iterators.lua",
    "src/13_standard_libraries.lua",
    "src/14_io.lua",
    "src/15_coroutines.lua",
    "src/16_errors.lua",
    "src/17_performance.lua",
    "src/18_project_demo.lua",
    "src/19_oop_in_depth.lua",
}

-- 用分隔线把各课输出区分开，便于阅读
local function banner(title)
    local line = string.rep("=", 60)
    print("\n" .. line .. "\n  " .. title .. "\n" .. line)
end

for _, path in ipairs(lessons) do
    -- 用 pcall 包裹：即使某一课出错，也不会中断后续课程
    -- 注意：课程文件正常执行完返回 nil，不能写成 assert(dofile(...))，
    -- 否则 assert(nil) 会误报"加载失败"。dofile 出错时 pcall 已能捕获。
    local ok, err = pcall(function()
        banner("运行课程: " .. path)
        dofile(path)
    end)
    if not ok then
        print("[错误] 课程运行失败: " .. path .. " -> " .. tostring(err))
    end
end

print("\n全部课程运行完毕。")
