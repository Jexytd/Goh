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

function __GH:CheckGame(id)
    local GameJSON = game:GetService("HttpService"):JSONDecode(self:FetchGit("Model/games.json"))

    if type(GameJSON) ~= "table" then return false end;

    for k,v in pairs(GameJSON['games']) do
        if v.id == id then
            return true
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

local GH = {}
setmetatable(GH, {
    __index = function(table, key) 
        return rawget(__GH, key) 
    end, 
    __newindex = function(table, key, val) 
        return print("Failed to add val : " .. tostring(table) .. tostring(key) .. tostring(val))
    end
});

return GH

-- EXAMPLE
-- local response = GH:CheckGame(game.PlaceId)
-- print(response)

-- local a = function(b, c)
--     -- return GH:hPOST("localhost/Goh/Api/Game.php", {["id"] = game.PlaceId, ["action"]="delete"})
--     return GH:CheckGame(game.PlaceId)
-- end

-- local response = GH:SafeCall(a, 1, 2);
-- print(response)
