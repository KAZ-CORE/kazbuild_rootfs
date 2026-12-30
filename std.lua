local std = {}

function std.quote(value)
    return '"' .. value:gsub('\\', '\\\\'):gsub('"', '\\"') .. '"'
end

function std.data_store(pathfile, data)

    local file, err = io.open(pathfile, "w")

    if not file then
        error(
            "Cannot open " .. pathfile .. ": " .. tostring(err),
            2
        )
    end

    local ok, write_err = file:write(
        "return " .. require("serpent").block(data)
    )

    if not ok then
        file:close()
        error(write_err, 2)
    end

    file:close()

    return true
end

function insert(data, value, capacity)
    for i = 1, capacity do
        if data[i] == nil then
            data[i] = value
            return i
        end
    end

    capacity = capacity + 1
    data[capacity] = value

    return capacity
end

return std
