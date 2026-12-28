
local host = {}

local not_unix_shell = {}

function not_unix_shell.windows()
    -- Undefined
end

local function unix_shell(command,mode)

    if (mode == 'r') then

        local handle = io.popen(command, "r")
        local output = handle:read("*a")
        local success = handle:close()
        return success, output

    end

    if (mode == 'w') then
        return os.execute(command)
    end

end

function host.shell(command, mode)
    return unix_shell(command, mode)
end

function host.is_root()

    local success,result = host.shell("id -u",'r')

    if (success == false) then
        return false
    end

	if (result == '0\n') then
        return true
    else
        return false
    end

end

function host.find_pkg(name)
	local success = host.shell("command -v " .. name,'r')
    if (success == nil) then
        return false
    else
        return true
    end
end

function host.check_uninstalled_pkg(pkgs, show_log)

    local result = {}

    for _,pkg in ipairs(pkgs) do
        local success = host.find_pkg(pkg)
        if (success == false) then
            result[#result+1] = pkg
        end
    end

    if (show_log) then
        if (#result > 0) then

            io.write("Plase install")
            for _,name in ipairs(result) do
                io.write(" " .. name)
            end
            io.write("\n")

        end
    end

    return result
end

return host
