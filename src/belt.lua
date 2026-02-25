local fifo = require("fifo")
local yaml = require("yaml")

---@alias Cup table { number: integer, actuators: integer, content: table}

---@alias Actuator table { name: string, action: function(Cup) -> Cup }

local function create_cup(num, ...)
    return {
        number = num,
        actuators = 0,
        content = { ... }
    }
end

---@param actuators table
---@param belt fifo
local function apply_actuators(actuators, belt)
    local n = #actuators
    local updated_belt = fifo.construct(n)
    local pos, cup, updated_cup
    for i=1,n do
        pos = n - i + 1
        cup = fifo.get(belt, pos)
        if cup then
            -- print("apply_actuator ", actuators[pos].name, "to the cup #", cup.number)
            updated_cup = actuators[pos].action(cup)
        else
            -- print("skip apply_actuator #", pos)
            updated_cup = cup
        end
        updated_belt = fifo.push_front(updated_belt, updated_cup)
    end
    -- print("belt:", require("yaml").encode(updated_belt))
    return updated_belt
end

local function do_conveyour_one_step(actuators, belt, cup)
    local updated_belt, ready_cup = fifo.push_front_pop_back(belt, cup)
    return apply_actuators(actuators, updated_belt), ready_cup
end

return {
    create_cup = create_cup,
    do_conveyour_one_step = do_conveyour_one_step
}
