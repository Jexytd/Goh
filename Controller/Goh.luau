local __GH = {
    __DEV = true
}

function __GH:FetchGit(path)
    local gitData = { 
        [1] = "https://raw.githubusercontent.com",
        [2] = "Jexytd",
        [3] = "Goh",
        [4] = "refs/heads",
        [5] = (self.__DEV and "dev") or "main",
        [6] = path or "README.md"
    }
    local url = "";
    for k,v in pairs(gitData) do
        if k == 1 then
            url = url .. v;
        else
            url = url .. "/" .. v;
        end
    end
    local response = request({
        Url = url,
        Method = "GET",
        Headers = {["Content-Type"] = "application/json"}
    });

    return (response.Success and response.Body) or response.StatusMessage
end

function __GH:CheckGame()
    local HttpService = game:GetService("HttpService")
    local GameJSON = HttpService:JSONDecode(self:FetchGit("Model/games.json"))

    if type(GameJSON) ~= "table" or type(GameJSON.games) ~= "table" then
        return false
    end

    local universeId = game.GameId
    local placeId = game.PlaceId

    for _, g in pairs(GameJSON.games) do
        if g.universeid == universeId then

            if not g.multipemaps then
                return { game = g }
            end

            for _, m in pairs(g.maps or {}) do
                if m.placeid == placeId then
                    return { game = g, map = m }
                end
            end

            return { game = g, map = nil }
        end
    end

    return false
end

function __GH:SafeCall(f, ...)
    local args = {...}
    local bool,response = pcall(f, table.unpack(args))

    return (bool and ((response == '' and bool) or response)) or bool;
end

function __GH:hGET(url)
    local response = request({
        Url = url,
        Method = "GET",
        Headers = {['Content-Type'] = "application/json"};
    })

    return (response.Success and response.Body) or response.StatusMessage;
end

function __GH:hPOST(url, metadata)
    local metadata = (type(metadata) == 'table' and game:GetService("HttpService"):JSONEncode(metadata)) or metadata
    local response = request({
        Url = url,
        Method = "POST",
        Headers = {['Content-Type'] = "application/json"},
        Body = metadata
    })

    return (response.Success and response.Body) or response.StatusMessage;
end

return setmetatable({}, {
    __index = function(table, key) 
        return rawget(__GH, key) 
    end, 
    __newindex = function(table, key, val) 
        return print("Failed to add val : " .. tostring(table) .. tostring(key) .. tostring(val))
    end
});