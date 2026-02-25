---@class fifo
local fifo = {}

---@alias item table { is_none: boolean, data: any }

local function construct(n)
    local fifo = {}
    for i=1,n do
        fifo[i] = {
            is_none = true,
            data = nil,
        }
    end
    return fifo
end

local function get(fifo, ix)
    return fifo[ix].data
end

---@param fifo table
---@param data any
---@return table newFifo
local function push_front(fifo, data)
    local new_fifo = {
        { is_none = data == nil, data = data }
    }
    local n = #fifo - 1
    for i=1,n do
        table.insert(new_fifo, fifo[i])
    end
    return new_fifo    
end

---@param fifo table
---@param data any
---@return table newFifo, any lastItem
local function push_front_pop_back(fifo, data)
    local new_fifo = {
        { is_none = data == nil, data = data }
    }
    local sz = #fifo
    local n = sz - 1
    for i=1,n do
        table.insert(new_fifo, fifo[i])
    end
    return new_fifo, fifo[sz].data
end

local function test_fifo()
    local yaml = require("yaml")
    local f = construct(3)
    local last
    print(yaml.encode(f))
    for i=1,4 do
        f, last = push_front_pop_back(f, 101 * i)
        print(string.format("[step #%d]: fifo:\n%s, last: %s",
            i, yaml.encode(f), last))
    end
end

return {
    construct = construct,
    get = get,
    push_front = push_front,
    push_front_pop_back = push_front_pop_back,
    test_fifo = test_fifo,
}
