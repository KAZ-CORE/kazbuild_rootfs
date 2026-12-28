local host = require("host")
local std = require("std")

local fuse_overlayfs = {}
fuse_overlayfs.data = {}

function fuse_overlayfs.init(path_target, path_work_overlayfs)
    fuse_overlayfs.data.path_lower = path_target
    fuse_overlayfs.data.path_work_overlayfs = path_work_overlayfs
    fuse_overlayfs.data.path_merged = path_work_overlayfs .. '/merged'
    fuse_overlayfs.data.path_work = path_work_overlayfs .. '/work'
    fuse_overlayfs.data.path_upper = path_work_overlayfs .. '/upper'

    fuse_overlayfs.free()

    host.shell(
        "rm -rf " .. fuse_overlayfs.data.path_work_overlayfs .. "/*"
        ,'w'
    )

    host.shell(
        "mkdir -p "
        .. fuse_overlayfs.data.path_merged .. ' '
        .. fuse_overlayfs.data.path_work .. ' '
        .. fuse_overlayfs.data.path_upper .. ' '
        ,'w'
    )
end

function fuse_overlayfs.run()

    host.shell(
        "fuse-overlayfs -o "
        .. "lowerdir=" .. std.quote(fuse_overlayfs.data.path_lower) .. ','
        .. "upperdir=" .. std.quote(fuse_overlayfs.data.path_upper) .. ','
        .. "workdir=" .. std.quote(fuse_overlayfs.data.path_work) .. ' '
        .. std.quote(fuse_overlayfs.data.path_merged)
        ,'w'
    )
end

function fuse_overlayfs.free()
    host.shell(
        "fusermount3 -u " .. fuse_overlayfs.data.path_merged
        .. " && rm -rf " .. fuse_overlayfs.data.path_work_overlayfs,
        'w'
    )
end

return fuse_overlayfs