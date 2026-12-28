local ghost = {}

function ghost.init (host_rootfs, addr)
	ghost.data = {
		host_rootfs = host_rootfs,
		addr = addr
	}
end

function ghost.shell(command,mode)
	return ghost.data.host_rootfs(ghost.data.addr,command,mode)
end

return ghost
