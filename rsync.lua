local host = require("host")
local std = require("std")
local rcync = {}

function rcync.run(destination, source, batch, flags)
    host.shell(
        "rsync " .. flags .. ' '
        .. "--exclude='/proc/***' "
        .. "--exclude='/sys/***' "
        .. "--exclude='/dev/***' "
        .. "--exclude='/run/***' "
        .. "--exclude='/tmp/***' "
        .. "--exclude='/var/tmp/***' "
        .. "--exclude='/var/log/***' "
        .. "--exclude='/var/cache/***' "
        .. "--exclude='/var/run/***' "
        .. "--exclude='/var/lock/***' "
        .. "--exclude='/mnt/***' "
        .. "--exclude='/media/***' "
        .. "--exclude='/lost+found/***' "
        .. "--only-write-batch=" .. std.quote(batch) .. ' '
        .. std.quote(source .. '/') .. ' '
        .. std.quote(destination .. '/') .. ' '
        ,'w'
    )
end

return rcync