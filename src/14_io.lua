--[[
================================================================================
 第 14 课：文件与 IO —— 读写文件的标准方式
================================================================================
 【本课目标】
   1. 掌握 io 库的两种文件操作方式：简单模式与完整模式。
   2. 学会逐行读取、整篇读写文件。
   3. 学会写文件，并处理常见错误。

 【注意】
   本课会在当前目录生成 output 目录及示例文件，运行后请查看。
================================================================================ ]]

--================ 0. 准备输出目录 ================

-- io 库不会自动建目录，这里用 os.execute 跨平台地创建 output 目录
local function ensure_dir(dir)
    -- 用 os.getenv("OS") 判断平台：Windows 的 OS 环境变量存在且为 "Windows_NT"
    local is_windows = os.getenv("OS") ~= nil
    if is_windows then
        os.execute('if not exist "' .. dir .. '" mkdir "' .. dir .. '"')
    else
        os.execute('mkdir -p "' .. dir .. '"')
    end
end
ensure_dir("output")

--================ 1. 简单模式：io.read / io.write ================

-- 简单模式下，io.read/io.write 直接操作标准输入/输出/错误流。
-- 注意：io.read() 会阻塞等待用户输入，本课为"可无交互一键运行"，
-- 把交互式示例放在注释里，需要时取消注释即可体验：

-- print("请输入一句话（也可以不输，直接回车跳过）：")
-- local input = io.read()          -- 从标准输入读一行
-- if input and input ~= "" then
--     print("你输入的是：", input)
-- else
--     print("没有输入，继续演示。")
-- end

--================ 2. 完整模式：io.open 显式打开文件 ================
-- 打开模式：
--   "r"  读（文件必须存在）
--   "w"  写（不存在则创建，存在则覆盖）
--   "a"  追加（不存在则创建，从末尾写）
--   "r+" 读写（文件必须存在）

------------ 2.1 写入文件 ------------
local file, err = io.open("output/io_demo.txt", "w")
if not file then
    -- 打开失败时 err 里是错误原因，一定要检查！
    error("打开文件失败：" .. tostring(err))
end
file:write("这是第一行。\n")
file:write("这是第二行，", "用一次 write 写多个参数。\n")   -- write 可多参数
file:write("数字也能写：", 42, "，时间戳：", os.time(), "\n")
file:close()                                -- 写完务必关闭
print("已写入 output/io_demo.txt")

------------ 2.2 读取文件 ------------
file, err = io.open("output/io_demo.txt", "r")
assert(file, "打开文件失败：" .. tostring(err))

-- 方式一：整篇读取
local content = file:read("*all")            -- "*all" 表示读取全部内容
file:close()
print("整篇读取内容：")
print(content)

------------ 2.3 逐行读取（处理大文件的推荐方式） ------------
file = assert(io.open("output/io_demo.txt", "r"))
print("逐行读取内容：")
-- read("*line") 每次读一行（不含换行符），读到末尾返回 nil
local line_no = 0
while true do
    local line = file:read("*line")
    if line == nil then break end
    line_no = line_no + 1
    print(string.format("第 %d 行：%s", line_no, line))
end
file:close()

------------ 2.4 读取指定大小 / 读取数字 ------------
file = assert(io.open("output/io_demo.txt", "r"))
-- read(n)：读取 n 个字节
local head = file:read(10)
print("前 10 个字节：[" .. head .. "]")
file:close()

--================ 3. 追加写入 ================

file = assert(io.open("output/io_demo.txt", "a"))   -- "a" 追加模式
file:write("这一行是追加写入的。\n")
file:close()

-- 验证：再次整篇读取
file = assert(io.open("output/io_demo.txt", "r"))
local all = file:read("*all")
file:close()
print("追加后的完整内容（共 " .. #all .. " 字节）：")
print(all)

--================ 4. 文件操作的常见坑 ================

-- 1) 每次 io.open 都要检查返回值（或用 assert），文件可能不存在/无权限；
-- 2) 写完一定 file:close()，否则缓冲区内容可能没落盘；
-- 3) 读取大文件优先用 "*line" 逐行处理，避免 "*all" 一次占满内存；
-- 4) 路径使用相对路径时，取决于运行时的工作目录（建议在项目根目录运行）。

-- 小结：
--   io.open(路径, 模式) 打开文件，返回文件句柄；
--   "r"/"w"/"a" 三种模式；write 写、read 读（*all/整篇、*line/一行、n/字节）；
--   始终检查错误、记得 close。
print("第 14 课完成：文件读写是脚本自动化的基础！")
