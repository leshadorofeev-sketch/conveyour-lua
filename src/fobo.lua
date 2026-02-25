local clock = require("clock")
local belt = require("belt")
local fifo = require("fifo")

local M = {}

M.actuators = {
    {
        name = "washer",
        action = function(cup)
            cup.actuators = cup.actuators + 1
            cup.content = {}
            return cup
        end
    },
    {
        name = "broth",
        action = function(cup)
            table.insert(cup.content, "бульон")
            cup.actuators = cup.actuators + 1
            return cup
        end        
    },
    {
        name = "beef",
        action = function(cup)
            table.insert(cup.content, "говядина")
            cup.actuators = cup.actuators + 1
            return cup
        end        
    },
    {
        name = "grass",
        action = function(cup)
            table.insert(cup.content, "трава")
            cup.actuators = cup.actuators + 1
            return cup
        end
    },
    {
        name = "spices",
        action = function(cup)
            table.insert(cup.content, "специи")
            cup.actuators = cup.actuators + 1
            return cup
        end        
    },
}

function M.run_fobo_conveyour(steps, ...)
    local ready_cups = 0
    local fini_steps = steps + #M.actuators
    local fobo_belt = fifo.construct(#M.actuators)
    local fobo_cup
    for i=1,fini_steps do
        fobo_belt, fobo_cup = belt.do_conveyour_one_step(
            M.actuators, fobo_belt, belt.create_cup(i, ...))
        if fobo_cup then
            ready_cups = ready_cups + 1
            -- print(string.format(
            --     "Step #00000%d: ready cup: number #00000%d with content { %s }",
            --     i, fobo_cup.number, table.concat(fobo_cup.content, ",")))
        else
            -- print(string.format("Step #0000%d", i))
        end
    end
    return ready_cups
end

local steps = 0
local content = {}
print("fobo args:")
if #arg > 0 then
    steps = tonumber(arg[1])
    print("\tsteps = " .. tostring(steps))
end
for i=2,#arg do
    table.insert(content, arg[i])
end
print("\tcontent = " .. table.concat(content, ", "))

local t1 = clock.monotonic64()
local ready_cups = M.run_fobo_conveyour(steps, unpack(content))
local t2 = clock.monotonic64()
local dt = tonumber(t2-t1) / 1e9
local cps = ready_cups/dt
print(string.format("Ready cups: %d at %.3f sec with CPS: %.1f",
    ready_cups, dt, cps))

return M