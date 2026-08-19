Name = "steam"
NamePretty = "Steam Games Launcher"
Icon = "steam"
Terminal = false
Cache = true
-- for the most part, available steam games should not be changing much
-- only time it changes is when games removed or downloaded
-- restarting the computer is a good time to refresh the list of game
-- restart elephant if want the steam games list to restart immediately
Action = "%VALUE%"

Home = os.getenv("HOME")
SteamAppInfoLocations = { Home .. "/.steam/steam/steamapps/" }
-- list of all possible locations for steam games
-- first one is default location, add more locations if you have multiple locations you have steam games, like a seperate games drive
SteamIconLocation = Home .. "/.local/share/icons/hicolor/32x32/apps/"
DefaultGameIcon = "steam"
-- It seems game icons only exist when ask steam to create a desktop shortcut (deleting the desktop shortcut still keeps the icon in the system)
-- location seems to be $HOME/.local/share/icons/hicolor/32x32/apps/ for all games? Hopefully
IgnoreAppID = { "1070560", "1391110", "228980", "4183110", "1493710" }
-- appid for steam linux runtimes, proton and more, is not comprehensive
-- feel free to add if you find stuff you don't want showing up

local function readlines(file)
    local f = io.open(file, "r")
    if f == nil then
        print("Unable to open file:" .. file)
        return nil
    end

    local app = {}
    for _ = 1, 5 do
        -- no need to read all lines, just first 5
        local line = f:read("*l") -- read line (skipping end of line char)
        for key, value in line:gmatch('"([^"]+)"%s+"([^"]+)"') do
            -- matches 2 parts inside " " in a line. Luckily steam puts "" arounds their info, so we use that to find our data
            app[key] = value
        end
    end
    f:close()
    return app
end

-- Checks if the appid needs to be ignored. Ignore means not adding to entries.
-- returns true to ignore, else false
local function ignoreAppid(appid)
    for _, id in ipairs(IgnoreAppID) do
        if appid == id then
            return true
        end
    end
    return false
end

-- Checks if the icon for a game exists. Game is specified using its appid
-- if icon file found, then return icon name for the app. Otherwise returns the default game icon.
local function iconToUse(appid)
    local appIcon = "steam_icon_" .. appid
    local iconFile = SteamIconLocation .. appIcon .. ".png"
    local f = io.open(iconFile, "r")
    -- if able to open, then icon exists
    if f then
        f:close()
        return appIcon
    end
    return DefaultGameIcon
end

function GetEntries()
    local dirs_to_look = ""
    for _, dir in ipairs(SteamAppInfoLocations) do
        dirs_to_look = dirs_to_look .. dir .. " "
        -- end up adding an extra space at the end, doesn't affect the find command
    end
    local command = "find " .. dirs_to_look .. " -maxdepth 1".. " -name '*.acf'"
    local handle = io.popen(command)
    if handle == nil then
        print("Did not expect command: " .. command .. ", to return nil")
        return {}
    end


    local entries = {}

    for file in handle:lines() do
        local appInfo = readlines(file)
        if appInfo == nil then
            print("Expected function readlines to not return nill")
            return {}
        end
        local key1 = "appid"
        local key2 = "name"
        local appid = appInfo[key1]
        local name = appInfo[key2]

        -- Filter out steam runtimes as those aren't games
        if ignoreAppid(appid) then goto continue end

        local icon = iconToUse(appid)
        table.insert(entries, { Text = name, Value = "steam steam://run/" .. appid, Icon = icon })

        ::continue::
    end

    handle:close()

    return entries
end
