local host = require('host')
local host_rootfs = require('host_rootfs')
local ghost = require('ghost')
local apt = require('apt')

local path_rootfs = "test"


host_rootfs.chroot.init(path_rootfs)
ghost.init(host_rootfs.chroot.exec, path_rootfs)
host_rootfs.chroot.exit()
apt.init(ghost)

apt.install("nano",'w')

os.exit(0)

local debootstrap = require('debootstap')

debootstrap.run(
    "amd64",
    "main",
    "minbase",
    nil,
    nil,
    "stable",
    "test",
    true
)