local apt = require("apt")
local ghost = require("ghost")
local host_rootfs = require("host_rootfs")
local debootstrap = require("debootstap")
local fuse_overlayfs = require("fuse_overlayfs")
local rsync = require("rsync")
local host = require("host")
local std = require("std")
local dar = require("dar")

local sys_conf = {}
sys_conf.data = {}

function sys_conf.init(path_base, path_patch, name_patch, path_work_overlayfs)
    sys_conf.data.path_base = path_base
    sys_conf.data.path_source = path_work_overlayfs .. "/merged"
    sys_conf.data.path_patch = path_patch
    sys_conf.data.name_patch = name_patch
    sys_conf.data.path_work_overlayfs = path_work_overlayfs
end

function sys_conf.mkbase(name, arch)
    debootstrap.run(
        arch,
        nil,
        "minbase",
        nil,
        nil,
        "stable",
        name,
        true
    )
end

local inited_apt = false
local inited_ghost = false

local function init_ghost(path)
    if inited_ghost then 
        return
    end

    ghost.init(host_rootfs.proot,path)
    inited_ghost = true
end

local function init_apt()
    if inited_apt then 
        return
    end

    init_ghost(sys_conf.data.path_base)

    apt.init(ghost)
    inited_apt = true
end

local function install_pkg(pkg)
    init_apt()
    apt.install(pkg,'w')
end

local function remove_pkg(pkg)
    init_apt()
    apt.remove(pkg,'w')
end

function sys_conf.setup_openbox()
    install_pkg("openbox")
end


function sys_conf.setup_app(pkg)
    install_pkg(pkg)
end

function sys_conf.run()
    fuse_overlayfs.init(
        sys_conf.data.path_base,
        sys_conf.data.path_work_overlayfs
    )   
    fuse_overlayfs.run()
end

function sys_conf.get_shell()
    init_ghost(sys_conf.data.path_source)
    ghost.shell("bash",'w')
end

function sys_conf.run_command(command, mode)
    init_ghost(sys_conf.data.path_source)
    ghost.shell(
        command,
        mode
    )
end

function sys_conf.run_gui_app(name_app)
 
      local command =
        " -w / -b /tmp/.X11-unix "
        .. "-b " .. std.quote("${XAUTHORITY:-$HOME/.Xauthority}:/tmp/.Xauthority") .. ' '
        .. "/usr/bin/env -i "
        .. "PATH=/usr/bin:/bin "
        .. "HOME=/root "
        .. "DISPLAY=" .. std.quote("$DISPLAY") .. ' '
        .. "XAUTHORITY=/tmp/.Xauthority "
        .. "LANG=C.UTF-8 "
        .. std.quote(name_app)

    print("proot -0 -r "  .. std.quote(sys_conf.data.path_source) .. command)

    host_rootfs.proot_manual(
        sys_conf.data.path_source,
        command
        ,'w'
    )


end

function sys_conf.export()
    print("Create Patch")
    rsync.run(
        sys_conf.data.path_base,
        sys_conf.data.path_source,
        sys_conf.data.path_patch .. '/' .. sys_conf.data.name_patch .. ".patch",
        "-aHAXS --numeric-ids --delete --checksum"
    )

    print("Create Restore Patch")
    rsync.run(
        sys_conf.data.path_source,
        sys_conf.data.path_base,
        sys_conf.data.path_patch .. '/' .. sys_conf.data.name_patch .. ".restore.patch",
        "-aHAXS --numeric-ids --delete --checksum"
    )

    fuse_overlayfs.free()
end

function sys_conf.export_dar()
    print("Create BASE...")
    dar.create_base(
        "base", 
        sys_conf.data.path_base
    )

    print("Create PATCH...")
    dar.create_patch(
        "patch",
        sys_conf.data.path_source,
        "base"
    )

end


return sys_conf
