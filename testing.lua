local host = require('host')
local host_rootfs = require('host_rootfs')
local ghost = require('ghost')
local apt = require('apt')
local std = require('std')

local debootstrap = require('debootstap')


local path_rootfs = "test_rootfs"

local result = host.shell(
    "find " .. std.quote(path_rootfs) .. " >/dev/null 2>&1"
    ,'r'
)

if result == nil then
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

host_rootfs.chroot.init(path_rootfs)
host_rootfs.chroot.exec(nil,"bash",'w')
ghost.init(host_rootfs.chroot.exec, path_rootfs)
host_rootfs.chroot.exit()
apt.init(ghost)

apt.install("nano",'w')
