local std = require("std")

local apt = {}

function apt.init(ghost)
	apt.ghost = ghost
end


function apt.set_manual_mirror(name,text_deb822)
    command = "mkdir -p ./rootfs/etc/apt/sources.list.d && cat > ./rootfs/etc/apt/sources.list.d/" .. name .. ".source <<'EOF'\n" .. text_deb822 .. "EOF\n"

    return apt.ghost.shell(command, 'w')
end

function apt.set_mirror(name, types, urls, suites, components, signed_by)
    command = "mkdir -p ./rootfs/etc/apt/sources.list.d && cat > ./rootfs/etc/apt/sources.list.d/" .. name .. ".source <<'EOF'\n"

    if not types or not urls or not suites then
        return false, nil
    end

    command = command .. "Types: " .. types .. '\n'
    command = command .. "URIs: " .. urls .. '\n'
    command = command .. "Suites: " .. suites .. '\n'

    if components then
        command = command .. "Components: " .. components .. '\n'
    end

    if signed_by then
        command = command .. "Signed-By: " .. signed_by .. '\n'
    end

    command = command .. "EOF"

    return apt.ghost.shell(command, 'w')

end

function apt.update(mode)
	apt.ghost.shell("apt update", mode)
end

function apt.clean(mode)
    apt.ghost.shell("apt clean", mode)
end

function apt.upgrade(mode)
    apt.ghost.shell("apt upgrade", mode)
end

function apt.has_pkg(name)
    local success = apt.ghost.shell(
        "apt-cache policy " .. std.quote(name) ..
        " | grep -qE 'Candidate: [^ (]'",
        "r"
    )

    return success == true
end

function apt.install(name_pkgs,mode)
    if not apt.has_pkg(name_pkgs) then
        print("Not found " .. name_pkgs)
        return
    end

	apt.ghost.shell("apt install " .. name_pkgs .. " -y", mode)
end

function apt.remove(name_pkgs,mode)
    if not apt.has_pkg(name_pkgs) then
        print("Not found " .. name_pkgs)
        return
    end

	apt.ghost.shell("apt remove " .. name_pkgs .. " -y", mode)
end

return apt
