local host = require('host')
local host_rootfs = require('host_rootfs')
local ghost = require('ghost')
local std = require('std')
local snapshot_model = require('snapshot_model')

local debootstrap = require('debootstap')


local path_rootfs = "test_rootfs"

local result = host.shell(
    "test -d " .. std.quote(path_rootfs),
    'r'
)

if result == nil then
    print("Making new rootfs..")
    debootstrap.run(
        "amd64",
        "main",
        "minbase",
        nil,
        nil,
        "stable",
        path_rootfs,
        true
    )
end


snapshot_model.init(path_rootfs)

local table_apps = snapshot_model.table.create(
    {
        {"apt", "nano"},
        {"apt" ,"fastfetch"}
    }
)

snapshot_model.apps.run(
    table_apps,
    path_rootfs
)