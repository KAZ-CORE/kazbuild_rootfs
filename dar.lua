local host = require("host")
local dar = {}

function dar.create_base(path_base, path_folder)
    host.shell(
        "dar -c " .. path_base .. ' '
        .. "-R " ..  path_folder .. ' '
        .. "-A + -8 sig"
        ,'w'
    )
end

function dar.create_patch(path_patch, path_folder_changed, base_snapshot)
    host.shell(
        "dar -c " .. path_patch .. ' '
        .. "-R " .. path_folder_changed .. ' '
        .. "-A " .. base_snapshot .. " -z"
        ,'w'
    )
end

function dar.apply_patch(path_patch, path_folder)
    host.shell(
        "dar -x " .. path_patch .. ' '
        .. "-R " .. path_folder .. " -wa" 
        ,'w'
    )
end

return dar