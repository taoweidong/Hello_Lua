--[[
================================================================================
 第 18 课：综合实战 —— 学生成绩管理小系统
================================================================================
 【本课目标】
   综合运用前 17 课的知识，搭建一个有实际意义的完整小程序：
   类与继承、表操作、文件读写、错误处理、模块组织，一次串起来。

 【功能】
   1. 用 class 构建 Student 类（封装 + 方法）；
   2. 增删改查学生、计算统计信息；
   3. 成绩排序、格式化输出；
   4. 数据可持久化到 output/students.txt。
================================================================================ ]]

--================ 0. 复用第 19 课的 class 工厂（require 加载） ================

-- 说明：本课为了保持独立可运行，内置了一份精简的 class；
-- 正式项目应把 class 放进 src/modules/class.lua 共享复用。
local function class()
    local cls = {}
    cls.__index = cls
    cls.new = function(self, ...)
        local instance = setmetatable({}, { __index = cls })
        if cls.__init then cls.__init(instance, ...) end
        return instance
    end
    return cls
end

--================ 1. Student 类：封装学生信息与操作 ================

local Student = class()

function Student.__init(self, id, name, score)
    self.id = id
    self.name = name
    self.score = score or 0      -- 成绩默认 0
end

-- 方法一：判断是否及格
function Student:is_pass()
    return self.score >= 60
end

-- 方法二：修改成绩（带校验，体现封装与错误处理）
function Student:set_score(new_score)
    assert(type(new_score) == "number", "成绩必须是数字")
    assert(new_score >= 0 and new_score <= 100, "成绩必须在 0~100 之间")
    self.score = new_score
end

-- 方法三：返回单行文本（格式化输出）
-- 注意：Lua 的 string.format 对 %s 不支持 "03" 这类宽度填充，
-- 需要补零时用 string.rep 手动补齐（这里把学号补成 3 位宽）
function Student:to_text()
    local padded_id = string.rep("0", math.max(0, 3 - #self.id)) .. self.id
    return string.format("[%s] %s - 成绩 %.1f（%s）",
        padded_id, self.name, self.score, self:is_pass() and "及格" or "不及格")
end

--================ 2. 班级管理：用表组织多个学生 ================

-- 班级就是一个"学生数组 + 按 id 的字典"的组合
local function new_class()
    local students = {}          -- 数组：保持插入顺序
    local by_id = {}             -- 字典：按学号快速查找

    return {
        -- 添加学生（重复学号则拒绝）
        add = function(id, name, score)
            if by_id[id] then
                return false, "学号 " .. id .. " 已存在"
            end
            local s = Student.new(id, name, score)
            by_id[id] = s
            students[#students + 1] = s
            return true, s
        end,

        -- 按学号查学生
        get = function(id)
            return by_id[id]
        end,

        -- 删除学生
        remove = function(id)
            if not by_id[id] then
                return false, "学号 " .. id .. " 不存在"
            end
            by_id[id] = nil
            for i = 1, #students do
                if students[i].id == id then
                    table.remove(students, i)
                    break
                end
            end
            return true
        end,

        -- 统计信息
        stats = function()
            local total, max_s, min_s = 0, 0, 100
            local pass_count = 0
            for _, s in ipairs(students) do
                total = total + s.score
                if s.score > max_s then max_s = s.score end
                if s.score < min_s then min_s = s.score end
                if s:is_pass() then pass_count = pass_count + 1 end
            end
            local count = #students
            return {
                count = count,
                average = count > 0 and total / count or 0,
                max = max_s,
                min = min_s,
                pass_rate = count > 0 and pass_count / count or 0,
            }
        end,

        -- 按成绩降序返回学生列表（不改变原顺序）
        sorted_by_score = function()
            local list = {}
            for i = 1, #students do
                list[i] = students[i]
            end
            table.sort(list, function(a, b) return a.score > b.score end)
            return list
        end,

        -- 逐个遍历（返回迭代器，呼应第 12 课）
        iterator = function()
            local i = 0
            local n = #students
            return function()
                i = i + 1
                if i <= n then return students[i] end
                return nil
            end
        end,

        -- 全部文本行
        to_lines = function()
            local lines = {}
            for _, s in ipairs(students) do
                lines[#lines + 1] = s:to_text()
            end
            return lines
        end,
    }
end

--================ 3. 使用班级管理系统 ================

local classroom = new_class()

-- 添加学生（用 pcall 演示错误处理：非法成绩会被拒绝）
local ok1, student1 = classroom.add(1001, "小明", 88)
print("添加学生：", ok1 and "成功" or "失败")
classroom.add(1002, "小红", 95)
classroom.add(1003, "小刚", 55)

local ok2, err2 = classroom.add(1001, "重复学号", 90)
print("重复学号添加：", ok2 and "成功" or ("失败 - " .. err2))

-- 修改成绩 + 校验
local stu = classroom.get(1003)
local ok3, err3 = pcall(stu.set_score, 150)
print("非法成绩修改：", ok3 and "成功" or ("被拒绝 - " .. err3))
stu:set_score(62)
print("合法成绩修改后：", stu:to_text())

-- 删除学生
local ok4, err4 = classroom.remove(9999)
print("删除不存在学生：", ok4 and "成功" or ("失败 - " .. err4))

-- 统计
print("\n班级统计：")
local st = classroom.stats()
print(string.format("人数：%d，平均分：%.1f，最高：%.0f，最低：%.0f，及格率：%.0f%%",
    st.count, st.average, st.max, st.min, st.pass_rate * 100))

-- 成绩排序展示
print("\n按成绩排序：")
for _, s in ipairs(classroom.sorted_by_score()) do
    print("  ", s:to_text())
end

-- 迭代器遍历展示
print("\n迭代器逐个访问：")
for s in classroom.iterator() do
    print("  ", s:to_text())
end

--================ 4. 数据持久化：写入并读回文件 ================

local OUTPUT = "output/students.txt"

-- 确保输出目录存在（Lua 5.4 没有 os.type，用 OS 环境变量判断平台）
if os.getenv("OS") ~= nil then
    os.execute('if not exist "output" mkdir "output"')
else
    os.execute('mkdir -p "output"')
end

-- 保存
local file = assert(io.open(OUTPUT, "w"))
for _, line in ipairs(classroom.to_lines()) do
    file:write(line, "\n")
end
file:close()
print("\n已保存到 " .. OUTPUT)

-- 读回并解析（演示"写入格式 -> 读取解析"的完整闭环）
file = assert(io.open(OUTPUT, "r"))
local lines = file:read("*all")
file:close()

print("从文件读回：")
for line in (lines:gmatch("[^\n]+")) do
    print("  ", line)
end

--================ 5. 本项目知识点串联回顾 ================

-- 本课用到了：
--   第 02 课  local 与作用域
--   第 06 课  循环与条件
--   第 07 课  函数与多返回值（add 返回 ok, 值）
--   第 08 课  闭包（班级管理接口表就是闭包封装）
--   第 09 课  表（数组 + 字典）
--   第 11 课  元表与面向对象（Student 类）
--   第 13 课  string.format / math
--   第 14 课  文件读写
--   第 16 课  pcall / assert 错误处理

-- 小结：
--   一个完整项目 = 类封装数据与行为 + 表组织集合 + 文件持久化
--   + 错误处理兜底。各课知识在此闭环。
print("第 18 课完成：综合实战，所有知识点串成了完整系统！")
