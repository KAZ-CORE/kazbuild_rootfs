local host = require("host")
local std = require("std")
local host_rootfs = {}


function host_rootfs.proot_manual(addr, full_command, mode)
    if not host.find_pkg("proot") then
        print("Plase install proot")
        os.exit(1)
    end

    return host.shell(
        "proot -0 -r " .. std.quote(addr) .. ' '
        .. full_command
        ,mode
    )

end

function host_rootfs.proot(addr, command, mode)
    if not host.find_pkg("proot") then
        print("Plase install proot")
        os.exit(1)
    end

    return host.shell(
        "proot -0 -r " .. std.quote(addr) ..
        " -w /root /bin/sh -c " .. std.quote(command),
        mode
    )
end

host_rootfs.chroot = {}
host_rootfs.chroot.data = {}

function host_rootfs.chroot.init(addr)

    if not host.is_root() then
        print("Root privileges are required")
        return false, nil
    end

    local success, result = host_rootfs.chroot.exit()

    if not success then
        return false, result
    end

    host_rootfs.chroot.data.path_root = std.quote(addr)

    return host.shell(
        "mount -t proc proc " .. host_rootfs.chroot.data.path_root .. "/proc && " ..
        "mount --rbind /dev " .. host_rootfs.chroot.data.path_root .. "/dev && " ..
        "mount --make-rslave " .. host_rootfs.chroot.data.path_root .. "/dev && " ..
        "mount --rbind /sys " .. host_rootfs.chroot.data.path_root .. "/sys && " ..
        "mount --make-rslave " .. host_rootfs.chroot.data.path_root .. "/sys",
        'r'
    )
end

function host_rootfs.chroot.exit()

    if not host.is_root() then
        print("Root privileges are required")
        return false, nil
    end

    local root = host_rootfs.chroot.data.path_root

    if not root then
        return true
    end

    return host.shell(
        "if mountpoint -q " .. root .. "/dev; then umount -R " .. root .. "/dev || exit 1; fi; " ..
        "if mountpoint -q " .. root .. "/sys; then umount -R " .. root .. "/sys || exit 1; fi; " ..
        "if mountpoint -q " .. root .. "/proc; then umount -R " .. root .. "/proc || exit 1; fi",
        'r'
    )
end

function host_rootfs.chroot.exec(arg_nil,command,mode)

    if not host.find_pkg("chroot") then
        print("Please install coreutils")
        return false
    end

    if not host.is_root() then
        print ("Root privileges are required")
        return false,nil
    end

    return host.shell(
        "chroot " .. host_rootfs.chroot.data.path_root .. " /bin/sh -c " .. std.quote(command),
        mode
    )

end

return host_rootfs
