local host = require("host")

local debootstrap = {}

local pkgs_needed = {
    "debootstrap",
    "sh",
    "wget",
    "tar",
    "grep",
    "sed" -- and more
}

local result = host.check_uninstalled_pkg(pkgs_needed,true)

if (#result > 0) then
    os.exit(1)
end

function debootstrap.run(arch, component, variant, include, exclude, suite, path, show_log)

    local command = "debootstrap"

    if arch then
        command = command .. " --arch=" .. arch
    end

    if component then
        command = command .. " --components=" .. component
    end

    if variant then
        command = command .. " --variant=" .. variant
    end

    if include then
        command = command .. " --include=" .. include
    end

    if exclude then
        command = command .. " --exclude=" .. exclude
    end

    if not suite or not path then
        io.stderr:write("E: Missing required argument: SUITE or TARGET\n")
        return false, nil
    end

    command = command .. " " .. suite .. " " .. path

    if not show_log then
        command = command .. " &> /dev/null"
    end

    local success, result = host.shell(command,'w')

    print(command)

    return success, result

end

return debootstrap
