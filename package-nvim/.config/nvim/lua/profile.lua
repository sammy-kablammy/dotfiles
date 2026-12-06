-- Currently there is no fancy output. just open the log file, sort it
--     :%!sort -h
-- and read what you can from that

local M = {}

local profile_log_name = "/tmp/sam_nvim_profile_logs"

local logfile
local profile_info

M.ignore = function(function_name)
    -- By default, ignore builtin lua functions (their names start with "@vim")
    return string.find(function_name, "@vim") ~= nil
end

local on_call = function(function_name)
    if M.ignore(function_name) then
        return
    end

    profile_info[function_name] = {}
    profile_info[function_name].call_time = vim.uv.hrtime()
    -- logfile:write("Called function " .. function_name .. " at time " .. profile_info[function_name].call_time .. "\n")
end

local on_return = function(function_name)
    if M.ignore(function_name) then
        return
    end

    if profile_info[function_name] == nil then
        -- (this happens for internal profiling functions sometimes, i don't really care)
        logfile:write("Profile info nil for '" .. function_name .. "'\n")
        return
    end
    if profile_info[function_name].call_time == nil then
        logfile:write("Function '" .. function_name .. "' returned but was never called\n")
        return
    end

    local return_time = vim.uv.hrtime()
    local difference = return_time - profile_info[function_name].call_time

    logfile:write(difference .. "ns for function '" .. function_name .. "'\n")
end

M.profile_start = function()
    profile_info = {}
    logfile = io.open(profile_log_name, "w")
    logfile:write("Profiling start\n")
    debug.sethook(function(data)
        local info = debug.getinfo(2, "nS")
        if info == nil or info.what == nil or info.what ~= "Lua" or info.name == nil then
            return
        end
        local function_name = info.source .. ":" .. info.name
        if data == "call" then
            on_call(function_name)
        elseif data == "return" then
            on_return(function_name)
        end
    end, "cr")
end

M.profile_end = function()
    profile_info = {}
    logfile:write("Profile end\n")
    logfile:close()
    debug.sethook()
end

return M
