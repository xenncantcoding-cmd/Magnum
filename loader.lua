-- Loader for XennSafeMode (split for Delta)
local env = getfenv()
local part1 = game:HttpGet("https://raw.githubusercontent.com/xenncantcoding-cmd/Magnum/refs/heads/main/part1.lua")
local part2 = game:HttpGet("https://raw.githubusercontent.com/xenncantcoding-cmd/Magnum/refs/heads/main/part2.lua")

local fn1 = loadstring(part1)
setfenv(fn1, env)
fn1()

local fn2 = loadstring(part2)
setfenv(fn2, env)
fn2()

print("XennSafeMode loaded")
