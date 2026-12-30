local clean = {}
clean.data = {}

local host_rootfs = require('host_rootfs')
local ghost = require('ghost')
local apt = require('apt')
local std = require('std')


function clean.init_chroot(addr)
    host_rootfs.chroot.init(addr)
    clean.init(host_rootfs.chroot.exec, addr)
end

function clean.init(host_rootfs, addr)
    clean.data.addr = addr
    ghost.init(host_rootfs, clean.data.addr)
    apt.init(ghost) 
end

function clean.exit_chroot()
    host_rootfs.chroot.exit()
end

function clean.apt()
    apt.clean('w')
end

function clean.tmpdir()
    local root = clean.data.addr

    return ghost.shell(
        "find " ..
        std.quote(root .. "/tmp") .. " " ..
        std.quote(root .. "/var/tmp") .. " " ..
        std.quote(root .. "/root/.cache") .. " " ..
        std.quote(root .. "/var/lib/systemd/coredump") .. " " ..
        std.quote(root .. "/var/cache/apt/archives") .. " " ..
        std.quote(root .. "/var/crash") .. " " ..
        std.quote(root .. "/var/log") ..
        " -mindepth 1 -delete"
    )
end

function clean.all_chroot(addr)
    clean.init_chroot(addr)
    clean.apt()
    clean.tmpdir()
    clean.exit_chroot()
end

function clean.all(host_rootfs, addr)
    clean.init(host_rootfs, addr)
    clean.apt()
    clean.tmpdir()
end


return clean