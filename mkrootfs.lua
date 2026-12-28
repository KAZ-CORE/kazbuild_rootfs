local host = require("host")
local debootstrap = require("debootstap")

local addr = "./rootfs"

debootstrap.run(
    "amd64",
    nil,
    "minbase",
    nil,
    nil,
    "stable",
    addr,
    true
)