-- Blue Loader (fixed for sevi0306 / BluZ)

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

local fetcher = {}
local urls = {}

-- Environment setup
local _ENV = (getgenv or getrenv or getfenv)()

-- Base URLs (fixed raw URL)
urls.Owner = "https://raw.githubusercontent.com/sevi0306/"
urls.Repository = urls.Owner .. "BluZ/main/"
urls.Translator = urls.Repository .. "Translator/"
urls.Utils = urls.Repository .. "Utils/"

-- Debounce to prevent rapid execution
do
    local last_exec = _ENV.rz_execute_debounce
    if last_exec and (tick() - last_exec) <= 5 then
        return
    end
    _ENV.rz_execute_debounce = tick()
end

-- Queue teleport if executor supports it
do
    local executor = syn or fluxus
    local queueTeleport = queue_on_teleport or (executor and executor.queue_on_teleport)

    if not _ENV.rz_added_teleport_queue and type(queueTeleport) == "function" then
        local ScriptSettings = {...}
        local SettingsCode = ""

        _ENV.rz_added_teleport_queue = true

        local success, encoded = pcall(function()
            return game:GetService("HttpService"):JSONEncode(ScriptSettings)
        end)

        if success and encoded then
            SettingsCode = "unpack(game:GetService('HttpService'):JSONDecode('" .. encoded .. "'))"
        end

        pcall(queueTeleport, ("loadstring(game:HttpGet('%smain.luau'))(%s)"):format(urls.Repository, SettingsCode))
    end
end

-- Error handling
do
    if _ENV.rz_error_message then
        _ENV.rz_error_message:Destroy()
    end

    local identifyExecutor = identifyexecutor or function() return "Unknown" end

    local function createError(text)
        _ENV.loadedFarm = nil
        _ENV.OnFarm = false

        local msg = Instance.new("Message", workspace)
        msg.Text = string.gsub(text, urls.Owner, "")
        _ENV.rz_error_message = msg

        error(text, 2)
    end

    local function formatUrl(url)
        for key, path in urls do
            if url:find("{" .. key .. "}") then
                return url:gsub("{" .. key .. "}", path)
            end
        end
        return url
    end

    function fetcher.get(url)
        local success, response = pcall(function()
            return game:HttpGet(formatUrl(url))
        end)
        if success then
            return response
        else
            createError(string.format("[1] [%s] failed to fetch: %s\n>>%s<<", identifyExecutor(), url, response))
        end
    end

    function fetcher.load(url, concat)
        local raw = fetcher.get(url) .. (concat or "")
        local func, err = loadstring(raw)
        if type(func) ~= "function" then
            createError(string.format("[2] [%s] syntax error: %s\n>>%s<<", identifyExecutor(), url, err))
        end
        return func
    end
end

-- Check if current place matches the script
local function IsPlace(script)
    return (script.PlacesIds and table.find(script.PlacesIds, game.PlaceId)) or (script.GameId and script.GameId == game.GameId)
end

-- Execute the script for the current place
for _, script in pairs(Scripts) do
    if IsPlace(script) then
        return fetcher.load("{Repository}Games/" .. script.UrlPath)(fetcher, ...)
    end
end
