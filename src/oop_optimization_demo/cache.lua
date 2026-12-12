-- cache.lua
-- LRU 缓存（Least Recently Used）：字典 O(1) 查找 + 双向链表维护顺序
--
-- 演示的 Lua 语言优化：
--   1. 字典 O(1) 查找：用表做哈希映射，键查找是常数时间，远快于线性遍历。
--   2. 用表模拟双向链表维护「最近使用」顺序，淘汰最久未用的条目，
--      避免缓存无限增长，兼顾命中率与内存占用。

local M = {}

M.__index = M

--- 创建 LRU 缓存。
-- @param capacity 容量上限
function M.new(capacity)
    local self = setmetatable({}, { __index = M })
    self._capacity = capacity or 128
    self._map = {}        -- key -> node
    self._head = {}       -- 链表头哨兵：最近使用
    self._tail = {}       -- 链表尾哨兵：最久未使用
    self._head.next = self._tail
    self._tail.prev = self._head
    self._size = 0
    return self
end

--- 把节点移动到链表头部（标记为最近使用）。
local function move_to_head(self, node)
    -- 先摘除
    local prev, next = node.prev, node.next
    prev.next = next
    next.prev = prev
    -- 再插入头部
    node.prev = self._head
    node.next = self._head.next
    self._head.next.prev = node
    self._head.next = node
end

--- 从链表尾部摘除最久未用的节点。
local function remove_tail(self)
    local node = self._tail.prev
    if node == self._head then
        return nil
    end
    local prev, next = node.prev, node.next
    prev.next = next
    next.prev = prev
    return node
end

--- 读取缓存，命中则更新为最近使用。
function M:get(key)
    local node = self._map[key]
    if not node then
        return nil
    end
    move_to_head(self, node)
    return node.value
end

--- 写入缓存，超出容量时淘汰最久未用的条目。
function M:set(key, value)
    local node = self._map[key]
    if node then
        node.value = value
        move_to_head(self, node)
        return
    end

    node = { key = key, value = value, prev = nil, next = nil }
    self._map[key] = node
    -- 插入头部
    node.prev = self._head
    node.next = self._head.next
    self._head.next.prev = node
    self._head.next = node
    self._size = self._size + 1

    if self._size > self._capacity then
        local dead = remove_tail(self)
        if dead then
            self._map[dead.key] = nil
            self._size = self._size - 1
        end
    end
end

--- 当前缓存条目数。
function M:count()
    return self._size
end

return M
