-- game_object.lua
-- 游戏对象体系：完整演示封装 / 继承 / 多态
--
-- 基于 class.lua 的 class 工厂，构建一个 游戏对象 -> 可移动对象 -> 敌人/道具
-- 的继承体系，并通过方法重写体现「多态」：调用方只依赖基类接口，
-- 具体行为由子类决定，新增类型无需修改调用方代码。

local class = require "class"

local M = {}

--================ 基类：游戏对象 ================

local GameObject = class.class("GameObject")

function GameObject.__init(self, id, x, y)
    self.id = id
    self.x = x
    self.y = y
    self.dead = false
end

function GameObject:move(dx, dy)
    self.x = self.x + dx
    self.y = self.y + dy
end

function GameObject:describe()
    return string.format("[%s] id=%d 位置(%.1f, %.1f) 存活=%s",
        self.name or "GameObject", self.id, self.x, self.y, self.dead)
end

M.GameObject = GameObject

--================ 子类：可移动对象 ================

local Movable = GameObject:extend("Movable")

function Movable.__init(self, id, x, y, speed)
    self.name = "Movable"
    -- 显式调用父类构造器（用点语法，self 已显式传入）
    GameObject.__init(self, id, x, y)
    self.speed = speed or 1
end

-- 重写 move：按速度缩放位移（多态体现：同样调用 move，行为不同）
function Movable:move(dx, dy)
    self.x = self.x + dx * self.speed
    self.y = self.y + dy * self.speed
end

M.Movable = Movable

--================ 子类：敌人 ================

local Enemy = Movable:extend("Enemy")

function Enemy.__init(self, id, x, y, speed, hp)
    self.name = "Enemy"
    Movable.__init(self, id, x, y, speed)
    self.hp = hp or 100
end

-- 重写 describe，追加血量信息
function Enemy:describe()
    return string.format("[%s] id=%d HP=%d 位置(%.1f, %.1f)",
        self.name, self.id, self.hp, self.x, self.y)
end

-- 敌人专属方法
function Enemy:takeDamage(amount)
    self.hp = self.hp - amount
    if self.hp <= 0 then
        self.dead = true
    end
    return self.hp
end

M.Enemy = Enemy

--================ 子类：道具 ================

local Item = GameObject:extend("Item")

function Item.__init(self, id, x, y, kind)
    self.name = "Item"
    GameObject.__init(self, id, x, y)
    self.kind = kind or "generic"
end

function Item:describe()
    return string.format("[%s] id=%d 类型=%s 位置(%.1f, %.1f)",
        self.name, self.id, self.kind, self.x, self.y)
end

M.Item = Item

return M
