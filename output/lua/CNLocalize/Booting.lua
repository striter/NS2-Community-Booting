
if Client then

    --local function OnConsoleHttp(url)
    --    Shared.Message("Pending:" .. url)
    --    Shared.SendHTTPRequest(url,"GET",{},function(response)
    --        Shared.Message(response) 
    --    end)
    --end
    --
    --Event.Hook("Console_http", OnConsoleHttp)


    --Core
    if not Locale.kTranslateMessage then
        Locale.kTranslateMessage = {}
        Locale.kLocales = {}
    end
    -- The official zhCN strings ship nearly complete, so the tables below only fill its gaps.
    local isChineseLocalization
    local function IsChineseLocalization()
        if isChineseLocalization == nil and Client.GetOptionString then
            isChineseLocalization = Client.GetOptionString("locale", "enUS") == "zhCN"
        end
        return isChineseLocalization == true
    end

    local kCommunityGuides = {
        zhCN = {
            mainPulloutTitle = "欢迎来到<物竞天择2中国社区>",
            subPulloutTitle = "点击查看指南",

            urlTitle = "物竞天择2中国社区 - 指南",
            url = "https://docs.qq.com/doc/DUFlBR0ZJeFRiRnRi",
        },
        enUS = {
            mainPulloutTitle = "Welcome to <NS2CN>",
            subPulloutTitle = "Click to read Guide",

            urlTitle = "<NS2CN> Community Guide",
            url = "https://docs.qq.com/doc/DUFVkbnBiSlVMb3Nx",
        },
    }
    Locale.kCommunityGuideTable = setmetatable({}, {
        __index = function(_, key)
            return (IsChineseLocalization() and kCommunityGuides.zhCN or kCommunityGuides.enUS)[key]
        end,
    })

    Script.Load("lua/CNLocalize/CNStringsMenu.lua")
    ModLoader.SetupFileHook("lua/Locale.lua", "lua/CNLocalize/CNStrings.lua", "post")

    --Locations
    Locale.kTranslateLocations = {}
    ModLoader.SetupFileHook("lua/Locale.lua", "lua/CNLocalize/CNLocations.lua", "post")
    function Locale.ResolveLocation(input)
        if not IsChineseLocalization() then return input end
        return Locale.kTranslateLocations[input] or input
    end

    local baseResolveString = Locale.ResolveString
    local function CNLocalizeResolve(input)
        if not input then return "" end

        local resolvedString = IsChineseLocalization() and rawget(Locale.kTranslateMessage, input) or nil
        resolvedString = resolvedString or rawget(Locale.kLocales, input)
        return resolvedString or baseResolveString(input)
    end
    Locale.ResolveString = CNLocalizeResolve

    local baseTryResolveString = Locale.TryResolveString
    local function CNLocalizeTryResolve(input)
        if input then
            local resolvedString = IsChineseLocalization() and rawget(Locale.kTranslateMessage, input) or nil
            resolvedString = resolvedString or rawget(Locale.kLocales, input)
            if resolvedString then
                return true, resolvedString
            end
        end
        if baseTryResolveString then
            return baseTryResolveString(input)
        end
        return false, nil
    end
    Locale.TryResolveString = CNLocalizeTryResolve

    local function TryLocalizedName(localeKey)
        local resolvedName = CNLocalizeResolve(localeKey)
        if type(resolvedName) ~= "string" or resolvedName == localeKey or resolvedName == "NO STRING" then
            return nil
        end
        return resolvedName
    end

    local function ResolveMissingDisplayKey(rawKey)
        local resolvedName = TryLocalizedName(rawKey)
        if resolvedName then
            return resolvedName
        end
        -- Enum names arrive in camel case while locale keys use upper snake case.
        local snakeKey = string.upper((string.gsub(rawKey, "(%l)(%u)", "%1_%2")))
        if snakeKey ~= rawKey then
            resolvedName = TryLocalizedName(snakeKey)
            if resolvedName then
                return resolvedName
            end
            local bareKey = (string.gsub(snakeKey, "_", ""))
            resolvedName = TryLocalizedName(bareKey)
            if resolvedName then
                return resolvedName
            end
        end
        return rawKey
    end

    local function StripMissingDisplayPrefix(displayName)
        if type(displayName) ~= "string" or string.byte(displayName) ~= 35 then
            return displayName
        end
        return ResolveMissingDisplayKey(string.sub(displayName, 2))
    end

    local baseGetDisplayNameForTechId = GetDisplayNameForTechId
    function GetDisplayNameForTechId(techId, defaultText)
        return StripMissingDisplayPrefix(baseGetDisplayNameForTechId(techId, defaultText))
    end

    local baseGetDisplayNameForAlert = GetDisplayNameForAlert
    function GetDisplayNameForAlert(techId, defaultText)
        return StripMissingDisplayPrefix(baseGetDisplayNameForAlert(techId, defaultText))
    end

    ModLoader.SetupFileHook("lua/Hud2/topBar/GUIHudRTCount.lua", "lua/CNLocalize/Hud2/GUIHudRTCount.lua", "post")
    ModLoader.SetupFileHook("lua/GUIMinimap.lua", "lua/CNLocalize/GUIMinimap.lua", "post")
    ModLoader.SetupFileHook("lua/GUIUnitStatus.lua", "lua/CNLocalize/GUIUnitStatus.lua", "replace")
    ModLoader.SetupFileHook("lua/Player_Client.lua", "lua/CNLocalize/Player_Client.lua", "post")
    ModLoader.SetupFileHook("lua/PhaseGate.lua", "lua/CNLocalize/PhaseGate.lua", "post")
    ModLoader.SetupFileHook("lua/Observatory.lua", "lua/CNLocalize/Observatory.lua", "post")
    ModLoader.SetupFileHook("lua/TunnelEntrance.lua", "lua/CNLocalize/TunnelEntrance.lua", "post")
    ModLoader.SetupFileHook("lua/GUIHiveStatus.lua", "lua/CNLocalize/GUIHiveStatus.lua", "post")
    ModLoader.SetupFileHook("lua/Hud/Commander/MarineGhostModel.lua", "lua/CNLocalize/MarineGhostModel.lua", "post")
    ModLoader.SetupFileHook("lua/TeamMessenger.lua", "lua/CNLocalize/TeamMessenger.lua", "replace")

    -- Name Fix
    ModLoader.SetupFileHook("lua/menu2/MenuUtilities.lua", "lua/CNLocalize/MenuUtilities.lua", "post")

    Script.Load("lua/CNLocalize/Signature.lua")
    ModLoader.SetupFileHook("lua/menu2/MenuData.lua", "lua/CNLocalize/MenuData.lua", "post")
    ModLoader.SetupFileHook("lua/menu2/NavBar/Screens/Options/GUIMenuOptions.lua", "lua/CNLocalize/GUI/GUIMenuOptions.lua", "post")

    --Additional Localizes
    ModLoader.SetupFileHook("lua/GUIGameEndStats.lua", "lua/CNLocalize/GUIGameEndStats.lua", "replace" )
    ModLoader.SetupFileHook("lua/GUIDeathStats.lua", "lua/CNLocalize/GUIDeathStats.lua", "replace" )
    ModLoader.SetupFileHook("lua/ConfigFileUtility.lua", "lua/CNLocalize/ShineExtensions.lua", "post" )        --Shine localizes
    ModLoader.SetupFileHook("lua/GUIWaypoints.lua", "lua/CNLocalize/GUIWaypoints.lua", "post" )
    ModLoader.SetupFileHook("lua/GUINotifications.lua", "lua/CNLocalize/GUINotifications.lua", "post")

    --Customization
    ModLoader.SetupFileHook("lua/menu2/PlayerScreen/Customize/GUIMenuCustomizeScreen.lua", "lua/CNLocalize/Customize/GUIMenuCustomizeScreen.lua", "replace" )
    ModLoader.SetupFileHook("lua/menu2/PlayerScreen/GUIMenuPlayerScreen.lua", "lua/CNLocalize/Customize/GUIMenuPlayerScreen.lua", "replace" )

    --Menu GUI
    ModLoader.SetupFileHook("lua/menu2/GUIMainMenu.lua", "lua/CNLocalize/GUI/GUIMainMenu.lua", "post")
    ModLoader.SetupFileHook("lua/menu2/NavBar/GUIMenuNavBar.lua", "lua/CNLocalize/GUI/GUIMenuNavBar.lua", "post")
    ModLoader.SetupFileHook("lua/menu2/NavBar/Screens/News/GUIMenuNewsFeedPullout.lua", "lua/CNLocalize/GUI/GUIMenuNewsFeedPullout.lua", "replace")

    --Chat Filter
    Script.Load("lua/CNLocalize/ChatFilters.lua")
    function CNChatFilter(input)
        return string.gsub(input, "%w+",kChatFilters)
    end
    Locale.ChatFilter = CNChatFilter


    --Spectator
    ModLoader.SetupFileHook("lua/GUIAssets.lua", "lua/CNLocalize/InsightFont.lua", "post")
    ModLoader.SetupFileHook("lua/GUIInsight_Location.lua", "lua/CNLocalize/Spectator/GUIInsight_Location.lua", "post")
    ModLoader.SetupFileHook("lua/GUIInsight_TechPoints.lua", "lua/CNLocalize/Spectator/GUIInsight_TechPoints.lua", "replace")
    ModLoader.SetupFileHook("lua/GUIInsight_PlayerFrames.lua", "lua/CNLocalize/Spectator/GUIInsight_PlayerFrames.lua", "replace")


end