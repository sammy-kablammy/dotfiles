-- This is basically done, just need to parse output. Try sourcing this file



local profile_log_name = "/tmp/sam_nvim_profile_logs"
local log = io.open(profile_log_name, "w")
log:write("Profiling start\n")

local profile_info = {}

on_call = function(function_name)
    profile_info[function_name] = {}
    profile_info[function_name].call_time = vim.uv.hrtime()
    -- log:write("Function " .. function_name .. " called at time " .. profile_info[function_name].call_time .. "\n")
end

on_return = function(function_name)
    if profile_info[function_name].call_time == nil then
        log:write("Function '" .. function_name .. "' returned but was never called\n")
        return
    end

    local return_time = vim.uv.hrtime()
    local difference = return_time - profile_info[function_name].call_time

    log:write(difference .. "ns for function '" .. function_name .. "'\n")
end

debug.sethook(function(data)
    local info = debug.getinfo(2, "nS")
    if info == nil or info.what == nil or info.what ~= "Lua" then
        return
    end
    local function_name = info.source .. ":" .. info.name
    if data == "call" then
        on_call(function_name)
    elseif data == "return" then
        on_return(function_name)
    end
end, "cr")

helper = function()
    local i = 0
    while i < 10 do
        i = i + 1
    end
    return vim.v.lang
end
test = function()
    print("Test function")
    local res = helper()
    print("result is", res)
end
test()

log:close()
debug.sethook()
