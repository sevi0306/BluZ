-- BluZ Loader v2 (sevi0306)

-- Scripts configuration
local Scripts = {
    {
        PlacesIds = {2753915549, 4442272183, 7449423635},
        UrlPath = "BloxFruits.luau"
    },
    {
        PlacesIds = {10260193230},
        UrlPath = "MemeSea.luau"
    }
}

-- GitHub URLs
local RepoOwner = "https://raw.githubusercontent.com/sevi0306/BluZ/main/"

-- Simple fetcher
local function fetchScript(path)
    local url = RepoOwner .. "Games/" .. path
    local success, result = pcall(function()
        return game:HttpGet(url)
    end)
    if success then
        local func, err = loadstring(result)
        if func then
            return func
        else
            error("[BluZ Loader] Syntax error in script: "..path.."\n"..tostring(err))
        end
    else
        error("[BluZ Loader] Failed to fetch script: "..path.."\n"..tostring(result))
    end
end

-- Check if the current place matches
local function isCurrentPlace(script)
    if script.PlacesIds then
        return table.find(script.PlacesIds, game.PlaceId) ~= nil
    elseif script.GameId then
        return script.GameId == game.GameId
    end
end

-- Execute the correct script for this place
for _, script in pairs(Scripts) do
    if isCurrentPlace(script) then
        print("[BluZ Loader] Loading script:", script.UrlPath)
        fetchScript(script.UrlPath)()
        break
    end
end
