local std = require("std")
local apt = require("apt")
local lfs = require("lfs")
local ghost = require("ghost")
local host_rootfs = require("host_rootfs")

local snapshot_model = {}
snapshot_model.apps = {}
snapshot_model.apps.data = {}
snapshot_model.table = {}

function snapshot_model.init(addr)
    host_rootfs.chroot.init(addr)
    ghost.init(host_rootfs.chroot.exec,addr)    
    apt.init(ghost)
end


function snapshot_model.apps.exit()
    host_rootfs.chroot.exit()
end

function snapshot_model.table.create(elements)
    
    if elements then 
        return {
            elements = elements,
            num = #elements
        }
    end

    return nil

end

function snapshot_model.table.insert(table, value)
    local path_element = std.insert(
        table.elements,
        value,
        table.num
    )

    if path_element > table.num then
        table.num = path_element
    end

    return path_element
end

function snapshot_model.table.remove(table, path_element)
    if path_element < 1 or path_element > table.num then
        return false
    end

    table.elements[path_element] = nil
    return true
end

function snapshot_model.apps.run(table_apps, path_rootfs)

    snapshot_model.init(path_rootfs)

    snapshot_model.apps.data.table_apps = table_apps
    snapshot_model.apps.data.path_metadata = path_rootfs .. "/metadata.lua"

    local attr = lfs.attributes(snapshot_model.apps.data.path_metadata)

    local metadata = nil

    if attr and attr.mode == "file" then
        metadata = dofile(snapshot_model.apps.data.path_metadata)
    end


    if metadata then
        for _, app in ipairs(snapshot_model.apps.data.table_apps.elements) do
            if not find_match(metadata.table_apps.elements, app) then
                install_by_source(app[1],app[2])
            end
        end

        for _, meta in ipairs(metadata.table_apps.elements) do
            if not find_match(snapshot_model.apps.data.table_apps.elements, meta) then
                remove_by_source(meta[1],meta[2])
            end
        end

    else

        for _, app in ipairs(snapshot_model.apps.data.table_apps.elements) do
            install_by_source(app[1], app[2])
        end
    end

    std.data_store(snapshot_model.apps.data.path_metadata, snapshot_model.apps.data)
end

function find_match(table, value)
    for _, e in ipairs(table) do
        if (e[1] == value[1] and e[2] == value[2]) then
            return true
        end
    end

    return false
end

function install_by_source(source,name)
    if (source == "apt") then
        apt.install(name,'w')
        print("installed " .. name)
    end 
end 


function remove_by_source(source,name)
    if (source == "apt") then
        apt.remove(name,'w')
        print("removed " .. name)
    end 
end 



return snapshot_model
