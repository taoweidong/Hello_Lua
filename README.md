# Hello_Lua —— Lua 从入门到进阶标准教程项目

一个面向 **Lua 语言初学者** 的标准项目，按"入门 → 进阶 → 应用"三阶段组织，
**19 节编号课程、逐文件拆分、全中文注释**，每节课可独立运行，也可一键顺序学完。

## 关于 Lua

### 语言介绍

**Lua**（葡萄牙语"月亮"之意）是一门**轻量级的脚本语言**，由巴西里约热内卢天主教大学的
Roberto Ierusalimschy 等人于 1993 年发布，至今仍由官方团队持续维护，当前最新稳定版为 **5.4**。
它的设计哲学是"小巧、快速、可嵌入"——整个语言**只有 20 多个精简的关键字**，标准库刻意保持精简，
却凭借**闭包、元表（metatable）和表（table）**这三大特性，拥有极强的表达力和扩展能力。
Lua 是一门**动态类型、解释执行**的语言，通过虚拟栈与宿主程序交互，天生适合作为"胶水语言"。

### 语言优势

- **极致轻量**：官方解释器仅约几百 KB，编译部署简单，启动开销极低。
- **性能出色**：基于寄存器的虚拟机设计，比多数基于栈的脚本语言执行更快，内存占用小。
- **简洁优雅**：语法极简、概念少，用一张"表"统一表达数组、字典、对象，学习曲线平缓。
- **强大的元表机制**：`__index`、`__newindex` 等元方法让面向对象、运算符重载、代理（proxy）成为可能。
- **闭包与函数式风格**：函数是一等公民，闭包天然支持私有数据与高阶函数。
- **出色的可嵌入性**：提供干净的 C API，可轻松嵌入 C/C++、Java、.NET、Go 等任意宿主程序。
- **跨平台**：源码可移植，在 Windows、Linux、macOS、移动端及嵌入式设备上均有良好支持。

### 使用场景

- **游戏开发**：`World of Warcraft` 插件、`Roblox`、众多 2D/3D 引擎（如 LÖVE、Defold、Solar2D）的脚本层。
- **嵌入式与设备**：路由器、机顶盒、智能硬件、汽车电子中作为配置与控制脚本。
- **软件脚本扩展**：`Nginx`（OpenResty）、Redis 的脚本、`Apache APISIX`、Mod 插件等。
- **构建与自动化**：`LuaMaker`、`LuaDist`、众多构建/打包工具的脚本引擎。
- **工业控制与安全**：因轻量、确定性强，广泛用于工控、机器人、安全产品的脚本配置。
- **教学语言**：语法清晰、环境搭建简单，非常适合作为编程入门与数据结构教学语言。

### 最佳学习材料链接

| 类型 | 推荐 | 地址 |
| --- | --- | --- |
| 官方站点 | Lua 官网（版本下载、文档入口） | <https://www.lua.org/> |
| 官方手册 | **Programming in Lua**（作者亲著，首推必读） | <https://www.lua.org/manual/> |
| 中文手册 | 《Lua 5.4 参考手册》中文翻译（GitHub） | <https://github.com/atom-l/lua5.4-manual-zh> |
| 在线教程 | Lua 中文教程（菜鸟教程，入门快） | <https://www.runoob.com/lua/lua-tutorial.html> |
| 进阶书籍 | 《Lua 程序设计》（Programming in Lua 中译，进阶深入） | 各图书平台可购 |
| 实战项目 | LÖVE（2D 游戏引擎，用 Lua 做完整项目） | <https://love2d.org/> |
| 社区问答 | Lua 用户与邮件列表 | <https://www.lua.org/faq.html> |

> 建议学习顺序：官方手册 `manual` 通读一遍 → 配合本项目 19 课动手实践 → 用 LÖVE 做一个小游戏巩固。

## 环境要求

- **Lua 5.4**（推荐）。安装方式（任选其一）：
  - Windows：`winget install -e --id DEVCOM.Lua`（安装后重开终端）
  - 官网下载：<https://www.lua.org/download.html>
- 可选：VS Code + Lua 扩展（`.vscode/launch.json` 已配置好 F5 调试入口）

## 运行方式

在项目根目录执行：

```bash
# 一键按顺序运行全部 19 节课程
lua main.lua

# 或单独运行某一课
lua src/01_first_program.lua
lua src/11_metatables_oop.lua
```

VS Code 中打开 `main.lua` 后按 **F5** 即可调试运行。

> 第 14 课会生成 `output/` 目录及示例文件；第 18 课会生成 `output/students.txt`。

## 项目结构

```
Hello_Lua/
├── main.lua                  # 总入口：按编号顺序运行全部课程
├── README.md                 # 本文档：学习路线 + 运行指南
├── hello.lua                 # 作者原始练习文件（保留，未改动）
├── .vscode/
│   ├── launch.json           # F5 调试配置（指向 main.lua）
│   └── settings.json
├── src/
│   ├── 01_first_program.lua      # 入门篇
│   ├── 02_variables_and_scope.lua
│   ├── 03_data_types.lua
│   ├── 04_strings.lua
│   ├── 05_operators.lua
│   ├── 06_control_flow.lua
│   ├── 07_functions.lua          # 进阶篇
│   ├── 08_closures.lua
│   ├── 09_tables.lua
│   ├── 10_modules.lua
│   ├── 11_metatables_oop.lua
│   ├── 12_iterators.lua
│   ├── 13_standard_libraries.lua # 应用篇
│   ├── 14_io.lua
│   ├── 15_coroutines.lua
│   ├── 16_errors.lua
│   ├── 17_performance.lua
│   ├── 18_project_demo.lua
│   ├── 19_oop_in_depth.lua
│   └── modules/
│       └── mystring.lua          # 第 10 课的自定义模块示例
└── output/                      # 运行第 14/18 课后生成
```

## 学习路线

### 第一阶段：入门篇（01–06）打好语法基础

| 课号 | 主题 | 核心知识点 |
| --- | --- | --- |
| 01 | 第一个程序 | `print`、单行/块注释、`do...end` 作用域、运行方式 |
| 02 | 变量与作用域 | 赋值与多重赋值、`local`、全局 vs 局部、作用域嵌套 |
| 03 | 基本数据类型 | `nil/boolean/number/string/function/table`、`type` |
| 04 | 字符串 | 拼接、`#`、`string.sub/find/gsub/format`、长括号字符串 |
| 05 | 运算符 | 算术/关系/逻辑/连接/长度、优先级、多重赋值交换 |
| 06 | 控制流 | `if/elseif`、`while`、`repeat-until`、两种 `for`、`break/goto` |

### 第二阶段：进阶篇（07–12）掌握 Lua 灵魂

| 课号 | 主题 | 核心知识点 |
| --- | --- | --- |
| 07 | 函数 | 定义、多返回值、可变参数 `...`、函数作为值 |
| 08 | 闭包 | 捕获外层变量、私有数据、缓存/记忆化、循环陷阱 |
| 09 | 表 | 数组/字典、增删读写、`ipairs/pairs`、`table` 库 |
| 10 | 模块与包 | `require`、`module()`、`package.path`、自定义模块 |
| 11 | 元表与面向对象 | `__index`、`__newindex`、运算符重载、类与继承 |
| 12 | 迭代器 | 泛型 `for` 原理、`ipairs/pairs`、自定义迭代器 |

### 第三阶段：应用篇（13–19）工程实战

| 课号 | 主题 | 核心知识点 |
| --- | --- | --- |
| 13 | 标准库速览 | `math`、`table`、`os`、`string` 常用函数 |
| 14 | 文件与 IO | `io.open` 模式、`read/write`、整篇/逐行读写、追加 |
| 15 | 协程 | `create/resume/yield`、参数传递、生产者-消费者 |
| 16 | 错误处理 | `error`、`pcall/xpcall`、`assert`、堆栈跟踪 |
| 17 | 性能优化 | `local` 优先、`table.concat`、预分配表、`os.clock` 实测对比 |
| 18 | 综合实战 | 学生成绩管理系统：类 + 表 + 文件 + 错误处理闭环 |
| 19 | 面向对象专题 | `class` 工厂、完整继承体系、封装私有字段、多态实战 |

## 学习建议

1. **按顺序学**：课号即学习顺序，前面课程的知识点会在后面反复出现并加深。
2. **动手改**：每节课的示例都可以改参数、改逻辑，改完运行看结果，是学 Lua 最快的方式。
3. **善用注释**：每个文件开头有"本课目标"，正文按 `============` 分小节，可当笔记复习。
4. **对照原文件**：`hello.lua` 是最初练习文件，可以对照本教程的写法体会进阶。

## 验证说明

- 全部 21 个 `.lua` 文件已通过 `luac -p` 语法检查。
- `lua main.lua` 一键运行全部 19 节课程，实测通过（Lua 5.4.6）。
