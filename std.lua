local std = {}

function std.quote(value)
    return '"' .. value:gsub('\\', '\\\\'):gsub('"', '\\"') .. '"'
end

function std.data_store(pathfile, data)

    local file = io.open(pathfile, "w")

    file:write("return " .. require("serpent").block(data))
    file:close()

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
