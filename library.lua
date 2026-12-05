-- ZANJI v17.1: uniform 10px desktop / 8px mobile card gaps; remove empty column spacers.
-- ZANJIHUB UI LIBRARY V13.00 | dual per-row Pick-Up / Place inputs
-- ZANJI V11.38: All AddLabel status cards center vertically by default.
-- ZANJI V11.35: restored original unmodified groupbox header/layout from original user library.
-- ZANJI V11.31: responsive key UI text, groupbox headers, and footer without bullet.
-- ZANJIHUB Obsidian V11.33: centered status cards and grouped icon/title headers.
local cloneref = (cloneref or clonereference or function(instance: any)
-- ZANJI V11.32: per-window compact footer font sizing for the ZANJIHUB login.
-- ZANJI V11.37: prevent groupbox title wrapping on first draw and adapt single-sided column width.
-- ZANJI V11.36: responsive minimum window width prevents one-line groupbox titles from wrapping while resizing.
-- ZANJI V11.30: global Fuse-style stable dropdown row recycling; no visible-row rebinding flicker.
-- ZANJI V11.30: smooth circular virtual-row recycling prevents dropdown scroll flicker.
-- ZANJI V11.29: value-dropdown rows support per-option inline inputs with virtualization-safe commit.
-- ZANJI V11.28: exact ZANJIHUB brand colors; InlineInput saved label updates only on commit.
-- ZANJI V11.27: dropdowns support a native inline input using the same field style as AddInput.
-- ZANJI V11.26: rectangular cards/fields use the configured corner radius consistently.
-- ZANJI V11.21: restored V11.16 dropdown renderer; manual refresh only; touch-safe mobile close.
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or toclipboard or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/ronzzofficial/ronzz-loader/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Window = nil,
    WindowContainer = nil,

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),

    Animations = {
        ToggleWindow = false,
        TabSwitch = false,
        Groupbox = false,
        Dropdown = false,
        KeyPicker = false
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = true,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 5,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = {
        -- ZANJI PRO: neutral graphite base + restrained violet accent.
        -- Higher contrast is reserved for interaction/focus states so the UI
        -- stays clean instead of looking neon-heavy.
        BackgroundColor = Color3.fromRGB(10, 12, 17),   -- #0A0C11
        MainColor = Color3.fromRGB(16, 19, 26),         -- #10131A
        AccentColor = Color3.fromRGB(151, 129, 255),    -- #9781FF
        OutlineColor = Color3.fromRGB(39, 45, 58),      -- #272D3A
        FontColor = Color3.fromRGB(242, 244, 248),      -- #F2F4F8
        Font = Font.fromEnum(Enum.Font.GothamMedium),

        RedColor = Color3.fromRGB(244, 96, 112),        -- #F46070
        DestructiveColor = Color3.fromRGB(216, 71, 88), -- #D84758
        DarkColor = Color3.fromRGB(5, 7, 11),           -- #05070B
        WhiteColor = Color3.fromRGB(250, 251, 253),     -- #FAFBFD

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Misc \\--
    ImageManager = CustomImageManager,
    ShowCursorBinding = string.sub(tostring({}), 10),

    Notify = nil, Toggle = nil -- we love luau lsp
}

--// ZANJI layered dark style \\--
-- Global neutral hierarchy used by every standard groupbox/control.
local LayeredStyle = {
    MainBackground = Color3.fromRGB(11, 11, 14),
    Sidebar = Color3.fromRGB(13, 13, 16),
    TopBar = Color3.fromRGB(15, 15, 18),

    OuterBox = Color3.fromRGB(20, 20, 24),
    InnerBox = Color3.fromRGB(15, 15, 18),
    Elevated = Color3.fromRGB(25, 25, 30),

    ControlRow = Color3.fromRGB(24, 24, 29),
    ControlHover = Color3.fromRGB(29, 29, 35),
    InputBox = Color3.fromRGB(19, 19, 23),
    InputHover = Color3.fromRGB(24, 24, 29),

    DropdownRow = Color3.fromRGB(22, 22, 27),
    DropdownHover = Color3.fromRGB(29, 29, 35),
    DropdownSelected = Color3.fromRGB(35, 31, 51),
    DropdownHoverBorder = Color3.fromRGB(92, 80, 140),

    TabHover = Color3.fromRGB(23, 23, 28),
    TabSelected = Color3.fromRGB(32, 29, 45),

    Border = Color3.fromRGB(43, 43, 51),
    BorderStrong = Color3.fromRGB(61, 61, 72),
    Separator = Color3.fromRGB(33, 33, 40),

    MainText = Color3.fromRGB(245, 245, 247),
    SecondaryText = Color3.fromRGB(166, 166, 176),
    MutedText = Color3.fromRGB(112, 112, 122),
}
Library.LayeredStyle = LayeredStyle
-- BEGIN ZANJI SHARED PRESENTATION
-- Pure, bounded display helpers used by all five groups and the live HUD.
Library.ZanjiPresentationVersion = 1
Library.ZanjiPresentationBuild = "2026-11-24-short-status"
function Library:CompactText(value, limit, firstSentence)
    local text = tostring(value or ""):gsub("<[^>]->", "")
        :gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if firstSentence then text = text:match("^(.-[.!?])%s+") or text end
    limit = math.max(4, math.floor(tonumber(limit) or 82))
    local length, invalidAt = utf8.len(text)
    -- Legacy callers may have cut a multibyte pet/plant name mid-character.
    if not length then
        text = text:sub(1, invalidAt - 1):gsub("%s+$", "")
        length = utf8.len(text)
    end
    if length and length > limit then
        local boundary = utf8.offset(text, limit - 2)
        text = text:sub(1, boundary - 1):gsub("%s+$", "") .. "..."
    end
    return text
end

local ZanjiStatusAliases = {
    stopped="Stopped", idle="Stopped", off="Stopped", disabled="Stopped",
    running="Running", active="Running", processing="Running", working="Running",
    switching="Running", claiming="Running", waiting="Waiting", checking="Waiting",
    paused="Paused", busy="Waiting", stopping="Stopping", starting="Starting",
    loading="Starting", preparing="Starting", resuming="Starting",
    completed="Done", complete="Done", done="Done", failed="Error", error="Error",
}
local ZanjiStatusIcons = {
    Stopped="🔴", Running="🟢", Waiting="🟡", Paused="🟡",
    Stopping="🟡", Starting="🟡", Done="🟢", Error="🔴",
}
local function ZanjiStripStatusIcon(text)
    for _, icon in ipairs({"🔴", "🟡", "🟢"}) do
        if text:sub(1, #icon) == icon then
            return text:sub(#icon + 1):gsub("^%s+", ""), icon
        end
    end
    return text, nil
end
function Library:IsAutomationStatus(value)
    local text = self:CompactText(value, 10000)
    local raw, icon = ZanjiStripStatusIcon(text)
    if icon or raw:match("^Status:") then return true end
    if raw:lower() == "not running" then return true end
    local word, rest = raw:match("^(%a+)(.*)$")
    return word ~= nil and ZanjiStatusAliases[word:lower()] ~= nil
        and (rest == "" or rest:match("^%s*•") ~= nil
            or rest:match("^%s*[:%-]") ~= nil)
end
function Library:IsDividerText(value)
    local text = tostring(value or ""):gsub("%s+", "")
    return text ~= "" and text:gsub("─", ""):gsub("━", ""):gsub("[-_]", "") == ""
end
function Library:FormatAutomationClock(seconds)
    seconds = tonumber(seconds) or 0
    if seconds ~= seconds or math.abs(seconds) > 9007199254740991 then seconds = 0 end
    seconds = math.max(0, math.ceil(seconds))
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor(seconds / 60) % 60
    local remainder = seconds % 60
    if hours > 0 then return string.format("%02d:%02d:%02d", hours, minutes, remainder) end
    return string.format("%02d:%02d", minutes, remainder)
end

function Library:NormalizeAutomationClocks(value)
    local text = self:CompactText(value, 10000)
    local function identified(first)
        return text:sub(first-1,first-1):match("[%w_/.#%-]") ~= nil
    end
    text = text:gsub("()(%d+)%s*[hH]%s*(%d+)%s*[mM]%s*(%d+)%s*[sS]%f[%A]()", function(first,h,m,s,last)
        if identified(first) then return text:sub(first,last-1) end
        return self:FormatAutomationClock(tonumber(h)*3600 + tonumber(m)*60 + tonumber(s))
    end)
    text = text:gsub("()(%d+)%s*[hH]%s*(%d+)%s*[mM]%f[%A]()", function(first,h,m,last)
        if identified(first) then return text:sub(first,last-1) end
        return self:FormatAutomationClock(tonumber(h)*3600 + tonumber(m)*60)
    end)
    text = text:gsub("()(%d+)%s*[mM]%s*(%d+)%s*[sS]%f[%A]()", function(first,m,s,last)
        if identified(first) then return text:sub(first,last-1) end
        return self:FormatAutomationClock(tonumber(m)*60 + tonumber(s))
    end)
    local lower = text:lower()
    local timed = lower:find("cooldown",1,true) or lower:find("remaining",1,true)
        or lower:find("next ",1,true) or lower:find("retry",1,true) or lower:find("feed in",1,true)
    text = text:gsub("()(%d+%.?%d*)%s*(%a+)()", function(first, number, unit, last)
        local before = text:sub(first-1, first-1)
        local original = text:sub(first, last-1)
        if before:match("[%w_/.#%-]") then return original end
        unit = unit:lower()
        local multiplier = (unit == "s" or unit == "sec" or unit == "secs" or unit == "second" or unit == "seconds") and 1
            or timed and (unit == "m" or unit == "min" or unit == "mins" or unit == "minutes") and 60
            or timed and (unit == "h" or unit == "hr" or unit == "hours") and 3600
        return multiplier and self:FormatAutomationClock(tonumber(number)*multiplier) or original
    end)
    -- Protect hours before normalizing minute clocks, avoiding partial matches.
    local clocks = {}
    local function clock(seconds)
        clocks[#clocks+1] = self:FormatAutomationClock(seconds)
        return "\1" .. #clocks .. "\2"
    end
    text = text:gsub("(%d+):(%d%d):(%d%d)", function(h,m,s) return clock(tonumber(h)*3600+tonumber(m)*60+tonumber(s)) end)
        :gsub("(%d+):(%d%d)", function(m,s) return clock(tonumber(m)*60+tonumber(s)) end)
        :gsub("\1(%d+)\2", function(index) return clocks[tonumber(index)] end)
    text = text:gsub("[Cc]ooldown%s*:%s*", "Cooldown ")
        :gsub("[Nn]ext%s+[Hh]unt%s+[Ii]n%s+", "Next hunt ")
    return text
end

function Library:ResolveAutomationStatus(value, enabled, preserveDetail)
    if enabled == false then return "Stopped", "Idle" end
    local text = tostring(value or ""):gsub("<[^>]->", "")
    text = text:gsub("^%s*Status:%s*", ""):gsub("[\r\n]+Info:%s*", " • ")
    text = self:CompactText(text, 10000)
    local raw, icon = ZanjiStripStatusIcon(text)
    raw = raw:gsub("^[Aa]uto [Cc]raft:%s*", ""):gsub("^[Aa]uto [Cc]ook:%s*", "")
    if raw == "" then return "Stopped", "Idle" end
    local word, rest = raw:match("^(%a+)(.*)$")
    local state = word and ZanjiStatusAliases[word:lower()]
    local detail = raw
    local separated = rest and (rest:match("^%s*•%s*(.*)$")
        or rest:match("^%s*:%s*(.*)$") or rest:match("^%s*%-%s*(.*)$"))
    if state and (rest == "" or separated ~= nil) then
        detail = separated or ""
        if word:lower() == "busy" and detail == "" then detail = "Busy" end
    else
        -- Only infer state for legacy messages without an explicit state.
        -- Words inside an explicit Waiting/Running detail never change it.
        local lower = raw:lower()
        if lower == "not running" or lower:match("^stopped") or lower:match(" off$") then
            state = "Stopped"
        elseif lower:match("^paused") then state = "Paused"
        elseif lower:match("^stopping") then state = "Stopping"
        elseif lower:match("^starting") or lower:match("^loading") or lower:match("^preparing") then state = "Starting"
        elseif lower:match("^error") or lower:find("failed", 1, true) or lower:find("invalid", 1, true) then state = "Error"
        elseif lower:match("^completed") or lower:match("^finished") or lower:match("^claimed ")
            or lower:match("^fed ") or lower:match("^collected ") or lower:match("^watered ") then state = "Done"
        elseif lower:match("^waiting") or lower:match("^no ") or lower:match("^select ")
            or lower:find("inventory full", 1, true)
            or lower:match("^need ") or lower:match("^nothing") or lower:match("^out of ")
            or lower:match("^checking") or lower:match("^confirming") or lower:find("missing", 1, true)
            or lower:find("unavailable", 1, true) or lower:find("not found", 1, true)
            or lower:find("cooldown", 1, true) or lower:find("feed in", 1, true)
            or icon == "🟡" then state = "Waiting"
        else state = state or "Running" end
        if state == "Waiting" and raw:match("^[Nn]o ") then
            detail = raw:match("^.-%s+%-%s+(.*)$") or raw:match("^.-%s+•%s+(.*)$") or detail
        end
    end
    if state == "Stopped" then return state, "Idle" end
    detail = detail:gsub("Plant_RE", "Planting"):gsub("Plants_Physical", "Farm plants")
        :gsub("Can_Plant", "Planting area"):gsub("Water_RE", "Watering")
        :gsub("TrowelRemote", "Plant moving"):gsub("Remove_Item", "Item removal")
        :gsub("ReclaimerService_RE", "Reclaimer"):gsub("Crops%.Collect", "Fruit collection")
        :gsub("PetMutationMachineService_RE", "Mutation Machine")
        :gsub("FireServer%(%)", ""):gsub("[Ww]ebhook", "notification")
        :gsub("[Ll]evel%s+(%d+)%s*/%s*(%d+)", "Age %1/%2")
    if not preserveDetail and (utf8.len(detail) or 0) > 48 then
        local age = detail:match("[Aa]ge%s+%d+%s*/%s*%d+")
        local kg = detail:match("[Kk][Gg]%s*[%d%.]+%s*/%s*[%d%.]+")
            or detail:match("[%d%.]+%s*/%s*[%d%.]+%s*[Kk][Gg]")
        if age or kg then detail = table.concat({age or "", kg or ""}, " • "):gsub("^ • ", ""):gsub(" • $", "") end
    end
    detail = self:CompactText(detail, preserveDetail and 10000 or 48)
    if detail == "" or detail:lower() == state:lower() or detail:lower() == "active and running" then
        detail = ({Running="Active", Waiting="Waiting", Paused="Paused", Starting="Starting",
            Stopping="Stopping", Done="Complete", Error="Check settings"})[state]
    end
    return state, detail
end
function Library:FormatAutomationStatus(value, enabled)
    local state, detail = self:ResolveAutomationStatus(value, enabled, true)
    local text = ZanjiStatusIcons[state] .. " " .. state
    detail = self:NormalizeAutomationClocks(detail)
    -- Remove repeated state wrappers without reclassifying explicit states.
    while true do
        local raw = ZanjiStripStatusIcon(detail)
        local word, rest = raw:match("^(%a+)(.*)$")
        local nextDetail = rest and (rest:match("^%s*•%s*(.*)$") or rest:match("^%s*[:%-]%s*(.*)$"))
        if word and ZanjiStatusAliases[word:lower()] == state and nextDetail then detail = nextDetail else break end
    end
    if state == "Waiting" then detail = detail:gsub("^[Ww]aiting%s+for%s+", "") end
    detail = detail:gsub("[Ss]elected%s+[Pp]et%s+[Dd]ata%s+[Ss]yncing", "Pet data syncing")
        :gsub("[Aa]nother automation is using a pet team", "Pet team busy")
        :gsub("[Oo]ther automation is active", "Automation busy")
        :gsub("[Cc]hecking selected target pets", "Checking pets")
    local budget = 44 - (utf8.len(text) or #text) - 3
    if (utf8.len(detail) or #detail) > budget then
        local tokens = {}
        local function protect(pattern, priority, transform)
            local from = 1
            while true do
                local first, last = detail:find(pattern, from)
                if not first then break end
                local overlap = false
                for _, token in ipairs(tokens) do
                    if first <= token.Last and last >= token.First then overlap = true; break end
                end
                if not overlap then
                    local value = detail:sub(first,last)
                    tokens[#tokens+1] = {First=first,Last=last,RawValue=value,Value=transform and transform(value) or value,Priority=priority}
                end
                from = last+1
            end
        end
        protect("%d+:%d%d:%d%d", 1)
        protect("%d+:%d%d", 1)
        protect("[Aa]ge%s+%d+%s*/%s*%d+", 2)
        protect("[Kk][Gg]%s*%d+%.?%d*%s*/%s*%d+%.?%d*", 2)
        protect("%d+%.?%d*%s*/%s*%d+%.?%d*%s*[Kk][Gg]", 2)
        protect("%d+%s*/%s*%d+", 2)
        protect("[Pp]et%s+#%w+", 3)
        protect("[Pp]et%s+[%w_%-]+", 3)
        protect("[Ii][Dd]%s*[:#]%s*[%w_%-]+", 3)
        local uuidPattern = "%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x"
        protect(uuidPattern, 3)
        for _, reason in ipairs({"rejected","unavailable","missing","failed","invalid"}) do
            local first,last = detail:lower():find(reason,1,true)
            if first then tokens[#tokens+1] = {First=first,Last=last,RawValue=detail:sub(first,last),Value=reason:sub(1,1):upper()..reason:sub(2),Priority=0}; break end
        end
        table.sort(tokens, function(a,b) return a.First < b.First end)
        local protected = {}
        for _, token in ipairs(tokens) do protected[#protected+1] = token.Value end
        local separator = " • "
        local suffix = table.concat(protected, separator)
        if (utf8.len(suffix) or #suffix) > budget then
            separator = " "
            suffix = table.concat(protected, separator)
        end
        if (utf8.len(suffix) or #suffix) > budget then
            -- A full UUID plus live progress cannot fit the display budget.
            -- Keep both identifying ends instead of discarding the pet/timer.
            protected = {}
            for _, token in ipairs(tokens) do
                if token.Priority == 3 then
                    token.Value = token.Value:gsub(uuidPattern,function(id) return id:sub(1,8).."..."..id:sub(-4) end)
                end
                protected[#protected+1] = token.Value
            end
            suffix = table.concat(protected,separator)
        end
        if (utf8.len(suffix) or #suffix) > budget then
            table.sort(tokens,function(a,b) return a.Priority==b.Priority and a.First<b.First or a.Priority<b.Priority end)
            protected = {}
            for _, token in ipairs(tokens) do
                local candidate = table.concat(protected,separator) .. (#protected>0 and separator or "") .. token.Value
                if (utf8.len(candidate) or #candidate) <= budget then protected[#protected+1] = token.Value end
            end
            suffix = table.concat(protected,separator)
        end
        if suffix ~= "" then
            local context = detail
            for _, token in ipairs(tokens) do
                local escaped = token.RawValue:gsub("([^%w])", "%%%1")
                context = context:gsub(escaped, "")
            end
            context = context:gsub("%s*•%s*", " "):gsub("^%s+", ""):gsub("%s+$", "")
            local contextBudget = budget - (utf8.len(suffix) or #suffix) - 3
            detail = context ~= "" and contextBudget >= 8 and (self:CompactText(context,contextBudget).." • "..suffix) or suffix
        else detail = self:CompactText(detail,budget) end
    end
    if detail ~= "Idle" and detail ~= "Active" and detail ~= "Complete"
        and detail:lower() ~= state:lower() then text ..= " • " .. detail end
    return text
end
function Library:SetStartupScheduler(callback)
    self.StartupScheduler = callback
    self.StartupLastYieldAt = os.clock()
end
function Library:CheckpointUI()
    if type(self.StartupScheduler) == "function" and os.clock() - self.StartupLastYieldAt >= 0.006 then
        assert(self.StartupScheduler(nil, false), "[ZANJI] UI startup superseded or stopped")
        self.StartupLastYieldAt = os.clock()
    end
end
-- END ZANJI SHARED PRESENTATION

-- ZANJI_NATIVE_UI_COMPAT_V1
local __ZanjiUICompat = {}
function __ZanjiUICompat.SelectionMap(value)
    local selected = {}
    if type(value) == "table" then
        for key, item in pairs(value) do
            if item == true or (type(key) == "string" and item == 1) then
                selected[key] = true
            elseif type(key) == "number" and (type(item) == "string" or type(item) == "number") then
                selected[item] = true
            end
        end
    elseif type(value) == "string" or type(value) == "number" then
        selected[value] = true
    end
    return selected
end
function __ZanjiUICompat.DefaultList(value)
    local list = {}
    for item in pairs(__ZanjiUICompat.SelectionMap(value)) do
        table.insert(list, item)
    end
    return list
end
function __ZanjiUICompat.UUID(value)
    if type(value) ~= "string" then return nil end
    local plain = value:gsub("<[^>]->", "")
    local uuid = plain:match("{([%w%-]+)}%s*$")
        or plain:match("([%x]+%-%x+%-%x+%-%x+%-%x+)%s*$")
    return uuid and uuid:lower() or nil
end
-- Set bold only on editable values and dropdown choices. The dropdown's
-- heading stays regular, including pet-team names with a bold fraction.
__ZanjiUICompat.StyledTextBoxes = setmetatable({}, {__mode = "k"})
function __ZanjiUICompat.KeepTextBoxBold(field)
    if typeof(field) ~= "Instance" or not field:IsA("TextBox") then return end
    local function bold()
        if not field.Parent then return end
        pcall(function()
            local font = field.FontFace
            if font.Weight ~= Enum.FontWeight.Bold then
                field.FontFace = Font.new(font.Family, Enum.FontWeight.Bold, font.Style)
            end
        end)
    end
    bold()
    if __ZanjiUICompat.StyledTextBoxes[field] then return end
    __ZanjiUICompat.StyledTextBoxes[field] = true
    -- Obsidian applies the unfocused style when Enter commits an input.
    -- Re-apply after its FocusLost handler and after later theme/font changes.
    field.FocusLost:Connect(function()
        task.defer(bold)
        -- Finished=true inputs can repaint after their commit callback and
        -- after the library's own delayed label/value update.
        task.delay(0.08, bold)
        task.delay(0.2, bold)
    end)
    field:GetPropertyChangedSignal("FontFace"):Connect(bold)
    pcall(function() field:GetPropertyChangedSignal("Font"):Connect(bold) end)
end
function __ZanjiUICompat.BoldControlValues(control, isDropdown)
    if type(control) ~= "table" then return end
    local title = tostring(control.Text or "")
    local plainTitle = title:gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local visited = {}
    local function apply(root)
        if typeof(root) ~= "Instance" or visited[root] then return end
        visited[root] = true
        local objects = {root}
        for _, child in ipairs(root:GetDescendants()) do objects[#objects + 1] = child end
        for _, obj in ipairs(objects) do
            local eligible = obj:IsA("TextBox")
            local partialRichText = false
            if isDropdown and (obj:IsA("TextLabel") or obj:IsA("TextButton")) then
                local text = tostring(obj.Text or "")
                local plain = text:gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", "")
                local teamHeading = text:find(":%s*<b>") ~= nil
                -- Pet Type labels contain a bold name followed by a colored
                -- rarity. Keeping the overall font regular lets RichText
                -- bold only the name, without also bolding the rarity.
                partialRichText = text:find("<b>", 1, true) ~= nil
                    and text:find("</b>", 1, true) ~= nil
                    and not teamHeading
                    and text:find("</b>", 1, true) < #text
                if text:find("<font", 1, true) or text:find("<b>", 1, true) then
                    pcall(function() obj.RichText = true end)
                end
                eligible = text ~= "" and text ~= title and plain ~= plainTitle and not teamHeading
            end
            if obj:IsA("TextBox") then
                __ZanjiUICompat.KeepTextBoxBold(obj)
            elseif partialRichText then
                pcall(function()
                    local font = obj.FontFace
                    obj.FontFace = Font.new(font.Family, Enum.FontWeight.Regular, font.Style)
                end)
            elseif eligible then
                pcall(function()
                    local font = obj.FontFace
                    obj.FontFace = Font.new(font.Family, Enum.FontWeight.Bold, font.Style)
                end)
            end
        end
    end
    apply(control.Holder)
    apply(control.Container)
    apply(control.TextBox)
    apply(control.InputBox)
    apply(control.Input)
    apply(control.Frame)
    if isDropdown then
        apply(control.Menu)
        apply(control.Popup)
        apply(control.PopupFrame)
        if type(control.Menu) == "table" then
            apply(control.Menu.Frame)
            apply(control.Menu.Holder)
        end
    end
end
-- Style only the recycled option row being displayed. The dropdown renderer
-- already knows the exact row; scanning every Gui descendant per open is slow.
function __ZanjiUICompat.StyleRowButton(obj)
    if typeof(obj) ~= "Instance" or not (obj:IsA("TextButton") or obj:IsA("TextLabel")) then return end
    local value = tostring(obj.Text or "")
    local close = value:find("</b>", 1, true)
    local hasUnboldSuffix = close and value:sub(close + 4):match("%S") ~= nil
    pcall(function()
        if value:find("<font", 1, true) or close then obj.RichText = true end
        local font = obj.FontFace
        local desired = hasUnboldSuffix and Enum.FontWeight.Regular or Enum.FontWeight.Bold
        if font.Weight ~= desired then
            obj.FontFace = Font.new(font.Family, desired, font.Style)
        end
    end)
end
-- The library creates its searchable choices inside a full-screen dialog,
-- not inside the dropdown's Holder/Menu. Style visible rows by their real
-- option values so unrelated labels and the dialog heading stay unchanged.
local function FindDropdownDialogRoot(screenGui)
    local function isVisible(obj)
        local node = obj
        while node and node ~= screenGui do
            if node:IsA("GuiObject") and not node.Visible then return false end
            node = node.Parent
        end
        return node == screenGui and screenGui.Enabled ~= false
    end
    for _, candidate in ipairs(screenGui:GetDescendants()) do
        -- Search items... is inside the separate modal opened by a dropdown,
        -- while Garden/Progression section headers live outside that modal.
        if candidate:IsA("TextBox")
            and tostring(candidate.PlaceholderText or ""):lower():find("search", 1, true)
            and isVisible(candidate) then
            local ancestor = candidate.Parent
            while ancestor and ancestor ~= screenGui do
                if ancestor:IsA("GuiObject") and isVisible(ancestor) then
                    for _, item in ipairs(ancestor:GetDescendants()) do
                        if (item:IsA("TextButton") or item:IsA("TextLabel"))
                            and tostring(item.Text or ""):lower() == "close"
                            and isVisible(item) then
                            return ancestor
                        end
                    end
                end
                ancestor = ancestor.Parent
            end
        end
    end
    return nil
end
-- An asynchronous post-open repaint used to show a visibly regular font for
-- one or more frames. Listen before rows mount and style synchronously.
__ZanjiUICompat.PopupFontWatcher = setmetatable({}, {__mode = "k"})
function __ZanjiUICompat.EnsurePopupFontWatcher(dropdown)
    if type(dropdown) ~= "table" then return nil end
    local holder = dropdown.Holder or dropdown.Container or dropdown.Frame
    if typeof(holder) ~= "Instance" then return nil end
    local screenGui = holder:FindFirstAncestorWhichIsA("ScreenGui")
    if not screenGui then return nil end
    local watcher = __ZanjiUICompat.PopupFontWatcher[screenGui]
    if not watcher then
        watcher = {
            choices = {},
            byDropdown = setmetatable({}, {__mode = "k"}),
            observed = setmetatable({}, {__mode = "k"}),
        }
        __ZanjiUICompat.PopupFontWatcher[screenGui] = watcher
        function watcher:Style(obj)
            if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
            local value = tostring(obj.Text or "")
            local plain = value:gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", "")
            if not self.choices[plain] or self.choices[plain] <= 0 then return end
            -- A large dropdown mounts many option rows in succession. Reusing
            -- its current dialog avoids scanning the entire UI for every row.
            -- Re-discover when the modal is destroyed or a new one is opened.
            local popupRoot = self.popupRoot
            if not popupRoot or not popupRoot.Parent or not obj:IsDescendantOf(popupRoot) then
                popupRoot = FindDropdownDialogRoot(screenGui)
                self.popupRoot = popupRoot
            end
            if not popupRoot or not obj:IsDescendantOf(popupRoot) then return end
            local partial = value:find("<b>", 1, true) ~= nil
                and value:find("</b>", 1, true) ~= nil
                and value:find("</b>", 1, true) < #value
            pcall(function()
                if value:find("<font", 1, true) or partial then obj.RichText = true end
                local font = obj.FontFace
                local weight = partial and Enum.FontWeight.Regular or Enum.FontWeight.Bold
                if font.Weight ~= weight then
                    obj.FontFace = Font.new(font.Family, weight, font.Style)
                end
            end)
        end
        screenGui.DescendantAdded:Connect(function(obj)
            if not (obj:IsA("TextLabel") or obj:IsA("TextButton")) then return end
            local value = tostring(obj.Text or "")
            local plain = value:gsub("<[^>]->", ""):gsub("^%s+", ""):gsub("%s+$", "")
            if not watcher.observed[obj] and (value == "" or (watcher.choices[plain] or 0) > 0) then
                watcher.observed[obj] = true
                -- Text can be assigned after parenting; the first visible
                -- value will already have its correct font.
                obj:GetPropertyChangedSignal("Text"):Connect(function() watcher:Style(obj) end)
                obj:GetPropertyChangedSignal("FontFace"):Connect(function() watcher:Style(obj) end)
            end
            watcher:Style(obj)
        end)
    end
    -- Update only this dropdown's catalog. Scanning every registered dropdown
    -- whenever a large inventory changes caused quadratic UI work.
    local previous = watcher.byDropdown[dropdown] or {}
    for choice in pairs(previous) do
        watcher.choices[choice] = math.max(0, (watcher.choices[choice] or 0) - 1)
    end
    local choices = {}
    for _, row in ipairs(dropdown.Values or {}) do
        local value = type(row) == "table" and (row.Value or row.Text) or row
        local label = type(row) == "table" and (row.Text or row.Value) or row
        for _, candidate in ipairs({value, label}) do
            local plain = tostring(candidate or ""):gsub("<[^>]->", "")
                :gsub("^%s+", ""):gsub("%s+$", "")
            if plain ~= "" then choices[plain] = true end
        end
    end
    watcher.byDropdown[dropdown] = choices
    for choice in pairs(choices) do
        watcher.choices[choice] = (watcher.choices[choice] or 0) + 1
    end
    return watcher, screenGui
end
function __ZanjiUICompat.BoldDropdownPopup(dropdown)
    local watcher, screenGui = __ZanjiUICompat.EnsurePopupFontWatcher(dropdown)
    if not watcher then return end
    local popupRoot = FindDropdownDialogRoot(screenGui)
    if not popupRoot then return end
    for _, obj in ipairs(popupRoot:GetDescendants()) do
        watcher:Style(obj)
    end
end
-- Ordinary dropdowns display literal markup when a feature passes RichText
-- choice strings. Promote such catalogs to the native value-label control,
-- the same rendering path used by Garden fruit and plant selectors. This
-- applies to every module without altering plain-option dropdown behavior.
function __ZanjiUICompat.RichTextChoiceRows(values)
    local rows = {}
    for _, choice in ipairs(type(values) == "table" and values or {}) do
        if type(choice) == "string" then
            rows[#rows + 1] = {Value = choice, Text = choice}
        elseif type(choice) == "table" then
            rows[#rows + 1] = choice
        end
    end
    return rows
end
function __ZanjiUICompat.TryPromoteRichDropdown(box, idx, info)
    if type(info) ~= "table" or info.ZanjiRichTextPromoted == true
        or type(box.AddValueDropdown) ~= "function" then return nil end
    local formatted = false
    for _, choice in ipairs(type(info.Values) == "table" and info.Values or {}) do
        local label = type(choice) == "table" and choice.Text or choice
        if type(label) == "string" and (
            label:find("<b>", 1, true) or label:find("<font", 1, true)
            or label:find("<stroke", 1, true) or label:find("<i>", 1, true)
            or label:find("<u>", 1, true)) then
            formatted = true
            break
        end
    end
    if not formatted then return nil end
    info.ZanjiRichTextPromoted = true
    info.LabelValueDropdown = true
    info.Values = __ZanjiUICompat.RichTextChoiceRows(info.Values)
    local dropdown = box:AddValueDropdown(idx, info)
    if dropdown and type(dropdown.SetValues) == "function" then
        local setValues = dropdown.SetValues
        function dropdown:SetValues(values, ...)
            return setValues(self, __ZanjiUICompat.RichTextChoiceRows(values), ...)
        end
    end
    return dropdown
end
function __ZanjiUICompat.InstallInput(input)
    if input.ZanjiBoldInputInstalled then return end
    input.ZanjiBoldInputInstalled = true
    local setValue = input.SetValue
    if type(setValue) == "function" then
        function input:SetValue(...)
            local results = table.pack(setValue(self, ...))
            __ZanjiUICompat.BoldControlValues(self, false)
            return table.unpack(results, 1, results.n)
        end
    end
    local holder = input.Holder or input.Container
    if typeof(holder) == "Instance" then
        holder.DescendantAdded:Connect(function(obj)
            if obj:IsA("TextBox") then
                __ZanjiUICompat.KeepTextBoxBold(obj)
            end
        end)
    end
    __ZanjiUICompat.BoldControlValues(input, false)
    task.defer(function() __ZanjiUICompat.BoldControlValues(input, false) end)
end
function __ZanjiUICompat.InstallDropdown(dropdown)
    if dropdown.ZanjiCompatibilityInstalled then return end
    dropdown.ZanjiCompatibilityInstalled = true
    -- Keep large dropdowns virtualized so opening stays instant.
    -- Actual inventory/value refresh remains manual-only elsewhere.
    dropdown.VirtualDropdownThreshold = tonumber(dropdown.VirtualDropdownThreshold) or 80
    local setValue, setValues = dropdown.SetValue, dropdown.SetValues
    -- Keep a saved multi-selection even if the server has only replicated
    -- some of the inventory/fruit choices. A deliberate SetValue (including
    -- Clear / Select All) replaces the held selection immediately.
    function dropdown:SetValue(value, suppressCallback)
        self.ZanjiRetainedCatalogSelection = nil
        if self.Multi then value = __ZanjiUICompat.SelectionMap(value) end
        local results = table.pack(setValue(self, value, suppressCallback))
        return table.unpack(results, 1, results.n)
    end
    function dropdown:SetValues(values)
        local previous = self.ZanjiRetainedCatalogSelection
            or (type(self.Value) == "table" and table.clone(self.Value) or self.Value)
        setValues(self, type(values) == "table" and values or {})
        local known, byUUID = {}, {}
        for _, value in ipairs(self.Values or {}) do
            local candidate = type(value) == "table" and (value.Value or value.Text) or value
            known[candidate] = candidate
            local uuid = __ZanjiUICompat.UUID(candidate)
            if uuid then byUUID[uuid] = candidate end
        end
        local function resolve(value)
            if value ~= nil and known[value] then return known[value] end
            local uuid = __ZanjiUICompat.UUID(value)
            return uuid and byUUID[uuid] or nil
        end
        if self.Multi then
            local restored, missing = {}, false
            local desired = __ZanjiUICompat.SelectionMap(previous)
            for value in pairs(desired) do
                local current = resolve(value)
                if current ~= nil then restored[current] = true else missing = true end
            end
            self.ZanjiRetainedCatalogSelection = missing and desired or nil
            setValue(self, restored, true)
        else
            local found = resolve(previous)
            self.ZanjiRetainedCatalogSelection = previous ~= nil and found == nil and previous or nil
            setValue(self, found, true)
        end
    end
    __ZanjiUICompat.BoldControlValues(dropdown, true)
    -- Popup rows are styled on creation/virtual rebind below. Never walk the
    -- full popup descendant tree on each open or stock refresh.
    -- The current dropdown renderer replaced the pool, but SetDPIScale still
    -- calls its old refresh method. Rebuild only its existing displayed data.
    if type(dropdown.RefreshPool) ~= "function" then
        function dropdown:RefreshPool()
            self:BuildDropdownList(self.Menu and self.Menu.Active == true)
        end
    end
end
Library.ZanjiNativeCompatVersion = 1
Library.ZanjiBoldControlValues = __ZanjiUICompat.BoldControlValues

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        Footer = "No Footer",
        FooterDiscord = "",
        FooterTextSize = 0, -- 0 uses the original per-device size; override per-window.

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(30, 30),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,

        -- CloverHub-style header options.
        HideTabHeader = false,
        SearchIconOnLeft = false,
        CenterSearchText = false,

        CornerRadius = 5,
        NotifySide = "Right",
        ShowCustomCursor = true,

        Font = Enum.Font.Code,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,
        -- Prevent main-window dragging from squeezing groupbox titles to a second line.
        -- Computed from each groupbox title and current sidebar width.
        PreserveSingleLineGroupboxTitles = true,

        --// Snapping \\--
        MinSidebarWidth = 128,
        SidebarCompactWidth = 48,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = false,
            TabSwitch = false,
            Groupbox = false,
            Dropdown = false,
            KeyPicker = false
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom"
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Loading = {
        Title = "mspaint",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = true,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",
        -- Show the last committed value beside the input title.
        -- Sensitive fields such as Webhook/Web API inputs explicitly disable this.
        ShowSavedValue = true,

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,

        -- Compact fixed dropdown popup defaults.
        PopupWidth = 560,
        PopupHeight = 460,
        ShowBulkActions = true,
        -- Refresh is opt-in. Only inventory-backed dropdowns should expose it.
        InventoryRefresh = false,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

local function ConnectTextBoxSubmit(Box, Callback, Connections)
    local FocusLost
    if UserInputService.TouchEnabled then
        local PendingBlur
        local ReturnPressed = Box.ReturnPressedFromOnScreenKeyboard:Connect(function()
            if Box:IsFocused() then
                Box:ReleaseFocus(true)
            elseif PendingBlur then
                PendingBlur = nil
                Callback(true)
            end
        end)
        if Connections then table.insert(Connections, ReturnPressed) end

        FocusLost = Box.FocusLost:Connect(function(Enter)
            PendingBlur = nil
            if Enter then
                Callback(true)
                return
            end

            -- Native keyboard Return can arrive after the focus change.
            local function DiscardDraft()
                if PendingBlur ~= DiscardDraft then return end
                PendingBlur = nil
                if not Library.Unloaded and not Box:IsFocused() then Callback(false) end
            end
            PendingBlur = DiscardDraft
            task.defer(DiscardDraft)
        end)
    else
        FocusLost = Box.FocusLost:Connect(Callback)
    end
    if Connections then table.insert(Connections, FocusLost) end
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

function Library:UpdateDependencyBoxes()
    if self.StartupDependencyBatch then
        self.StartupDependenciesDirty = true
        return
    end
    local initializerActive = self.StartupScheduler ~= nil
    for _, Depbox in Library.DependencyBoxes do
        if initializerActive then self:CheckpointUI() end
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:SetStartupDependencyBatch(enabled)
    self.StartupDependencyBatch = enabled == true
    if not enabled and self.StartupDependenciesDirty then
        self.StartupDependenciesDirty = nil
        if not self.Unloaded then self:UpdateDependencyBoxes() end
    end
end

local function CheckDepbox(Box, Search)
    local VisibleElements = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                Visible = true
            else
                ElementInfo.Base.Visible = false
            end
            if ElementInfo.SubButton.Text:lower():find(Search, 1, true) and ElementInfo.SubButton.Visible then
                Visible = true
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        VisibleElements += CheckDepbox(Depbox, Search)
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    Box:Resize()
    Box.Holder.Visible = true

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        RestoreDepbox(Depbox)
    end
end

local function RestoreGroupbox(Groupbox)
    if not Groupbox then
        return
    end

    for _, ElementInfo in Groupbox.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    for _, Depbox in Groupbox.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        RestoreDepbox(Depbox)
    end

    Groupbox:Resize()
    Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
end

local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return
    end

    local HasVisible = false

    --// Loop through Groupboxes to get Elements Info
    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        local GroupboxName = tostring(Groupbox.SearchText or ""):lower()
        local GroupboxDescription = tostring(Groupbox.SearchDescription or ""):lower()
        local GroupboxMatched =
            (GroupboxName ~= "" and GroupboxName:find(Search, 1, true) ~= nil)
            or (GroupboxDescription ~= "" and GroupboxDescription:find(Search, 1, true) ~= nil)

        if GroupboxMatched then
            RestoreGroupbox(Groupbox)
            HasVisible = true
            continue
        end

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                    Visible = true
                else
                    ElementInfo.Base.Visible = false
                end
                if ElementInfo.SubButton.Text:lower():find(Search, 1, true) and ElementInfo.SubButton.Visible then
                    Visible = true
                else
                    ElementInfo.SubButton.Base.Visible = false
                end
                ElementInfo.Holder.Visible = Visible

                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            VisibleElements += CheckDepbox(Depbox, Search)
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            Groupbox:Resize()
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false

                    --// Check if Search matches Element's Name and if Element is Visible
                    if ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                        Visible = true
                    else
                        ElementInfo.Base.Visible = false
                    end
                    if ElementInfo.SubButton.Text:lower():find(Search, 1, true) and ElementInfo.SubButton.Visible then
                        Visible = true
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end
                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and ElementInfo.Text:lower():find(Search, 1, true) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                VisibleElements[SubTab] += CheckDepbox(Depbox, Search)
            end
        end

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                if Tabbox.ActiveTab == SubTab then
                    SubTab:Resize()
                elseif Tabbox.ActiveTab and VisibleElements[Tabbox.ActiveTab] == 0 then
                    SubTab:Show()
                end
            end
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
    end

    return HasVisible
end
local function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            RestoreDepbox(Depbox)
        end

        Groupbox:Resize()
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToReset = {}

    if Library.GlobalSearch then
        for _, Tab in Library.Tabs do
            if typeof(Tab) == "table" and not Tab.IsKeyTab then
                table.insert(TabsToReset, Tab)
            end
        end
    elseif Library.LastSearchTab and typeof(Library.LastSearchTab) == "table" then
        table.insert(TabsToReset, Library.LastSearchTab)
    end

    for _, Tab in ipairs(TabsToReset) do
        ResetTab(Tab)
    end

    local Search = SearchText:lower()
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local TabsToSearch = {}

    if Library.GlobalSearch then
        TabsToSearch = TabsToReset
        if #TabsToSearch == 0 then
            for _, Tab in Library.Tabs do
                if typeof(Tab) == "table" and not Tab.IsKeyTab then
                    table.insert(TabsToSearch, Tab)
                end
            end
        end
    elseif Library.ActiveTab then
        table.insert(TabsToSearch, Library.ActiveTab)
    end

    local FirstVisibleTab = nil
    local ActiveHasVisible = false

    for _, Tab in ipairs(TabsToSearch) do
        local HasVisible = ApplySearchToTab(Tab, Search)
        if HasVisible then
            if not FirstVisibleTab then
                FirstVisibleTab = Tab
            end
            if Tab == Library.ActiveTab then
                ActiveHasVisible = true
            end
        end
    end

    if Library.GlobalSearch then
        if ActiveHasVisible and Library.ActiveTab then
            Library.ActiveTab:RefreshSides()
        elseif FirstVisibleTab then
            local SearchMarker = SearchText
            task.defer(function()
                if Library.SearchText ~= SearchMarker then
                    return
                end

                if Library.ActiveTab ~= FirstVisibleTab then
                    FirstVisibleTab:Show()
                end
            end)
        end
        Library.LastSearchTab = nil
    else
        Library.LastSearchTab = Library.ActiveTab
    end
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    local initializerActive = Library.StartupScheduler ~= nil
    for _, Option in Options do
        if Option.Type == "Dropdown" then
            if initializerActive then Library:CheckpointUI() end
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end

    (Library :: any):UpdateNotificationPositions(true)
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string)
    if not FetchIcons
    or type(Icons) ~= "table"
    or type(Icons.GetAsset) ~= "function" then
        return
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    if not Success then
        return
    end

    return Icon
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        -- Each control owns its defaults, including nested selection tables.
        local Defaults = table.clone(Template)
        for Key, Value in pairs(Defaults) do
            if typeof(Value) == "table" then
                Defaults[Key] = Library:Validate(nil, Value)
            end
        end
        return Defaults
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

-- Garden-only rich dropdown styling. Keep actual option values as plain IDs.
local ZanjiGardenRainbowLabels = setmetatable({}, {__mode = "k"})
local ZanjiGardenRainbowRunning = false
local function ZanjiGardenEscape(value)
    local s = tostring(value or "")
    return s:gsub("&", "&amp;"):gsub("<", "&lt;")
        :gsub(">", "&gt;"):gsub('"', "&quot;")
end
local function ZanjiGardenRainbowRichText()
    -- FruitMutation_UI game diagnostic: one RichText color for the WHOLE
    -- word, full saturation, cycling through HSV in ~5 seconds.
    local c = Color3.fromHSV((os.clock() * 0.2) % 1, 1, 1)
    local color = string.format("#%02X%02X%02X",
        math.floor(c.R * 255 + 0.5),
        math.floor(c.G * 255 + 0.5),
        math.floor(c.B * 255 + 0.5))
    return '<font color="' .. color .. '">Rainbow</font>'
end
-- Garden-only visual rarity badge colors. When the game publishes a
-- rarity-color table, prefer it; otherwise use the familiar palette as a
-- visual fallback. The rarity TEXT always comes from game metadata.
local ZanjiGardenRarityColors = {
    Common = "#B5B5B5", Uncommon = "#55D76D", Rare = "#559DFF",
    Legendary = "#FFD452", Mythical = "#CF65FF", Divine = "#FFBA4D",
    Prismatic = "#FF6BB2", Transcendent = "#FF616F",
}
local function ZanjiGardenRarityMarkup(rarity)
    if not rarity or rarity == "" then return "" end
    local key = tostring(rarity)
    local color = ZanjiGardenRarityColors[key]
    -- Prefer exact Color3 provided by the replicated game catalog, if any.
    local liveColors = Library.ZanjiGardenRarityColors
    local liveColor = type(liveColors) == "table" and liveColors[key] or nil
    if typeof(liveColor) == "Color3" then
        color = string.format("#%02X%02X%02X",
            math.floor(liveColor.R * 255 + 0.5),
            math.floor(liveColor.G * 255 + 0.5),
            math.floor(liveColor.B * 255 + 0.5))
    end
    -- Unknown tiers should be displayed neutrally rather than guessed.
    local label = "[" .. ZanjiGardenEscape(key) .. "]"
    if not color then return " " .. label end
    return ' <font color="' .. color .. '">' .. label .. '</font>'
end
-- Shared quantity and rarity styling for ALL option sources, including the
-- Market's preformatted value-label catalogs. Do not wrap an already-colored
-- rarity/stock span a second time, and keep mutation multipliers neutral.
local function ZanjiTintDropdownOption(value, semanticKind)
    local text = tostring(value or "")
    local rarity = text:match("%[([^%[%]]+)%]")
    if rarity then
        local color = ZanjiGardenRarityColors[rarity]
        if not color then
            for known, knownColor in pairs(ZanjiGardenRarityColors) do
                if known:lower() == rarity:lower() then
                    color = knownColor
                    break
                end
            end
        end
        local token = "[" .. rarity .. "]"
        if color and not text:find(token .. "</font>", 1, true) then
            local first, last = text:find(token, 1, true)
            if first then
                text = text:sub(1, first - 1)
                    .. '<font color="' .. color .. '">' .. token .. '</font>'
                    .. text:sub(last + 1)
            end
        end
    end
    if semanticKind == "Variant" or semanticKind == "FruitMutation" then
        return text
    end
    text = text:gsub("([%s%-])([xX]%d+)", function(before, token)
        local amount = tonumber(token:sub(2))
        if amount == nil then return before .. token end
        local color = amount > 0 and "#43E17D" or "#FF646C"
        return before .. '<font color="' .. color .. '">' .. token .. '</font>'
    end)
    return text
end
-- Popup metrics need a width estimate, not a TextService call for every stock
-- row every time a market dropdown opens. Measure the longest few candidates.
local function ZanjiDropdownMaxTextWidth(values, toText, font, textSize)
    local candidates = {}
    for _, value in pairs(values or {}) do
        local plain = tostring(toText(value) or ""):gsub("<[^<>]->", "")
        local charCount = #plain
        if charCount > 0 then
            local insertAt = #candidates + 1
            for i, entry in ipairs(candidates) do
                if charCount > entry.length then insertAt = i; break end
            end
            if insertAt <= 6 then
                table.insert(candidates, insertAt, {text = plain, length = charCount})
                if #candidates > 6 then table.remove(candidates) end
            end
        end
    end
    local maximum = 0
    for _, candidate in ipairs(candidates) do
        local textWidth = Library:GetTextBounds(candidate.text, font, textSize, 100000)
        maximum = math.max(maximum, textWidth)
    end
    return maximum
end
local function ZanjiGardenDropdownRichText(value, semanticKind, formatted)
    local name = tostring(value or "")
    local display = tostring(formatted == nil and value or formatted)
    local bare, quantity = display:match("^(.-)%s+%-%s+x([%d%?]+)$")
    local main = bare or display
    local mainName, rarity = main:match("^(.-)%s+%[([^%[%]]+)%]$")
    -- Only the item name is bold; [Rarity], the hyphen and xQuantity
    -- are regular weight. RichText is for presentation only.
    if mainName and rarity then
        main = "<b>" .. ZanjiGardenEscape(mainName) .. "</b>"
            .. ZanjiGardenRarityMarkup(rarity)
    else
        local kind = tostring(semanticKind or "")
        if name == "Rainbow" and (kind == "Variant" or kind == "FruitMutation"
            or kind == "PetMutation" or kind == "Auto") then
            main = "<b>" .. ZanjiGardenRainbowRichText() .. "</b>"
        else
            local colored = nil
            if kind ~= "" and type(ZanjiFormatDropdownOption) == "function" then
                local ok, output = pcall(ZanjiFormatDropdownOption, "", name, kind)
                if ok and type(output) == "string" then colored = output end
            end
            main = "<b>" .. (colored or ZanjiGardenEscape(main)) .. "</b>"
        end
    end
    if quantity then
        local amount = tonumber(quantity)
        local kind = tostring(semanticKind or "")
        local isMultiplier = kind == "Variant" or kind == "FruitMutation"
        -- Multipliers have normal neutral text; only inventory stock is
        -- green/red. The dash and multiplier are never bold.
        if isMultiplier then
            return main .. " - x" .. quantity
        end
        local color = amount == nil and "#9CA3AF"
            or (amount > 0 and "#43E17D" or "#FF646C")
        return main .. " - " .. '<font color="' .. color .. '">x'
            .. quantity .. '</font>'
    end
    return main
end
-- Sort only Garden item dropdowns: AVAILABLE first, then highest rarity,
-- then largest stock. Out-of-stock x0 stays below any positive stock, even if
-- its rarity is higher. Plant/Fruit lists without counts sort by rarity.
local ZanjiGardenItemRarityRank = {
    common=1, uncommon=2, rare=3, legendary=4,
    mythical=5, divine=6, prismatic=7, transcendent=8,
}
local function ZanjiGardenUsesItemSort(info)
    if info.ZanjiGardenStyle ~= true then return false end
    local label = tostring(info.Text or ""):lower()
    return label == "seeds" or label == "plants" or label == "fruits"
        or label == "waters" or label == "spray" or label == "sprinklers"
end
local function ZanjiGardenSortItemValues(values, info)
    if not ZanjiGardenUsesItemSort(info) then return false end
    local entries = {}
    for _, value in ipairs(values) do
        local display = tostring(value)
        if type(info.FormatDisplayValue) == "function" then
            local ok, output = pcall(info.FormatDisplayValue, value)
            if ok and output ~= nil then display = tostring(output) end
        end
        local stock = display:match("%s+%-%s+x(%d+)$")
        local rarity = display:match("%[([^%[%]]+)%]%s+%-%s+x%d+$")
            or display:match("%[([^%[%]]+)%]%s*$")
        local quantity = stock ~= nil and tonumber(stock) or nil
        entries[value] = {
            quantity = quantity,
            rank = ZanjiGardenItemRarityRank[tostring(rarity or ""):lower()] or 0,
            name = tostring(value):lower(),
        }
    end
    table.sort(values, function(a,b)
        local x,y = entries[a],entries[b]
        -- When counts exist, known positive stock ALWAYS precedes zero.
        local ax = x.quantity and x.quantity > 0 and 2
            or (x.quantity == nil and 1 or 0)
        local by = y.quantity and y.quantity > 0 and 2
            or (y.quantity == nil and 1 or 0)
        if ax ~= by then return ax > by end
        if x.rank ~= y.rank then return x.rank > y.rank end
        if x.quantity ~= nil and y.quantity ~= nil
            and x.quantity ~= y.quantity then
            return x.quantity > y.quantity
        end
        return x.name < y.name
    end)
    return true
end

-- Consistent Garden-only mutation/variant ranking. The callback comes from
-- live ReplicatedStorage mutation metadata; enum IDs are never multiplied.
-- Normal is always first, recognized numeric multipliers descend, unknowns
-- alphabetical below known entries. This applies to both dropdown renderers.
local function ZanjiGardenUsesMultiplierSort(info)
    return info.ZanjiGardenStyle == true
        and (info.ZanjiColorKind == "Variant"
            or info.ZanjiColorKind == "FruitMutation")
end
local function ZanjiGardenSortMultiplierValues(values, info)
    if not ZanjiGardenUsesMultiplierSort(info) then return false end
    local convert = Library.ZanjiGardenMultiplierFormatter
    local amounts = {}
    for _, value in ipairs(values) do
        if type(convert) == "function" then
            local ok, result = pcall(convert, info.ZanjiColorKind, value)
            if ok then amounts[value] = tonumber(result) end
        end
    end
    table.sort(values, function(a, b)
        local an, bn = tostring(a):lower(), tostring(b):lower()
        if an == "normal" then return true end
        if bn == "normal" then return false end
        local av, bv = amounts[a], amounts[b]
        if av ~= nil and bv ~= nil and av ~= bv then return av > bv end
        if (av ~= nil) ~= (bv ~= nil) then return av ~= nil end
        return an < bn
    end)
    return true
end

local function ZanjiGardenBindRainbow(element, getValue)
    if not element or type(getValue) ~= "function" then return end
    ZanjiGardenRainbowLabels[element] = getValue
    if ZanjiGardenRainbowRunning then return end
    ZanjiGardenRainbowRunning = true
    task.spawn(function()
        -- One shared low-frequency timer; never create a loop per dropdown row.
        while not Library.Unloaded do
            task.wait(0.24)
            for target, makeText in pairs(ZanjiGardenRainbowLabels) do
                if not target.Parent then
                    ZanjiGardenRainbowLabels[target] = nil
                elseif target.Visible then
                    local ok, rich = pcall(makeText)
                    if ok and rich and target.Text ~= rich then target.Text = rich end
                end
            end
        end
        ZanjiGardenRainbowRunning = false
    end)
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        Instance[key] = value
    end

    if GetTableSize(ThemeProperties) > 0 then
        Library.Registry[Instance] = ThemeProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    Library:CheckpointUI()
    local Instance = Instance.new(ClassName)

    -- Slightly rounded rectangular controls (up to 5 px).
    -- Preserve genuinely circular UI elements, such as toggle knobs and rails.
    -- The sidebar's selected-tab corners are specified as 0 separately below.
    if ClassName == "UICorner" and typeof(Properties.CornerRadius) == "UDim" then
        local radius = Properties.CornerRadius
        if radius.Scale == 0 and radius.Offset > 5 then
            Properties.CornerRadius = UDim.new(0, 5)
        end
    end

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Instance)
    end
    FillInstance(Properties, Instance)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Instance.ZIndex = Properties.Parent.ZIndex
        end)
    end

    return Instance
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

-- V12.99: Owned UI host. Potassium's permission probe showed that
-- the hub UI created under gethui/CoreGui is protected by Plugin capability,
-- whereas an ordinary PlayerGui TextLabel is writable by the SAME main script.
-- Parent ALL library-owned GUIs in the local PlayerGui so future SetText / rich
-- text card updates are accessible. This intentionally does NOT call protectgui.
local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    local playerGui = Library.LocalPlayer:WaitForChild("PlayerGui", 20)
    assert(playerGui, "[ZANJIHUB UI] PlayerGui missing; cannot create accessible UI")
    local ok,err=pcall(function()
        UI.Parent = playerGui
    end)
    assert(ok and UI.Parent == playerGui,
        "[ZANJIHUB UI] PlayerGui parenting failed: "..tostring(err))
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    Library:RemoveFromRegistry(Instance)
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Cursor
local Cursor, CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Size = UDim2.fromOffset(9, 1),
        Visible = false,
        ZIndex = 11000,
        Parent = ScreenGui,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 10999,
        Parent = Cursor,
    })

    local CursorV = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1, 9),
        ZIndex = 11000,
        Parent = Cursor,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 10999,
        Parent = CursorV,
    })

    CursorCustomImage = New("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 11000,
        Visible = false,
        Parent = Cursor
    })
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 280, 1, -12),
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Lib Functions \\--
function Library:ResetCursorIcon()
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
end

function Library:ChangeCursorIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library:ResetCursorIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCustomImage.Visible = true
    CursorCustomImage.Image = Icon.Url
    CursorCustomImage.ImageRectOffset = Icon.ImageRectOffset
    CursorCustomImage.ImageRectSize = Icon.ImageRectSize
end

function Library:ChangeCursorIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local SafeText = tostring(Text or "")
    local SafeSize = math.clamp(tonumber(Size) or 14, 1, 200)
    local Camera = workspace.CurrentCamera
    local ViewportWidth = Camera and Camera.ViewportSize.X or 1920
    local SafeWidth = tonumber(Width) or (ViewportWidth - 32)

    -- Tooltip positions briefly report an off-screen AbsolutePosition while
    -- the UI is mounting. That used to produce a zero/negative Width and made
    -- GetTextBoundsAsync throw "Temp read failed", aborting the public build.
    if SafeWidth ~= SafeWidth or SafeWidth == math.huge or SafeWidth == -math.huge then
        SafeWidth = ViewportWidth - 32
    end
    SafeWidth = math.clamp(SafeWidth, 1, 100000)

    local Success, Bounds = pcall(function()
        local Params = Instance.new("GetTextBoundsParams")
        Params.Text = SafeText
        Params.RichText = true
        Params.Font = Font
        Params.Size = SafeSize
        Params.Width = SafeWidth
        return TextService:GetTextBoundsAsync(Params)
    end)

    if Success and Bounds then
        return Bounds.X, Bounds.Y
    end

    -- Legacy GetTextSize does not understand RichText. Strip formatting tags
    -- before either fallback so tags such as <font> and <b> cannot be counted
    -- as visible characters and create enormous blank-looking label heights.
    local PlainText = SafeText:gsub("<[^<>]->", "")

    -- Some executors intermittently fail the newer async API even with valid
    -- parameters. The legacy measurement keeps the UI usable without allowing
    -- a cosmetic text calculation to stop the complete script.
    local LegacySuccess, LegacyBounds = pcall(function()
        return TextService:GetTextSize(
            PlainText,
            SafeSize,
            Enum.Font.SourceSans,
            Vector2.new(SafeWidth, 100000)
        )
    end)

    if LegacySuccess and LegacyBounds then
        return LegacyBounds.X, LegacyBounds.Y
    end

    -- Last-resort deterministic estimate for executors that expose neither
    -- measurement API reliably. It only affects cosmetic UI sizing.
    local CharacterWidth = math.max(1, SafeSize * 0.55)
    local CharactersPerLine = math.max(1, math.floor(SafeWidth / CharacterWidth))
    local LongestLine = 0
    local LineCount = 0

    for Line in (PlainText .. "\n"):gmatch("(.-)\n") do
        local Length = #Line
        LongestLine = math.max(LongestLine, math.min(Length, CharactersPerLine))
        LineCount = LineCount + math.max(1, math.ceil(Length / CharactersPerLine))
    end

    return math.min(SafeWidth, LongestLine * CharacterWidth), math.max(SafeSize, LineCount * SafeSize * 1.2)
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

function Library:MakeDraggable(UI: GuiObject, DragFrame: GuiObject, IgnoreToggled: boolean?, IsMainWindow: boolean?)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Position =
                UDim2.new(FramePos.X.Scale, FramePos.X.Offset + Delta.X, FramePos.Y.Scale, FramePos.Y.Offset + Delta.Y)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?, GetMinimumWidth: (() -> number)?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            -- Window-specific minimum; other draggable/resizable UIs keep their defaults.
            local minimumWidth = Library.MinSize.X
            if type(GetMinimumWidth) == "function" then
                local ok, width = pcall(GetMinimumWidth)
                if ok and type(width) == "number" and width == width then
                    minimumWidth = math.max(minimumWidth, width)
                end
            end
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, minimumWidth, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1,
        Transparency = 0.3,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local TransparencyCache = {}
local ActiveTabTweens = setmetatable({}, { __mode = "k" })

function Library:PlayTabAnimation(TabCanvas: CanvasGroup, Showing: boolean, OnComplete: (() -> ())?)
    if not TabCanvas then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local Existing = ActiveTabTweens[TabCanvas]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabCanvas] = nil
    end

    local BaseZIndex = TabCanvas.ZIndex
    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabCanvas.Visible = Showing
        TabCanvas.GroupTransparency = Showing and 0 or 1
        TabCanvas.Position = UDim2.fromScale(0, 0)
        TabCanvas.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or 26
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition

        if SwipeFrom == "left" then
            StartPosition = UDim2.fromOffset(-Offset, 0)
        elseif SwipeFrom == "top" then
            StartPosition = UDim2.fromOffset(0, -Offset)
        elseif SwipeFrom == "right" then
            StartPosition = UDim2.fromOffset(Offset, 0)
        else -- bottom (Default)
            StartPosition = UDim2.fromOffset(0, Offset)
        end

        TabCanvas.ZIndex = BaseZIndex + 1
        TabCanvas.GroupTransparency = 1
        TabCanvas.Position = StartPosition
        TabCanvas.Visible = true

        local Tween = TweenService:Create(TabCanvas, TweenInfo, {
            GroupTransparency = 0,
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabCanvas] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabCanvas] == Tween then
                ActiveTabTweens[TabCanvas] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabCanvas.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabCanvas.GroupTransparency = 1
        TabCanvas.Visible = false
        TabCanvas.Position = UDim2.fromScale(0, 0)
        TabCanvas.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 10,
        Parent = ScreenGui,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = IconImage or New("ImageLabel", {
                BackgroundTransparency = 1,
                ImageColor3 = "AccentColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 11,
                Parent = Label,
            })

            IconImage.Image = CustomIcon.Url
            IconImage.ImageRectOffset = CustomIcon.ImageRectOffset
            IconImage.ImageRectSize = CustomIcon.ImageRectSize
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local DragThreshold = if ExcludeDragging then 0.25 else math.huge
    Button.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        local Start = tick()

        local Changed
        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            local IsLikelyDragging = tick() - Start > DragThreshold
            if IsLikelyDragging then
                return
            end

            Library:SafeCallback(Func, DraggableButton)

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    Library:MakeDraggable(Button, Button, true)
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 10,
        Parent = ScreenGui,
    })

    local IconImage = New("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
                ImageColor3 = "AccentColor",
        ZIndex = 11,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local DragThreshold = if ExcludeDragging then 0.25 else math.huge
    Button.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        local Start = tick()

        local Changed
        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            local IsLikelyDragging = tick() - Start > DragThreshold
            if IsLikelyDragging then
                return
            end

            Library:SafeCallback(Func, DraggableImageButton)

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        IconImage.Image = CustomIcon.Url
        IconImage.ImageRectOffset = CustomIcon.ImageRectOffset
        IconImage.ImageRectSize = CustomIcon.ImageRectSize
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    Library:MakeDraggable(Button, Button, true)
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu
function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "none")?
)
    local Menu
    local ParentGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local MenuZIndex = math.max(10, Holder.ZIndex + 1)
    if ParentGui ~= ScreenGui and (Library.ActiveLoading and ParentGui ~= Library.ActiveLoading.ScreenGui) then
        ParentGui = ScreenGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = MenuZIndex,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = MenuZIndex,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        Holder = Holder,
        Menu = Menu,
        List = nil,
        Signal = nil,

        Size = Size,

        AutoSizeY = List == 1,
        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        elseif CurrentMenu then
            CurrentMenu:Close()
        end

        CurrentMenu = Table
        Table.Active = true

        if typeof(Offset) == "function" then
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset()[2])
            )
        else
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset[2])
            )
        end

        local TargetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = Menu.AbsoluteSize.Y

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            local Connection; Connection = Library:GiveSignal(Tween.Completed:Once(function()
                if Connection then
                    Connection:Disconnect()
                end

                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end))

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if typeof(Offset) == "function" then
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset()[2])
                )
            else
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset[2])
                )
            end

            if not Library:IsInsideFrame(Library.WindowContainer, Holder) and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        Table.Active = false
        CurrentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            local Connection; Connection = Library:GiveSignal(Tween.Completed:Once(function(PlaybackState)
                if Connection then
                    Connection:Disconnect()
                end

                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end))

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if CurrentMenu == Table then
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        if Menu then
            Menu:Destroy()
        end
    end

    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        if
            CurrentMenu
            and not (
                Library:MouseIsOverFrame(CurrentMenu.Menu, Location)
                or Library:MouseIsOverFrame(CurrentMenu.Holder, Location)
            )
        then
            CurrentMenu:Close()
        end
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 20,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
table.insert(
    Library.Corners,
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
        Parent = TooltipLabel,
    })
)
TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    if Library.Unloaded then
        return
    end

    local X, _ = Library:GetTextBounds(
        TooltipLabel.Text,
        TooltipLabel.FontFace,
        TooltipLabel.TextSize,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    TooltipLabel.Size = UDim2.fromOffset(X + 8, 0)
end)

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    if type(InfoStr) == "string" then InfoStr = self:CompactText(InfoStr, 96, true) end
    if type(DisabledInfoStr) == "string" then DisabledInfoStr = self:CompactText(DisabledInfoStr, 96, true) end
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local ParentGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if ParentGui ~= ScreenGui and (Library.ActiveLoading and ParentGui ~= Library.ActiveLoading.ScreenGui) then
            ParentGui = ScreenGui
        end
        TooltipLabel.Parent = ParentGui

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Visible = true

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

-- BEGIN COMPACT GAME NOTIFICATIONS
function Library:CreateCompactGameNotifications(playerGui, isCurrent)
    local owner = self
    local previous = owner._CompactGameNotificationsController
    if previous and type(previous.Stop) == "function" then
        previous:Stop()
    end

    local controller = { Active = true, Stopped = false, Connections = {} }
    local styled, watched = {}, {}
    local stackSuffix = "%[X(%d+)%]%s*$"
    local stackColor = Color3.fromRGB(255, 220, 50)
    local stackPending, merging = false, false
    local queueStackCheck
    owner._CompactGameNotificationsController = controller

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        controller.Connections[connection] = true
        return connection
    end

    local function disconnect(connection)
        if connection then
            controller.Connections[connection] = nil
            pcall(function() connection:Disconnect() end)
        end
    end

    local function restoreStyle(instance)
        local state = styled[instance]
        if state then
            styled[instance] = nil
            disconnect(state.Connection)
            for property, saved in pairs(state.Properties) do
                pcall(function()
                    if instance[property] == saved.Compact then
                        instance[property] = saved.Original
                    end
                end)
            end
        end
        local connections = watched[instance]
        if connections then
            watched[instance] = nil
            for _, connection in ipairs(connections) do disconnect(connection) end
        end
    end

    function controller:Stop()
        if self.Stopped then return end
        self.Stopped = true
        self.Active = false
        stackPending = false
        for connection in pairs(self.Connections) do disconnect(connection) end
        for instance in pairs(styled) do restoreStyle(instance) end
        table.clear(watched)
        if owner._CompactGameNotificationsController == self then
            owner._CompactGameNotificationsController = nil
        end
    end

    local function live()
        if not controller.Active then controller:Stop() return false end
        local current = owner.Unloaded ~= true and owner._CompactGameNotificationsController == controller
        if current and type(isCurrent) == "function" then
            local ok, result = pcall(isCurrent)
            current = ok and result == true
        end
        if not current then controller:Stop() end
        return current
    end

    local frameStyle = {
        Size = function(size) return UDim2.new(size.X.Scale, size.X.Offset, 0, 28) end,
    }
    local labelStyle = {
        Size = function(size) return UDim2.new(size.X.Scale, size.X.Offset, 0, 24) end,
        TextSize = 14,
        TextScaled = false,
        TextStrokeTransparency = 0.5,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextColor3 = function(color, label)
            return label.Text:match(stackSuffix) and stackColor or color
        end,
    }
    local paddingStyle = { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) }
    local iconStyle = { ImageTransparency = 1, BackgroundTransparency = 1 }

    local function applyStyle(instance, rules)
        if not instance or styled[instance] or not live() then return end
        local state = { Properties = {}, Writing = false }
        styled[instance] = state
        local function update(property)
            local rule = rules[property]
            if rule == nil then return end
            local current = instance[property]
            local saved = state.Properties[property]
            if not saved then
                saved = { Original = current }
                state.Properties[property] = saved
            elseif current ~= saved.Compact then
                saved.Original = current
            end
            local compact = type(rule) == "function" and rule(saved.Original, instance) or rule
            saved.Compact = compact
            if current ~= compact then
                state.Writing = true
                instance[property] = compact
                state.Writing = false
            end
        end
        state.Connection = connect(instance.Changed, function(property)
            if state.Writing or styled[instance] ~= state or not live() then return end
            update(property == "Text" and "TextColor3" or property)
            if property == "Text" and queueStackCheck then queueStackCheck() end
        end)
        for property in pairs(rules) do update(property) end
    end

    local function findList()
        local gui = playerGui and playerGui:FindFirstChild("Top_Notification")
        return gui and gui:FindFirstChild("Frame")
    end

    local function findLabel(frame)
        if frame:IsA("Frame") then
            local label = frame:FindFirstChild("TextLabel")
            if label and label:IsA("TextLabel") then return label end
        end
    end

    local function styleNotification(frame)
        if not live() or not frame:IsA("Frame") then return end
        if not watched[frame] then
            watched[frame] = { connect(frame:GetAttributeChangedSignal("OG"), function()
                if live() then queueStackCheck() end
            end) }
        end
        local label = findLabel(frame)
        if not label then return end
        applyStyle(frame, frameStyle)
        applyStyle(label, labelStyle)
        applyStyle(frame:FindFirstChildOfClass("UIPadding"), paddingStyle)
        applyStyle(frame:FindFirstChildOfClass("ImageLabel"), iconStyle)
        local counter = frame:FindFirstChild("VAL_OBJ")
        if counter and (counter:IsA("IntValue") or counter:IsA("NumberValue")) and not watched[counter] then
            watched[counter] = { connect(counter.Changed, function()
                if live() then queueStackCheck() end
            end) }
        end
    end

    local function mergeDuplicates(list)
        local messages = {}
        for _, frame in ipairs(list:GetChildren()) do
            local label = findLabel(frame)
            local message = label and frame:GetAttribute("OG")
            if type(message) == "string" and message ~= "" then
                local counter = frame:FindFirstChild("VAL_OBJ")
                if counter and not (counter:IsA("IntValue") or counter:IsA("NumberValue")) then counter = nil end
                local count = math.max(1, tonumber(label.Text:match(stackSuffix)) or 1, counter and counter.Value or 1)
                local kept = messages[message]
                if kept then
                    kept.Count += count
                    table.insert(kept.Duplicates, frame)
                else
                    messages[message] = { Frame = frame, Label = label, Counter = counter, Count = count, Duplicates = {} }
                end
            end
        end
        for message, kept in pairs(messages) do
            if not live() then return end
            if #kept.Duplicates > 0 then
                local text = kept.Label.Text:gsub("%s*" .. stackSuffix, "")
                if text == "" then text = message end
                if kept.Counter then kept.Counter.Value = kept.Count end
                kept.Label.Text = text .. " [X" .. kept.Count .. "]"
                kept.Frame:SetAttribute("NotificationTimer", 3.5)
                for _, duplicate in ipairs(kept.Duplicates) do duplicate:Destroy() end
            end
        end
    end

    queueStackCheck = function()
        if merging or stackPending or not live() then return end
        stackPending = true
        -- Run once after the game has initialized the entry and native stack counter.
        task.delay(0, function()
            if not live() then return end
            stackPending = false
            local list = findList()
            if list then
                merging = true
                mergeDuplicates(list)
                merging = false
            end
        end)
    end

    local function styleList(list)
        for _, frame in ipairs(list:GetChildren()) do styleNotification(frame) end
        queueStackCheck()
    end

    if not owner._CompactGameNotificationsUnloadRegistered then
        owner._CompactGameNotificationsUnloadRegistered = true
        owner:OnUnload(function()
            local active = owner._CompactGameNotificationsController
            if active then active:Stop() end
        end)
    end
    if not playerGui or not live() then
        controller:Stop()
        return controller
    end
    connect(playerGui.DescendantAdded, function(instance)
        if not live() then return end
        local list = findList()
        if not list then return end
        local parent = instance.Parent
        if instance == list or instance == list.Parent then
            styleList(list)
        elseif parent == list then
            styleNotification(instance)
            queueStackCheck()
        elseif parent and parent.Parent == list then
            styleNotification(parent)
            queueStackCheck()
        end
    end)
    connect(playerGui.DescendantRemoving, function(instance)
        restoreStyle(instance)
    end)
    local list = findList()
    if list then styleList(list) end
    return controller
end
-- END COMPACT GAME NOTIFICATIONS

local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    local compiler = loadstring or load

    assert(
        type(compiler) == "function",
        "loadstring/load is unavailable"
    )

    local iconSource = game:HttpGet(BaseURL .. "source.lua", true)

    assert(
        type(iconSource) == "string"
        and #iconSource > 100,
        "Icon source is unavailable"
    )

    local chunk, compileError =
        compiler(iconSource)

    assert(
        type(chunk) == "function",
        tostring(
            compileError
            or "Icon source compile failed"
        )
    )

    return chunk()
end)
if OnlineFetchIcons and OnlineIcons then
    Library:SetIconModule(OnlineIcons)
end

local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local MaxPickerWidth = 75
        local SlidingLabel

        local LastPickerWidth = 0
        local SlideForwardTween
        local SlideBackTween
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local CancelSlidingTweens = function()
            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 14,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 14,
                FontFace = Picker.FontFace,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })

            Library:AddToRegistry(SlidingLabel, {
                TextColor3 = "FontColor",
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = UDim.new(0, 9),
                Parent = Holder,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = New("ImageLabel", {
                Image = CheckIcon and CheckIcon.Url or "",
                ImageColor3 = "AccentColor",
                ImageRectOffset = CheckIcon and CheckIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = CheckIcon and CheckIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                Label.TextTransparency = State and 0 or 0.5
                CheckImage.ImageTransparency = State and 0 or 1
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                Holder.Active = not Normal
                Label.Position = Normal and UDim2.fromOffset(0, 0) or UDim2.fromOffset(22, 0)
                Checkbox.Visible = not Normal
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            Holder.MouseButton1Click:Connect(function()
                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
            end)

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local TotalModeButtons = GetTableSize(Info.Modes)
        local MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            PickerCorner.TopRightRadius = Active and UDim.new(0, 0) or UDim.new(0, Library.CornerRadius / 2)
            PickerCorner.BottomRightRadius = Active and UDim.new(0, 0) or UDim.new(0, Library.CornerRadius / 2)
        end, false, if TotalModeButtons == 1 then "no_left" else "no_top_left", "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                table.insert(Library.SpecificCorners, New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                }))
            elseif Index == 1 then
                table.insert(Library.SpecificCorners, New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                }))
            elseif Index == TotalModeButtons then
                table.insert(Library.SpecificCorners, New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                }))
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end)

            Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end)

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                if LastPickerWidth == Picker.AbsoluteSize.X then
                    return
                end

                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                SlidingLabel.Text = DisplayText

                local OffsetScale = X + 9
                local PickerWidth = math.min(OffsetScale, MaxPickerWidth)
                Picker.Size = UDim2.new(0, PickerWidth, 1, 0)

                if OffsetScale > PickerWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)
                    SlidingLabel.Position = UDim2.fromOffset(4.5, 0)

                    RunService.RenderStepped:Wait()

                    local RealPickerWidth = Picker.AbsoluteSize.X
                    if RealPickerWidth <= 0 then RealPickerWidth = PickerWidth end

                    LastPickerWidth = RealPickerWidth

                    local OverflowDistance = OffsetScale - RealPickerWidth - 4.5
                    if OverflowDistance > 0 then
                        CancelSlidingTweens()

                        local Duration = OverflowDistance / 25
                        local TweenInfo = TweenInfo.new(
                            Duration,
                            Enum.EasingStyle.Linear, Enum.EasingDirection.InOut
                        )

                        SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                            Position = UDim2.fromOffset(-OverflowDistance, 0)
                        })

                        SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                            Position = UDim2.fromOffset(4.5, 0)
                        })

                        SlideForwardTween:Play()

                        SlideForwardTween.Completed:Connect(HandleForwardTween)
                        SlideBackTween.Completed:Connect(HandleBackTween)
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X
                )
                Picker.Text = DisplayText
                Picker.Size = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset((X + 9), (Y + 4))
            end
        end

        function KeyPicker:Update()
            KeyPicker:Display()

            if Info.NoUI then
                return
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(true)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()
        end

        local SetPickingState = function(State)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                RunService.RenderStepped:Wait()
            end

            KeyPicker:Update()
        end

        Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking then
                return
            end

            SetPickingState(true)

            if IsForButton and SlideOverflow then
                KeyPicker:Display("...")
            else
                Picker.Text = "..."
                Picker.Size = IsForButton and UDim2.new(0, 29, 1, 0) or UDim2.fromOffset(29, 18)
            end

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end)
        Picker.MouseButton2Click:Connect(MenuTable.Toggle)

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if KeyPicker.Mode == "Toggle" then
                if HoldingKey then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                end
            elseif KeyPicker.Mode == "Press" then
                if HoldingKey then
                    KeyPicker:DoClick()
                end
            end

            KeyPicker:Update()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputEnded:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            KeyPicker:Update()
        end))

        KeyPicker:Update()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker)
        end

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = KeyPicker

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = Library:GetDarkerColor(ColorPicker.Value),
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Holder,
        }); table.insert(Library.SpecificCorners, ColorPickerCorner)

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HolderTransparency,
            })
        )

        --// Color Menu \\--
        local ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(Info.Transparency and 256 or 234, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                ColorPickerCorner.BottomRightRadius = Active and UDim.new(0, 0) or UDim.new(0, Library.CornerRadius / 2)
                ColorPickerCorner.BottomLeftRadius = Active and UDim.new(0, 0) or UDim.new(0, Library.CornerRadius / 2)
            end, false, "no_top_left")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        table.insert(
            Library.SpecificCorners,
            New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = FooterBackground,
            })
        )
        Library:MakeCover(FooterBackground, "Top")
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 200),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(200, 200),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(16, 200),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(16, 200),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = 16
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = BaseMapSize
            ColorPicker.MapHeight = BaseMapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local BarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + BarWidth + BasePadding
                if Info.Transparency then
                    Width += (BarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin
                local MaxHeight = ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local BarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, BarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, BarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            New("ImageLabel", {
                Image = ResizeIcon and ResizeIcon.Url or "",
                ImageColor3 = "AccentColor",
                ImageRectOffset = ResizeIcon and ResizeIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = ResizeIcon and ResizeIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = Vector2.new(Mouse.X, Mouse.Y) - StartMouse
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            ColorPickerCorner.TopRightRadius = Active and UDim.new(0, 0) or UDim.new(0, Library.CornerRadius / 2)
            ColorPickerCorner.BottomRightRadius = Active and UDim.new(0, 0) or UDim.new(0, Library.CornerRadius / 2)
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end)

                Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end)

                Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end)
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            Holder.BackgroundColor3 = ColorPicker.Value
            HolderStroke.Color = Library:GetDarkerColor(ColorPicker.Value)
            HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        function ColorPicker:RunChanged()
            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()
            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(ColorMenu.Toggle))
        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(ContextMenu.Toggle))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        ConnectTextBoxSubmit(HueBox, function(Enter)
            if ColorPicker.Destroyed then return end
            if not Enter then
                ColorPicker:Display()
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end, ColorPicker.Connections)

        ConnectTextBoxSubmit(RgbBox, function(Enter)
            if ColorPicker.Destroyed then return end
            if not Enter then
                ColorPicker:Display()
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end, ColorPicker.Connections)

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Display()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, ColorPicker)
        end

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

local BaseGroupbox = {}
do
    local Funcs = {}

    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        Groupbox:Resize()

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            Groupbox:Resize()
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            -- ZANJI V11.38: vertically center ALL labels by default, including
            -- wrapped status cards used by Eggs, Pets, Events, and Login.
            -- Individual labels can still opt out with CenterVertically = false.
            Data.CenterVertically = Params.CenterVertically ~= false
            Data.Size = Params.Size or (Library.IsMobile and 12 or 13)
            Data.Visible = Params.Visible ~= false
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            -- Positional AddLabel(text, doesWrap) uses the same centered default.
            Data.CenterVertically = true
            Data.Size = Library.IsMobile and 12 or 13
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local IsStatusLabel = Library:IsAutomationStatus(Data.Text)
        local function FormatSemanticLabelText(Value)
            if IsStatusLabel or Library:IsAutomationStatus(Value) then
                IsStatusLabel = true
                return Library:FormatAutomationStatus(Value)
            end
            if type(ZanjiColorizeSemanticText) == "function" then
                local ok, formatted = pcall(
                    ZanjiColorizeSemanticText,
                    Value,
                    "Auto"
                )
                if ok and formatted ~= nil then
                    return tostring(formatted)
                end
            end
            return tostring(Value or "")
        end

        Data.Text = FormatSemanticLabelText(Data.Text)

        -- ZANJI V11.31: a wrapping label must wrap naturally at its CURRENT
        -- container width. Do not require a literal newline; status messages
        -- and descriptions often change from one short sentence to many lines.

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,
            CenterVertically = Data.CenterVertically == true,
            IsDivider = Library:IsDividerText(Data.Text),

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",
        }

        local TextLabel = New("TextLabel", {
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = Label.IsDivider and 1 or 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, Label.IsDivider and 10 or (Library.IsMobile and 26 or 28)),
            Text = Label.IsDivider and "" or Label.Text,
            TextColor3 = LayeredStyle.MainText,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextTruncate = Label.DoesWrap and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            TextYAlignment = (Label.CenterVertically or not Label.DoesWrap)
                and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = TextLabel,
        })
        local LabelStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Transparency = Label.IsDivider and 1 or 0,
            Parent = TextLabel,
        })

        if Label.IsDivider then
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = LayeredStyle.Separator,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 4, 0.5, 0),
                Size = UDim2.new(1, -8, 0, 1),
                Parent = TextLabel,
            })
        end
        -- Symmetrical insets keep text visually centered on every status card.
        -- The height calculation below includes this padding for wrapped text.
        local LabelVerticalPadding = Label.CenterVertically and 7 or 1
        New("UIPadding", {
            PaddingBottom = UDim.new(0, LabelVerticalPadding),
            PaddingLeft = UDim.new(0, Library.IsMobile and 8 or 10),
            PaddingRight = UDim.new(0, Library.IsMobile and 8 or 10),
            PaddingTop = UDim.new(0, LabelVerticalPadding),
            Parent = TextLabel,
        })

        function Label:Display()
            if Label.IsDivider then
                TextLabel.Size = UDim2.new(1, 0, 0, 10)
                return
            end

            local WrapNow = Label.DoesWrap
            TextLabel.TextWrapped = WrapNow
            TextLabel.TextTruncate = WrapNow and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd
            TextLabel.TextYAlignment = (Label.CenterVertically or not WrapNow)
                and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top

            if not WrapNow then
                TextLabel.Size = UDim2.new(1, 0, 0, Library.IsMobile and 24 or 28)
                return
            end

            local Width = TextLabel.AbsoluteSize.X
            if Width <= 32 then
                -- The groupbox can report a tiny transient width while its tab
                -- is mounting. Measuring long stock/farm text at that width
                -- creates a huge label with the text far below the title.
                TextLabel.Size = UDim2.new(1, 0, 0, Library.IsMobile and 26 or 28)
                return
            end

            -- Exclude the left/right UIPadding from the usable text width.
            -- A little extra height absorbs Roblox font rounding at small DPI.
            local PaddingX = Library.IsMobile and 16 or 20
            local TextWidth = math.max(8, Width / math.max(Library.DPIScale, 0.1) - PaddingX - 4)
            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextWidth)
            local TotalInset = Label.CenterVertically and (LabelVerticalPadding * 2 + 2)
                or (Library.IsMobile and 10 or 12)
            TextLabel.Size = UDim2.new(1, 0, 0,
                math.max(Library.IsMobile and 26 or 28, math.ceil(Y) + TotalInset))
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            Groupbox:Resize()
        end

        function Label:SetText(Text: string)
            if Label.Destroyed or Groupbox.Destroyed or Library.Unloaded then return end
            local DisplayText = FormatSemanticLabelText(Text)
            if Label.Text == DisplayText then return end
            Label.Text = DisplayText
            TextLabel.Text = Label.IsDivider and "" or DisplayText

            Label:Display()
            Groupbox:Resize()
        end

        if Label.DoesWrap then
            Label:Display()

            local LastWidth = -1
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                -- Height changes are a RESULT of wrapping. Only a width
                -- change needs another measurement; avoids layout feedback.
                if Label.Destroyed or Groupbox.Destroyed then return end
                local Width = TextLabel.AbsoluteSize.X
                if math.abs(Width - LastWidth) < 0.5 then return end
                LastWidth = Width
                Label:Display()
                Groupbox:Resize()
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        Groupbox:Resize()

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Label.DoesWrap then
            -- Recalculate after the parent column receives its final width.
            -- This also fixes labels created while Home is not the active tab.
            task.defer(function()
                if Label.Destroyed or Groupbox.Destroyed then return end
                Label:Display()
                Groupbox:Resize()
            end)
        end

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = Params.Visible ~= false
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Tween = nil,
            Type = "Button",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Library.IsMobile and 25 or 29),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, Library.IsMobile and 6 or 9),
            Parent = Holder,
        })

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                AutoButtonColor = false,
                BackgroundColor3 = LayeredStyle.InputBox,
                Size = UDim2.fromScale(1, 1),
                Text = Button.Text,
                TextColor3 = LayeredStyle.MainText,
                TextSize = Library.IsMobile and 12 or 13,
                TextTransparency = 0.04,
                TextYAlignment = Enum.TextYAlignment.Center,
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = Button.Disabled and LayeredStyle.Border or LayeredStyle.Border,
                Transparency = Button.Disabled and 0.5 or 0,
                Thickness = 1,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = Base,
                })
            )

            return Base, Stroke
        end

        local function InitEvents(Button)
            Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                StopTween(Button.Tween)
                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    BackgroundColor3 = LayeredStyle.ControlHover,
                    TextTransparency = 0,
                })
                Button.Tween:Play()
                TweenService:Create(Button.Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                    Transparency = 0.35,
                }):Play()
            end)
            Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                StopTween(Button.Tween)
                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    BackgroundColor3 = LayeredStyle.InputBox,
                    TextTransparency = 0.04,
                })
                Button.Tween:Play()
                TweenService:Create(Button.Stroke, Library.TweenInfo, {
                    Color = LayeredStyle.Border,
                    Transparency = 0,
                }):Play()
            end)

            Button.Base.MouseButton1Down:Connect(function()
                if Button.Disabled then return end
                TweenService:Create(Button.Base, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    BackgroundColor3 = Library.Scheme.AccentColor:Lerp(LayeredStyle.InputBox, 0.78),
                }):Play()
            end)

            Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    Button.Base.Text = "Are you sure?"
                    Button.Base.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Base].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Base.Text = Button.Text
                    Button.Base.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Base].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait() --// Mouse Button fires without waiting (i hate roblox)
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end)
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and LayeredStyle.ControlRow
                    or LayeredStyle.InputBox
                SubButton.Base.TextTransparency = SubButton.Disabled and 0.8 or 0.04
                SubButton.Stroke.Color = LayeredStyle.Border
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                Library.Registry[SubButton.Base].BackgroundColor3 = function()
                    return SubButton.Disabled and LayeredStyle.ControlRow or LayeredStyle.InputBox
                end
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                Groupbox:Resize()
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Base.Text = Text
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            if SubButton.Risky then
                SubButton.Base.TextColor3 = Library.Scheme.RedColor
                Library.Registry[SubButton.Base].TextColor3 = "RedColor"
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and LayeredStyle.ControlRow
                or LayeredStyle.InputBox
            Button.Base.TextTransparency = Button.Disabled and 0.8 or 0.04
            Button.Stroke.Color = LayeredStyle.Border
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            Library.Registry[Button.Base].BackgroundColor3 = function()
                return Button.Disabled and LayeredStyle.ControlRow or LayeredStyle.InputBox
            end
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            Groupbox:Resize()
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Base.Text = Text
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        if Button.Risky then
            Button.Base.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Button.Base].TextColor3 = "RedColor"
        end

        Button:UpdateColors()
        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker

        function Button:Destroy()
            Button.Destroyed = true

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            AutoButtonColor = false,
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, Library.IsMobile and 30 or 32),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Button,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(36, 0),
            Size = UDim2.new(1, -46, 1, 0),
            Text = Toggle.Text,
            TextColor3 = LayeredStyle.MainText,
            TextSize = Library.IsMobile and 12 or 13,
            TextTransparency = 0.16,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = LayeredStyle.InputBox,
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(16, 16),
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, math.max(2, Library.CornerRadius / 2)),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Checkbox,
        })

        -- Checkbox/Stroke use direct Color3 values, so New() does not create
        -- theme-registry entries for them automatically. Pet Sell Rules uses
        -- AddCheckbox for every "Override Weight" row; without these guards,
        -- Toggle:Display() errors on the first checkbox and the egg-specific
        -- pet list is only partially built.
        Library.Registry[Checkbox] = Library.Registry[Checkbox] or {}
        Library.Registry[CheckboxStroke] = Library.Registry[CheckboxStroke] or {}

        local CheckImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = CheckIcon and CheckIcon.Url or "",
            ImageColor3 = "AccentColor",
            ImageRectOffset = CheckIcon and CheckIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = CheckIcon and CheckIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(12, 12),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                CheckImage.ImageTransparency = Toggle.Value and 0.8 or 1

                Checkbox.BackgroundColor3 = LayeredStyle.InputBox
                CheckboxStroke.Color = LayeredStyle.Border
                CheckboxStroke.Transparency = 0.45
                Library.Registry[Checkbox].BackgroundColor3 = function()
                    return LayeredStyle.InputBox
                end
                Library.Registry[CheckboxStroke].Color = function()
                    return LayeredStyle.Border
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(CheckImage, Library.TweenInfo, {
                ImageTransparency = Toggle.Value and 0 or 1,
            }):Play()

            Checkbox.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor:Lerp(LayeredStyle.InputBox, 0.82)
                or LayeredStyle.InputBox
            CheckboxStroke.Color = Toggle.Value and Library.Scheme.AccentColor or LayeredStyle.Border
            CheckboxStroke.Transparency = Toggle.Value and 0.08 or 0
            Library.Registry[Checkbox].BackgroundColor3 = function()
                return Toggle.Value and Library.Scheme.AccentColor:Lerp(LayeredStyle.InputBox, 0.82)
                    or LayeredStyle.InputBox
            end
            Library.Registry[CheckboxStroke].Color = function()
                return Toggle.Value and Library.Scheme.AccentColor or LayeredStyle.Border
            end
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseEnter:Connect(function()
            if Toggle.Disabled then return end
            TweenService:Create(Button, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.ControlHover,
            }):Play()
        end))
        table.insert(Toggle.Connections, Button.MouseLeave:Connect(function()
            if Toggle.Disabled then return end
            TweenService:Create(Button, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.ControlRow,
            }):Play()
        end))

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label] = Library.Registry[Label] or {}
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            AutoButtonColor = false,
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, Library.IsMobile and 30 or 32),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Button,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -64, 1, 0),
            Text = Toggle.Text,
            -- Use a function so New() registers this property. Some toggle
            -- states later update Library.Registry[Label].TextColor3.
            TextColor3 = function()
                return LayeredStyle.MainText
            end,
            TextSize = Library.IsMobile and 12 or 13,
            TextTransparency = 0.4,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextWrapped = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            -- Must be registered because Toggle:Display() changes the registry
            -- entry between AccentColor and the layered inactive color.
            BackgroundColor3 = function()
                return LayeredStyle.InputBox
            end,
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(34, 19),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            -- Same reason as Switch: Toggle:Display() updates this registry row.
            Color = function()
                return LayeredStyle.Border
            end,
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or LayeredStyle.InputBox
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or LayeredStyle.Border

            -- Defensive fallback for executors/forks that may skip registry setup.
            Library.Registry[Switch] = Library.Registry[Switch] or {}
            Library.Registry[SwitchStroke] = Library.Registry[SwitchStroke] or {}
            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or function() return LayeredStyle.InputBox end
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or function() return LayeredStyle.Border end

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:UpdateDependencyBoxes()

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseEnter:Connect(function()
            if Toggle.Disabled then return end
            TweenService:Create(Button, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.ControlHover,
            }):Play()
        end))
        table.insert(Toggle.Connections, Button.MouseLeave:Connect(function()
            if Toggle.Disabled then return end
            TweenService:Create(Button, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.ControlRow,
            }):Play()
        end))

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Toggles[Idx] = nil
        end

        return Toggle
    end

    -- ZANJI: reusable, stable two-column row for ANY pair of controls.
    -- Example:
    --   local dropdown, input = box:AddControlPair(
    --       function(left) return left:AddDropdown("MyDropdown", {...}) end,
    --       function(right) return right:AddInput("MyInput", {...}) end
    --   )
    -- Both controls keep their OWN holders, callbacks and state. Rebuilding
    -- dropdown options or changing a selection cannot detach its sibling.
    -- This works in all tabs/groupboxes, not only Garden > Planting.
    function Funcs:AddControlPair(LeftBuilder, RightBuilder, Info)
        assert(type(LeftBuilder) == "function", "AddControlPair: left builder must be a function")
        assert(type(RightBuilder) == "function", "AddControlPair: right builder must be a function")
        assert(self.Container ~= nil, "AddControlPair: requires a groupbox container")
        if self.Destroyed then return nil, nil, nil end

        Info = type(Info) == "table" and Info or {}
        local Owner = self
        local Gap = math.clamp(tonumber(Info.Gap) or (Library.IsMobile and 4 or 6), 0, 24)
        local LeftRatio = math.clamp(tonumber(Info.LeftRatio) or 0.5, 0.2, 0.8)

        -- The row itself is the ONE item in the outer group's UIListLayout.
        -- Inside it, each control gets a separate stable column/container.
        local Row = New("Frame", {
            Name = "ZanjiControlPair",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            Visible = true,
            Parent = Owner.Container,
        })

        local LeftCell = New("Frame", {
            Name = "LeftControl",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(LeftRatio, -Gap * LeftRatio, 1, 0),
            Parent = Row,
        })
        local RightCell = New("Frame", {
            Name = "RightControl",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = false,
            Position = UDim2.new(LeftRatio, Gap * (1 - LeftRatio), 0, 0),
            Size = UDim2.new(1 - LeftRatio, -Gap * (1 - LeftRatio), 1, 0),
            Parent = Row,
        })

        local LeftList = New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 0),
            Parent = LeftCell,
        })
        local RightList = New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 0),
            Parent = RightCell,
        })

        -- A proxy redirects only the control's parent. Its methods, elements,
        -- change callbacks, dependency tracking and Resize still belong to
        -- the ORIGINAL groupbox, so the paired controls behave normally.
        local function ColumnProxy(Cell)
            return setmetatable({ Container = Cell }, {
                __index = function(_, Key)
                    return Owner[Key]
                end,
            })
        end

        local LeftControl = LeftBuilder(ColumnProxy(LeftCell))
        local RightControl = RightBuilder(ColumnProxy(RightCell))

        local function MeasuredHeight(Cell, List)
            local Scale = math.max(tonumber(Library.DPIScale) or 1, 0.01)
            local Measured = List.AbsoluteContentSize.Y / Scale
            -- Before the first layout pass, the list size can still be 0.
            -- This fallback prevents the row from temporarily disappearing.
            if Measured <= 0 then
                for _, Child in ipairs(Cell:GetChildren()) do
                    if Child:IsA("GuiObject") and Child.Visible then
                        Measured = Measured + math.max(0, Child.Size.Y.Offset)
                    end
                end
            end
            return math.max(0, Measured)
        end

        local function SyncPairHeight()
            if Owner.Destroyed or not Row.Parent then return end
            local H = math.max(MeasuredHeight(LeftCell, LeftList), MeasuredHeight(RightCell, RightList))
            local ShouldShow = H > 0
            if Row.Visible ~= ShouldShow then
                Row.Visible = ShouldShow
            end
            local Rounded = math.ceil(H)
            if Row.Size.Y.Offset ~= Rounded then
                Row.Size = UDim2.new(1, 0, 0, Rounded)
                Owner:Resize()
            end
        end

        local function DeferPairSync()
            if not Owner.Destroyed and Row.Parent then
                task.defer(SyncPairHeight)
            end
        end
        local LeftConnection = LeftList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(DeferPairSync)
        local RightConnection = RightList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(DeferPairSync)
        if Owner.Connections then
            table.insert(Owner.Connections, LeftConnection)
            table.insert(Owner.Connections, RightConnection)
        end
        DeferPairSync()
        return LeftControl, RightControl, Row
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        Info = Info or {}
        if Info.ZanjiGardenStyle == nil then Info.ZanjiGardenStyle = true end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            -- Mobile keyboards should edit the existing value, not erase it on focus.
            -- Keep the original desktop behavior for controls that intentionally request clear-on-focus.
            ClearTextOnFocus = not Library.IsMobile and Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,
            ShowSavedValue = Info.ShowSavedValue ~= false,
            BaseText = tostring(Info.Text or "Input"),

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Input",
        }

        -- V11.10 unified control metrics.
        local ControlTopPadding = Library.IsMobile and 5 or 6
        local OriginalControlLabelHeight = Library.IsMobile and 12 or 14
        local ControlLabelHeight = OriginalControlLabelHeight
        -- Key-entry labels must never render as ZANJIH... at smaller widths.
        -- Ordinary input rows keep their original compact single-line layout.
        local WrapInputTitle = Info.WrapTitle == true or (
            Info.WrapTitle ~= false and tostring(Info.Text or ""):lower():find("key", 1, true) ~= nil
        )
        local ControlLabelGap = 3
        local ControlFieldHeight = Library.IsMobile and 25 or 29
        local ControlBottomPadding = Library.IsMobile and 5 or 6
        local ControlFieldTop = ControlTopPadding + ControlLabelHeight + ControlLabelGap
        local ControlHolderHeight = ControlFieldTop + ControlFieldHeight + ControlBottomPadding

        local Holder = New("Frame", {
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, ControlHolderHeight),
            Visible = Input.Visible,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Holder,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(Library.IsMobile and 8 or 10, ControlTopPadding),
            Size = UDim2.new(1, Library.IsMobile and -16 or -20, 0, ControlLabelHeight),
            Text = Input.Text,
            -- Render the native committed-value indicator (Label: value).
            -- The label is refreshed only when the input value is committed.
            RichText = true,
            TextColor3 = LayeredStyle.MainText,
            TextSize = Library.IsMobile and 12 or 13,
            TextWrapped = WrapInputTitle,
            TextTruncate = WrapInputTitle and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = WrapInputTitle and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            ZIndex = 2,
            Parent = Holder,
        })

        -- V11.24: show the last committed/saved value in the title so users can
        -- immediately tell whether an edit was actually accepted. The green
        -- value changes only when Input:SetValue commits a value, not merely
        -- while the user is typing in a Finished input.
        local function EscapeInputRichText(Value)
            local Text = tostring(Value == nil and "" or Value)
            Text = Text:gsub("&", "&amp;")
            Text = Text:gsub("<", "&lt;")
            Text = Text:gsub(">", "&gt;")
            Text = Text:gsub('"', "&quot;")
            Text = Text:gsub("'", "&apos;")
            return Text
        end

        local function SavedValueText(Value)
            local Text = tostring(Value == nil and "" or Value)
            if Trim(Text) == "" then
                return "---"
            end
            return Text
        end

        local function RefreshSavedValueLabel()
            if Input.ShowSavedValue ~= true then
                Label.Text = Input.BaseText
                return
            end

            local Base = tostring(Input.BaseText or "Input"):gsub("%s*:%s*$", "")
            local Saved = SavedValueText(Input.Value)
            local indicatorColor = "#43E17D"
            if Info.ZanjiGardenStyle == true and tonumber(Saved) == 0 then
                indicatorColor = "#FF646C"
            end
            Label.Text = EscapeInputRichText(Base)
                .. ': <font color="' .. indicatorColor .. '"><b>'
                .. EscapeInputRichText(Saved)
                .. "</b></font>"
        end

        RefreshSavedValueLabel()

        local BoxClip -- initialized below; repositioned when the title grows
        local function RefreshInputTitleSize()
            if not WrapInputTitle or Input.Destroyed then return end
            local Width = Label.AbsoluteSize.X
            if Width <= 24 then return end -- wait for the groupbox to mount
            local TextWidth = math.max(12, Width / math.max(Library.DPIScale, 0.1) - 4)
            local _, TextHeight = Library:GetTextBounds(Label.Text, Label.FontFace, Label.TextSize, TextWidth)
            local NewLabelHeight = math.max(OriginalControlLabelHeight, math.ceil(TextHeight) + 3)
            if NewLabelHeight == ControlLabelHeight then return end
            ControlLabelHeight = NewLabelHeight
            ControlFieldTop = ControlTopPadding + ControlLabelHeight + ControlLabelGap
            Holder.Size = UDim2.new(1, 0, 0, ControlFieldTop + ControlFieldHeight + ControlBottomPadding)
            Label.Size = UDim2.new(1, Library.IsMobile and -16 or -20, 0, ControlLabelHeight)
            if BoxClip then
                BoxClip.Position = UDim2.new(0, Library.IsMobile and 8 or 10, 0, ControlFieldTop)
            end
            Groupbox:Resize()
        end

        -- ZANJI: every AddInput uses one fixed 30px single-line field.
        -- When unfocused, a clipped TextLabel preview renders long values with
        -- ... at the end. When focused, the real TextBox takes over so editing
        -- and cursor scrolling still work normally.
        BoxClip = New("Frame", {
            AnchorPoint = Vector2.zero,
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Position = UDim2.new(0, Library.IsMobile and 8 or 10, 0, ControlFieldTop),
            Size = UDim2.new(1, Library.IsMobile and -16 or -20, 0, ControlFieldHeight),
            Parent = Holder,
        })

        local Preview = New("TextLabel", {
            Active = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(1, -18, 1, 0),
            Text = tostring(Input.Value or ""),
            TextColor3 = LayeredStyle.MainText,
            FontFace = Info.ZanjiGardenStyle == true
                and Font.fromEnum(Enum.Font.GothamBold) or Library.Scheme.Font,
            TextSize = Library.IsMobile and 12 or 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextWrapped = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 1,
            Parent = BoxClip,
        })

        local Box = New("TextBox", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            ClipsDescendants = true,
            MultiLine = false,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Text = Input.Value,
            TextColor3 = LayeredStyle.MainText,
            FontFace = Info.ZanjiGardenStyle == true
                and Font.fromEnum(Enum.Font.GothamBold) or Library.Scheme.Font,
            TextEditable = not Input.Disabled,
            TextScaled = false,
            TextWrapped = false,
            TextSize = Library.IsMobile and 12 or 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 2,
            Parent = BoxClip,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 9),
            PaddingRight = UDim.new(0, 9),
            Parent = Box,
        })

        local Editing = false

        local function IsTextboxEditing()
            if Editing then
                return true
            end

            local ok, focused = pcall(function()
                return Box:IsFocused()
            end)
            if ok and focused == true then
                return true
            end

            -- Some mobile Roblox clients update CursorPosition while the
            -- software keyboard is open before/without a reliable Focused
            -- callback. Treat an active cursor as editing as well.
            return tonumber(Box.CursorPosition) ~= nil and Box.CursorPosition >= 0
        end

        local function RefreshPreview()
            local raw = tostring(Box.Text or "")
            local empty = raw == ""

            Preview.Text = empty and tostring(Input.Placeholder or "") or raw
            Preview.TextTransparency = Input.Disabled and 0.8 or (empty and 0.5 or 0)

            -- Android/touch clients can lose the preview/edit handoff after
            -- reopening the software keyboard. On mobile the real TextBox is
            -- therefore the single renderer in both focused and unfocused
            -- states. This keeps every keystroke visible on every focus cycle.
            if Library.IsMobile then
                Preview.Visible = false
                Box.TextColor3 = LayeredStyle.MainText
                Box.TextTransparency = Input.Disabled and 0.8 or 0
                return
            end

            local editingNow = IsTextboxEditing()
            Preview.Visible = not editingNow
            Box.TextColor3 = LayeredStyle.MainText
            Box.TextTransparency = editingNow and (Input.Disabled and 0.8 or 0) or 1
        end

        local BoxStroke = New("UIStroke", {
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = BoxClip,
        })
        Library.Registry[BoxStroke] = Library.Registry[BoxStroke] or {}

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = BoxClip,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            RefreshPreview()
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text
            RefreshPreview()
            RefreshSavedValueLabel()
            RefreshInputTitleSize()

            if not Input.Disabled then
                Input:RunChanged()
            end
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            Groupbox:Resize()
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Input.BaseText = tostring(Text or "")
            RefreshSavedValueLabel()
            RefreshInputTitleSize()
        end

        if Input.Finished then
            ConnectTextBoxSubmit(Box, function(Enter)
                if Input.Destroyed then return end
                if Enter and not Input.Disabled then
                    Input:SetValue(Box.Text)
                else
                    Box.Text = tostring(Input.Value or "")
                    RefreshPreview()
                end
            end, Input.Connections)
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            Editing = true
            -- Force visibility immediately; some touch keyboards repaint the
            -- TextBox before the next property-change event.
            Preview.Visible = false
            Box.TextColor3 = LayeredStyle.MainText
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            RefreshPreview()
            task.defer(function()
                if not Input.Destroyed then
                    RefreshPreview()
                end
            end)
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxClip, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputHover,
            }):Play()
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
                Thickness = 1.15,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            Editing = false
            RefreshPreview()
            Library.Registry[BoxStroke].Color = function()
                return LayeredStyle.Border
            end
            TweenService:Create(BoxClip, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputBox,
            }):Play()
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = LayeredStyle.Border,
                Thickness = 1,
            }):Play()
        end))

        table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
            RefreshPreview()
        end))

        table.insert(Input.Connections, Box:GetPropertyChangedSignal("CursorPosition"):Connect(function()
            RefreshPreview()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        if WrapInputTitle then
            -- React to the actual available width after tab switches/resizing.
            -- Ignore height-only changes caused by this same resize function.
            local LastTitleWidth = -1
            table.insert(Input.Connections, Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if Input.Destroyed or Groupbox.Destroyed then return end
                local Width = Holder.AbsoluteSize.X
                if math.abs(Width - LastTitleWidth) < 0.5 then return end
                LastTitleWidth = Width
                RefreshInputTitleSize()
            end))
            task.defer(function()
                if not Input.Destroyed and not Groupbox.Destroyed then
                    RefreshInputTitleSize()
                end
            end)
        end
        Groupbox:Resize()

        Input.Holder = Holder
        Input.TextBox = Box
        Input.DisplayText = Preview
        Input.BoxClip = BoxClip
        RefreshPreview()
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        __ZanjiUICompat.InstallInput(Input)
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, Info.Compact and 34 or 52),
            Visible = Slider.Visible,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Holder,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(10, 6),
                Size = UDim2.new(1, -20, 0, 14),
                Text = Slider.Text,
                TextColor3 = LayeredStyle.MainText,
                TextSize = Library.IsMobile and 12 or 13,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = LayeredStyle.InputBox,
            Position = UDim2.new(0, 10, 1, -8),
            Size = UDim2.new(1, -20, 0, 16),
            Text = "",
            Parent = Holder,
        })

        New("UIStroke", {
            Color = LayeredStyle.Border,
            Parent = Bar,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = Library.IsMobile and 12 or 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = Bar.ZIndex + 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = "DarkColor",
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local InputTextBox
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = Library.IsMobile and 12 or 13,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = Bar.ZIndex + 3,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = Bar,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = InputTextBox,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Bar,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Bar,
            })
        )

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Fill,
            })
        )

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            if Slider.Disabled then
                return
            end

            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            Groupbox:Resize()
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text
                local AsNum = tonumber(Text)

                if #tostring(Text) > 0 and not AsNum and Text ~= "-" then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local DecimalPos = Text:find("%.")
                    if DecimalPos and Slider.Rounding > 0 then
                        local Decimals = #Text - DecimalPos
                        if Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text

                    if AsNum then
                        if AsNum > Slider.Max then
                            InputTextBox.Text = tostring(Slider.Max)
                        elseif AsNum < Slider.Min then
                            InputTextBox.Text = tostring(Slider.Min)
                        end
                    end
                end
            end))

            ConnectTextBoxSubmit(InputTextBox, function(Enter)
                if Slider.Destroyed then return end
                InputTextBox.Visible = false
                DisplayLabel.Visible = true
                if not Enter then return end

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end, Slider.Connections)
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = false
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            if Library.ActiveTab then
                for _, Side in Library.ActiveTab.Sides do
                    Side.ScrollingEnabled = true
                end
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end
        end))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Slider
    end

    local function ZanjiIsEmptyDropdownValue(Value)
        if Value == nil then return true end
        if typeof(Value) ~= "string" then return false end
        local normalized = tostring(Value):gsub("%s+", ""):lower()
        return normalized == ""
            or normalized == "-"
            or normalized == "--"
            or normalized == "---"
            or normalized == "none"
            or normalized == "nil"
    end

    function Funcs:AddValueDropdown(Idx, Info)
        Info = Info or {}
        if Info.ZanjiGardenStyle == nil then Info.ZanjiGardenStyle = true end
        Info = Library:Validate(Info, Templates.Dropdown)
        Info.LabelValueDropdown = true

        if Info.AllowNull == true and Info.Multi ~= true then
            if ZanjiIsEmptyDropdownValue(Info.Default) then
                Info.Default = nil
            end
            if typeof(Info.Values) == "table" then
                local cleaned = {}
                for key, item in pairs(Info.Values) do
                    if typeof(key) == "number" then
                        local rawValue = item
                        if typeof(item) == "table" then
                            rawValue = item.Value or item.Text or item.Title or item.Label or item.Name or item[1]
                        end
                        if not ZanjiIsEmptyDropdownValue(rawValue) then
                            table.insert(cleaned, item)
                        end
                    else
                        -- Preserve map-style value dropdowns (display -> value).
                        if not ZanjiIsEmptyDropdownValue(key)
                            and not ZanjiIsEmptyDropdownValue(item) then
                            cleaned[key] = item
                        end
                    end
                end
                Info.Values = cleaned
            end
        end

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local UseValueOptions = Info.LabelValueDropdown == true

        local function NormalizeDropdownValues(Values)
            if not UseValueOptions then
                return Values, nil, nil, nil
            end

            local NormalizedValues = {}
            local NormalizedOptions = {}
            local OptionByValue = {}
            local ValueLookup = {}

            local function AddOption(Text, Value, Raw)
                if Value == nil then
                    return
                end

                if Text == nil then
                    Text = Value
                end

                local Option = {
                    Text = Text,
                    Value = Value,
                    Raw = Raw,
                    RowInput =
                        typeof(Raw) == "table"
                        and typeof(Raw.RowInput) == "table"
                        and Raw.RowInput
                        or nil,
                    RowInput2 =
                        typeof(Raw) == "table"
                        and typeof(Raw.RowInput2) == "table"
                        and Raw.RowInput2
                        or nil,
                }

                table.insert(NormalizedOptions, Option)
                table.insert(NormalizedValues, Value)

                OptionByValue[Value] = Option
                ValueLookup[Value] = true
            end

            if typeof(Values) ~= "table" then
                return NormalizedValues, NormalizedOptions, OptionByValue, ValueLookup
            end

            for _, Item in ipairs(Values) do
                if typeof(Item) == "table" and (Item.Value ~= nil or Item.Text ~= nil or Item.Title ~= nil or Item.Label ~= nil or Item.Name ~= nil) then
                    local Text = Item.Text or Item.Title or Item.Label or Item.Name or Item[1] or Item.Value
                    local Value = Item.Value

                    if Value == nil then
                        if Item[2] ~= nil then
                            Value = Item[2]
                        else
                            Value = Text
                        end
                    end

                    AddOption(Text, Value, Item)
                else
                    AddOption(Item, Item, Item)
                end
            end

            local MapOptions = {}
            for Text, Value in pairs(Values) do
                if typeof(Text) ~= "number" then
                    table.insert(MapOptions, {
                        Text = Text,
                        Value = Value,
                    })
                end
            end

            table.sort(MapOptions, function(A, B)
                return tostring(A.Text):lower() < tostring(B.Text):lower()
            end)

            for _, Option in ipairs(MapOptions) do
                AddOption(Option.Text, Option.Value, Option)
            end

            return NormalizedValues, NormalizedOptions, OptionByValue, ValueLookup
        end

        local InitialValues, InitialOptions, InitialOptionByValue, InitialValueLookup = NormalizeDropdownValues(Info.Values)

        local Dropdown = {
            Text = typeof(Info.Text) == "string" and Info.Text or nil,
            Value = Info.Multi and {} or nil,
            Values = InitialValues,
            RawValues = Info.Values,
            ValueOptions = InitialOptions,
            OptionByValue = InitialOptionByValue,
            ValueLookup = InitialValueLookup,
            DisabledValues = Info.DisabledValues,
            Multi = Info.Multi,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            RefreshFunc = Info.RefreshFunc or Info.RefreshValues,
            InventoryRefresh = Info.InventoryRefresh == true,
            EquipFunc = type(Info.EquipFunc) == "function" and Info.EquipFunc or nil,
            ShowEquipAction = Info.ShowEquipAction == true or type(Info.EquipFunc) == "function",

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local CompactMobileDropdown = Library.IsMobile == true
        local ControlTopPadding = CompactMobileDropdown and 5 or 6
        local ControlLabelHeight = CompactMobileDropdown and 12 or 14
        local ControlLabelGap = 3
        local ControlFieldHeight = CompactMobileDropdown and 25 or 29
        local ControlBottomPadding = CompactMobileDropdown and 5 or 6
        local ControlFieldTop = ControlTopPadding + ControlLabelHeight + ControlLabelGap
        local ControlHolderHeight = Dropdown.Text
            and (ControlFieldTop + ControlFieldHeight + ControlBottomPadding)
            or (ControlFieldHeight + ControlTopPadding + ControlBottomPadding)

        local Holder = New("Frame", {
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, ControlHolderHeight),
            Visible = Dropdown.Visible,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Holder,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(CompactMobileDropdown and 8 or 10, ControlTopPadding),
            Size = UDim2.new(1, CompactMobileDropdown and -16 or -20, 0, ControlLabelHeight),
            Text = Dropdown.Text,
            TextColor3 = LayeredStyle.MainText,
            TextSize = Library.IsMobile and 12 or 13,
            TextTruncate = Enum.TextTruncate.None,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = not not Info.Text,
            ZIndex = 2,
            Parent = Holder,
        })

        local Display = New("TextButton", {
            Active = not Dropdown.Disabled,
            AnchorPoint = Vector2.zero,
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Position = UDim2.new(0, CompactMobileDropdown and 8 or 10, 0, Dropdown.Text and ControlFieldTop or ControlTopPadding),
            Size = UDim2.new(1, CompactMobileDropdown and -16 or -20, 0, ControlFieldHeight),
            Text = "---",
            RichText = true,
            TextSize = Library.IsMobile and 12 or 13,
            TextTruncate = Enum.TextTruncate.None,
            TextWrapped = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 1,
            Parent = Holder,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Display,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 9),
            -- Reserve only the chevron footprint; the chevron itself is parented
            -- to Holder so this padding never changes its physical position.
            PaddingRight = UDim.new(0, CompactMobileDropdown and 28 or 32),
            Parent = Display,
        })

        New("UIStroke", {
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Display,
        })

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Image = ArrowIcon and ArrowIcon.Url or "",
            ImageColor3 = LayeredStyle.SecondaryText,
            ImageRectOffset = ArrowIcon and ArrowIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ArrowIcon and ArrowIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.28,
            -- Parent to Holder: the icon stays vertically centered in its field
            -- and only ~7-8px from the field's actual right border.
            Position = UDim2.new(
                1,
                CompactMobileDropdown and -16 or -18,
                0,
                (Dropdown.Text and ControlFieldTop or ControlTopPadding) + (ControlFieldHeight / 2)
            ),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 3,
            Parent = Holder,
        })

        Display.MouseEnter:Connect(function()
            if Dropdown.Disabled then return end
            TweenService:Create(Display, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputHover,
            }):Play()
            TweenService:Create(ArrowImage, Library.TweenInfo, {
                ImageColor3 = Library.Scheme.AccentColor,
                ImageTransparency = 0.08,
            }):Play()
        end)
        Display.MouseLeave:Connect(function()
            if Dropdown.Disabled then return end
            TweenService:Create(Display, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputBox,
            }):Play()
            TweenService:Create(ArrowImage, Library.TweenInfo, {
                ImageColor3 = LayeredStyle.SecondaryText,
                ImageTransparency = 0.35,
            }):Play()
        end)

        local ClickBlocker = New("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 0.62, -- subtle focus dim
            BorderSizePixel = 0,
            Modal = true,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Visible = false,
            ZIndex = 119,
            Parent = Library.ScreenGui,
        })

        local Popup = New("Frame", {
            Active = true,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = LayeredStyle.OuterBox,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(
                Library.IsMobile and 250 or (tonumber(Info.PopupWidth) or 560),
                Library.IsMobile and 220 or (tonumber(Info.PopupHeight) or 470)
            ),
            Visible = false,
            ZIndex = 120,
            Parent = Library.ScreenGui,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 2),
            Parent = Popup,
        })

        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1.2,
            Transparency = 0.15,
            Color = LayeredStyle.Border,
            Parent = Popup,
        })

        local PopupHeaderBg = New("Frame", {
            BackgroundColor3 = LayeredStyle.OuterBox,
            BorderSizePixel = 0,
            ZIndex = 120,
            Parent = Popup,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = PopupHeaderBg,
        })

        local PopupHeaderDivider = New("Frame", {
            BackgroundColor3 = LayeredStyle.Separator,
            BorderSizePixel = 0,
            ZIndex = 121,
            Parent = Popup,
        })

        local PopupBody = New("Frame", {
            BackgroundColor3 = LayeredStyle.InnerBox,
            BorderSizePixel = 0,
            ZIndex = 121,
            Parent = Popup,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = PopupBody,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Transparency = 0.15,
            Parent = PopupBody,
        })

        local Header = New("Frame", {
            Active = true,
            BackgroundTransparency = 1,
            ZIndex = 122,
            Parent = Popup,
        })

        local Title = New("TextLabel", {
            BackgroundTransparency = 1,
            Text = Dropdown.Text or "Select",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 15,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 123,
            Parent = Header,
        })

        local CloseButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = Info.Multi and "Done" or "Close",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 13,
            ZIndex = 123,
            Parent = Header,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = CloseButton,
        })

        local CloseButtonStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = Library.Scheme.AccentColor,
            Thickness = 1,
            Transparency = 0.45,
            Parent = CloseButton,
        })

        local SearchInput = New("TextBox", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            PlaceholderText = tostring(Info.SearchPlaceholder or "Search items..."),
            PlaceholderColor3 = LayeredStyle.SecondaryText,
            ClearTextOnFocus = false,
            TextColor3 = LayeredStyle.MainText,
            TextTransparency = 0,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = Info.Searchable == true,
            ZIndex = 123,
            Parent = PopupBody,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = SearchInput,
        })
        local SearchInputStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = SearchInput,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 8),
            Parent = SearchInput,
        })

        local function RefreshSearchTypingVisual()
            -- Keep mobile search text readable at every edit state.
            -- Do not recolor an empty focused TextBox to fake-hide the caret.
            SearchInput.TextTransparency = 0
            SearchInput.TextColor3 = LayeredStyle.MainText
        end

        SearchInput.Focused:Connect(function()
            RefreshSearchTypingVisual()
            TweenService:Create(SearchInput, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputHover,
            }):Play()
            TweenService:Create(SearchInputStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
                Transparency = 0.18,
            }):Play()
        end)
        SearchInput.FocusLost:Connect(function()
            SearchInput.TextTransparency = 0
            SearchInput.TextColor3 = LayeredStyle.MainText
            TweenService:Create(SearchInput, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputBox,
            }):Play()
            TweenService:Create(SearchInputStroke, Library.TweenInfo, {
                Color = LayeredStyle.Border,
                Transparency = 0,
            }):Play()
        end)

        local BulkActions = New("Frame", {
            BackgroundTransparency = 1,
            Visible = (Info.Multi == true and Info.ShowBulkActions ~= false)
                or (Dropdown.InventoryRefresh and type(Dropdown.RefreshFunc) == "function")
                or (Dropdown.ShowEquipAction and type(Dropdown.EquipFunc) == "function"),
            ZIndex = 123,
            Parent = PopupBody,
        })

        local SelectAllButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = "Select All",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = SelectAllButton,
        })

        local ClearButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = "Clear",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = ClearButton,
        })

        local RefreshButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = "Refresh",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = Dropdown.InventoryRefresh and type(Dropdown.RefreshFunc) == "function",
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = RefreshButton,
        })

        local EquipButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = tostring(Info.EquipText or "Equip"),
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = Dropdown.ShowEquipAction and type(Dropdown.EquipFunc) == "function",
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = EquipButton,
        })

local List = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            -- Darker canvas makes every option row visibly separate.
            BackgroundColor3 = LayeredStyle.OuterBox,
            BorderColor3 = LayeredStyle.Border,
            BorderSizePixel = 1,
            ClipsDescendants = true,
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = LayeredStyle.SecondaryText,
            ScrollBarThickness = 4,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            ZIndex = 123,
            Parent = PopupBody,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = List,
        })

        local ListLayout = New("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = List,
        })

        -- The reference keeps the first/last option away from the list border.
        -- These transparent spacers plus the 4px list gap create ~8px top/bottom breathing room.
        local ListTopSpacer = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = -1000000,
            Size = UDim2.new(1, 0, 0, 4),
            Parent = List,
        })

        local ListBottomSpacer = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 1000000,
            Size = UDim2.new(1, 0, 0, 4),
            Parent = List,
        })

        local ResizeHandle = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            AutoButtonColor = false,
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(1, 1),
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Visible = false,
            ZIndex = 124,
            Parent = Popup,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = ResizeHandle,
        })

        local Buttons = {}
        local MenuState = { Active = false, Menu = Popup }
        local PopupFixedWidth = tonumber(Info.PopupWidth) or 560
        local PopupFixedHeight = tonumber(Info.PopupHeight) or 460
        local CurrentRowHeight = Info.RowInputRows == true and 44 or 38
        local CurrentRowGap = 4
        local CurrentOptionTextSize = 13
        local RenderVirtualRows
        local LayoutRowInputControls
        local VirtualState = {
            Active = false,
            Values = {},
            DisabledLookup = {},
            Rows = {},
            RowCount = 0,
            LastFirstIndex = -1,
        }
        local VirtualDropdownThreshold = tonumber(Info.VirtualDropdownThreshold) or (Library.IsMobile and 64 or 80)
        local VirtualDropdownBuffer = tonumber(Info.VirtualDropdownBuffer) or 12

        local function ClearDropdownList()
            VirtualState.Active = false
            VirtualState.Values = {}
            VirtualState.DisabledLookup = {}
            VirtualState.RowCount = 0
            VirtualState.LastFirstIndex = -1

            for Button, _ in pairs(Buttons) do
                if Button then
                    Button:Destroy()
                end
            end

            table.clear(Buttons)
            table.clear(VirtualState.Rows)

            ListLayout.Parent = List
            List.AutomaticCanvasSize = Enum.AutomaticSize.Y
            List.CanvasSize = UDim2.fromOffset(0, 0)
            List.CanvasPosition = Vector2.zero
        end

        local function StripRichText(Text)
            return tostring(Text or ""):gsub("<[^<>]->", "")
        end

        local function ContainsValue(Value)
            if UseValueOptions then
                return Dropdown.ValueLookup and Dropdown.ValueLookup[Value] == true
            end

            return table.find(Dropdown.Values, Value) ~= nil
        end

        local function ResolveOptionValue(Value)
            if UseValueOptions and typeof(Value) == "table" and Value.Value ~= nil then
                return Value.Value
            end

            return Value
        end

        local function GetOptionText(Value)
            if UseValueOptions then
                local Option = Dropdown.OptionByValue and Dropdown.OptionByValue[Value]
                if Option and Option.Text ~= nil then
                    return ZanjiTintDropdownOption(Option.Text, Info.ZanjiColorKind)
                end
            end

            return ZanjiTintDropdownOption(Value, Info.ZanjiColorKind)
        end

        local function GetRowInputInfo(Value, Slot)
            if not UseValueOptions then return nil end
            local Option = Dropdown.OptionByValue and Dropdown.OptionByValue[Value]
            local RowInput = Option and (Slot == 2 and Option.RowInput2 or Option.RowInput) or nil
            return typeof(RowInput) == "table" and RowInput or nil
        end

        local function EscapeRowInputRichText(Value)
            local Text = tostring(Value == nil and "" or Value)
            Text = Text:gsub("&", "&amp;")
            Text = Text:gsub("<", "&lt;")
            Text = Text:gsub(">", "&gt;")
            Text = Text:gsub('"', "&quot;")
            Text = Text:gsub("'", "&apos;")
            return Text
        end

        local function ResolveRowInputValue(RowInfo, Value)
            if typeof(RowInfo) ~= "table" then
                return ""
            end

            local Source =
                RowInfo.GetValue
                or RowInfo.Value
                or RowInfo.Default

            if typeof(Source) == "function" then
                local ok, result =
                    pcall(
                        Source,
                        Value,
                        Dropdown,
                        RowInfo
                    )

                Source =
                    ok
                    and result
                    or RowInfo.Default
            end

            return tostring(Source == nil and "" or Source)
        end

        local function NormalizeRowInputValue(RowInfo, RawValue, Fallback)
            local Text = tostring(RawValue == nil and "" or RawValue)

            if RowInfo.Numeric == true then
                local Number = tonumber(Text)

                if not Number
                    or Number ~= Number
                    or Number == math.huge
                    or Number == -math.huge
                then
                    return tostring(Fallback or "")
                end

                if tonumber(RowInfo.Min) then
                    Number = math.max(tonumber(RowInfo.Min), Number)
                end
                if tonumber(RowInfo.Max) then
                    Number = math.min(tonumber(RowInfo.Max), Number)
                end

                local Decimals = tonumber(RowInfo.Decimals)
                if Decimals then
                    Decimals = math.clamp(math.floor(Decimals), 0, 6)
                    Text = string.format("%." .. tostring(Decimals) .. "f", Number)
                    if RowInfo.TrimZeros ~= false then
                        Text = Text:gsub("(%..-)0+$", "%1")
                        Text = Text:gsub("%.$", "")
                    end
                else
                    Text = tostring(Number)
                end
            elseif RowInfo.AllowEmpty ~= true and Text == "" then
                Text = tostring(Fallback or "")
            end

            return Text
        end

        local function GetDisplayText(Value)
            if UseValueOptions then
                local Option = Dropdown.OptionByValue and Dropdown.OptionByValue[Value]
                local Text = Option and Option.Text or Value

                if Info.FormatDisplayValue then
                    return ZanjiTintDropdownOption(Info.FormatDisplayValue(Value, Text, Option), Info.ZanjiColorKind)
                end

                return ZanjiTintDropdownOption(Text, Info.ZanjiColorKind)
            end

            return ZanjiTintDropdownOption(
                Info.FormatDisplayValue and Info.FormatDisplayValue(Value) or Value,
                Info.ZanjiColorKind)
        end

        local function GetSearchText(Value)
            if UseValueOptions then
                return (StripRichText(GetOptionText(Value)) .. " " .. tostring(Value)):lower()
            end

            return tostring(Value):lower()
        end

        local function IsSelected(Value)
            if Info.Multi then
                return Dropdown.Value[Value] == true
            end
            return Dropdown.Value == Value
        end

        local function UpdateCloseButtonStyle()
            if Info.Multi then
                CloseButton.Text = "Done"
                CloseButton.BackgroundColor3 = Library.Scheme.AccentColor:Lerp(Library.Scheme.MainColor, 0.34)
                CloseButtonStroke.Color = Library.Scheme.AccentColor:Lerp(Library.Scheme.WhiteColor, 0.12)
                CloseButtonStroke.Transparency = 0.2
            else
                CloseButton.Text = "Close"
                CloseButton.BackgroundColor3 = Library.Scheme.MainColor
                CloseButtonStroke.Color = Library.Scheme.OutlineColor
                CloseButtonStroke.Transparency = 0.35
            end
        end

        local function GetPopupMetrics()
            local camera = workspace.CurrentCamera
            local viewport = (camera and camera.ViewportSize)
                or (Library.ScreenGui and Library.ScreenGui.AbsoluteSize)
                or Vector2.new(1280, 720)

            -- Mobile dropdowns follow the same UI scale as the main window.
            -- Height is fixed by device/scale; width grows sideways to fit text.
            if Library.IsMobile then
                local screenSize = Library.ScreenGui and Library.ScreenGui.AbsoluteSize
                local rawVW = tonumber(viewport.X) or 360
                local rawVH = tonumber(viewport.Y) or 640
                if screenSize and screenSize.X > 1 and screenSize.Y > 1 then
                    rawVW = math.min(rawVW, screenSize.X)
                    rawVH = math.min(rawVH, screenSize.Y)
                end

                local vw = math.max(240, rawVW)
                local vh = math.max(220, rawVH)
                local landscape = vw > vh
                local shortSide = math.min(vw, vh)

                local uiScale = math.clamp(tonumber(Library.DPIScale) or 1, 0.65, 1.05)
                local deviceScale = shortSide < 360 and 0.90 or (shortSide < 430 and 0.95 or 1)
                local scale = math.clamp(uiScale * deviceScale, 0.64, 1.0)

                local optionText = math.clamp(math.floor(12 * scale + 0.5), 11, 12)
                local titleText = math.clamp(math.floor(13 * scale + 0.5), 11, 13)
                local inputText = math.clamp(math.floor(12 * scale + 0.5), 10, 12)
                local rowH = math.max(21, math.floor(27 * scale + 0.5))
                if Info.RowInputRows == true then
                    rowH = math.max(30, rowH, math.floor(38 * scale + 0.5))
                end
                local headerH = math.max(23, math.floor(29 * scale + 0.5))
                local searchH = math.max(21, math.floor(26 * scale + 0.5))
                local actionH = math.max(20, math.floor(23 * scale + 0.5))
                local gap = math.max(3, math.floor(4 * scale + 0.5))
                local padX = math.max(6, math.floor(8 * scale + 0.5))
                local padY = math.max(4, math.floor(6 * scale + 0.5))

                local sideMargin = math.clamp(math.floor(vw * 0.012), 6, 12)
                local verticalMargin = math.clamp(math.floor(vh * 0.05), 12, 24)
                local maxAllowedW = math.max(210, vw - sideMargin * 2)
                local minW = math.min(maxAllowedW, math.floor((landscape and 250 or 230) * scale))
                -- Do not cap landscape popups to an arbitrary logical width.
                -- If a long pet/item label fits on the physical phone screen,
                -- allow the popup to grow to that safe viewport width.
                local maxW = maxAllowedW

                local function mobilePlainText(value)
                    local text = value
                    if typeof(value) == "table" then
                        text = value.Text or value.Value or ""
                    end
                    return tostring(text or ""):gsub("<[^<>]->", "")
                end

                local longestTextWidth = ZanjiDropdownMaxTextWidth(
                    Dropdown.Values, mobilePlainText, Library.Scheme.Font, optionText
                )

                -- Mobile dropdown text keeps the UI-scaled font size. The popup
                -- grows horizontally to fit the longest value, then clamps only
                -- at the physical viewport margin. Never shrink option text just
                -- to force it inside a narrower popup.
                local textReserve = math.max(48, math.floor(64 * scale))
                local desiredW = math.max(minW, math.ceil(longestTextWidth + textReserve))
                if Info.RowInputRows == true then
                    desiredW = math.max(
                        desiredW,
                        math.min(maxAllowedW, math.floor(760 * scale))
                    )
                end
                if Dropdown.Text and Dropdown.Text ~= "" then
                    local titleWidth = Library:GetTextBounds(
                        tostring(Dropdown.Text):gsub("<[^<>]->", ""),
                        Library.Scheme.Font,
                        titleText,
                        100000
                    )
                    desiredW = math.max(desiredW, math.ceil(titleWidth + 105 * scale))
                end

                local hasSearch = Info.Searchable == true
                local hasBulk = (Info.Multi == true and Info.ShowBulkActions ~= false)
                    or (Info.Multi ~= true and Info.AllowNull == true)
                    or type(Dropdown.RefreshFunc) == "function"
                    or type(Dropdown.EquipFunc) == "function"
                if hasSearch and hasBulk then
                    desiredW = math.max(desiredW, math.floor(340 * scale))
                elseif hasSearch then
                    desiredW = math.max(desiredW, math.floor(280 * scale))
                end

                local width = math.clamp(desiredW, minW, maxW)

                -- Slightly shorter than V10.6 and always clamped to the real
                -- ScreenGui height so the centered popup cannot leave screen.
                local availableH = math.max(160, vh - verticalMargin * 2)
                local logicalH = landscape and 285 or 360
                local scaledH = math.floor(logicalH * scale + 0.5)
                local height = math.min(math.max(180, scaledH), availableH)

                return {
                    width = width,
                    height = height,
                    padX = padX,
                    padY = padY,
                    headerH = headerH,
                    searchH = searchH,
                    actionH = actionH,
                    gap = gap,
                    titleText = titleText,
                    inputText = inputText,
                    optionText = optionText,
                    rowH = rowH,
                }
            end

            -- Auto-fit the popup width to the longest dropdown option.
            -- It only grows wider than PopupWidth when needed, and always stays
            -- inside the current viewport so long labels are not clipped.
            local maxWidth = math.max(320, viewport.X - 32)
            local maxHeight = math.max(300, viewport.Y - 24)
            local desiredWidth = PopupFixedWidth
            local measureTextSize = 14

            -- Covers popup/body/list margins, row padding and scrollbar.
            desiredWidth = math.max(desiredWidth, math.ceil(ZanjiDropdownMaxTextWidth(
                Dropdown.Values, GetOptionText, Library.Scheme.Font, measureTextSize
            ) + 150))

            if Dropdown.Text and Dropdown.Text ~= "" then
                local titleWidth = Library:GetTextBounds(
                    StripRichText(Dropdown.Text),
                    Library.Scheme.Font,
                    18,
                    100000
                )
                -- Extra room for the Done/Close button on the right.
                desiredWidth = math.max(desiredWidth, math.ceil(titleWidth + 165))
            end

            local width = math.min(desiredWidth, maxWidth)
            local height = math.min(PopupFixedHeight, maxHeight)

            local padX = math.max(11, math.floor(width * 0.024))
            local padY = math.max(9, math.floor(height * 0.02))
            local headerH = 38
            local searchH = 34
            local actionH = 24
            local gap = 7

            local titleText = 16
            local inputText = 13
            local optionText = 13
            local rowH = Info.RowInputRows == true and 44 or 34

            return {
                width = width,
                height = height,
                padX = padX,
                padY = padY,
                headerH = headerH,
                searchH = searchH,
                actionH = actionH,
                gap = gap,
                titleText = titleText,
                inputText = inputText,
                optionText = optionText,
                rowH = rowH,
            }
        end

        local function UpdateTextTruncateForActualWidth(TextObject, ExtraReserve, ForceEllipsisOnMobile)
            if not TextObject or not TextObject.Parent then return end

            local function apply()
                if not TextObject or not TextObject.Parent then return end

                local width = tonumber(TextObject.AbsoluteSize.X) or 0
                if width <= 1 then
                    TextObject.TextTruncate = Enum.TextTruncate.None
                    return
                end

                local horizontalPadding = 0
                local padding = TextObject:FindFirstChildOfClass("UIPadding")
                if padding then
                    horizontalPadding = math.max(0, tonumber(padding.PaddingLeft.Offset) or 0)
                        + math.max(0, tonumber(padding.PaddingRight.Offset) or 0)
                end

                local available = math.max(1, width - horizontalPadding - (tonumber(ExtraReserve) or 0))
                local rawText = tostring(TextObject.Text or "")
                local plainText = rawText:gsub("<[^<>]->", "")

                local baseSize = tonumber(TextObject:GetAttribute("ZanjiBaseTextSize"))
                if not baseSize then
                    baseSize = tonumber(TextObject.TextSize) or 13
                    pcall(function() TextObject:SetAttribute("ZanjiBaseTextSize", baseSize) end)
                end
                TextObject.TextSize = baseSize

                local textWidth = Library:GetTextBounds(
                    plainText,
                    TextObject.FontFace or Library.Scheme.Font,
                    baseSize,
                    100000
                )

                if Library.IsMobile then
                    -- Popup rows stay full-width because the popup itself expands.
                    -- Closed dropdown fields are different: they are fixed-width
                    -- controls, so overflow must end in an ellipsis instead of
                    -- drawing outside the field.
                    TextObject.TextSize = baseSize
                    if ForceEllipsisOnMobile == true then
                        TextObject.TextTruncate = textWidth > (available + 2)
                            and Enum.TextTruncate.AtEnd
                            or Enum.TextTruncate.None
                    else
                        TextObject.TextTruncate = Enum.TextTruncate.None
                    end
                    return
                end

                TextObject.TextTruncate = textWidth > (available + 2)
                    and Enum.TextTruncate.AtEnd
                    or Enum.TextTruncate.None
            end

            apply()
            task.defer(apply)
        end

        local function ApplyPopupLayout()
            local M = GetPopupMetrics()
            local closeH = math.floor(M.headerH * 0.72)
            local closeW = Library.IsMobile
                and math.max(46, math.floor(closeH * 1.68))
                or math.max(78, math.floor(closeH * 2.05))
            local bodyTop, innerPadX, innerPadY, listTop

            Popup.Size = UDim2.fromOffset(M.width, M.height)

            Header.Position = UDim2.fromOffset(M.padX, M.padY)
            Header.Size = UDim2.new(1, -M.padX * 2, 0, M.headerH)

            Title.Position = UDim2.fromOffset(0, 0)
            Title.Size = UDim2.new(1, -(closeW + 12), 1, 0)
            Title.TextSize = M.titleText
            Title.TextYAlignment = Enum.TextYAlignment.Center
            Title.TextYAlignment = Enum.TextYAlignment.Center

            CloseButton.Size = UDim2.fromOffset(closeW, closeH)
            CloseButton.Position = UDim2.new(1, -closeW, 0.5, -math.floor(closeH / 2))
            CloseButton.TextSize = math.max(12, M.inputText - 1)

            PopupHeaderBg.Position = UDim2.fromOffset(0, 0)
            PopupHeaderBg.Size = UDim2.new(1, 0, 0, M.padY + M.headerH + M.gap * 0.65)

            PopupHeaderDivider.Position = UDim2.fromOffset(0, math.floor(M.padY + M.headerH + M.gap * 0.65))
            PopupHeaderDivider.Size = UDim2.new(1, 0, 0, 1)

            bodyTop = math.floor(M.padY + M.headerH + M.gap + 2)
            PopupBody.Position = UDim2.fromOffset(M.padX, bodyTop)
            PopupBody.Size = UDim2.new(1, -M.padX * 2, 1, -(bodyTop + M.padY))

            innerPadX = math.max(10, math.floor(M.padX * 0.7))
            innerPadY = math.max(10, math.floor(M.padY * 0.65))

            listTop = innerPadY

            -- Search and multi-select actions share one compact toolbar row.
            -- If bulk actions are hidden (for example a single-select dropdown),
            -- the search box expands all the way to the right with no dead gap.
            local hasSearch = SearchInput.Visible
            local showMultiActions = Info.Multi == true and Info.ShowBulkActions ~= false
            local showClearAction = (Info.Multi ~= true and Info.AllowNull == true)
            local showRefreshAction = Dropdown.InventoryRefresh == true and type(Dropdown.RefreshFunc) == "function"
            local showEquipAction = Dropdown.ShowEquipAction == true and type(Dropdown.EquipFunc) == "function"
            BulkActions.Visible = showMultiActions or showClearAction or showRefreshAction or showEquipAction
            local hasBulkActions = BulkActions.Visible

            if hasSearch or hasBulkActions then
                local selectAllWidth = Library.IsMobile and math.max(48, math.floor(M.actionH * 2.05)) or 78
                local clearWidth = Library.IsMobile and math.max(36, math.floor(M.actionH * 1.50)) or 52
                local refreshWidth = Library.IsMobile and math.max(48, math.floor(M.actionH * 2.00)) or 76
                local equipWidth = Library.IsMobile and math.max(44, math.floor(M.actionH * 1.80)) or 54
                local actionGap = Library.IsMobile and math.max(3, math.floor(M.gap * 0.8)) or 6
                local toolbarGap = Library.IsMobile and math.max(4, M.gap) or 8
                local bulkWidth = 0

                if showMultiActions then
                    bulkWidth += selectAllWidth + actionGap + clearWidth
                elseif showClearAction then
                    bulkWidth += clearWidth
                end
                if showRefreshAction then
                    if bulkWidth > 0 then bulkWidth += actionGap end
                    bulkWidth += refreshWidth
                end
                if showEquipAction then
                    if bulkWidth > 0 then bulkWidth += actionGap end
                    bulkWidth += equipWidth
                end

                local toolbarHeight = math.max(M.searchH, M.actionH)

                if hasSearch then
                    SearchInput.Position = UDim2.fromOffset(innerPadX, listTop)
                    SearchInput.TextSize = M.inputText

                    if hasBulkActions then
                        SearchInput.Size = UDim2.new(
                            1,
                            -(innerPadX * 2 + bulkWidth + toolbarGap),
                            0,
                            M.searchH
                        )
                    else
                        SearchInput.Size = UDim2.new(1, -(innerPadX * 2), 0, M.searchH)
                    end
                end

                if hasBulkActions then
                    BulkActions.Position = UDim2.new(1, -(innerPadX + bulkWidth), 0, listTop)
                    BulkActions.Size = UDim2.fromOffset(bulkWidth, M.searchH)

                    local x = 0
                    SelectAllButton.Visible = showMultiActions
                    ClearButton.Visible = showMultiActions or showClearAction
                    RefreshButton.Visible = showRefreshAction
                    EquipButton.Visible = showEquipAction

                    if showMultiActions then
                        SelectAllButton.Size = UDim2.fromOffset(selectAllWidth, M.searchH)
                        SelectAllButton.Position = UDim2.fromOffset(x, 0)
                        SelectAllButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                        x += selectAllWidth + actionGap
                    end

                    if showMultiActions or showClearAction then
                        ClearButton.Size = UDim2.fromOffset(clearWidth, M.searchH)
                        ClearButton.Position = UDim2.fromOffset(x, 0)
                        ClearButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                        x += clearWidth
                    end

                    if showRefreshAction then
                        if x > 0 then x += actionGap end
                        RefreshButton.Size = UDim2.fromOffset(refreshWidth, M.searchH)
                        RefreshButton.Position = UDim2.fromOffset(x, 0)
                        RefreshButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                        x += refreshWidth
                    end

                    if showEquipAction then
                        if x > 0 then x += actionGap end
                        EquipButton.Size = UDim2.fromOffset(equipWidth, M.searchH)
                        EquipButton.Position = UDim2.fromOffset(x, 0)
                        EquipButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                    end
                end

                listTop += toolbarHeight + M.gap
            end

            List.Position = UDim2.fromOffset(innerPadX, listTop)
            List.Size = UDim2.new(1, -(innerPadX * 2), 1, -(listTop + innerPadY))

            -- Mobile safety: stale first-frame measurements must never collapse the option list.
            if Library.IsMobile then
                local minimumListHeight = math.max(CurrentRowHeight + 10, 34)
                local availableListHeight = math.max(minimumListHeight, M.height - listTop - innerPadY - bodyTop - M.padY)
                if List.AbsoluteSize.Y <= 2 then
                    List.Size = UDim2.new(1, -(innerPadX * 2), 0, availableListHeight)
                end
            end

            CurrentRowHeight = M.rowH
            CurrentOptionTextSize = M.optionText
            ListLayout.Padding = UDim.new(0, CurrentRowGap)

            for _, Entry in pairs(Buttons) do
                Entry.Button.Size = UDim2.new(1, Library.IsMobile and -8 or -16, 0, CurrentRowHeight)
                Entry.Button.TextSize = CurrentOptionTextSize
                pcall(function() Entry.Button:SetAttribute("ZanjiBaseTextSize", CurrentOptionTextSize) end)
                if Entry.RowInputRoot then
                    LayoutRowInputControls(Entry)
                end
                UpdateTextTruncateForActualWidth(Entry.Button, 0)
            end

            if RenderVirtualRows then
                RenderVirtualRows(true)
            end
        end

        local UpdateEntry

        local function EnsureRowInputControls(Entry)
            if Entry.RowInputRoot and Entry.RowInputRoot.Parent then
                return
            end

            local Button = Entry.Button

            local NameLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(0.36, -6, 1, 0),
                RichText = true,
                Text = "",
                TextColor3 = LayeredStyle.MainText,
                TextSize = CurrentOptionTextSize,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                Visible = false,
                ZIndex = 124,
                Parent = Button,
            })

            local SavedLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0.36, 2, 0, 0),
                Size = UDim2.new(0.39, -8, 1, 0),
                RichText = true,
                Text = "",
                TextColor3 = LayeredStyle.MainText,
                TextSize = math.max(10, CurrentOptionTextSize - 1),
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                Visible = false,
                ZIndex = 124,
                Parent = Button,
            })

            local InputClip = New("Frame", {
                BackgroundColor3 = LayeredStyle.InputBox,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Position = UDim2.new(0.75, 4, 0.5, -14),
                Size = UDim2.new(0.25, -4, 0, 28),
                Visible = false,
                ZIndex = 124,
                Parent = Button,
            })

            New("UICorner", {
                CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
                Parent = InputClip,
            })

            local InputStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = LayeredStyle.Border,
                Thickness = 1,
                Transparency = 0.06,
                Parent = InputClip,
            })

            local TextBox = New("TextBox", {
                BackgroundTransparency = 1,
                ClearTextOnFocus = false,
                MultiLine = false,
                PlaceholderColor3 = LayeredStyle.MutedText,
                PlaceholderText = "",
                Position = UDim2.fromOffset(8, 0),
                Size = UDim2.new(1, -16, 1, 0),
                Text = "",
                TextColor3 = LayeredStyle.MainText,
                TextSize = CurrentOptionTextSize,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 125,
                Parent = InputClip,
            })

            TextBox.Focused:Connect(function()
                Entry.RowEditingValue = Entry.Value
                Entry.RowInputCommitted = TextBox.Text

                TweenService:Create(InputClip, Library.TweenInfo, {
                    BackgroundColor3 = LayeredStyle.InputHover,
                }):Play()
                TweenService:Create(InputStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                    Transparency = 0.12,
                }):Play()
            end)

            ConnectTextBoxSubmit(TextBox, function(EnterPressed)
                local EditingValue = Entry.RowEditingValue or Entry.Value
                local RowInfo = GetRowInputInfo(EditingValue)

                if RowInfo and EnterPressed then
                    local Fallback =
                        Entry.RowInputCommitted
                        or ResolveRowInputValue(RowInfo, EditingValue)

                    local NextValue =
                        NormalizeRowInputValue(
                            RowInfo,
                            TextBox.Text,
                            Fallback
                        )

                    local CallbackResult =
                        Library:SafeCallback(
                            RowInfo.Callback,
                            NextValue,
                            EditingValue,
                            Dropdown,
                            TextBox,
                            EnterPressed == true
                        )

                    if CallbackResult ~= nil then
                        NextValue =
                            NormalizeRowInputValue(
                                RowInfo,
                                CallbackResult,
                                NextValue
                            )
                    end

                    TextBox.Text = NextValue
                    Entry.RowInputCommitted = NextValue

                    Library:SafeCallback(
                        RowInfo.Changed,
                        NextValue,
                        EditingValue,
                        Dropdown,
                        TextBox,
                        EnterPressed == true
                    )
                end

                if RowInfo and not EnterPressed then
                    TextBox.Text = Entry.RowInputCommitted or ResolveRowInputValue(RowInfo, EditingValue)
                end
                Entry.RowEditingValue = nil

                TweenService:Create(InputClip, Library.TweenInfo, {
                    BackgroundColor3 = LayeredStyle.InputBox,
                }):Play()
                TweenService:Create(InputStroke, Library.TweenInfo, {
                    Color = LayeredStyle.Border,
                    Transparency = 0.06,
                }):Play()

                if UpdateEntry and Entry.Value then
                    UpdateEntry(Entry)
                end
            end)

            Entry.RowInputRoot = InputClip
            Entry.RowInputName = NameLabel
            Entry.RowInputSaved = SavedLabel
            Entry.RowInputBox = TextBox
            Entry.RowInputStroke = InputStroke
        end


        -- ZANJIHUB dual value row, opt-in with RowInput2. Each textbox keeps its
        -- own focus/commit state even when virtual rows are rebound on scroll.
        local function EnsureRowInput2Controls(Entry)
            if Entry.RowInput2Root and Entry.RowInput2Root.Parent then return end
            local Button = Entry.Button
            local Label = New("TextLabel", {
                BackgroundTransparency = 1, Position = UDim2.fromScale(0.68, 0),
                Size = UDim2.new(0.12, 0, 1, 0), RichText = true,
                Text = "Place:", TextColor3 = LayeredStyle.SecondaryText,
                TextSize = CurrentOptionTextSize, TextTruncate = Enum.TextTruncate.AtEnd,
                TextWrapped = false, TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center, Visible = false,
                ZIndex = 124, Parent = Button,
            })
            local Clip = New("Frame", {
                BackgroundColor3 = LayeredStyle.InputBox,
                Position = UDim2.new(0.83, 0, 0.5, -14),
                Size = UDim2.new(0.17, -2, 0, 28),
                ClipsDescendants = true, Visible = false, ZIndex = 124, Parent = Button,
            })
            New("UICorner", {CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)), Parent = Clip})
            local Stroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = LayeredStyle.Border, Thickness = 1,
                Transparency = 0.06, Parent = Clip,
            })
            local Input = New("TextBox", {
                BackgroundTransparency = 1, ClearTextOnFocus = false,
                MultiLine = false, PlaceholderColor3 = LayeredStyle.MutedText,
                PlaceholderText = "0", Position = UDim2.fromOffset(5, 0),
                Size = UDim2.new(1, -10, 1, 0), Text = "",
                TextColor3 = LayeredStyle.MainText, TextSize = CurrentOptionTextSize,
                TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 125, Parent = Clip,
            })
            Input.Focused:Connect(function()
                Entry.Row2EditingValue = Entry.Value
                Entry.Row2Committed = Input.Text
                Clip.BackgroundColor3 = LayeredStyle.InputHover
                Stroke.Color = Library.Scheme.AccentColor
            end)
            ConnectTextBoxSubmit(Input, function(EnterPressed)
                local EditingValue = Entry.Row2EditingValue or Entry.Value
                local RowInfo = GetRowInputInfo(EditingValue, 2)
                if RowInfo and EnterPressed then
                    local Fallback = Entry.Row2Committed or ResolveRowInputValue(RowInfo, EditingValue)
                    local NewValue = NormalizeRowInputValue(RowInfo, Input.Text, Fallback)
                    local Result = Library:SafeCallback(RowInfo.Callback, NewValue,
                        EditingValue, Dropdown, Input, EnterPressed == true)
                    if Result ~= nil then
                        NewValue = NormalizeRowInputValue(RowInfo, Result, NewValue)
                    end
                    Input.Text = NewValue
                    Entry.Row2Committed = NewValue
                    Library:SafeCallback(RowInfo.Changed, NewValue,
                        EditingValue, Dropdown, Input, EnterPressed == true)
                end
                if RowInfo and not EnterPressed then
                    Input.Text = Entry.Row2Committed or ResolveRowInputValue(RowInfo, EditingValue)
                end
                Entry.Row2EditingValue = nil
                Clip.BackgroundColor3 = LayeredStyle.InputBox
                Stroke.Color = LayeredStyle.Border
                if UpdateEntry and Entry.Value then UpdateEntry(Entry) end
            end)
            Entry.RowInput2Root = Clip
            Entry.RowInput2Name = Label
            Entry.RowInput2Box = Input
        end

        LayoutRowInputControls = function(Entry)
            if not Entry.RowInputRoot then return end
            if GetRowInputInfo(Entry.Value, 2) then
                local height = math.clamp(CurrentRowHeight - 12, 22, 30)
                -- Compact aligned pair: Name | Pick-Up: [0.6] Place: [0]
                -- Equal input widths / vertical centers on PC and mobile.
                Entry.RowInputName.Position = UDim2.fromOffset(0, 0)
                Entry.RowInputName.Size = UDim2.new(0.465, -3, 1, 0)
                Entry.RowInputName.TextTruncate = Enum.TextTruncate.AtEnd
                Entry.RowInputSaved.Position = UDim2.new(0.475, 0, 0, 0)
                Entry.RowInputSaved.Size = UDim2.new(0.110, -1, 1, 0)
                Entry.RowInputRoot.Position = UDim2.new(0.585, 0, 0.5, -math.floor(height / 2))
                Entry.RowInputRoot.Size = UDim2.new(0.135, -1, 0, height)
                Entry.RowInputName.TextSize = CurrentOptionTextSize
                Entry.RowInputSaved.TextSize = math.max(10, CurrentOptionTextSize - 1)
                Entry.RowInputBox.TextSize = CurrentOptionTextSize
                Entry.RowInputBox.TextXAlignment = Enum.TextXAlignment.Center
                Entry.RowInputBox.TextYAlignment = Enum.TextYAlignment.Center
                if Entry.RowInput2Root then
                    Entry.RowInput2Name.Position = UDim2.new(0.730, 0, 0, 0)
                    Entry.RowInput2Name.Size = UDim2.new(0.090, -1, 1, 0)
                    Entry.RowInput2Root.Position = UDim2.new(0.820, 0, 0.5, -math.floor(height / 2))
                    Entry.RowInput2Root.Size = UDim2.new(0.135, -1, 0, height)
                    Entry.RowInput2Name.TextSize = math.max(10, CurrentOptionTextSize - 1)
                    Entry.RowInput2Box.TextSize = CurrentOptionTextSize
                    Entry.RowInput2Box.TextXAlignment = Enum.TextXAlignment.Center
                    Entry.RowInput2Box.TextYAlignment = Enum.TextYAlignment.Center
                end
                return
            end

            Entry.RowInputBox.TextXAlignment = Enum.TextXAlignment.Left
            local NameRatio = Library.IsMobile and 0.31 or 0.36
            local SavedRatio = Library.IsMobile and 0.41 or 0.39
            local InputStart = NameRatio + SavedRatio

            Entry.RowInputName.Position = UDim2.fromOffset(0, 0)
            Entry.RowInputName.Size = UDim2.new(NameRatio, -6, 1, 0)
            Entry.RowInputSaved.Position = UDim2.new(NameRatio, 2, 0, 0)
            Entry.RowInputSaved.Size = UDim2.new(SavedRatio, -8, 1, 0)

            local InputHeight =
                math.min(
                    math.max(24, CurrentRowHeight - 10),
                    31
                )

            Entry.RowInputRoot.Position =
                UDim2.new(
                    InputStart,
                    4,
                    0.5,
                    -math.floor(InputHeight / 2)
                )
            Entry.RowInputRoot.Size =
                UDim2.new(
                    1 - InputStart,
                    -4,
                    0,
                    InputHeight
                )

            Entry.RowInputName.TextSize = CurrentOptionTextSize
            Entry.RowInputSaved.TextSize = math.max(10, CurrentOptionTextSize - 1)
            Entry.RowInputBox.TextSize = CurrentOptionTextSize
        end

        UpdateEntry = function(Entry)
            local selected = IsSelected(Entry.Value)
            local rowStroke = Entry.Button:FindFirstChild("ZanjiDropdownRowStroke")
            local RowInfo = GetRowInputInfo(Entry.Value)

            local hovered = Entry.Hovered == true and not Entry.Disabled and not Dropdown.Disabled

            if selected then
                Entry.Button.BackgroundColor3 = LayeredStyle.DropdownSelected
            elseif hovered then
                Entry.Button.BackgroundColor3 = LayeredStyle.DropdownHover
            else
                Entry.Button.BackgroundColor3 = LayeredStyle.DropdownRow
            end

            Entry.Button.BackgroundTransparency = 0
            Entry.Button.TextColor3 = LayeredStyle.MainText
            Entry.Button.TextTransparency = Entry.Disabled and 0.65 or 0

            local DynamicVisible = RowInfo and RowInfo.VisibleWhen
            if type(DynamicVisible) == "function" then
                local ok, visible = pcall(DynamicVisible, Entry.Value, Dropdown)
                DynamicVisible = ok and visible == true
            end
            local ShowRowInput =
                RowInfo
                and (RowInfo.VisibleWhenSelected ~= true or selected)
                and DynamicVisible ~= false

            if ShowRowInput then
                EnsureRowInputControls(Entry)
                local RowInfo2 = GetRowInputInfo(Entry.Value, 2)
                if RowInfo2 then EnsureRowInput2Controls(Entry) end
                LayoutRowInputControls(Entry)

                Entry.Button.Text = ""
                Entry.RowInputName.Visible = true
                Entry.RowInputSaved.Visible = true
                Entry.RowInputRoot.Visible = true
                Entry.RowInputName.Text = tostring(GetOptionText(Entry.Value))
                __ZanjiUICompat.StyleRowButton(Entry.RowInputName)

                local currentValue = ResolveRowInputValue(RowInfo, Entry.Value)
                Entry.RowInputCommitted = currentValue

                if UserInputService:GetFocusedTextBox() ~= Entry.RowInputBox then
                    Entry.RowInputBox.Text = currentValue
                end

                local LabelText =
                    tostring(
                        (Library.IsMobile and RowInfo.MobileText)
                        or RowInfo.Text
                        or "Value"
                    )
                local SavedColor = RowInfo.SavedColor or "#52D68A"
                local SavedText =
                    RowInfo.ShowSavedValue == false
                    and ""
                    or (
                        " <font color=\""
                        .. tostring(SavedColor)
                        .. "\"><b>"
                        .. EscapeRowInputRichText(currentValue)
                        .. "</b></font>"
                    )

                Entry.RowInputSaved.Text =
                    EscapeRowInputRichText(LabelText)
                    .. (LabelText:sub(-1) == ":" and "" or ":")
                    .. (RowInfo2 and "" or SavedText)

                Entry.RowInputBox.PlaceholderText =
                    tostring(RowInfo.Placeholder or currentValue or "")
                if RowInfo2 and Entry.RowInput2Root then
                    local secondValue = ResolveRowInputValue(RowInfo2, Entry.Value)
                    Entry.Row2Committed = secondValue
                    if UserInputService:GetFocusedTextBox() ~= Entry.RowInput2Box then
                        Entry.RowInput2Box.Text = secondValue
                    end
                    local secondLabel = tostring((Library.IsMobile and RowInfo2.MobileText)
                        or RowInfo2.Text or "Place")
                    Entry.RowInput2Name.Text = EscapeRowInputRichText(secondLabel)
                        .. (secondLabel:sub(-1) == ":" and "" or ":")
                    Entry.RowInput2Box.PlaceholderText =
                        tostring(RowInfo2.Placeholder or secondValue or "")
                    local disabled2 = Entry.Disabled or Dropdown.Disabled or RowInfo2.Disabled == true
                    Entry.RowInput2Box.TextEditable = not disabled2
                    Entry.RowInput2Box.Active = not disabled2
                    Entry.RowInput2Box.TextTransparency = disabled2 and 0.55 or 0
                    Entry.RowInput2Root.Visible = true
                    Entry.RowInput2Name.Visible = true
                elseif Entry.RowInput2Root then
                    Entry.RowInput2Root.Visible = false
                    Entry.RowInput2Name.Visible = false
                end

                local RowDisabled =
                    Entry.Disabled
                    or Dropdown.Disabled
                    or RowInfo.Disabled == true

                Entry.RowInputBox.TextEditable = not RowDisabled
                Entry.RowInputBox.Active = not RowDisabled
                Entry.RowInputBox.TextTransparency = RowDisabled and 0.55 or 0
                Entry.RowInputName.TextTransparency = Entry.Disabled and 0.65 or 0
                Entry.RowInputSaved.TextTransparency = Entry.Disabled and 0.65 or 0
            else
                Entry.Button.Text = tostring(GetOptionText(Entry.Value))
                __ZanjiUICompat.StyleRowButton(Entry.Button)
                if Entry.RowInputRoot then
                    Entry.RowInputName.Visible = false
                    Entry.RowInputSaved.Visible = false
                    Entry.RowInputRoot.Visible = false
                end
                if Entry.RowInput2Root then
                    Entry.RowInput2Root.Visible = false
                    Entry.RowInput2Name.Visible = false
                end
                UpdateTextTruncateForActualWidth(Entry.Button, 0)
            end

            if rowStroke then
                if selected then
                    rowStroke.Color = LayeredStyle.Border
                    rowStroke.Transparency = 1
                elseif hovered then
                    rowStroke.Color = LayeredStyle.DropdownHoverBorder
                    rowStroke.Transparency = 0.04
                else
                    rowStroke.Color = LayeredStyle.Border
                    rowStroke.Transparency = 0.12
                end
            end
        end

        local function RefreshButtons()
            for _, Entry in pairs(Buttons) do
                UpdateEntry(Entry)
            end
        end

        local function ClosePopup()
            if not MenuState.Active then
                return
            end

            MenuState.Active = false
            ClickBlocker.Visible = false
            Popup.Visible = false

            local FocusedTextBox = UserInputService:GetFocusedTextBox()
            if FocusedTextBox
                and FocusedTextBox ~= SearchInput
                and FocusedTextBox:IsDescendantOf(List)
            then
                pcall(function()
                    FocusedTextBox:ReleaseFocus(true)
                end)
            end

            ClearDropdownList()

            if UserInputService:GetFocusedTextBox() == SearchInput then
                pcall(function()
                    SearchInput:ReleaseFocus()
                end)
            end

            Dropdown:UpdateColors()
        end

        local function BuildOrderedValues(Query: string, PrioritizeSelected: boolean)
            -- Garden seed/watering lists stay alphabetical even when entries
            -- are checked. Other dropdowns retain their selected-first order.
            if Info.ZanjiKeepAlphabetical == true
                or ZanjiGardenUsesItemSort(Info)
                or ZanjiGardenUsesMultiplierSort(Info) then
                PrioritizeSelected = false
            end
            local Selected = {}
            local Unselected = {}

            for _, Value in pairs(Dropdown.Values or {}) do
                if Query ~= "" then
                    local SearchText = GetSearchText(Value)

                    if UseValueOptions then
                        if not SearchText:find(Query, 1, true) then
                            continue
                        end
                    elseif not SearchText:find(Query, 1, true) then
                        continue
                    end
                end

                if PrioritizeSelected and IsSelected(Value) then
                    table.insert(Selected, Value)
                else
                    table.insert(Unselected, Value)
                end
            end

            if not ZanjiGardenSortMultiplierValues(Unselected, Info)
                and not ZanjiGardenSortItemValues(Unselected, Info)
                and Info.ZanjiKeepAlphabetical == true then
                table.sort(Unselected, function(a, b)
                    return tostring(a):lower() < tostring(b):lower()
                end)
            end
            if not PrioritizeSelected then
                return Unselected
            end

            for i = 1, #Unselected do
                table.insert(Selected, Unselected[i])
            end

            return Selected
        end

        local function ApplySelection(Value)
            local wasSelected = IsSelected(Value)
            local nextSelected = not wasSelected

            if Dropdown:GetActiveValues() == 1 and not nextSelected and not Info.AllowNull then
                return
            end

            if Info.Multi then
                Dropdown.Value[Value] = nextSelected and true or nil
            else
                Dropdown.Value = nextSelected and Value or nil
            end

            Dropdown:Display()
            RefreshButtons()

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
            Library:UpdateDependencyBoxes()

            if not Info.Multi then
                ClosePopup()
            end
        end

        local function CreateDropdownButton(LayoutOrder)
            local Button = New("TextButton", {
                BackgroundColor3 = LayeredStyle.DropdownRow,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = LayoutOrder or 0,
                Size = UDim2.new(1, Library.IsMobile and -8 or -16, 0, CurrentRowHeight),
                Text = "",
                TextColor3 = LayeredStyle.MainText,
                RichText = true,
                TextSize = CurrentOptionTextSize,
                                TextTruncate = Enum.TextTruncate.None,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 123,
                Parent = List,
            })

            New("UICorner", {
                CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
                Parent = Button,
            })

            New("UIStroke", {
                Name = "ZanjiDropdownRowStroke",
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = LayeredStyle.Border,
                Thickness = 1,
                Transparency = 0.12,
                Parent = Button,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, Library.IsMobile and 8 or 12),
                PaddingRight = UDim.new(0, Library.IsMobile and 8 or 12),
                Parent = Button,
            })

            Button.MouseEnter:Connect(function()
                local Entry = Buttons[Button]
                if not Entry then
                    return
                end

                Entry.Hovered = true
                UpdateEntry(Entry)
            end)

            Button.MouseLeave:Connect(function()
                local Entry = Buttons[Button]
                if not Entry then
                    return
                end

                Entry.Hovered = false
                UpdateEntry(Entry)
            end)

            Button.MouseButton1Click:Connect(function()
                local Entry = Buttons[Button]
                if not Entry or Entry.Disabled or Dropdown.Disabled then
                    return
                end

                local FocusedTextBox = UserInputService:GetFocusedTextBox()
                if FocusedTextBox and FocusedTextBox:IsDescendantOf(Button) then
                    return
                end

                ApplySelection(Entry.Value)
            end)

            return Button
        end

        RenderVirtualRows = function(Force)
            if not MenuState.Active or not VirtualState.Active then
                return
            end

            local values = VirtualState.Values or {}
            local total = #values
            local rowHeight = math.max(CurrentRowHeight, 1)
            local rowStep = rowHeight + CurrentRowGap
            local rowCount = math.max(1, tonumber(VirtualState.RowCount) or 1)

            if total <= 0 then
                return
            end

            local firstIndex = math.floor((List.CanvasPosition.Y or 0) / rowStep) + 1
            firstIndex = math.clamp(firstIndex, 1, total)

            if not Force and firstIndex == VirtualState.LastFirstIndex then
                return
            end

            VirtualState.LastFirstIndex = firstIndex

            local lastIndex = math.min(
                total,
                firstIndex + rowCount - 1
            )

            -- Stable Fuse-style recycling:
            -- rows that still represent an index inside the wanted buffered
            -- range keep their exact button/entry. Only rows that actually
            -- leave the range become recyclable edge rows.
            local rowByIndex = {}
            local freeButtons = {}

            for row = 1, rowCount do
                local button = VirtualState.Rows[row]

                if not button then
                    button = CreateDropdownButton(row)
                    button.AnchorPoint = Vector2.zero
                    VirtualState.Rows[row] = button
                end

                local entry = Buttons[button]
                local currentIndex =
                    entry
                    and tonumber(entry.VirtualIndex)
                    or nil

                if currentIndex
                    and currentIndex >= firstIndex
                    and currentIndex <= lastIndex
                    and rowByIndex[currentIndex] == nil
                then
                    rowByIndex[currentIndex] = button
                else
                    table.insert(freeButtons, button)
                end
            end

            local freeCursor = 1

            for index = firstIndex, lastIndex do
                local button = rowByIndex[index]

                if button then
                    local entry = Buttons[button]

                    if entry then
                        if Force then
                            local value = values[index]
                            local disabled =
                                VirtualState.DisabledLookup[value] == true

                            entry.Value = value
                            entry.Disabled = disabled
                            entry.VirtualIndex = index
                            UpdateEntry(entry)
                        end

                        button.Visible = true
                        button.LayoutOrder = index
                        button.Position =
                            UDim2.fromOffset(
                                8,
                                8 + ((index - 1) * rowStep)
                            )
                        button.Size =
                            UDim2.new(
                                1,
                                -16,
                                0,
                                rowHeight
                            )
                        button.TextSize = CurrentOptionTextSize
                    end
                else
                    button = freeButtons[freeCursor]
                    freeCursor += 1

                    if button then
                        local value = values[index]
                        local entry =
                            Buttons[button]
                            or {
                                Button = button
                            }

                        -- This recycled row should be outside the visible
                        -- viewport thanks to the buffer. Update it completely
                        -- while hidden, then expose it at the new edge.
                        button.Visible = false

                        entry.Value = value
                        entry.Disabled =
                            VirtualState.DisabledLookup[value] == true
                        entry.Hovered = false
                        entry.VirtualIndex = index

                        Buttons[button] = entry

                        button.LayoutOrder = index
                        button.Position =
                            UDim2.fromOffset(
                                8,
                                8 + ((index - 1) * rowStep)
                            )
                        button.Size =
                            UDim2.new(
                                1,
                                -16,
                                0,
                                rowHeight
                            )
                        button.TextSize = CurrentOptionTextSize

                        UpdateEntry(entry)
                        button.Visible = true
                    end
                end
            end

            -- Keep unused pooled rows hidden; never destroy/recreate them
            -- while the user is scrolling.
            while freeCursor <= #freeButtons do
                local button = freeButtons[freeCursor]
                freeCursor += 1

                local entry = Buttons[button]
                if entry then
                    entry.Hovered = false
                    entry.VirtualIndex = nil
                end

                button.Visible = false
            end
        end

        function Dropdown:BuildDropdownList(PrioritizeSelected)
            if not MenuState.Active then
                ClearDropdownList()
                Dropdown:Display()
                return
            end

            local query = SearchInput.Visible and (SearchInput.Text or ""):lower() or ""
            local orderedValues = BuildOrderedValues(query, PrioritizeSelected == true)
            local disabledLookup = {}

            for _, Value in pairs(Dropdown.DisabledValues or {}) do
                disabledLookup[ResolveOptionValue(Value)] = true
            end

            ClearDropdownList()

            if #orderedValues > VirtualDropdownThreshold then
                ListLayout.Parent = nil
                List.AutomaticCanvasSize = Enum.AutomaticSize.None

                VirtualState.Active = true
                VirtualState.Values = orderedValues
                VirtualState.DisabledLookup = disabledLookup
                local visibleRows = math.max(8, math.floor(tonumber(Info.MaxVisibleDropdownItems) or 8))
                VirtualState.RowCount = math.min(
                    #orderedValues,
                    visibleRows + (math.max(2, math.floor(VirtualDropdownBuffer)) * 2)
                )
                VirtualState.LastFirstIndex = -1

                ApplyPopupLayout()
                List.CanvasSize = UDim2.fromOffset(
                    0,
                    math.ceil(16 + (#orderedValues * CurrentRowHeight) + (math.max(0, #orderedValues - 1) * CurrentRowGap))
                )
                List.CanvasPosition = Vector2.zero
                RenderVirtualRows(true)
                Dropdown:Display()
                return
            end

            ListLayout.Parent = List
            List.AutomaticCanvasSize = Enum.AutomaticSize.Y

            for i = 1, #orderedValues do
                local Value = orderedValues[i]
                local IsDisabled = disabledLookup[Value] == true
                local Button = CreateDropdownButton(i)
                local Entry = {
                    Button = Button,
                    Value = Value,
                    Disabled = IsDisabled,
                    Hovered = false,
                }

                Buttons[Button] = Entry
                UpdateEntry(Entry)
            end

            List.CanvasPosition = Vector2.zero
            ApplyPopupLayout()
            Dropdown:Display()
        end

        function Dropdown:BuildDropdownListNew()
            Dropdown:BuildDropdownList(true)
        end

        function Dropdown:RecalculateListSize(_)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            Display.TextTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or (MenuState.Active and 0 or 0.28)
            ArrowImage.Rotation = MenuState.Active and 180 or 0
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""

            if Info.Multi then
                local SelectedCount = 0
                local TotalCount = 0
                local SingleSelectedValue = nil

                for _, Value in pairs(Dropdown.Values) do
                    TotalCount += 1

                    if Dropdown.Value[Value] then
                        SelectedCount += 1
                        SingleSelectedValue = Value
                    end
                end

                if SelectedCount == 1 then
                    Str = tostring(GetDisplayText(SingleSelectedValue))
                elseif SelectedCount > 1 and TotalCount > 0 and SelectedCount >= TotalCount then
                    Str = "All"
                elseif SelectedCount > 1 then
                    Str = tostring(SelectedCount) .. " selected"
                end
            else
                if UseValueOptions then
                    Str = Dropdown.Value ~= nil and tostring(GetDisplayText(Dropdown.Value)) or ""
                else
                    Str = Dropdown.Value and tostring(Dropdown.Value) or ""
                    if Str ~= "" and Info.FormatDisplayValue then
                        Str = tostring(Info.FormatDisplayValue(Str))
                    end
                end
            end

            if Info.AllowNull == true and Info.Multi ~= true
                and ZanjiIsEmptyDropdownValue(Str) then
                Str = ""
            end

            Display.Text = (Str == "" and "---" or Str)
            -- Recycled popup rows already honor <b>name</b> + normal suffix.
            -- Match that same base weight in the closed value field.
            __ZanjiUICompat.StyleRowButton(Display)
            UpdateTextTruncateForActualWidth(Display, 0, true)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:SetRefreshFunc(Func, ShowInventoryRefresh)
            Dropdown.RefreshFunc = type(Func) == "function" and Func or nil
            if ShowInventoryRefresh ~= nil then
                Dropdown.InventoryRefresh = ShowInventoryRefresh == true
            end
            RefreshButton.Visible = Dropdown.InventoryRefresh
                and type(Dropdown.RefreshFunc) == "function"
            BulkActions.Visible = (Info.Multi == true and Info.ShowBulkActions ~= false)
                or RefreshButton.Visible
                or EquipButton.Visible
            ApplyPopupLayout()
        end

        function Dropdown:SetEquipFunc(Func, ShowEquipAction, Text)
            Dropdown.EquipFunc = type(Func) == "function" and Func or nil
            if ShowEquipAction ~= nil then
                Dropdown.ShowEquipAction = ShowEquipAction == true
            end
            if type(Text) == "string" and Text ~= "" then
                EquipButton.Text = Text
            end
            EquipButton.Visible = Dropdown.ShowEquipAction
                and type(Dropdown.EquipFunc) == "function"
            BulkActions.Visible = (Info.Multi == true and Info.ShowBulkActions ~= false)
                or RefreshButton.Visible
                or EquipButton.Visible
            ApplyPopupLayout()
        end

        function Dropdown:RefreshValues()
            if Dropdown.Disabled or type(Dropdown.RefreshFunc) ~= "function" then
                return false
            end

            local ok, result = pcall(Dropdown.RefreshFunc, Dropdown)
            if not ok then
                warn("[Dropdown Refresh] " .. tostring(result))
                return false
            end

            if type(result) == "table" then
                Dropdown:SetValues(result)
            else
                Dropdown:BuildDropdownList(MenuState.Active)
            end

            ApplyPopupLayout()
            return true
        end

        function Dropdown:RunChanged()
            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        function Dropdown:GetActiveValues()
            if Info.Multi then
                local Table = {}
                for Value, _ in pairs(Dropdown.Value) do
                    table.insert(Table, Value)
                end
                return Table
            end
            if UseValueOptions then
                return Dropdown.Value ~= nil and 1 or 0
            end

            return Dropdown.Value and 1 or 0
        end

        function Dropdown:SetValue(Value, suppressCallback)
            if Info.AllowNull == true and Info.Multi ~= true
                and ZanjiIsEmptyDropdownValue(Value) then
                Value = nil
            end

            if Info.Multi then
                local Table = {}

                for Val, Active in pairs(Value or {}) do
                    if Active == true and ContainsValue(Val) then
                        Table[Val] = true
                    elseif UseValueOptions and ContainsValue(Active) then
                        Table[Active] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ContainsValue(Value) then
                    Dropdown.Value = Value
                elseif (UseValueOptions and Value == nil) or (not UseValueOptions and not Value) then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            RefreshButtons()

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
                if not suppressCallback then
                    Dropdown:RunChanged()
                end
            end
        end

        function Dropdown:SetValues(Values)
            if UseValueOptions then
                local ValuesList, ValueOptions, OptionByValue, ValueLookup = NormalizeDropdownValues(Values)

                Dropdown.RawValues = Values or {}
                Dropdown.Values = ValuesList
                Dropdown.ValueOptions = ValueOptions
                Dropdown.OptionByValue = OptionByValue
                Dropdown.ValueLookup = ValueLookup

                if Info.Multi then
                    for Value, _ in pairs(Dropdown.Value) do
                        if not ContainsValue(Value) then
                            Dropdown.Value[Value] = nil
                        end
                    end
                elseif Dropdown.Value ~= nil and not ContainsValue(Dropdown.Value) then
                    Dropdown.Value = nil
                end
            else
                Dropdown.Values = Values
            end

            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:AddValues(Values)
            if UseValueOptions then
                if typeof(Dropdown.RawValues) ~= "table" then
                    Dropdown.RawValues = {}
                end

                if typeof(Values) == "table" then
                    for Key, Value in pairs(Values) do
                        if typeof(Key) == "number" then
                            table.insert(Dropdown.RawValues, Value)
                        else
                            Dropdown.RawValues[Key] = Value
                        end
                    end
                elseif Values ~= nil then
                    table.insert(Dropdown.RawValues, Values)
                else
                    return
                end

                Dropdown:SetValues(Dropdown.RawValues)
                return
            end

            if typeof(Values) == "table" then
                for _, val in pairs(Values) do
                    table.insert(Dropdown.Values, val)
                end
            elseif typeof(Values) == "string" then
                table.insert(Dropdown.Values, Values)
            else
                return
            end

            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in pairs(DisabledValues) do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            elseif UseValueOptions and DisabledValues ~= nil then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            ClosePopup()
            Display.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible
            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text

            -- Dynamic target/team titles keep the original compact dimensions.
            Holder.Size = UDim2.new(
                1,
                0,
                0,
                Text
                    and (ControlFieldTop + ControlFieldHeight + ControlBottomPadding)
                    or (ControlFieldHeight + ControlTopPadding + ControlBottomPadding)
            )

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
            Label.TextYAlignment = Enum.TextYAlignment.Center
            Title.Text = Text or "Select"

            Groupbox:Resize()
        end

        -- function MenuState:Open_old()
        --     if MenuState.Active or Dropdown.Disabled then
        --         return
        --     end

        --     MenuState.Active = true
        --     ClickBlocker.Visible = true
        --     Popup.Visible = true
        --     Title.Text = Dropdown.Text or "Select"
        --     UpdateCloseButtonStyle()

        --     if SearchInput.Visible then
        --         SearchInput.Text = ""
        --     end

        --     Dropdown:BuildDropdownList(true)
        --     Dropdown:UpdateColors()
        -- end

        function MenuState:Open()
            -- V11.21: opening is passive; never refresh/rebuild data from RefreshFunc here.
            if MenuState.Active or Dropdown.Disabled then
                return
            end

            if SearchInput.Visible and SearchInput.Text ~= "" then
                SearchInput.Text = ""
            end

            MenuState.Active = true
            ClickBlocker.Visible = true
            Popup.Visible = true
            Title.Text = Dropdown.Text or "Select"
            UpdateCloseButtonStyle()

            Dropdown:BuildDropdownList(true)
            Dropdown:UpdateColors()
        end

        function MenuState:Close()
            ClosePopup()
        end

        function MenuState:Toggle()
            if MenuState.Active then
                ClosePopup()
            else
                MenuState:Open()
            end
        end

        Display.MouseButton1Click:Connect(function()
            if Dropdown.Disabled then
                return
            end
            MenuState:Toggle()
        end)

        CloseButton.Activated:Connect(ClosePopup)
        ClickBlocker.Activated:Connect(ClosePopup)

        SelectAllButton.MouseButton1Click:Connect(function()
            if not Info.Multi or Dropdown.Disabled then
                return
            end

            local Selected = {}
            local DisabledLookup = {}

            for _, DisabledValue in pairs(Dropdown.DisabledValues or {}) do
                DisabledLookup[ResolveOptionValue(DisabledValue)] = true
            end

            for _, Value in pairs(Dropdown.Values or {}) do
                if not DisabledLookup[Value] then
                    Selected[Value] = true
                end
            end

            Dropdown:SetValue(Selected)
        end)

        ClearButton.MouseButton1Click:Connect(function()
            if Dropdown.Disabled then
                return
            end

            if Info.Multi then
                Dropdown:SetValue({})
            elseif Info.AllowNull == true then
                Dropdown:SetValue(nil)
            end
        end)

        RefreshButton.MouseButton1Click:Connect(function()
            Dropdown:RefreshValues()
        end)

        EquipButton.MouseButton1Click:Connect(function()
            if Dropdown.Disabled or type(Dropdown.EquipFunc) ~= "function" then
                return
            end

            local ok, err = pcall(Dropdown.EquipFunc, Dropdown)
            if not ok then
                warn("[Dropdown Equip] " .. tostring(err))
            end
        end)

        Library:GiveSignal(List:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if VirtualState.Active and RenderVirtualRows then
                local FocusedTextBox = UserInputService:GetFocusedTextBox()
                if FocusedTextBox and FocusedTextBox:IsDescendantOf(List) then
                    pcall(function()
                        FocusedTextBox:ReleaseFocus(true)
                    end)
                end
                RenderVirtualRows(false)
            end
        end))

        if SearchInput.Visible then
            SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
                RefreshSearchTypingVisual()
                Dropdown:BuildDropdownList(true)
            end)
        end

        if Library.ScreenGui then
            Library:GiveSignal(Library.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                ApplyPopupLayout()
            end))
        end

        pcall(function()
            Library:MakeDraggable(Popup, Header, false, true)
        end)


        if Info.Multi and type(Info.Default) == "table" then
            Info.Default = __ZanjiUICompat.DefaultList(Info.Default)
        end
        local Defaults = {}
        local function AddDefaultValue(Value)
            local Index = table.find(Dropdown.Values, Value)
            if Index then
                table.insert(Defaults, Index)
            end
        end

        if typeof(Info.Default) == "string" then
            AddDefaultValue(Info.Default)
        elseif typeof(Info.Default) == "table" then
            for Key, Value in next, Info.Default do
                if UseValueOptions and Value == true then
                    AddDefaultValue(Key)
                elseif not (UseValueOptions and Value == false) then
                    AddDefaultValue(Value)
                end
            end
        elseif Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        elseif UseValueOptions then
            AddDefaultValue(Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index]
                end

                if not Info.Multi then
                    break
                end
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, Display)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        UpdateCloseButtonStyle()
        Dropdown.Menu = MenuState
        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList(false)
        ApplyPopupLayout()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)

        __ZanjiUICompat.InstallDropdown(Dropdown)
        Options[Idx] = Dropdown
        return Dropdown
    end





    function Funcs:AddDropdown(Idx, Info)
        Info = Info or {}
        if Info.ZanjiGardenStyle == nil then Info.ZanjiGardenStyle = true end
        if Info.VirtualDropdownThreshold == nil then
            Info.VirtualDropdownThreshold = Library.IsMobile and 64 or 80
        end
        local richValueDropdown = __ZanjiUICompat.TryPromoteRichDropdown(self, Idx, Info)
        if richValueDropdown ~= nil then return richValueDropdown end
        Info = Library:Validate(Info, Templates.Dropdown)

        if Info.AllowNull == true and Info.Multi ~= true then
            if ZanjiIsEmptyDropdownValue(Info.Default) then
                Info.Default = nil
            end
            if typeof(Info.Values) == "table" then
                local cleaned = {}
                for key, item in pairs(Info.Values) do
                    if typeof(key) == "number" then
                        if not ZanjiIsEmptyDropdownValue(item) then
                            table.insert(cleaned, item)
                        end
                    else
                        if not ZanjiIsEmptyDropdownValue(key)
                            and not ZanjiIsEmptyDropdownValue(item) then
                            cleaned[key] = item
                        end
                    end
                end
                Info.Values = cleaned
            end
        end

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Text = typeof(Info.Text) == "string" and Info.Text or nil,
            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            Multi = Info.Multi,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            RefreshFunc = Info.RefreshFunc or Info.RefreshValues,
            InventoryRefresh = Info.InventoryRefresh == true,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local function FormatZanjiDropdownValue(Value)
            if Info.ZanjiGardenStyle == true then
                local formatted = nil
                if type(Info.FormatDisplayValue) == "function" then
                    local ok, result = pcall(Info.FormatDisplayValue, Value)
                    if ok and result ~= nil then formatted = result end
                elseif type(Library.ZanjiGardenMultiplierFormatter) == "function"
                    and (Info.ZanjiColorKind == "Variant"
                        or Info.ZanjiColorKind == "FruitMutation") then
                    local ok, amount = pcall(Library.ZanjiGardenMultiplierFormatter,
                        Info.ZanjiColorKind, Value)
                    if ok and amount ~= nil then
                        formatted = tostring(Value) .. " - x" .. tostring(amount)
                    end
                end
                return ZanjiGardenDropdownRichText(Value, Info.ZanjiColorKind, formatted)
            end
            if type(Info.FormatDisplayValue) == "function" then
                local ok, formatted = pcall(Info.FormatDisplayValue, Value)
                if ok and formatted ~= nil then return tostring(formatted) end
            end
            if type(ZanjiFormatDropdownOption) == "function" then
                local ok, formatted = pcall(
                    ZanjiFormatDropdownOption, Dropdown.Text, Value,
                    Info.ZanjiColorKind, Info.ZanjiSemanticDetails)
                if ok and formatted ~= nil then return tostring(formatted) end
            end
            return tostring(Value)
        end

        local CompactMobileDropdown = Library.IsMobile == true
        -- V11.5: label and field use explicit top positions instead of bottom anchoring.
        -- This keeps the title-to-dropdown gap identical on PC and mobile at any UI scale.
        local DropdownTopPadding = CompactMobileDropdown and 5 or 6
        local DropdownLabelHeight = CompactMobileDropdown and 12 or 14
        local DropdownLabelGap = 3
        local DropdownFieldHeight = CompactMobileDropdown and 25 or 29
        local DropdownBottomPadding = CompactMobileDropdown and 5 or 6
        local DropdownFieldTop = DropdownTopPadding + DropdownLabelHeight + DropdownLabelGap
        local DropdownHolderHeight = Dropdown.Text
            and (DropdownFieldTop + DropdownFieldHeight + DropdownBottomPadding)
            or (DropdownFieldHeight + DropdownTopPadding + DropdownBottomPadding)

        local Holder = New("Frame", {
            BackgroundColor3 = LayeredStyle.ControlRow,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, DropdownHolderHeight),
            Visible = Dropdown.Visible,
            Parent = Container,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Holder,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(CompactMobileDropdown and 8 or 10, DropdownTopPadding),
            Size = UDim2.new(1, CompactMobileDropdown and -16 or -20, 0, DropdownLabelHeight),
            Text = Dropdown.Text,
            TextColor3 = LayeredStyle.MainText,
            TextSize = Library.IsMobile and 12 or 13,
            TextTruncate = Enum.TextTruncate.None,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = not not Info.Text,
            ZIndex = 2,
            Parent = Holder,
        })

        local Display = New("TextButton", {
            Active = not Dropdown.Disabled,
            AnchorPoint = Vector2.zero,
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Position = UDim2.new(0, CompactMobileDropdown and 8 or 10, 0, Dropdown.Text and DropdownFieldTop or DropdownTopPadding),
            Size = UDim2.new(1, CompactMobileDropdown and -16 or -20, 0, DropdownFieldHeight),
            Text = "---",
            RichText = true,
            TextSize = Library.IsMobile and 12 or 13,
            -- Closed dropdowns can contain long rich pet/item names.
            -- Truncate only the compact field; the popup still shows full text.
            TextTruncate = Enum.TextTruncate.None,
            TextWrapped = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 1,
            Parent = Holder,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Display,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 9),
            -- Reserve only the chevron footprint; the chevron itself is parented
            -- to Holder so this padding never changes its physical position.
            PaddingRight = UDim.new(0, CompactMobileDropdown and 28 or 32),
            Parent = Display,
        })

        New("UIStroke", {
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = Display,
        })

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Image = ArrowIcon and ArrowIcon.Url or "",
            ImageColor3 = LayeredStyle.SecondaryText,
            ImageRectOffset = ArrowIcon and ArrowIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ArrowIcon and ArrowIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.28,
            -- Keep the 18px chevron in the center of the field, close to its
            -- right edge, independent of display text padding.
            Position = UDim2.new(
                1,
                CompactMobileDropdown and -16 or -18,
                0,
                (Dropdown.Text and DropdownFieldTop or DropdownTopPadding) + (DropdownFieldHeight / 2)
            ),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 3,
            Parent = Holder,
        })


        -- ZANJI V11.27: optional native input rendered INSIDE this dropdown card.
        local InlineInputInfo =
            typeof(Info.InlineInput) == "table"
            and Info.InlineInput
            or nil

        local InlineInput = nil
        local InlineRoot = nil
        local InlineBox = nil
        local InlineBoxClip = nil
        local InlineLabel = nil

        local InlineGap = CompactMobileDropdown and 4 or 5
        local InlineLabelHeight = CompactMobileDropdown and 12 or 14
        local InlineLabelGap = 3
        local InlineFieldHeight = CompactMobileDropdown and 25 or 29
        local InlineBottomPadding = CompactMobileDropdown and 5 or 6
        local InlineRootHeight =
            InlineLabelHeight
            + InlineLabelGap
            + InlineFieldHeight
            + InlineBottomPadding

        local function EscapeInlineInputRichText(Value)
            local Text = tostring(Value == nil and "" or Value)
            Text = Text:gsub("&", "&amp;")
            Text = Text:gsub("<", "&lt;")
            Text = Text:gsub(">", "&gt;")
            Text = Text:gsub('"', "&quot;")
            Text = Text:gsub("'", "&apos;")
            return Text
        end

        local function InlineInputShouldBeVisible()
            if not InlineInputInfo
                or InlineInputInfo.Visible == false
            then
                return false
            end

            local VisibleWhen =
                InlineInputInfo.VisibleWhen

            if typeof(VisibleWhen) == "function" then
                local ok, result =
                    pcall(
                        VisibleWhen,
                        Dropdown.Value,
                        Dropdown
                    )

                return ok
                    and result == true
            end

            if VisibleWhen ~= nil then
                return Dropdown.Value
                    == VisibleWhen
            end

            return true
        end

        local function RefreshDropdownHolderHeight()
            local ShowInline =
                InlineInput ~= nil
                and InlineInputShouldBeVisible()

            if InlineRoot then
                InlineRoot.Visible =
                    ShowInline
            end

            local BaseHeight =
                Dropdown.Text
                and (
                    DropdownFieldTop
                    + DropdownFieldHeight
                    + DropdownBottomPadding
                )
                or (
                    DropdownFieldHeight
                    + DropdownTopPadding
                    + DropdownBottomPadding
                )

            Holder.Size = UDim2.new(
                1,
                0,
                0,
                BaseHeight
                + (
                    ShowInline
                    and (
                        InlineGap
                        + InlineRootHeight
                    )
                    or 0
                )
            )

            Groupbox:Resize()
        end

        if InlineInputInfo then

            InlineInput = {
                Text =
                    tostring(
                        InlineInputInfo.Text
                        or "Input"
                    ),

                Value =
                    InlineInputInfo.Default
                    ~= nil
                    and InlineInputInfo.Default
                    or "",

                Numeric =
                    InlineInputInfo.Numeric
                    == true,

                Min =
                    tonumber(
                        InlineInputInfo.Min
                    ),

                Max =
                    tonumber(
                        InlineInputInfo.Max
                    ),

                Finished =
                    InlineInputInfo.Finished
                    ~= false,

                Disabled =
                    InlineInputInfo.Disabled
                    == true,

                Callback =
                    InlineInputInfo.Callback,

                Changed =
                    InlineInputInfo.Changed,

                Type = "InlineInput",
            }

            InlineRoot = New("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new(
                    0,
                    CompactMobileDropdown
                        and 8
                        or 10,
                    0,
                    DropdownHolderHeight
                        + InlineGap
                ),
                Size = UDim2.new(
                    1,
                    CompactMobileDropdown
                        and -16
                        or -20,
                    0,
                    InlineRootHeight
                ),
                Visible = false,
                ZIndex = 2,
                Parent = Holder,
            })

            InlineLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(
                    1,
                    0,
                    0,
                    InlineLabelHeight
                ),
                RichText = true,
                TextColor3 = LayeredStyle.MainText,
                TextSize =
                    Library.IsMobile
                    and 12
                    or 13,
                TextTruncate =
                    Enum.TextTruncate.AtEnd,
                TextXAlignment =
                    Enum.TextXAlignment.Left,
                TextYAlignment =
                    Enum.TextYAlignment.Center,
                ZIndex = 3,
                Parent = InlineRoot,
            })

            InlineBoxClip = New("Frame", {
                BackgroundColor3 =
                    LayeredStyle.InputBox,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Position = UDim2.new(
                    0,
                    0,
                    0,
                    InlineLabelHeight
                        + InlineLabelGap
                ),
                Size = UDim2.new(
                    1,
                    0,
                    0,
                    InlineFieldHeight
                ),
                ZIndex = 2,
                Parent = InlineRoot,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius =
                        UDim.new(
                            0,
                            Library.CornerRadius
                        ),
                    Parent = InlineBoxClip,
                })
            )

            local InlineStroke =
                New("UIStroke", {
                    ApplyStrokeMode =
                        Enum.ApplyStrokeMode.Border,
                    Color =
                        LayeredStyle.Border,
                    Thickness = 1,
                    Parent = InlineBoxClip,
                })

            Library.Registry[InlineStroke] =
                Library.Registry[InlineStroke]
                or {}

            InlineBox = New("TextBox", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                ClipsDescendants = true,
                MultiLine = false,
                PlaceholderText =
                    tostring(
                        InlineInputInfo.Placeholder
                        or ""
                    ),
                Position =
                    UDim2.fromScale(0, 0),
                Size =
                    UDim2.fromScale(1, 1),
                Text =
                    tostring(
                        InlineInput.Value
                    ),
                TextColor3 =
                    LayeredStyle.MainText,
                TextEditable =
                    not InlineInput.Disabled,
                TextScaled = false,
                TextWrapped = false,
                TextSize =
                    Library.IsMobile
                    and 12
                    or 13,
                TextXAlignment =
                    Enum.TextXAlignment.Left,
                TextYAlignment =
                    Enum.TextYAlignment.Center,
                ZIndex = 3,
                Parent = InlineBoxClip,
            })

            New("UIPadding", {
                PaddingLeft =
                    UDim.new(0, 9),
                PaddingRight =
                    UDim.new(0, 9),
                Parent = InlineBox,
            })

            local function RefreshInlineLabel(
                PreviewValue
            )
                local Value =
                    PreviewValue ~= nil
                    and PreviewValue
                    or InlineInput.Value

                InlineLabel.Text =
                    EscapeInlineInputRichText(
                        InlineInput.Text
                    )
                    .. ': <font color="#43E17D">'
                    .. EscapeInlineInputRichText(
                        Value
                    )
                    .. "</font>"
            end

            local function NormalizeInlineValue(
                Value
            )
                local Text =
                    tostring(
                        Value == nil
                        and ""
                        or Value
                    )

                if InlineInput.Numeric then
                    local Number =
                        tonumber(Text)

                    if not Number then
                        return InlineInput.Value
                    end

                    if InlineInput.Min then
                        Number =
                            math.max(
                                InlineInput.Min,
                                Number
                            )
                    end

                    if InlineInput.Max then
                        Number =
                            math.min(
                                InlineInput.Max,
                                Number
                            )
                    end

                    if Number % 1 == 0 then
                        return tostring(
                            math.floor(Number)
                        )
                    end

                    return tostring(Number)
                end

                return Text
            end

            function InlineInput:OnChanged(Func)
                InlineInput.Changed = Func
                return InlineInput
            end

            function InlineInput:RunChanged()
                Library:SafeCallback(
                    InlineInput.Callback,
                    InlineInput.Value
                )

                Library:SafeCallback(
                    InlineInput.Changed,
                    InlineInput.Value
                )
            end

            function InlineInput:SetValue(
                Value,
                SuppressCallback
            )
                local NewValue =
                    NormalizeInlineValue(
                        Value
                    )

                InlineInput.Value =
                    NewValue

                if InlineBox
                    and InlineBox.Text
                        ~= tostring(NewValue)
                then
                    InlineBox.Text =
                        tostring(NewValue)
                end

                RefreshInlineLabel()

                if not InlineInput.Disabled
                    and SuppressCallback
                        ~= true
                then
                    InlineInput:RunChanged()
                end

                return InlineInput.Value
            end

            function InlineInput:SetDisabled(
                Disabled
            )
                InlineInput.Disabled =
                    Disabled == true

                InlineBox.TextEditable =
                    not InlineInput.Disabled

                InlineBox.TextTransparency =
                    InlineInput.Disabled
                    and 0.8
                    or 0

                InlineLabel.TextTransparency =
                    InlineInput.Disabled
                    and 0.8
                    or 0
            end

            function InlineInput:SetText(Text)
                InlineInput.Text =
                    tostring(
                        Text
                        or "Input"
                    )

                RefreshInlineLabel()
            end

            InlineBox.Focused:
                Connect(function()

                    if InlineInput.Disabled then
                        return
                    end

                    Library.Registry[
                        InlineStroke
                    ].Color = "AccentColor"

                    TweenService:Create(
                        InlineBoxClip,
                        Library.TweenInfo,
                        {
                            BackgroundColor3 =
                                LayeredStyle.InputHover,
                        }
                    ):Play()

                    TweenService:Create(
                        InlineStroke,
                        Library.TweenInfo,
                        {
                            Color =
                                Library.Scheme.AccentColor,
                            Thickness = 1.15,
                        }
                    ):Play()

                end)

            ConnectTextBoxSubmit(InlineBox, function(Enter)

                Library.Registry[
                    InlineStroke
                ].Color =
                    function()
                        return LayeredStyle.Border
                    end

                TweenService:Create(
                    InlineBoxClip,
                    Library.TweenInfo,
                    {
                        BackgroundColor3 =
                            LayeredStyle.InputBox,
                    }
                ):Play()

                TweenService:Create(
                    InlineStroke,
                    Library.TweenInfo,
                    {
                        Color =
                            LayeredStyle.Border,
                        Thickness = 1,
                    }
                ):Play()

                if InlineInput.Finished and not Enter then
                    InlineBox.Text = tostring(InlineInput.Value or "")
                else
                    InlineInput:SetValue(InlineBox.Text)
                end
            end)

            InlineBox:
                GetPropertyChangedSignal("Text"):
                Connect(function()

                    -- Match AddInput behavior:
                    -- Finished=true keeps the green title value as the last
                    -- committed/saved value while the user is still typing.
                    if not InlineInput.Finished then
                        InlineInput:SetValue(
                            InlineBox.Text
                        )
                    end

                end)

            InlineInput.TextBox =
                InlineBox

            InlineInput.Holder =
                InlineRoot

            Dropdown.InlineInput =
                InlineInput

            InlineInput:SetValue(
                InlineInput.Value,
                true
            )

        end


        Display.MouseEnter:Connect(function()
            if Dropdown.Disabled then return end
            TweenService:Create(Display, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputHover,
            }):Play()
            TweenService:Create(ArrowImage, Library.TweenInfo, {
                ImageColor3 = Library.Scheme.AccentColor,
                ImageTransparency = 0.08,
            }):Play()
        end)
        Display.MouseLeave:Connect(function()
            if Dropdown.Disabled then return end
            TweenService:Create(Display, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputBox,
            }):Play()
            TweenService:Create(ArrowImage, Library.TweenInfo, {
                ImageColor3 = LayeredStyle.SecondaryText,
                ImageTransparency = 0.35,
            }):Play()
        end)

        local ClickBlocker = New("TextButton", {
            Active = true,
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 0.62, -- subtle focus dim
            BorderSizePixel = 0,
            Modal = true,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Visible = false,
            ZIndex = 119,
            Parent = Library.ScreenGui,
        })

        local Popup = New("Frame", {
            Active = true,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = LayeredStyle.OuterBox,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(
                Library.IsMobile and 250 or (tonumber(Info.PopupWidth) or 560),
                Library.IsMobile and 220 or (tonumber(Info.PopupHeight) or 470)
            ),
            Visible = false,
            ZIndex = 120,
            Parent = Library.ScreenGui,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 2),
            Parent = Popup,
        })

        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = 1.2,
            Transparency = 0.15,
            Color = LayeredStyle.Border,
            Parent = Popup,
        })

        local PopupHeaderBg = New("Frame", {
            BackgroundColor3 = LayeredStyle.OuterBox,
            BorderSizePixel = 0,
            ZIndex = 120,
            Parent = Popup,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = PopupHeaderBg,
        })

        local PopupHeaderDivider = New("Frame", {
            BackgroundColor3 = LayeredStyle.Separator,
            BorderSizePixel = 0,
            ZIndex = 121,
            Parent = Popup,
        })

        local PopupBody = New("Frame", {
            BackgroundColor3 = LayeredStyle.InnerBox,
            BorderSizePixel = 0,
            ZIndex = 121,
            Parent = Popup,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = PopupBody,
        })

        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Transparency = 0.15,
            Parent = PopupBody,
        })

        local Header = New("Frame", {
            Active = true,
            BackgroundTransparency = 1,
            ZIndex = 122,
            Parent = Popup,
        })

        local Title = New("TextLabel", {
            BackgroundTransparency = 1,
            Text = Dropdown.Text or "Select",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 15,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 123,
            Parent = Header,
        })

        local CloseButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = Info.Multi and "Done" or "Close",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 13,
            ZIndex = 123,
            Parent = Header,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = CloseButton,
        })

        local CloseButtonStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = Library.Scheme.AccentColor,
            Thickness = 1,
            Transparency = 0.45,
            Parent = CloseButton,
        })

        local SearchInput = New("TextBox", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            PlaceholderText = tostring(Info.SearchPlaceholder or "Search items..."),
            PlaceholderColor3 = LayeredStyle.SecondaryText,
            ClearTextOnFocus = false,
            TextColor3 = LayeredStyle.MainText,
            TextTransparency = 0,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = Info.Searchable == true,
            ZIndex = 123,
            Parent = PopupBody,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = SearchInput,
        })

        local SearchInputStroke = New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = SearchInput,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 8),
            Parent = SearchInput,
        })

        local function RefreshSearchTypingVisual()
            -- Keep mobile search text readable at every edit state.
            -- Do not recolor an empty focused TextBox to fake-hide the caret.
            SearchInput.TextTransparency = 0
            SearchInput.TextColor3 = LayeredStyle.MainText
        end

        SearchInput.Focused:Connect(function()
            RefreshSearchTypingVisual()
            TweenService:Create(SearchInput, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputHover,
            }):Play()
            TweenService:Create(SearchInputStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
                Transparency = 0.18,
            }):Play()
        end)
        SearchInput.FocusLost:Connect(function()
            SearchInput.TextTransparency = 0
            SearchInput.TextColor3 = LayeredStyle.MainText
            TweenService:Create(SearchInput, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputBox,
            }):Play()
            TweenService:Create(SearchInputStroke, Library.TweenInfo, {
                Color = LayeredStyle.Border,
                Transparency = 0,
            }):Play()
        end)

        local BulkActions = New("Frame", {
            BackgroundTransparency = 1,
            Visible = (Info.Multi == true and Info.ShowBulkActions ~= false)
                or (Dropdown.InventoryRefresh and type(Dropdown.RefreshFunc) == "function"),
            ZIndex = 123,
            Parent = PopupBody,
        })

        local SelectAllButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = "Select All",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = SelectAllButton,
        })

        local ClearButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = "Clear",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = ClearButton,
        })

        local RefreshButton = New("TextButton", {
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Text = "Refresh",
            TextColor3 = LayeredStyle.MainText,
            TextSize = 12,
            TextYAlignment = Enum.TextYAlignment.Center,
            Visible = Dropdown.InventoryRefresh and type(Dropdown.RefreshFunc) == "function",
            ZIndex = 124,
            Parent = BulkActions,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
            Parent = RefreshButton,
        })

        local List = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            -- Darker canvas makes every option row visibly separate.
            BackgroundColor3 = LayeredStyle.OuterBox,
            BorderColor3 = LayeredStyle.Border,
            BorderSizePixel = 1,
            ClipsDescendants = true,
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = LayeredStyle.SecondaryText,
            ScrollBarThickness = 4,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            ZIndex = 123,
            Parent = PopupBody,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius + 1),
            Parent = List,
        })

        local ListLayout = New("UIListLayout", {
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = List,
        })

        -- The reference keeps the first/last option away from the list border.
        -- These transparent spacers plus the 4px list gap create ~8px top/bottom breathing room.
        local ListTopSpacer = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = -1000000,
            Size = UDim2.new(1, 0, 0, 4),
            Parent = List,
        })

        local ListBottomSpacer = New("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 1000000,
            Size = UDim2.new(1, 0, 0, 4),
            Parent = List,
        })

        local ResizeHandle = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            AutoButtonColor = false,
            BackgroundColor3 = LayeredStyle.InputBox,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(1, 1),
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Visible = false,
            ZIndex = 124,
            Parent = Popup,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, 4),
            Parent = ResizeHandle,
        })

        local Buttons = {}
        local MenuState = { Active = false, Menu = Popup }
        local PopupFixedWidth = tonumber(Info.PopupWidth) or 560
        local PopupFixedHeight = tonumber(Info.PopupHeight) or 460
        local CurrentRowHeight = 38
        local CurrentRowGap = 4
        local CurrentOptionTextSize = 13
        local RenderVirtualRows
        local VirtualState = {
            Active = false,
            Values = {},
            DisabledLookup = {},
            Rows = {},
            RowCount = 0,
            LastFirstIndex = -1,
        }
        local VirtualDropdownThreshold = tonumber(Info.VirtualDropdownThreshold) or (Library.IsMobile and 64 or 80)
        local VirtualDropdownBuffer = tonumber(Info.VirtualDropdownBuffer) or 12

        local function ClearDropdownList()
            VirtualState.Active = false
            VirtualState.Values = {}
            VirtualState.DisabledLookup = {}
            VirtualState.RowCount = 0
            VirtualState.LastFirstIndex = -1

            for Button, _ in pairs(Buttons) do
                if Button then
                    Button:Destroy()
                end
            end

            table.clear(Buttons)
            table.clear(VirtualState.Rows)

            ListLayout.Parent = List
            List.AutomaticCanvasSize = Enum.AutomaticSize.Y
            List.CanvasSize = UDim2.fromOffset(0, 0)
            List.CanvasPosition = Vector2.zero
        end

        local function IsSelected(Value)
            if Info.Multi then
                return Dropdown.Value[Value] == true
            end
            return Dropdown.Value == Value
        end

        local function UpdateCloseButtonStyle()
            if Info.Multi then
                CloseButton.Text = "Done"
                CloseButton.BackgroundColor3 = Library.Scheme.AccentColor:Lerp(Library.Scheme.MainColor, 0.34)
                CloseButtonStroke.Color = Library.Scheme.AccentColor:Lerp(Library.Scheme.WhiteColor, 0.12)
                CloseButtonStroke.Transparency = 0.2
            else
                CloseButton.Text = "Close"
                CloseButton.BackgroundColor3 = Library.Scheme.MainColor
                CloseButtonStroke.Color = Library.Scheme.OutlineColor
                CloseButtonStroke.Transparency = 0.35
            end
        end

        local function GetPopupMetrics()
            local camera = workspace.CurrentCamera
            local viewport = (camera and camera.ViewportSize)
                or (Library.ScreenGui and Library.ScreenGui.AbsoluteSize)
                or Vector2.new(1280, 720)

            -- Mobile dropdowns follow the same UI scale as the main window.
            -- Height is fixed by device/scale; width grows sideways to fit text.
            if Library.IsMobile then
                local screenSize = Library.ScreenGui and Library.ScreenGui.AbsoluteSize
                local rawVW = tonumber(viewport.X) or 360
                local rawVH = tonumber(viewport.Y) or 640
                if screenSize and screenSize.X > 1 and screenSize.Y > 1 then
                    rawVW = math.min(rawVW, screenSize.X)
                    rawVH = math.min(rawVH, screenSize.Y)
                end

                local vw = math.max(240, rawVW)
                local vh = math.max(220, rawVH)
                local landscape = vw > vh
                local shortSide = math.min(vw, vh)

                local uiScale = math.clamp(tonumber(Library.DPIScale) or 1, 0.65, 1.05)
                local deviceScale = shortSide < 360 and 0.90 or (shortSide < 430 and 0.95 or 1)
                local scale = math.clamp(uiScale * deviceScale, 0.64, 1.0)

                local optionText = math.clamp(math.floor(12 * scale + 0.5), 11, 12)
                local titleText = math.clamp(math.floor(13 * scale + 0.5), 11, 13)
                local inputText = math.clamp(math.floor(12 * scale + 0.5), 10, 12)
                local rowH = math.max(21, math.floor(27 * scale + 0.5))
                local headerH = math.max(23, math.floor(29 * scale + 0.5))
                local searchH = math.max(21, math.floor(26 * scale + 0.5))
                local actionH = math.max(20, math.floor(23 * scale + 0.5))
                local gap = math.max(3, math.floor(4 * scale + 0.5))
                local padX = math.max(6, math.floor(8 * scale + 0.5))
                local padY = math.max(4, math.floor(6 * scale + 0.5))

                local sideMargin = math.clamp(math.floor(vw * 0.012), 6, 12)
                local verticalMargin = math.clamp(math.floor(vh * 0.05), 12, 24)
                local maxAllowedW = math.max(210, vw - sideMargin * 2)
                local minW = math.min(maxAllowedW, math.floor((landscape and 250 or 230) * scale))
                -- Do not cap landscape popups to an arbitrary logical width.
                -- If a long pet/item label fits on the physical phone screen,
                -- allow the popup to grow to that safe viewport width.
                local maxW = maxAllowedW

                local function mobilePlainText(value)
                    local text = value
                    if typeof(value) == "table" then
                        text = value.Text or value.Value or ""
                    end
                    return tostring(text or ""):gsub("<[^<>]->", "")
                end

                local longestTextWidth = ZanjiDropdownMaxTextWidth(
                    Dropdown.Values, mobilePlainText, Library.Scheme.Font, optionText
                )

                -- Mobile dropdown text keeps the UI-scaled font size. The popup
                -- grows horizontally to fit the longest value, then clamps only
                -- at the physical viewport margin. Never shrink option text just
                -- to force it inside a narrower popup.
                local textReserve = math.max(48, math.floor(64 * scale))
                local desiredW = math.max(minW, math.ceil(longestTextWidth + textReserve))
                if Dropdown.Text and Dropdown.Text ~= "" then
                    local titleWidth = Library:GetTextBounds(
                        tostring(Dropdown.Text):gsub("<[^<>]->", ""),
                        Library.Scheme.Font,
                        titleText,
                        100000
                    )
                    desiredW = math.max(desiredW, math.ceil(titleWidth + 105 * scale))
                end

                local hasSearch = Info.Searchable == true
                local hasBulk = (Info.Multi == true and Info.ShowBulkActions ~= false)
                    or (Info.Multi ~= true and Info.AllowNull == true)
                    or type(Dropdown.RefreshFunc) == "function"
                if hasSearch and hasBulk then
                    desiredW = math.max(desiredW, math.floor(340 * scale))
                elseif hasSearch then
                    desiredW = math.max(desiredW, math.floor(280 * scale))
                end

                local width = math.clamp(desiredW, minW, maxW)

                -- Slightly shorter than V10.6 and always clamped to the real
                -- ScreenGui height so the centered popup cannot leave screen.
                local availableH = math.max(160, vh - verticalMargin * 2)
                local logicalH = landscape and 285 or 360
                local scaledH = math.floor(logicalH * scale + 0.5)
                local height = math.min(math.max(180, scaledH), availableH)

                return {
                    width = width,
                    height = height,
                    padX = padX,
                    padY = padY,
                    headerH = headerH,
                    searchH = searchH,
                    actionH = actionH,
                    gap = gap,
                    titleText = titleText,
                    inputText = inputText,
                    optionText = optionText,
                    rowH = rowH,
                }
            end

            -- Auto-fit the popup width to the longest formatted dropdown option.
            -- Keep the normal width for short lists, grow for long labels, then
            -- clamp to the viewport so the popup never goes off-screen.
            local maxWidth = math.max(320, viewport.X - 32)
            local maxHeight = math.max(300, viewport.Y - 24)
            local desiredWidth = PopupFixedWidth
            local measureTextSize = 14

            -- Covers popup/body/list margins, row padding and scrollbar.
            desiredWidth = math.max(desiredWidth, math.ceil(ZanjiDropdownMaxTextWidth(
                Dropdown.Values, FormatZanjiDropdownValue, Library.Scheme.Font, measureTextSize
            ) + 150))

            if Dropdown.Text and Dropdown.Text ~= "" then
                local titleText = tostring(Dropdown.Text):gsub("<[^<>]->", "")
                local titleWidth = Library:GetTextBounds(
                    titleText,
                    Library.Scheme.Font,
                    18,
                    100000
                )
                -- Extra room for the Done/Close button on the right.
                desiredWidth = math.max(desiredWidth, math.ceil(titleWidth + 165))
            end

            local width = math.min(desiredWidth, maxWidth)
            local height = math.min(PopupFixedHeight, maxHeight)

            local padX = math.max(11, math.floor(width * 0.024))
            local padY = math.max(9, math.floor(height * 0.02))
            local headerH = 38
            local searchH = 34
            local actionH = 24
            local gap = 7

            local titleText = 16
            local inputText = 13
            local optionText = 13
            local rowH = 34

            return {
                width = width,
                height = height,
                padX = padX,
                padY = padY,
                headerH = headerH,
                searchH = searchH,
                actionH = actionH,
                gap = gap,
                titleText = titleText,
                inputText = inputText,
                optionText = optionText,
                rowH = rowH,
            }
        end

        local function UpdateTextTruncateForActualWidth(TextObject, ExtraReserve, ForceEllipsisOnMobile)
            if not TextObject or not TextObject.Parent then return end

            local function apply()
                if not TextObject or not TextObject.Parent then return end

                local width = tonumber(TextObject.AbsoluteSize.X) or 0
                if width <= 1 then
                    TextObject.TextTruncate = Enum.TextTruncate.None
                    return
                end

                local horizontalPadding = 0
                local padding = TextObject:FindFirstChildOfClass("UIPadding")
                if padding then
                    horizontalPadding = math.max(0, tonumber(padding.PaddingLeft.Offset) or 0)
                        + math.max(0, tonumber(padding.PaddingRight.Offset) or 0)
                end

                local available = math.max(1, width - horizontalPadding - (tonumber(ExtraReserve) or 0))
                local rawText = tostring(TextObject.Text or "")
                local plainText = rawText:gsub("<[^<>]->", "")

                local baseSize = tonumber(TextObject:GetAttribute("ZanjiBaseTextSize"))
                if not baseSize then
                    baseSize = tonumber(TextObject.TextSize) or 13
                    pcall(function() TextObject:SetAttribute("ZanjiBaseTextSize", baseSize) end)
                end
                TextObject.TextSize = baseSize

                local textWidth = Library:GetTextBounds(
                    plainText,
                    TextObject.FontFace or Library.Scheme.Font,
                    baseSize,
                    100000
                )

                if Library.IsMobile then
                    -- Popup rows stay full-width because the popup itself expands.
                    -- Closed dropdown fields are different: they are fixed-width
                    -- controls, so overflow must end in an ellipsis instead of
                    -- drawing outside the field.
                    TextObject.TextSize = baseSize
                    if ForceEllipsisOnMobile == true then
                        TextObject.TextTruncate = textWidth > (available + 2)
                            and Enum.TextTruncate.AtEnd
                            or Enum.TextTruncate.None
                    else
                        TextObject.TextTruncate = Enum.TextTruncate.None
                    end
                    return
                end

                TextObject.TextTruncate = textWidth > (available + 2)
                    and Enum.TextTruncate.AtEnd
                    or Enum.TextTruncate.None
            end

            apply()
            task.defer(apply)
        end

        local function ApplyPopupLayout()
            local M = GetPopupMetrics()
            local closeH = math.floor(M.headerH * 0.72)
            local closeW = Library.IsMobile
                and math.max(46, math.floor(closeH * 1.68))
                or math.max(78, math.floor(closeH * 2.05))
            local bodyTop, innerPadX, innerPadY, listTop

            Popup.Size = UDim2.fromOffset(M.width, M.height)

            Header.Position = UDim2.fromOffset(M.padX, M.padY)
            Header.Size = UDim2.new(1, -M.padX * 2, 0, M.headerH)

            Title.Position = UDim2.fromOffset(0, 0)
            Title.Size = UDim2.new(1, -(closeW + 12), 1, 0)
            Title.TextSize = M.titleText

            CloseButton.Size = UDim2.fromOffset(closeW, closeH)
            CloseButton.Position = UDim2.new(1, -closeW, 0.5, -math.floor(closeH / 2))
            CloseButton.TextSize = math.max(12, M.inputText - 1)

            PopupHeaderBg.Position = UDim2.fromOffset(0, 0)
            PopupHeaderBg.Size = UDim2.new(1, 0, 0, M.padY + M.headerH + M.gap * 0.65)

            PopupHeaderDivider.Position = UDim2.fromOffset(0, math.floor(M.padY + M.headerH + M.gap * 0.65))
            PopupHeaderDivider.Size = UDim2.new(1, 0, 0, 1)

            bodyTop = math.floor(M.padY + M.headerH + M.gap + 2)
            PopupBody.Position = UDim2.fromOffset(M.padX, bodyTop)
            PopupBody.Size = UDim2.new(1, -M.padX * 2, 1, -(bodyTop + M.padY))

            innerPadX = math.max(10, math.floor(M.padX * 0.7))
            innerPadY = math.max(10, math.floor(M.padY * 0.65))

            listTop = innerPadY

            -- Search and multi-select actions share one compact toolbar row.
            -- If bulk actions are hidden (for example a single-select dropdown),
            -- the search box expands all the way to the right with no dead gap.
            local hasSearch = SearchInput.Visible
            local showMultiActions = Info.Multi == true and Info.ShowBulkActions ~= false
            local showClearAction = (Info.Multi ~= true and Info.AllowNull == true)
            local showRefreshAction = Dropdown.InventoryRefresh == true and type(Dropdown.RefreshFunc) == "function"
            BulkActions.Visible = showMultiActions or showClearAction or showRefreshAction
            local hasBulkActions = BulkActions.Visible

            if hasSearch or hasBulkActions then
                local selectAllWidth = Library.IsMobile and math.max(48, math.floor(M.actionH * 2.05)) or 78
                local clearWidth = Library.IsMobile and math.max(36, math.floor(M.actionH * 1.50)) or 52
                local refreshWidth = Library.IsMobile and math.max(48, math.floor(M.actionH * 2.00)) or 76
                local actionGap = Library.IsMobile and math.max(3, math.floor(M.gap * 0.8)) or 6
                local toolbarGap = Library.IsMobile and math.max(4, M.gap) or 8
                local bulkWidth = 0

                if showMultiActions then
                    bulkWidth += selectAllWidth + actionGap + clearWidth
                elseif showClearAction then
                    bulkWidth += clearWidth
                end
                if showRefreshAction then
                    if bulkWidth > 0 then bulkWidth += actionGap end
                    bulkWidth += refreshWidth
                end

                local toolbarHeight = math.max(M.searchH, M.actionH)

                if hasSearch then
                    SearchInput.Position = UDim2.fromOffset(innerPadX, listTop)
                    SearchInput.TextSize = M.inputText

                    if hasBulkActions then
                        SearchInput.Size = UDim2.new(
                            1,
                            -(innerPadX * 2 + bulkWidth + toolbarGap),
                            0,
                            M.searchH
                        )
                    else
                        SearchInput.Size = UDim2.new(1, -(innerPadX * 2), 0, M.searchH)
                    end
                end

                if hasBulkActions then
                    BulkActions.Position = UDim2.new(1, -(innerPadX + bulkWidth), 0, listTop)
                    BulkActions.Size = UDim2.fromOffset(bulkWidth, M.searchH)

                    local x = 0
                    SelectAllButton.Visible = showMultiActions
                    ClearButton.Visible = showMultiActions or showClearAction
                    RefreshButton.Visible = showRefreshAction

                    if showMultiActions then
                        SelectAllButton.Size = UDim2.fromOffset(selectAllWidth, M.searchH)
                        SelectAllButton.Position = UDim2.fromOffset(x, 0)
                        SelectAllButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                        x += selectAllWidth + actionGap
                    end

                    if showMultiActions or showClearAction then
                        ClearButton.Size = UDim2.fromOffset(clearWidth, M.searchH)
                        ClearButton.Position = UDim2.fromOffset(x, 0)
                        ClearButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                        x += clearWidth
                    end

                    if showRefreshAction then
                        if x > 0 then x += actionGap end
                        RefreshButton.Size = UDim2.fromOffset(refreshWidth, M.searchH)
                        RefreshButton.Position = UDim2.fromOffset(x, 0)
                        RefreshButton.TextSize = Library.IsMobile and math.max(10, M.inputText - 1) or 12
                    end
                end

                listTop += toolbarHeight + M.gap
            end

            List.Position = UDim2.fromOffset(innerPadX, listTop)
            List.Size = UDim2.new(1, -(innerPadX * 2), 1, -(listTop + innerPadY))

            -- Mobile safety: stale first-frame measurements must never collapse the option list.
            if Library.IsMobile then
                local minimumListHeight = math.max(CurrentRowHeight + 10, 34)
                local availableListHeight = math.max(minimumListHeight, M.height - listTop - innerPadY - bodyTop - M.padY)
                if List.AbsoluteSize.Y <= 2 then
                    List.Size = UDim2.new(1, -(innerPadX * 2), 0, availableListHeight)
                end
            end

            CurrentRowHeight = M.rowH
            CurrentOptionTextSize = M.optionText
            ListLayout.Padding = UDim.new(0, CurrentRowGap)

            for _, Entry in pairs(Buttons) do
                Entry.Button.Size = UDim2.new(1, Library.IsMobile and -8 or -16, 0, CurrentRowHeight)
                Entry.Button.TextSize = CurrentOptionTextSize
                pcall(function() Entry.Button:SetAttribute("ZanjiBaseTextSize", CurrentOptionTextSize) end)
                UpdateTextTruncateForActualWidth(Entry.Button, 0)
            end

            if RenderVirtualRows then
                RenderVirtualRows(true)
            end
        end

        local function UpdateEntry(Entry)
            local selected = IsSelected(Entry.Value)
            local rowStroke = Entry.Button:FindFirstChild("ZanjiDropdownRowStroke")

            local hovered = Entry.Hovered == true and not Entry.Disabled and not Dropdown.Disabled

            -- Reference behavior:
            -- normal = dark row, hover = lighter row, selected = subtle accent fill.
            if selected then
                Entry.Button.BackgroundColor3 = LayeredStyle.DropdownSelected
            elseif hovered then
                Entry.Button.BackgroundColor3 = LayeredStyle.DropdownHover
            else
                Entry.Button.BackgroundColor3 = LayeredStyle.DropdownRow
            end

            Entry.Button.BackgroundTransparency = 0
            Entry.Button.TextColor3 = LayeredStyle.MainText
            Entry.Button.TextTransparency = Entry.Disabled and 0.65 or 0
            Entry.Button.Text = ZanjiTintDropdownOption(FormatZanjiDropdownValue(Entry.Value), Info.ZanjiColorKind)
            __ZanjiUICompat.StyleRowButton(Entry.Button)
            Entry.Button.TextStrokeColor3 = Color3.new(0, 0, 0)
            Entry.Button.TextStrokeTransparency =
                Info.ZanjiGardenStyle == true and tostring(Entry.Value) == "Rainbow"
                and 0.15 or 1
            -- Virtualized rows are recycled: release the old Rainbow binding
            -- before reusing a row for a different option.
            ZanjiGardenRainbowLabels[Entry.Button] = nil
            if Info.ZanjiGardenStyle == true
                and tostring(Entry.Value) == "Rainbow"
                and (Info.ZanjiColorKind == "Variant"
                    or Info.ZanjiColorKind == "FruitMutation") then
                ZanjiGardenBindRainbow(Entry.Button, function()
                    return FormatZanjiDropdownValue(Entry.Value)
                end)
            end
            UpdateTextTruncateForActualWidth(Entry.Button, 0)

            if rowStroke then
                if selected then
                    -- Selected state uses fill only. No outline, so item icons stay unobstructed.
                    rowStroke.Color = LayeredStyle.Border
                    rowStroke.Transparency = 1
                elseif hovered then
                    rowStroke.Color = LayeredStyle.DropdownHoverBorder
                    rowStroke.Transparency = 0.04
                else
                    rowStroke.Color = LayeredStyle.Border
                    rowStroke.Transparency = 0.12
                end
            end
        end

        local function RefreshButtons()
            for _, Entry in pairs(Buttons) do
                UpdateEntry(Entry)
            end
        end

        local function ClosePopup()
            if not MenuState.Active then
                return
            end

            MenuState.Active = false
            ClickBlocker.Visible = false
            Popup.Visible = false

            ClearDropdownList()

            if UserInputService:GetFocusedTextBox() == SearchInput then
                pcall(function()
                    SearchInput:ReleaseFocus()
                end)
            end

            Dropdown:UpdateColors()
        end

        local function BuildOrderedValues(Query: string, PrioritizeSelected: boolean)
            -- Garden seed/watering lists stay alphabetical even when entries
            -- are checked. Other dropdowns retain their selected-first order.
            if Info.ZanjiKeepAlphabetical == true
                or ZanjiGardenUsesItemSort(Info)
                or ZanjiGardenUsesMultiplierSort(Info) then
                PrioritizeSelected = false
            end
            local Selected = {}
            local Unselected = {}

            for _, Value in pairs(Dropdown.Values or {}) do
                if Query ~= "" and not tostring(Value):lower():find(Query, 1, true) then
                    continue
                end

                if PrioritizeSelected and IsSelected(Value) then
                    table.insert(Selected, Value)
                else
                    table.insert(Unselected, Value)
                end
            end

            if not ZanjiGardenSortMultiplierValues(Unselected, Info)
                and not ZanjiGardenSortItemValues(Unselected, Info)
                and Info.ZanjiKeepAlphabetical == true then
                table.sort(Unselected, function(a, b)
                    return tostring(a):lower() < tostring(b):lower()
                end)
            end
            if not PrioritizeSelected then
                return Unselected
            end

            for i = 1, #Unselected do
                table.insert(Selected, Unselected[i])
            end

            return Selected
        end

        local function ApplySelection(Value)
            local wasSelected = IsSelected(Value)
            local nextSelected = not wasSelected

            if Dropdown:GetActiveValues() == 1 and not nextSelected and not Info.AllowNull then
                return
            end

            if Info.Multi then
                Dropdown.Value[Value] = nextSelected and true or nil
            else
                Dropdown.Value = nextSelected and Value or nil
            end

            Dropdown:Display()
            RefreshButtons()
            RefreshDropdownHolderHeight()

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
            Library:UpdateDependencyBoxes()

            if not Info.Multi then
                ClosePopup()
            end
        end

        local function CreateDropdownButton(LayoutOrder)
            local Button = New("TextButton", {
                BackgroundColor3 = LayeredStyle.DropdownRow,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = LayoutOrder or 0,
                Size = UDim2.new(1, Library.IsMobile and -8 or -16, 0, CurrentRowHeight),
                Text = "",
                TextColor3 = LayeredStyle.MainText,
                RichText = true,
                TextSize = CurrentOptionTextSize,
                TextTruncate = Enum.TextTruncate.None,
                TextWrapped = false,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 123,
                Parent = List,
            })

            New("UICorner", {
                CornerRadius = UDim.new(0, math.max(1, Library.CornerRadius)),
                Parent = Button,
            })

            New("UIStroke", {
                Name = "ZanjiDropdownRowStroke",
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = LayeredStyle.Border,
                Thickness = 1,
                Transparency = 0.12,
                Parent = Button,
            })

            New("UIPadding", {
                PaddingLeft = UDim.new(0, Library.IsMobile and 8 or 12),
                PaddingRight = UDim.new(0, Library.IsMobile and 8 or 12),
                Parent = Button,
            })

            Button.MouseEnter:Connect(function()
                local Entry = Buttons[Button]
                if not Entry then
                    return
                end

                Entry.Hovered = true
                UpdateEntry(Entry)
            end)

            Button.MouseLeave:Connect(function()
                local Entry = Buttons[Button]
                if not Entry then
                    return
                end

                Entry.Hovered = false
                UpdateEntry(Entry)
            end)

            Button.MouseButton1Click:Connect(function()
                local Entry = Buttons[Button]
                if not Entry or Entry.Disabled or Dropdown.Disabled then
                    return
                end

                ApplySelection(Entry.Value)
            end)

            return Button
        end

        RenderVirtualRows = function(Force)
            if not MenuState.Active or not VirtualState.Active then
                return
            end

            local values = VirtualState.Values or {}
            local total = #values
            local rowHeight = math.max(CurrentRowHeight, 1)
            local rowStep = rowHeight + CurrentRowGap
            local rowCount = math.max(1, tonumber(VirtualState.RowCount) or 1)

            if total <= 0 then
                return
            end

            local firstIndex = math.floor((List.CanvasPosition.Y or 0) / rowStep) + 1
            firstIndex = math.clamp(firstIndex, 1, total)

            if not Force and firstIndex == VirtualState.LastFirstIndex then
                return
            end

            VirtualState.LastFirstIndex = firstIndex

            local lastIndex = math.min(
                total,
                firstIndex + rowCount - 1
            )

            -- Stable Fuse-style recycling:
            -- rows that still represent an index inside the wanted buffered
            -- range keep their exact button/entry. Only rows that actually
            -- leave the range become recyclable edge rows.
            local rowByIndex = {}
            local freeButtons = {}

            for row = 1, rowCount do
                local button = VirtualState.Rows[row]

                if not button then
                    button = CreateDropdownButton(row)
                    button.AnchorPoint = Vector2.zero
                    VirtualState.Rows[row] = button
                end

                local entry = Buttons[button]
                local currentIndex =
                    entry
                    and tonumber(entry.VirtualIndex)
                    or nil

                if currentIndex
                    and currentIndex >= firstIndex
                    and currentIndex <= lastIndex
                    and rowByIndex[currentIndex] == nil
                then
                    rowByIndex[currentIndex] = button
                else
                    table.insert(freeButtons, button)
                end
            end

            local freeCursor = 1

            for index = firstIndex, lastIndex do
                local button = rowByIndex[index]

                if button then
                    local entry = Buttons[button]

                    if entry then
                        if Force then
                            local value = values[index]
                            local disabled =
                                VirtualState.DisabledLookup[value] == true

                            entry.Value = value
                            entry.Disabled = disabled
                            entry.VirtualIndex = index
                            UpdateEntry(entry)
                        end

                        button.Visible = true
                        button.LayoutOrder = index
                        button.Position =
                            UDim2.fromOffset(
                                8,
                                8 + ((index - 1) * rowStep)
                            )
                        button.Size =
                            UDim2.new(
                                1,
                                -16,
                                0,
                                rowHeight
                            )
                        button.TextSize = CurrentOptionTextSize
                    end
                else
                    button = freeButtons[freeCursor]
                    freeCursor += 1

                    if button then
                        local value = values[index]
                        local entry =
                            Buttons[button]
                            or {
                                Button = button
                            }

                        -- This recycled row should be outside the visible
                        -- viewport thanks to the buffer. Update it completely
                        -- while hidden, then expose it at the new edge.
                        button.Visible = false

                        entry.Value = value
                        entry.Disabled =
                            VirtualState.DisabledLookup[value] == true
                        entry.Hovered = false
                        entry.VirtualIndex = index

                        Buttons[button] = entry

                        button.LayoutOrder = index
                        button.Position =
                            UDim2.fromOffset(
                                8,
                                8 + ((index - 1) * rowStep)
                            )
                        button.Size =
                            UDim2.new(
                                1,
                                -16,
                                0,
                                rowHeight
                            )
                        button.TextSize = CurrentOptionTextSize

                        UpdateEntry(entry)
                        button.Visible = true
                    end
                end
            end

            -- Keep unused pooled rows hidden; never destroy/recreate them
            -- while the user is scrolling.
            while freeCursor <= #freeButtons do
                local button = freeButtons[freeCursor]
                freeCursor += 1

                local entry = Buttons[button]
                if entry then
                    entry.Hovered = false
                    entry.VirtualIndex = nil
                end

                button.Visible = false
            end
        end

        function Dropdown:BuildDropdownList(PrioritizeSelected)
            if not MenuState.Active then
                ClearDropdownList()
                Dropdown:Display()
                return
            end

            local query = SearchInput.Visible and (SearchInput.Text or ""):lower() or ""
            local orderedValues = BuildOrderedValues(query, PrioritizeSelected == true)
            local disabledLookup = {}

            for _, Value in pairs(Dropdown.DisabledValues or {}) do
                disabledLookup[Value] = true
            end

            ClearDropdownList()

            if #orderedValues > VirtualDropdownThreshold then
                ListLayout.Parent = nil
                List.AutomaticCanvasSize = Enum.AutomaticSize.None

                VirtualState.Active = true
                VirtualState.Values = orderedValues
                VirtualState.DisabledLookup = disabledLookup
                local visibleRows = math.max(8, math.floor(tonumber(Info.MaxVisibleDropdownItems) or 8))
                VirtualState.RowCount = math.min(
                    #orderedValues,
                    visibleRows + (math.max(2, math.floor(VirtualDropdownBuffer)) * 2)
                )
                VirtualState.LastFirstIndex = -1

                ApplyPopupLayout()
                List.CanvasSize = UDim2.fromOffset(
                    0,
                    math.ceil(16 + (#orderedValues * CurrentRowHeight) + (math.max(0, #orderedValues - 1) * CurrentRowGap))
                )
                List.CanvasPosition = Vector2.zero
                RenderVirtualRows(true)
                Dropdown:Display()
                return
            end

            ListLayout.Parent = List
            List.AutomaticCanvasSize = Enum.AutomaticSize.Y

            for i = 1, #orderedValues do
                local Value = orderedValues[i]
                local IsDisabled = disabledLookup[Value] == true
                local Button = CreateDropdownButton(i)
                local Entry = {
                    Button = Button,
                    Value = Value,
                    Disabled = IsDisabled,
                    Hovered = false,
                }

                Buttons[Button] = Entry
                UpdateEntry(Entry)
            end

            List.CanvasPosition = Vector2.zero
            ApplyPopupLayout()
            Dropdown:Display()
        end

        function Dropdown:BuildDropdownListNew()
            Dropdown:BuildDropdownList(true)
        end

        function Dropdown:RecalculateListSize(_)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            Display.TextTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or (MenuState.Active and 0 or 0.28)
            ArrowImage.Rotation = MenuState.Active and 180 or 0
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""

            if Info.Multi then
                local SelectedCount = 0
                local TotalCount = 0
                local SingleSelectedValue = nil

                for _, Value in pairs(Dropdown.Values) do
                    TotalCount += 1

                    if Dropdown.Value[Value] then
                        SelectedCount += 1
                        SingleSelectedValue = Value
                    end
                end

                if SelectedCount == 1 then
                    Str = FormatZanjiDropdownValue(SingleSelectedValue)
                elseif SelectedCount > 1 and TotalCount > 0 and SelectedCount >= TotalCount then
                    Str = "All"
                elseif SelectedCount > 1 then
                    Str = tostring(SelectedCount) .. " selected"
                end
            else
                Str = Dropdown.Value and FormatZanjiDropdownValue(Dropdown.Value) or ""
            end

            if Info.AllowNull == true and Info.Multi ~= true
                and ZanjiIsEmptyDropdownValue(Str) then
                Str = ""
            end

            if Info.ZanjiGardenStyle == true then
                if Str == "All" then
                    Str = "<b>All</b>"
                elseif tostring(Str):match("^%d+ selected$") then
                    Str = "<b>" .. tostring(Str) .. "</b>"
                end
            end
            Display.Text = ZanjiTintDropdownOption(Str == "" and "---" or Str, Info.ZanjiColorKind)
            __ZanjiUICompat.StyleRowButton(Display)
            Display.TextStrokeColor3 = Color3.new(0, 0, 0)
            Display.TextStrokeTransparency =
                (Info.ZanjiGardenStyle == true and tostring(Str):find("Rainbow", 1, true)
                    and (Info.ZanjiColorKind == "Variant"
                        or Info.ZanjiColorKind == "FruitMutation")) and 0.15 or 1
            if Info.ZanjiGardenStyle == true
                and (Info.ZanjiColorKind == "Variant"
                    or Info.ZanjiColorKind == "FruitMutation") then
                local selectedRainbow = (Info.Multi == true and Dropdown.Value["Rainbow"] == true
                    and (function()
                        local n = 0
                        for _ in pairs(Dropdown.Value) do n += 1 end
                        return n == 1
                    end)())
                    or (Info.Multi ~= true and Dropdown.Value == "Rainbow")
                if selectedRainbow then
                    ZanjiGardenBindRainbow(Display, function()
                        return FormatZanjiDropdownValue("Rainbow")
                    end)
                else
                    ZanjiGardenRainbowLabels[Display] = nil
                end
            end
            UpdateTextTruncateForActualWidth(Display, 0, true)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:SetRefreshFunc(Func, ShowInventoryRefresh)
            Dropdown.RefreshFunc = type(Func) == "function" and Func or nil
            if ShowInventoryRefresh ~= nil then
                Dropdown.InventoryRefresh = ShowInventoryRefresh == true
            end
            RefreshButton.Visible = Dropdown.InventoryRefresh
                and type(Dropdown.RefreshFunc) == "function"
            BulkActions.Visible = (Info.Multi == true and Info.ShowBulkActions ~= false)
                or RefreshButton.Visible
            ApplyPopupLayout()
        end

        function Dropdown:RefreshValues()
            if Dropdown.Disabled or type(Dropdown.RefreshFunc) ~= "function" then
                return false
            end

            local ok, result = pcall(Dropdown.RefreshFunc, Dropdown)
            if not ok then
                warn("[Dropdown Refresh] " .. tostring(result))
                return false
            end

            if type(result) == "table" then
                Dropdown:SetValues(result)
            else
                Dropdown:BuildDropdownList(MenuState.Active)
            end

            ApplyPopupLayout()
            return true
        end

        function Dropdown:RunChanged()
            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        function Dropdown:GetActiveValues()
            if Info.Multi then
                local Table = {}
                for Value, _ in pairs(Dropdown.Value) do
                    table.insert(Table, Value)
                end
                return Table
            end
            return Dropdown.Value and 1 or 0
        end

        function Dropdown:SetValue(Value, suppressCallback)
            if Info.AllowNull == true and Info.Multi ~= true
                and ZanjiIsEmptyDropdownValue(Value) then
                Value = nil
            end

            if Info.Multi then
                local Table = {}

                for Val, Active in pairs(Value or {}) do
                    if Active and table.find(Dropdown.Values, Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if table.find(Dropdown.Values, Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            RefreshButtons()

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
                if not suppressCallback then
                    Dropdown:RunChanged()
                end
            end
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values
            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) == "table" then
                for _, val in pairs(Values) do
                    table.insert(Dropdown.Values, val)
                end
            elseif typeof(Values) == "string" then
                table.insert(Dropdown.Values, Values)
            else
                return
            end

            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in pairs(DisabledValues) do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList(MenuState.Active)
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            ClosePopup()
            Display.Active = not Dropdown.Disabled

            if InlineInput then
                InlineInput:SetDisabled(
                    Dropdown.Disabled
                )
            end

            Dropdown:UpdateColors()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible
            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
            Label.TextYAlignment = Enum.TextYAlignment.Center
            Title.Text = Text or "Select"

            RefreshDropdownHolderHeight()
        end

        -- function MenuState:Open_old()
        --     if MenuState.Active or Dropdown.Disabled then
        --         return
        --     end

        --     MenuState.Active = true
        --     ClickBlocker.Visible = true
        --     Popup.Visible = true
        --     Title.Text = Dropdown.Text or "Select"
        --     UpdateCloseButtonStyle()

        --     if SearchInput.Visible then
        --         SearchInput.Text = ""
        --     end

        --     Dropdown:BuildDropdownList(true)
        --     Dropdown:UpdateColors()
        -- end

        function MenuState:Open()
            -- V11.21: opening is passive; never refresh/rebuild data from RefreshFunc here.
            if MenuState.Active or Dropdown.Disabled then
                return
            end

            if SearchInput.Visible and SearchInput.Text ~= "" then
                SearchInput.Text = ""
            end

            MenuState.Active = true
            ClickBlocker.Visible = true
            Popup.Visible = true
            Title.Text = Dropdown.Text or "Select"
            UpdateCloseButtonStyle()

            Dropdown:BuildDropdownList(true)
            Dropdown:UpdateColors()
        end

        function MenuState:Close()
            ClosePopup()
        end

        function MenuState:Toggle()
            if MenuState.Active then
                ClosePopup()
            else
                MenuState:Open()
            end
        end

        Display.MouseButton1Click:Connect(function()
            if Dropdown.Disabled then
                return
            end
            MenuState:Toggle()
        end)

        CloseButton.Activated:Connect(ClosePopup)
        ClickBlocker.Activated:Connect(ClosePopup)

        SelectAllButton.MouseButton1Click:Connect(function()
            if not Info.Multi or Dropdown.Disabled then
                return
            end

            local Selected = {}
            local DisabledLookup = {}

            for _, DisabledValue in pairs(Dropdown.DisabledValues or {}) do
                DisabledLookup[DisabledValue] = true
            end

            for _, Value in pairs(Dropdown.Values or {}) do
                if not DisabledLookup[Value] then
                    Selected[Value] = true
                end
            end

            Dropdown:SetValue(Selected)
        end)

        ClearButton.MouseButton1Click:Connect(function()
            if Dropdown.Disabled then
                return
            end

            if Info.Multi then
                Dropdown:SetValue({})
            elseif Info.AllowNull == true then
                Dropdown:SetValue(nil)
            end
        end)

        RefreshButton.MouseButton1Click:Connect(function()
            Dropdown:RefreshValues()
        end)

        Library:GiveSignal(List:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if VirtualState.Active and RenderVirtualRows then
                RenderVirtualRows(false)
            end
        end))

        if SearchInput.Visible then
            SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
                RefreshSearchTypingVisual()
                Dropdown:BuildDropdownList(true)
            end)
        end

        if Library.ScreenGui then
            Library:GiveSignal(Library.ScreenGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                ApplyPopupLayout()
            end))
        end

        pcall(function()
            Library:MakeDraggable(Popup, Header, false, true)
        end)


        if Info.Multi and type(Info.Default) == "table" then
            Info.Default = __ZanjiUICompat.DefaultList(Info.Default)
        end
        local Defaults = {}
        if typeof(Info.Default) == "string" then
            local Index = table.find(Dropdown.Values, Info.Default)
            if Index then
                table.insert(Defaults, Index)
            end
        elseif typeof(Info.Default) == "table" then
            for _, Value in next, Info.Default do
                local Index = table.find(Dropdown.Values, Value)
                if Index then
                    table.insert(Defaults, Index)
                end
            end
        elseif Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end

        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index]
                end

                if not Info.Multi then
                    break
                end
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, Display)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        UpdateCloseButtonStyle()
        Dropdown.Menu = MenuState
        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList(false)
        ApplyPopupLayout()
        Groupbox:Resize()

        RefreshDropdownHolderHeight()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)

        __ZanjiUICompat.InstallDropdown(Dropdown)
        Options[Idx] = Dropdown
        return Dropdown
    end





    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = true
                LastMousePos = input.Position
            elseif input.UserInputType == Enum.UserInputType.Touch and not Pinching then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                Dragging = false
            elseif input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                local Position = (Viewport.Object :: PVInstance):GetPivot().Position
                local Camera = Viewport.Camera

                local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.01)
                Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

                local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.01)
                local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

                if PitchedCFrame.UpVector.Y > 0.1 then
                    Camera.CFrame = PitchedCFrame
                end
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                local ZoomAmount = input.Position.Z * 2
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * ZoomAmount
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, scale, velocity, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * delta
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            Groupbox:Resize()
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            BackgroundTransparency = Image.BackgroundTransparency,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ImageProperties = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = Image.Image,
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ImageRectOffset = Image.RectOffset,
            ImageRectSize = Image.RectSize,
            ScaleType = Image.ScaleType,
            Parent = Box,
        }

        local Icon = Library:GetCustomIcon(ImageProperties.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        ImageProperties.Image = Icon.Url
        ImageProperties.ImageRectOffset = Icon.ImageRectOffset
        ImageProperties.ImageRectSize = Icon.ImageRectSize

        local ImageLabel = New("ImageLabel", ImageProperties)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            NewImage = Icon.Url
            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            ImageLabel.Image = NewImage
            Image.Image = NewImage
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        Groupbox:Resize()

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            Groupbox:Resize()
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox(Params)
        if self.Destroyed then return nil end

        Params = typeof(Params) == "table" and Params or {}
        local Boxed = Params.Boxed == true
        local AnchorElement = typeof(Params.AnchorElement) == "table" and Params.AnchorElement or nil
        local Anchored = AnchorElement ~= nil and typeof(AnchorElement.Holder) == "Instance"
        local HideWhenInactive = Anchored and Params.HideWhenInactive == true
        local FullWidthChildren = Anchored and Params.FullWidthChildren == true
        -- FlatWrapper keeps the anchor row and child cards visually separate.
        -- The wrapper still handles expansion/layout, but draws no extra outer
        -- background or border around the whole expanded group.
        local FlatWrapper = Anchored and Params.FlatWrapper == true
        local AnchoredSpacing = math.max(0, tonumber(Params.Spacing) or 8)
        local AnchoredBottomPadding = math.max(0, tonumber(Params.BottomPadding) or 10)

        local Groupbox = self
        local Container = Groupbox.Container
        -- Nested dependency boxes must respect the visibility/expanded state of
        -- their parent. Without this gate a global UpdateDependencyBoxes() can
        -- re-show a child even while its parent card is collapsed.
        local ParentDependencyBox =
            type(Groupbox) == "table"
            and type(Groupbox.Dependencies) == "table"
            and Groupbox
            or nil

        local DepboxContainer
        local DepboxList
        local DepboxStroke
        local DepboxPadding
        local AnchorStroke

        do
            local ContainerProps = {
                BackgroundTransparency = (Boxed and not Anchored) and 0 or 1,
                BorderSizePixel = 0,
                ClipsDescendants = Anchored,
                Size = UDim2.fromScale(1, 1),
                Visible = Anchored and not HideWhenInactive,
                Parent = Container,
            }

            if Anchored and not FlatWrapper then
                -- Expanded dependencies normally look like one continuous card.
                ContainerProps.BackgroundColor3 = LayeredStyle.ControlRow
            elseif Boxed and not Anchored then
                ContainerProps.BackgroundColor3 = LayeredStyle.InnerBox
            end

            DepboxContainer = New("Frame", ContainerProps)

            if (Anchored and not FlatWrapper) or (Boxed and not Anchored) then
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = DepboxContainer,
                    })
                )
                DepboxStroke = New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = LayeredStyle.Border,
                    Thickness = 1,
                    Enabled = not Anchored,
                    Parent = DepboxContainer,
                })
            end

            if Boxed and not Anchored then
                DepboxPadding = New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = DepboxContainer,
                })
            end

            DepboxList = New("UIListLayout", {
                HorizontalAlignment = Anchored and Enum.HorizontalAlignment.Center or Enum.HorizontalAlignment.Left,
                Padding = UDim.new(0, Anchored and 0 or 8),
                Parent = DepboxContainer,
            })

            if Anchored then
                AnchorStroke = AnchorElement.Holder:FindFirstChildOfClass("UIStroke")
                -- Wrapper takes the exact slot where the parent used to live.
                -- The original parent row stays intact inside it, so its text,
                -- switch/arrow and interaction never move when children appear.
                AnchorElement.Holder.Parent = DepboxContainer
            end
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = Anchored and not HideWhenInactive,
            Active = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,
            AnchorElement = AnchorElement,

            Elements = {},
            DependencyBoxes = {}
        }

        local function SizeAnchoredChildren()
            if not Anchored then return end

            local anchorHolder = AnchorElement and AnchorElement.Holder
            if anchorHolder then
                local y = anchorHolder.Size.Y
                anchorHolder.Size = UDim2.new(1, 0, y.Scale, y.Offset)
            end

            local childOffset = FullWidthChildren and 0 or -20
            for _, Element in Depbox.Elements do
                -- Only size direct children of this dependency box. When an
                -- element becomes the AnchorElement of a nested dependency box,
                -- AddDependencyBox reparents its Holder into that nested box.
                -- Resizing it here as well would incorrectly inset the nested
                -- anchor row twice (for example Override Weight).
                if Element
                and Element.Holder
                and Element.Holder.Parent == DepboxContainer then
                    local y = Element.Holder.Size.Y
                    Element.Holder.Size = UDim2.new(1, childOffset, y.Scale, y.Offset)
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox
                and SubDepbox.Holder
                and SubDepbox.Holder.Parent == DepboxContainer then
                    local y = SubDepbox.Holder.Size.Y
                    SubDepbox.Holder.Size = UDim2.new(1, childOffset, y.Scale, y.Offset)
                end
            end
        end

        local function SetAnchoredExpanded(Expanded)
            Expanded = Expanded == true
            Depbox.Active = Expanded

            if HideWhenInactive and not Expanded then
                Depbox.Visible = false
                DepboxContainer.Visible = false
                if AnchorElement and AnchorElement.Holder then
                    AnchorElement.Holder.Visible = false
                end
                for _, Element in Depbox.Elements do
                    if Element and Element.Holder then
                        Element.Holder.Visible = false
                    end
                end
                for _, SubDepbox in Depbox.DependencyBoxes do
                    if SubDepbox and SubDepbox.Holder then
                        SubDepbox.Holder.Visible = false
                    end
                end
                return
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true

            DepboxContainer.BackgroundTransparency = FlatWrapper and 1 or (Expanded and 0 or 1)
            -- Normal anchored groups use one continuous wrapper border. A flat
            -- wrapper leaves the parent row's own border visible and draws no
            -- additional outline around the expanded children.
            if DepboxStroke then
                DepboxStroke.Enabled = not FlatWrapper
            end
            if AnchorStroke then
                AnchorStroke.Enabled = FlatWrapper
            end

            DepboxList.Padding = UDim.new(0, Expanded and AnchoredSpacing or 0)

            -- Only child controls collapse. The original parent control always
            -- remains visible at the top of the same expandable box.
            if AnchorElement and AnchorElement.Holder then
                AnchorElement.Holder.Visible = AnchorElement.Visible ~= false
            end

            for _, Element in Depbox.Elements do
                if Element and Element.Holder then
                    Element.Holder.Visible = Expanded and Element.Visible ~= false
                end
            end
            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox and SubDepbox.Holder then
                    if Expanded and type(SubDepbox.Update) == "function" then
                        SubDepbox:Update(true)
                    else
                        SubDepbox.Holder.Visible = false
                    end
                end
            end

            SizeAnchoredChildren()
        end

        function Depbox:Resize()
            if Anchored then
                if HideWhenInactive and not Depbox.Visible then
                    DepboxContainer.Size = UDim2.new(1, 0, 0, 0)
                    Groupbox:Resize()
                    return
                end
                SizeAnchoredChildren()
                local bottomPadding = Depbox.Active and AnchoredBottomPadding or 0
                DepboxContainer.Size = UDim2.new(
                    1,
                    0,
                    0,
                    (DepboxList.AbsoluteContentSize.Y / Library.DPIScale) + bottomPadding
                )
            else
                local ExtraHeight = Boxed and 14 or 0
                DepboxContainer.Size = UDim2.new(
                    1,
                    0,
                    0,
                    (DepboxList.AbsoluteContentSize.Y / Library.DPIScale) + ExtraHeight
                )
            end
            Groupbox:Resize()
        end

        function Depbox:Update(CancelSearch)
            if ParentDependencyBox then
                local parentHidden = ParentDependencyBox.Visible ~= true
                local parentCollapsed =
                    ParentDependencyBox.AnchorElement ~= nil
                    and ParentDependencyBox.Active ~= true

                if parentHidden or parentCollapsed then
                    Depbox.Visible = false
                    DepboxContainer.Visible = false
                    Depbox.Active = false

                    if AnchorElement and AnchorElement.Holder then
                        AnchorElement.Holder.Visible = false
                    end
                    for _, Element in Depbox.Elements do
                        if Element and Element.Holder then
                            Element.Holder.Visible = false
                        end
                    end
                    for _, SubDepbox in Depbox.DependencyBoxes do
                        if SubDepbox and SubDepbox.Holder then
                            SubDepbox.Holder.Visible = false
                        end
                    end
                    return
                end
            end

            local Matches = true
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    Matches = false
                    break
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            Matches = false
                            break
                        end
                    else
                        if Element.Value ~= Value then
                            Matches = false
                            break
                        end
                    end
                end
            end

            if Anchored then
                SetAnchoredExpanded(Matches)
                task.defer(function()
                    if not Depbox.Destroyed then
                        Depbox:Resize()
                    end
                end)
                if Library.Searching and not CancelSearch then
                    Library:UpdateSearch(Library.SearchText)
                end
                return
            end

            if not Matches then
                DepboxContainer.Visible = false
                Depbox.Visible = false
                return
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            for _, Element in ipairs(Depbox.Elements) do
                if Element.Holder then Element.Holder.Visible = Element.Visible ~= false end
            end
            for _, Child in ipairs(Depbox.DependencyBoxes) do
                if type(Child.Update) == "function" then Child:Update(true) end
            end
            if not Library.Searching then
                task.defer(function()
                    Depbox:Resize()
                end)
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end
            Depbox:Resize()
        end)

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            Depbox:Resize()
        end)

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if Anchored and AnchorElement and AnchorElement.Holder and AnchorElement.Holder.Parent == DepboxContainer then
                AnchorElement.Holder.Parent = Groupbox.Container
                if AnchorStroke then
                    AnchorStroke.Enabled = true
                end
            end

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        if Anchored then
            task.defer(function()
                if not Depbox.Destroyed then
                    Depbox:Update()
                end
            end)
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft = Library.NotifySide:lower() == "left"
    local XScale = IsLeft and 0 or 1
    local RunningY = 0

    -- Keep the newest notification at the upper corner and stack older
    -- notifications downward. This is consistent on desktop and mobile.
    for Index = #NotifyOrder, 1, -1 do
        local FakeBackground = NotifyOrder[Index]
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        FakeBackground.AnchorPoint = Vector2.new(XScale, 0)
        local Target = UDim2.new(XScale, 0, 0, RunningY)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y + 8
    end
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    local IsLeft = Side:lower() == "left"
    if IsLeft then
        NotificationArea.AnchorPoint = Vector2.new(0, 0)
        NotificationArea.Position = UDim2.fromOffset(6, 6)
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 0)
        NotificationArea.Position = UDim2.new(1, -6, 0, 6)
    end

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = if IsLeft then Vector2.new(0, 0) else Vector2.new(1, 0)
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    local function CompactNotifyText(value, limit)
        local text = Library:CompactText(value, limit)
        return text ~= "" and text or nil
    end

    if typeof(Info) == "table" then
        Data.Title = CompactNotifyText(Info.Title, 44)
        Data.TitleColor = Info.TitleColor

        Data.Description = CompactNotifyText(Info.Description, 82)
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 3.0
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist
        Data.Indeterminate = Info.Indeterminate == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = CompactNotifyText(Info, 82)
        Data.Time = select(2, ...) or 3.0
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    if Data.Title and Data.Description and Data.Title:lower() == Data.Description:lower() then
        Data.Description = nil
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local FakeBackground = New("Frame", {
        AnchorPoint = Library.NotifySide:lower() == "left" and Vector2.new(0, 0) or Vector2.new(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    New("UIListLayout", {
        Padding = UDim.new(0, 2),
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 7),
        Parent = Holder,
    })
    Library:AddOutline(Holder)

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(1, 0),
        Parent = Holder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(24, 24),
                Image = ParsedIcon.Url,
                ImageColor3 = Data.IconColor or "AccentColor",
                ImageRectOffset = ParsedIcon.ImageRectOffset,
                ImageRectSize = ParsedIcon.ImageRectSize,
                Parent = ContentContainer,
            })
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromScale(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 2),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                Image = ParsedIcon.Url,
                ImageColor3 = Data.IconColor or "AccentColor",
                ImageRectOffset = ParsedIcon.ImageRectOffset,
                ImageRectSize = ParsedIcon.ImageRectSize,
                Parent = TitleContainer,
            })
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (Data.Icon and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or "FontColor",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            LineHeight = 1.05,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0

        if Title then
            local X, Y =
                Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y =
                Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth, 0)

        if Library.Notifications[FakeBackground] then
            Library:UpdateNotificationPositions()
        end
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = CompactNotifyText(Text, 44) or ""
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = CompactNotifyText(Text, 82) or ""
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    local IndeterminateTween
    function Data:Destroy()
        if Data.Destroyed then return end
        Data.Destroyed = true
        if IndeterminateTween then
            IndeterminateTween:Cancel()
            IndeterminateTween = nil
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    Data:Resize()

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = Data.Indeterminate == true or (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = Holder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        ClipsDescendants = Data.Indeterminate == true,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })

    if Data.Indeterminate then
        -- Native Loading: animate the SAME accent bar as normal notifications.
        -- TweenService repeats in the engine; no per-frame Lua loops.
        TimerFill.Size = UDim2.fromScale(0.30, 1)
        TimerFill.Position = UDim2.fromScale(-0.30, 0)
        IndeterminateTween = TweenService:Create(
            TimerFill,
            TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
            { Position = UDim2.fromScale(1, 0) }
        )
        IndeterminateTween:Play()
    elseif typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Library:UpdateNotificationPositions()

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        if not Data.Destroyed then
            Data:Destroy()
        end
    end)

    return Data
end

function Library:BeginZanjiStartup(area)
    if self.ZanjiStartupGate then return end
    self.ZanjiStartupGate = true
    self.ZanjiStartupTitle = "ZANJIHUB - " .. area
    local toggleGui = self.ZanjiToggleGui
    if toggleGui and toggleGui.Parent then toggleGui.Enabled = false end
    local env = type(getgenv) == "function" and getgenv() or _G
    local runtime = env.ZANJIHUB69_LOADER_RUNTIME or _G.ZANJIHUB69_LOADER_RUNTIME
    if type(runtime) == "table" and runtime.Loading == true and runtime.JobId == tostring(game.JobId)
        and runtime.InitializingTitle == self.ZanjiStartupTitle then
        self.ZanjiStartupUntil = runtime.InitializingUntil
        return
    end
    local ok, notice = pcall(self.Notify, self, {
        Title = self.ZanjiStartupTitle,
        Description = "Initializing script, please wait...",
        Time = 3,
    })
    if ok then self.ZanjiStartupNotice = notice end
end

function Library:FinishZanjiStartup(openWindow, success)
    if self.ZanjiStartupGate ~= true then return end
    self.ZanjiStartupNotice = nil
    if success then
        local title = self.ZanjiStartupTitle
        local function notifyReady()
            if self.Unloaded then return end
            pcall(self.Notify, self, {Title = title, Description = "Script loaded successfully. Ready to use.", Time = 4})
        end
        local delay = (self.ZanjiStartupUntil or 0) - os.clock()
        if delay > 0 then task.delay(delay, notifyReady) else notifyReady() end
    end
    self.ZanjiStartupTitle = nil
    self.ZanjiStartupUntil = nil
    self.ZanjiStartupGate = nil
    local toggleGui = self.ZanjiToggleGui
    if toggleGui and toggleGui.Parent then toggleGui.Enabled = true end
    if type(self.Toggle) == "function" and self.Toggled ~= openWindow then
        self:Toggle(openWindow)
    end
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)

    -- Automatically use the clean CloverHub-style header for ZANJIHUB.
    -- This also overrides an older main script's fixed 270px search width.
    -- Other window titles retain their original header unless opted in.
    local IsZanjiHubWindow = tostring(WindowInfo.Title or "")
        :gsub("%s+", ""):upper() == "ZANJIHUB"
    if IsZanjiHubWindow then
        WindowInfo.HideTabHeader = true
        WindowInfo.SearchIconOnLeft = true
        WindowInfo.CenterSearchText = true
    end
    if WindowInfo.HideTabHeader then
        WindowInfo.SearchbarSize = UDim2.fromScale(1, 1)
    end

    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    -- Small, consistent rounded corners without fully pill-shaped boxes.
    WindowInfo.CornerRadius = math.clamp(WindowInfo.CornerRadius, 0, 5)

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64, WindowInfo.MinSidebarWidth)
    WindowInfo.SidebarCompactWidth = math.max(48, WindowInfo.SidebarCompactWidth)
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(48, WindowInfo.CompactWidthActivation)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.max(0, WindowInfo.TabTransitionTime or 0.22),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or 26)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local BottomBackground
    local FooterLabel
    local FooterDiscordButton
    local TopBar
    local UpdateBrandLayout

    local InitialLeftWidth = math.ceil(WindowInfo.Size.X.Offset * 0.3)
    local IsCompact = WindowInfo.SidebarCompacted
    local LastExpandedWidth = InitialLeftWidth

    -- ZANJI: content-aware sidebar sizing.
    -- Tracks the widest tab label instead of leaving the sidebar at 30%
    -- of the entire window width.
    local AutoSidebarLongestTextWidth = 0
    local AutoSidebarHorizontalAllowance = 62
    local AutoSidebarMinWidth = math.max(
        150,
        tonumber(WindowInfo.MinSidebarWidth) or 128
    )

    -- Track the widest normal groupbox title in this window. A groupbox occupies
    -- half of the content area (TabLeft / TabRight), so simply using a 256px
    -- minimum window width can squeeze a 14px title into one character per row.
    -- We preserve the library's ordinary wrap behavior for long descriptions.
    local MinimumSingleLineGroupboxWidth = 0

    -- V11.37: keep the title width limit correct on the very first paint, not
    -- just inside the window resize mouse handler. A 50/50 layout remains the
    -- default; a one-sided tab may borrow unused width from the empty side.
    local GetMinWidthForSingleLineTitles
    local function EnsureSingleLineWindowWidth()
        if not MainFrame or not MainFrame.Parent then return end
        if WindowInfo.PreserveSingleLineGroupboxTitles == false then return end
        local needed = GetMinWidthForSingleLineTitles()
        local width = MainFrame.Size.X.Offset
        if needed > width then
            MainFrame.Size = UDim2.new(MainFrame.Size.X.Scale, needed,
                MainFrame.Size.Y.Scale, MainFrame.Size.Y.Offset)
            if WindowInfo.Center then
                MainFrame.Position = UDim2.new(0.5, -needed / 2,
                    MainFrame.Position.Y.Scale, MainFrame.Position.Y.Offset)
            end
        end
    end

    local function RegisterSingleLineGroupboxTitle(name, withIcon)
        if WindowInfo.PreserveSingleLineGroupboxTitles == false then return end
        local title = tostring(name or "")
        if title == "" then return end
        local font = Library.Scheme.Font
        local textWidth = select(1, Library:GetTextBounds(
            title, font, Library.IsMobile and 13 or 14, 2000
        ))
        -- Header: 9px side insets, 22px icon rail, 38px arrow rail,
        -- 6px text insets on both sides and a little tolerance for rendering.
        -- Text measurement can underreport Enum.Font.Code's actual rendered
        -- width in some Roblox/executor combinations. Reserve extra space for
        -- the icon, arrow, inset paddings and the final glyph.
        local estimatedWidth = #title * (Library.IsMobile and 8 or 9)
        local groupboxWidth = math.ceil(math.max(tonumber(textWidth) or 0, estimatedWidth))
            + (withIcon and 22 or 0) + 38 + 18 + 12 + 16
        MinimumSingleLineGroupboxWidth = math.max(MinimumSingleLineGroupboxWidth, groupboxWidth)
        return groupboxWidth
    end

    GetMinWidthForSingleLineTitles = function()
        local baseWidth = Library.MinSize.X
        if WindowInfo.PreserveSingleLineGroupboxTitles == false
            or MinimumSingleLineGroupboxWidth <= 0 then
            return baseWidth
        end
        local sidebarWidth = Tabs and Tabs.Size.X.Offset or InitialLeftWidth
        -- Tabs with both columns in use need half-width headers. A tab with
        -- only one populated column can borrow empty space, so don't force an
        -- unnecessarily wide minimum just to preserve the original split.
        local requiredContent = 0
        for _, tab in Library.Tabs do
            if type(tab) == "table" and tab.SingleLineHeaderWidths then
                local required = math.max(
                    tab.SingleLineHeaderWidths[1] or 0,
                    tab.SingleLineHeaderWidths[2] or 0)
                if required > 0 then
                    local sides = tab.SideContentCount or { 0, 0 }
                    local bothPopulated = sides[1] > 0 and sides[2] > 0
                    local content = if bothPopulated
                        then 2 * (required + 12)
                        else math.ceil((required + 14) / 0.95) + 8
                    requiredContent = math.max(requiredContent, content)
                end
            end
        end
        -- Fallback for a window still constructing its first tab.
        if requiredContent == 0 then
            requiredContent = 2 * (MinimumSingleLineGroupboxWidth + 9)
        end
        local needed = sidebarWidth + 1 + 12 + requiredContent
        local camera = workspace.CurrentCamera
        local available = camera and math.max(160, camera.ViewportSize.X - 64) or MaxX
        return math.max(baseWidth, math.min(math.ceil(needed), available))
    end

    do
        Library.KeybindFrame, Library.KeybindContainer = Library:AddDraggableMenu("Keybinds")
        Library.KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        Library.KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        Library.KeybindFrame.Visible = false

        MainFrame = New("TextButton", {
            BackgroundColor3 = LayeredStyle.MainBackground,
            Name = "Main",
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)
        Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 48),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = LayeredStyle.Separator,
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            Parent = MainFrame,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        BackgroundImage = New("ImageLabel", {
            Image = BackgroundIcon and BackgroundIcon.Url or "",
            ImageRectOffset = BackgroundIcon and BackgroundIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = BackgroundIcon and BackgroundIcon.ImageRectSize or Vector2.zero,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = 999,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = BackgroundIcon ~= nil,
            Parent = MainFrame,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundColor3 = LayeredStyle.TopBar,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = TopBar,
        })
        Library:MakeCover(TopBar, "Bottom")
        Library:MakeDraggable(MainFrame, TopBar, false, true)

        --// Title \--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })

        -- ZANJI brand header: restore the original logo + title layout.
        -- The Garden runtime applies the final gradient styling to the title.
        local BrandGap = 4
        local BrandTextSize = 21

        if WindowInfo.Icon then
            local Icon = Library:GetCustomIcon(WindowInfo.Icon)
            WindowIcon = New("ImageLabel", {
                BackgroundTransparency = 1,
                Image = Icon and Icon.Url or "",
                ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
                ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = WindowInfo.IconSize,
                ScaleType = Enum.ScaleType.Fit,
                Parent = TitleHolder,
            })
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextColor3 = "AccentColor",
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        local IsZanjiBrandTitle =
            tostring(WindowInfo.Title or "")
                :gsub("%s+", "")
                :upper()
            == "ZANJIHUB"

        local BrandTitleText =
            IsZanjiBrandTitle
            and (
                '<b><font color="#FAFBFD">ZANJI</font>'
                .. '<font color="#9781FF">HUB</font></b>'
            )
            or tostring(WindowInfo.Title or "")

        local X =
            Library:GetTextBounds(
                BrandTitleText,
                Library.Scheme.Font,
                BrandTextSize,
                2000
            )

        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, X, 1, 0),
            RichText = true,
            Text = BrandTitleText,
            TextColor3 = Color3.fromRGB(250, 251, 253),
            TextSize = BrandTextSize,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TitleHolder,
        })

        -- Exact brand colors: ZANJI = white, HUB = the same AccentColor used
        -- by icons (#9781FF). No UIGradient is attached because it would tint
        -- the per-word RichText colors.
        WindowTitle.FontFace =
            IsZanjiBrandTitle
            and Font.fromEnum(Enum.Font.GothamBold)
            or Library.Scheme.Font

        Library.Registry[WindowTitle] = nil

        UpdateBrandLayout = function()
            if not TitleHolder or not WindowTitle or not WindowIcon then return end

            local titleWidth = select(1, Library:GetTextBounds(WindowTitle.Text, WindowTitle.FontFace or Library.Scheme.Font, BrandTextSize, 2000))
            titleWidth = math.max(1, math.ceil(tonumber(titleWidth) or X or 1))
            WindowTitle.Size = UDim2.new(0, titleWidth, 1, 0)

            if IsCompact == true then
                WindowTitle.Visible = false
                WindowIcon.Visible = true
                WindowIcon.AnchorPoint = Vector2.new(0.5, 0.5)
                WindowIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
                return
            end

            WindowTitle.Visible = true
            WindowIcon.Visible = WindowInfo.Icon ~= nil

            local iconWidth = WindowInfo.Icon and math.max(1, WindowInfo.IconSize.X.Offset) or 0
            local gap = iconWidth > 0 and BrandGap or 0
            local totalWidth = iconWidth + gap + titleWidth
            local leftOffset = -math.floor(totalWidth / 2)

            if WindowInfo.Icon then
                WindowIcon.AnchorPoint = Vector2.new(0, 0.5)
                WindowIcon.Position = UDim2.new(0.5, leftOffset, 0.5, 0)
            end

            WindowTitle.AnchorPoint = Vector2.new(0, 0.5)
            WindowTitle.Position = UDim2.new(0.5, leftOffset + iconWidth + gap, 0.5, 0)
            WindowTitle.TextXAlignment = Enum.TextXAlignment.Left
        end

        UpdateBrandLayout()

        --// Top Right Bar \--
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - 1, 1, -16),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Library.IsMobile and 13 or 15),
            AutomaticSize = Enum.AutomaticSize.None,
            Text = "",
            TextWrapped = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextSize = Library.IsMobile and 11 or 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = LayeredStyle.InputBox,
            PlaceholderText = "Search",
            PlaceholderColor3 = LayeredStyle.SecondaryText,
            Size = WindowInfo.SearchbarSize,
            TextScaled = false,
            TextSize = Library.IsMobile and 12 or 13,
            TextColor3 = LayeredStyle.MainText,
            TextXAlignment = WindowInfo.CenterSearchText
                and Enum.TextXAlignment.Center
                or Enum.TextXAlignment.Left,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            -- Symmetric input padding keeps "Search" horizontally centered
            -- while reserving room for the left-side magnifying glass.
            PaddingLeft = UDim.new(0, WindowInfo.SearchIconOnLeft and 32 or 11),
            PaddingRight = UDim.new(0, WindowInfo.SearchIconOnLeft and 32 or 30),
            PaddingTop = UDim.new(0, 6),
            Parent = SearchBox,
        })
        local SearchStroke = New("UIStroke", {
            Color = LayeredStyle.Border,
            Thickness = 1,
            Parent = SearchBox,
        })

        SearchBox.Focused:Connect(function()
            TweenService:Create(SearchBox, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputHover,
            }):Play()
            TweenService:Create(SearchStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
                Transparency = 0.18,
            }):Play()
        end)
        SearchBox.FocusLost:Connect(function()
            TweenService:Create(SearchBox, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.InputBox,
            }):Play()
            TweenService:Create(SearchStroke, Library.TweenInfo, {
                Color = LayeredStyle.Border,
                Transparency = 0,
            }):Play()
        end)

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            New("ImageLabel", {
                AnchorPoint = WindowInfo.SearchIconOnLeft
                    and Vector2.new(0, 0.5)
                    or Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                Image = SearchIcon.Url,
                ImageColor3 = "AccentColor",
                ImageRectOffset = SearchIcon.ImageRectOffset,
                ImageRectSize = SearchIcon.ImageRectSize,
                ImageTransparency = 0.18,
                -- SearchBox UIPadding already adds 32px on the left;
                -- offset -22 places the actual icon 10px from the box edge.
                Position = WindowInfo.SearchIconOnLeft
                    and UDim2.new(0, -22, 0.5, 0)
                    or UDim2.new(1, -9, 0.5, 0),
                Size = UDim2.fromOffset(15, 15),
                Parent = SearchBox,
            })
        end

        if MoveIcon then
            New("ImageLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Image = MoveIcon.Url,
                ImageColor3 = "OutlineColor",
                ImageRectOffset = MoveIcon.ImageRectOffset,
                ImageRectSize = MoveIcon.ImageRectSize,
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = LayeredStyle.OuterBox,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20 + WindowInfo.CornerRadius),
            Parent = MainFrame
        })
        Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -20),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            Parent = MainFrame,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BottomBackground,
            })
        )

        --// Footer \\--
        -- Per-window footer font size. Does not change text in normal controls.
        local FooterFontSize = tonumber(WindowInfo.FooterTextSize) or 0
        if FooterFontSize <= 0 then
            FooterFontSize = Library.IsMobile and 11 or 14
        end
        FooterFontSize = math.clamp(FooterFontSize, 8, 18)
        -- ZANJI: centered inline footer, matching Ride A Pet:
        -- underlined/clickable Discord invite • version text.
        local FooterRow = New("Frame", {
            Name = "ZanjiFooterRow",
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Parent = BottomBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 3),
            Parent = FooterRow,
        })

        FooterDiscordButton = New("TextButton", {
            Name = "ZanjiFooterDiscordButton",
            LayoutOrder = 1,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            RichText = true,
            Text = tostring(WindowInfo.FooterDiscord or "") ~= ""
                and ("<u>" .. tostring(WindowInfo.FooterDiscord or "") .. "</u>")
                or "",
            TextSize = FooterFontSize,
            TextColor3 = Color3.fromRGB(172, 158, 224),
            TextTransparency = 0.15,
            TextXAlignment = Enum.TextXAlignment.Center,
            Visible = tostring(WindowInfo.FooterDiscord or "") ~= "",
            Parent = FooterRow,
        })

        FooterLabel = New("TextLabel", {
            Name = "FooterVersion",
            LayoutOrder = 2,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(WindowInfo.Footer or ""):gsub("^%s*•%s*", ""),
            TextSize = FooterFontSize,
            TextColor3 = Color3.fromRGB(210, 210, 218),
            TextTransparency = 0.45,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterRow,
        })

        FooterDiscordButton.Activated:Connect(function()
            local invite = tostring(WindowInfo.FooterDiscord or "")
            if invite == "" then return end

            local copyValue = invite:match("^https?://") and invite or ("https://" .. invite)
            local copy = type(setclipboard) == "function" and setclipboard
                or type(toclipboard) == "function" and toclipboard
                or nil

            if type(copy) == "function" then
                pcall(copy, copyValue)
            end
        end)

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end, GetMinWidthForSingleLineTitles)
        end

        New("ImageLabel", {
            Image = ResizeIcon and ResizeIcon.Url or "",
                ImageColor3 = "AccentColor",
            ImageRectOffset = ResizeIcon and ResizeIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ResizeIcon and ResizeIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = LayeredStyle.Sidebar,
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarThickness = 0,
            Size = UDim2.new(0, InitialLeftWidth, 1, -70),
            Parent = MainFrame,
        })
        New("UIListLayout", {
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = LayeredStyle.MainBackground,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 49),
            Size = UDim2.new(1, -InitialLeftWidth - 1, 1, -70),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    local function SetUICorner(UICorner, Corner, HalfCurrent, HalfValue, Value)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = Current.Offset == HalfCurrent and HalfValue or Value
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowInfo.Title = title
        if type(UpdateBrandLayout) == "function" then
            UpdateBrandLayout()
        else
            WindowTitle.Text = title
        end
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                BackgroundImage.Image = BackgroundIcon.Url
                BackgroundImage.ImageRectOffset = BackgroundIcon.ImageRectOffset
                BackgroundImage.ImageRectSize = BackgroundIcon.ImageRectSize
                BackgroundImage.Visible = true
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        BackgroundImage.Image = CustomImageManager.GetAsset(FileName)
                        BackgroundImage.ImageRectOffset = Vector2.zero
                        BackgroundImage.ImageRectSize = Vector2.zero
                        BackgroundImage.Visible = true
                    end
                end
            end
        end

        if not ValidIcon then
            BackgroundImage.Image = ""
            BackgroundImage.ImageRectOffset = Vector2.zero
            BackgroundImage.ImageRectSize = Vector2.zero
            BackgroundImage.Visible = false
        end

        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string)
        assert(typeof(Footer) == "string", "Expected string for footer got: " .. typeof(Footer))

        WindowInfo.Footer = Footer:gsub("^%s*•%s*", "")
        if FooterLabel then
            FooterLabel.Text = WindowInfo.Footer
        end
    end

    function Window:SetFooterDiscord(Invite: string)
        assert(typeof(Invite) == "string", "Expected string for footer Discord got: " .. typeof(Invite))

        WindowInfo.FooterDiscord = Invite
        if FooterDiscordButton then
            FooterDiscordButton.Text = Invite ~= "" and ("<u>" .. Invite .. "</u>") or ""
            FooterDiscordButton.Visible = Invite ~= ""
        end
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        -- Window theme updates retain a subtle 5px maximum rounding.
        Radius = math.clamp(Radius, 0, 5)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if UICorner.CornerRadius.Offset == HalfCurrent then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", HalfCurrent, RadiusHalf, RadiusUDim)
            SetUICorner(UICorner, "TopLeftRadius", HalfCurrent, RadiusHalf, RadiusUDim)
            SetUICorner(UICorner, "BottomRightRadius", HalfCurrent, RadiusHalf, RadiusUDim)
            SetUICorner(UICorner, "BottomLeftRadius", HalfCurrent, RadiusHalf, RadiusUDim)
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        BottomBackground.Size = UDim2.new(1, 0, 0, 20 + Radius)

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.max(0, TabTransitionTime or 0.22),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    local function ApplyCompact()
        IsCompact = Window:GetSidebarWidth() == WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        if type(UpdateBrandLayout) == "function" then UpdateBrandLayout() end

        for _, Button in Library.TabButtons do
            if not Button.Icon then
                continue
            end

            Button.Label.Visible = not IsCompact
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 6 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
            Button.Icon.SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY
        end
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        local maxSidebarWidth = MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1
        if WindowInfo.PreserveSingleLineGroupboxTitles ~= false
            and MinimumSingleLineGroupboxWidth > 0 then
            -- Sidebar dragging must not squeeze the two content columns either.
            local readableContentWidth = 12 + 2 * (MinimumSingleLineGroupboxWidth + 9)
            local readableMax = MainFrame.Size.X.Offset - readableContentWidth - 1
            if readableMax >= math.max(48, WindowInfo.MinSidebarWidth) then
                maxSidebarWidth = math.min(maxSidebarWidth, readableMax)
            end
        end
        Width = math.clamp(Width, 48, math.max(48, maxSidebarWidth))

        DividerLine.Position = UDim2.fromOffset(Width, 0)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 57 - 1, 1, -16)
        Tabs.Size = UDim2.new(0, Width, 1, -70)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    local ZanjiAutoFitSidebarToTabName
    function Window:FitSidebarToTabName(Name)
        ZanjiAutoFitSidebarToTabName(
            Name
        )
    end

    function Window:ShowTabInfo(Name, Description)
        -- Only hide the top-bar tab name/description. Sidebar stays untouched.
        if WindowInfo.HideTabHeader then
            CurrentTabInfo.Visible = false
            SearchBox.Size = UDim2.fromScale(1, 1)
            return
        end

        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Library:CompactText(Description, 82, true)

        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(0.5, 1)
        end
        CurrentTabInfo.Visible = true
    end

    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if WindowInfo.HideTabHeader or IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    ZanjiAutoFitSidebarToTabName = function(TabName)
        if IsCompact then
            return
        end

        TabName =
            tostring(
                TabName
                or ""
            )

        if TabName == "" then
            return
        end

        local measuredWidth = 0

        -- Use Roblox's actual text measurement so the width follows the
        -- current font and label length instead of a guessed character count.
        local ok,
            bounds =
            pcall(function()
                return TextService:GetTextSize(
                    TabName,
                    16,
                    WindowInfo.Font
                        or Enum.Font.Code,
                    Vector2.new(
                        2000,
                        40
                    )
                )
            end)

        if ok
        and typeof(bounds) == "Vector2" then
            measuredWidth =
                bounds.X
        else
            -- Safe fallback for executors where GetTextSize is unavailable.
            measuredWidth =
                #TabName * 9
        end

        AutoSidebarLongestTextWidth =
            math.max(
                AutoSidebarLongestTextWidth,
                measuredWidth
            )

        local desiredWidth =
            math.ceil(
                AutoSidebarLongestTextWidth
                + AutoSidebarHorizontalAllowance
            )

        desiredWidth =
            math.max(
                AutoSidebarMinWidth,
                desiredWidth
            )

        -- Avoid needless layout refreshes.
        if math.abs(
            Window:GetSidebarWidth()
            - desiredWidth
        ) >= 1 then
            Window:SetSidebarWidth(
                desiredWidth
            )
        end
    end


    function Window:AddTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Order = Info.Order
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke
        local TabRail

        local TabContainer
        local TabCanvas
        local TabLeft
        local TabRight

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = LayeredStyle.TabHover,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 38),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 0), Parent = TabButton })
            TabStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "AccentColor",
                Thickness = 1,
                Transparency = 1,
                Parent = TabButton,
            })
            TabRail = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.new(0, 3, 0.5, 0),
                Size = UDim2.fromOffset(0, 0),
                Parent = TabButton,
            })
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = TabRail,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextColor3 = LayeredStyle.SecondaryText,
                TextSize = 14,
                TextTransparency = 0.18,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    Image = Icon.Url,
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageRectOffset = Icon.ImageRectOffset,
                    ImageRectSize = Icon.ImageRectSize,
                    ImageTransparency = 0.5,
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            table.insert(Library.TabButtons, {
                Button = TabButton,
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
                Stroke = TabStroke,
            })

            -- Resize the whole left sidebar according to the longest tab
            -- created so far. This removes the large blank horizontal gap.
            ZanjiAutoFitSidebarToTabName(
                Name
            )

            --// Tab Canvas \\--
            TabCanvas = New("CanvasGroup", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                GroupTransparency = 0,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = true,
                Parent = TabCanvas,
            })

            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, Library.IsMobile and -1 or -2, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                -- Exactly one gap between visible cards; wrapper padding is zero.
                Padding = UDim.new(0, Library.IsMobile and 8 or 10),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, Library.IsMobile and 3 or 4),
                PaddingLeft = UDim.new(0, Library.IsMobile and 3 or 4),
                PaddingRight = UDim.new(0, Library.IsMobile and 2 or 3),
                PaddingTop = UDim.new(0, Library.IsMobile and 3 or 4),
                Parent = TabLeft,
            })
            -- No invisible spacer frames: they interfere with actual card gaps.

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, Library.IsMobile and -1 or -2, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                -- Exactly one gap between visible cards; wrapper padding is zero.
                Padding = UDim.new(0, Library.IsMobile and 8 or 10),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, Library.IsMobile and 3 or 4),
                PaddingLeft = UDim.new(0, Library.IsMobile and 2 or 3),
                PaddingRight = UDim.new(0, Library.IsMobile and 3 or 4),
                PaddingTop = UDim.new(0, Library.IsMobile and 3 or 4),
                Parent = TabRight,
            })
            -- No invisible spacer frames: they interfere with actual card gaps.
        end

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Canvas = TabCanvas,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},
            -- Per-side header width requirements for this tab, not globally.
            SingleLineHeaderWidths = { 0, 0 },
            SideContentCount = { 0, 0 },
        }

        function Tab:UpdateWarningBox(Info)
            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor
                or Color3.fromRGB(127, 0, 0)

            WarningBoxShadowOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor
                or Color3.fromRGB(85, 0, 0)
            WarningBoxOutline.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(255, 50, 50)

            WarningTitle.TextColor3 = Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor
                or Color3.fromRGB(255, 50, 50)
            WarningStroke.Color = Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor
                or Color3.fromRGB(169, 0, 0)

            if not Library.Registry[WarningBox] then
                Library:AddToRegistry(WarningBox, {})
            end
            if not Library.Registry[WarningBoxShadowOutline] then
                Library:AddToRegistry(WarningBoxShadowOutline, {})
            end
            if not Library.Registry[WarningBoxOutline] then
                Library:AddToRegistry(WarningBoxOutline, {})
            end
            if not Library.Registry[WarningTitle] then
                Library:AddToRegistry(WarningTitle, {})
            end
            if not Library.Registry[WarningStroke] then
                Library:AddToRegistry(WarningStroke, {})
            end

            Library.Registry[WarningBox].BackgroundColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
            end

            Library.Registry[WarningBoxShadowOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
            end

            Library.Registry[WarningBoxOutline].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningTitle].TextColor3 = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningStroke].Color = function()
                return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
            end
        end

        function Tab:RefreshSides()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + (Library.IsMobile and 4 or 6) or 0
            local leftFraction, rightFraction = 0.5, 0.5
            local widths = Tab.SingleLineHeaderWidths
            if WindowInfo.PreserveSingleLineGroupboxTitles ~= false and widths then
                local available = TabContainer.AbsoluteSize.X
                if available > 0 then
                    -- If only one side has controls, it can borrow just enough
                    -- width from the unused column to keep its icon + title
                    -- on a single line. It does not expand to full width.
                    if widths[1] > 0 and Tab.SideContentCount[2] == 0 then
                        leftFraction = math.clamp((widths[1] + 14) / available, 0.5, 0.95)
                        rightFraction = 1 - leftFraction
                    elseif widths[2] > 0 and Tab.SideContentCount[1] == 0 then
                        rightFraction = math.clamp((widths[2] + 14) / available, 0.5, 0.95)
                        leftFraction = 1 - rightFraction
                    end
                end
            end
            local widthGap = Library.IsMobile and -1 or -2
            Tab.Sides[1].Position = UDim2.new(0, 0, 0, Offset)
            Tab.Sides[1].Size = UDim2.new(leftFraction, widthGap, 1, -Offset)
            Tab.Sides[2].Position = UDim2.new(1, 0, 0, Offset)
            Tab.Sides[2].Size = UDim2.new(rightFraction, widthGap, 1, -Offset)
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor(TabContainer.AbsoluteSize.Y / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        local function AddTabbox(self, Info)
            local ParentObj = self

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error("Invalid side:", Info.Side)
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if ParentObj.Type == "Groupbox" then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 0),
                Parent = BoxHolder,
            })
            -- The parent side column supplies all vertical spacing.
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 0),
                PaddingTop = UDim.new(0, 0),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = LayeredStyle.OuterBox,
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = LayeredStyle.Border,
                    Thickness = 1,
                    Parent = TabboxHolder,
                })

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox = {
                Connections = {},
                Destroyed = false,

                ActiveTab = nil,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {}
            }

            function Tabbox:UpdateCorners()
                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            function Tabbox:AddTab(Name, IconName)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = LayeredStyle.ControlRow,
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = New("ImageLabel", {
                        Image = BoxIcon.Url,
                        ImageColor3 = "AccentColor",
                        ImageRectOffset = BoxIcon.ImageRectOffset,
                        ImageRectSize = BoxIcon.ImageRectSize,
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextColor3 = LayeredStyle.MainText,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })
                Line.BackgroundColor3 = LayeredStyle.Separator
                Library.Registry[Line] = nil

                local Container = New("Frame", {
                    BackgroundColor3 = LayeredStyle.InnerBox,
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = LayeredStyle.Border,
                    Thickness = 1,
                    Parent = Container,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        ButtonIcon.ImageTransparency = 0
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        ButtonIcon.ImageTransparency = 0.5
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    TabboxHolder.Size = UDim2.new(1, 0, 0, (List.AbsoluteContentSize.Y / Library.DPIScale) + 49)
                    if ParentObj.Type == "Groupbox" then
                        ParentObj:Resize()
                    end
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            function Tabbox:Destroy()
                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end
            if ParentObj.Type ~= "Groupbox" and Tab.SideContentCount then
                local side = (Info.Side == 1) and 1 or 2
                Tab.SideContentCount[side] = Tab.SideContentCount[side] + 1
                Tab:RefreshSides()
            end

            return Tabbox
        end

        Tab.AddTabbox = AddTabbox

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error("Invalid side:", Info.Side)
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 0),
                Parent = BoxHolder,
            })
            -- The parent side column supplies all vertical spacing.
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 0),
                PaddingTop = UDim.new(0, 0),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContentShell
            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = LayeredStyle.OuterBox,
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = LayeredStyle.Border,
                    Thickness = 1,
                    Parent = GroupboxHolder,
                })

                -- Record this title's required width before the user starts resizing.
                -- Applies to every script using this Obsidian library, not just Login.
                local minTitleWidth = RegisterSingleLineGroupboxTitle(
                    Info.Name, Library:GetCustomIcon(Info.IconName) ~= nil)
                if minTitleWidth and Tab.SingleLineHeaderWidths then
                    local side = (Info.Side == 1) and 1 or 2
                    Tab.SingleLineHeaderWidths[side] = math.max(
                        Tab.SingleLineHeaderWidths[side], minTitleWidth)
                end

                -- Match the compact 36px header rows from the reference.
                -- Headers with descriptions still grow to fit both lines.
                local CompactGroupboxHeader = Info.Description == nil
                GroupboxTop = New("Frame", {
                    AutomaticSize = CompactGroupboxHeader
                        and Enum.AutomaticSize.None
                        or Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = CompactGroupboxHeader
                        and UDim2.new(1, 0, 0, Library.IsMobile and 34 or 36)
                        or UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, Library.IsMobile and 6 or 7),
                    PaddingLeft = UDim.new(0, Library.IsMobile and 8 or 9),
                    PaddingRight = UDim.new(0, Library.IsMobile and 8 or 9),
                    PaddingTop = UDim.new(0, Library.IsMobile and 6 or 7),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    New("ImageLabel", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Image = BoxIcon.Url,
                        ImageColor3 = "AccentColor",
                        ImageRectOffset = BoxIcon.ImageRectOffset,
                        ImageRectSize = BoxIcon.ImageRectSize,
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(Library.IsMobile and 16 or 18, Library.IsMobile and 16 or 18),
                        Parent = GroupboxTop,
                    })
                end

                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 22 or 0, 0),
                    -- Reserve a fixed rail on the right for the collapse arrow.
                    Size = UDim2.new(1, -38 - (BoxIcon and 22 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextColor3 = LayeredStyle.MainText,
                    TextSize = Library.IsMobile and 13 or 14,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.None,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, Library.IsMobile and 12 or 14),
                    Text = Library:CompactText(Info.Description, 82, true),
                    TextColor3 = LayeredStyle.SecondaryText,
                    TextSize = Library.IsMobile and 10 or 11,
                    TextTransparency = 0.12,
                    TextWrapped = false,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Center,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                if Info.DisableCollapsing ~= true then
                    GroupboxCollapseArrow = New("ImageButton", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        AutoButtonColor = false,
                        BackgroundTransparency = 1,
                        Image = ArrowIcon and ArrowIcon.Url or "",
                        ImageColor3 = LayeredStyle.MainText,
                        ImageRectOffset = ArrowIcon and ArrowIcon.ImageRectOffset or Vector2.zero,
                        ImageRectSize = ArrowIcon and ArrowIcon.ImageRectSize or Vector2.zero,
                        ImageTransparency = 0.04,
                        Rotation = 0,
                        -- Vertically centered, larger and aligned near the right edge.
                        Position = UDim2.new(1, -3, 0.5, 0),
                        Size = UDim2.fromOffset(19, 19),
                        ZIndex = 6,
                        Parent = GroupboxTop,
                    })
                    GroupboxCollapseArrow.MouseEnter:Connect(function()
                        TweenService:Create(GroupboxCollapseArrow, Library.TweenInfo, {
                            ImageColor3 = Library.Scheme.AccentColor,
                            ImageTransparency = 0,
                        }):Play()
                    end)
                    GroupboxCollapseArrow.MouseLeave:Connect(function()
                        TweenService:Create(GroupboxCollapseArrow, Library.TweenInfo, {
                            ImageColor3 = LayeredStyle.MainText,
                            ImageTransparency = 0.04,
                        }):Play()
                    end)
                end

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })
                GroupboxLine.BackgroundColor3 = LayeredStyle.Separator
                Library.Registry[GroupboxLine] = nil

                -- Main inner box with a single outer inset.
                GroupboxContentShell = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxContainer = New("Frame", {
                    BackgroundColor3 = LayeredStyle.InnerBox,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(8, 8),
                    Size = UDim2.new(1, -16, 0, 0),
                    Parent = GroupboxContentShell,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, math.max(2, WindowInfo.CornerRadius)),
                    Parent = GroupboxContainer,
                })
                New("UIStroke", {
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = LayeredStyle.Border,
                    Thickness = 1,
                    Parent = GroupboxContainer,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, Library.IsMobile and 5 or 7),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, Library.IsMobile and 6 or 8),
                    PaddingLeft = UDim.new(0, Library.IsMobile and 7 or 8),
                    PaddingRight = UDim.new(0, Library.IsMobile and 7 or 8),
                    PaddingTop = UDim.new(0, Library.IsMobile and 6 or 8),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox = {
                Type = "Groupbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                SearchText = Info.Name,
                SearchDescription = Info.Description,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            function Groupbox:Resize()
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local MeasuredContentHeight = math.max(0, GroupboxList.AbsoluteContentSize.Y / Library.DPIScale)
                local ContainerSize = MeasuredContentHeight + 16
                local ContentShellSize = ContainerSize + 16

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContentShellSize))

                GroupboxContentShell.Size = UDim2.new(1, 0, 0, ContentShellSize)
                GroupboxContainer.Size = UDim2.new(1, -16, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    local Connection; Connection = Library:GiveSignal(Tween.Completed:Once(function()
                        if Connection then
                            Connection:Disconnect()
                        end

                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end
                    end))

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                end
            end

            -- Keep the layered inner container synced with its controls.
            -- UIListLayout.AbsoluteContentSize can update one frame after an element
            -- is inserted; without this signal the outer groupbox may keep its old
            -- height and controls appear to spill outside / overlap the next box.
            local GroupboxContentSizeConnection =
                GroupboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if Groupbox.Destroyed then
                        return
                    end

                    task.defer(function()
                        if not Groupbox.Destroyed then
                            Groupbox:Resize()
                        end
                    end)
                end)
            table.insert(Groupbox.Connections, GroupboxContentSizeConnection)

            -- One deferred pass handles controls that already mounted before the
            -- first AbsoluteContentSize notification is delivered by Roblox.
            task.defer(function()
                if not Groupbox.Destroyed then
                    Groupbox:Resize()
                end
            end)

            function Groupbox:SetDescription(Description: string | nil)
                GroupboxDescription.Text = Library:CompactText(Description, 82, true)
                GroupboxDescription.Visible = (Description ~= nil)
                local HasDescription = Description ~= nil
                GroupboxTop.AutomaticSize = HasDescription
                    and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
                GroupboxTop.Size = HasDescription
                    and UDim2.fromScale(1, 0)
                    or UDim2.new(1, 0, 0, Library.IsMobile and 34 or 36)
                Groupbox:Resize()
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 180 else 0

                GroupboxContentShell.Visible = not Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    local Connection; Connection = Library:GiveSignal(Tween.Completed:Connect(function()
                        if Connection then
                            Connection:Disconnect()
                        end

                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end))

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                Groupbox:Resize()
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            function Groupbox:Destroy()
                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible

                if Visible == true and Library.Searching then
                    Library:UpdateSearch(Library.SearchText)
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                -- Make the entire groupbox header clickable, not only the chevron.
                -- A transparent button sits over the header so clicking the icon,
                -- title, empty header space, or chevron toggles the groupbox.
                local GroupboxHeaderButton = New("TextButton", {
                    Active = true,
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Position = UDim2.fromScale(0, 0),
                    Size = UDim2.fromScale(1, 1),
                    Text = "",
                    ZIndex = 5,
                    Parent = GroupboxTop,
                })

                GroupboxHeaderButton.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)

                -- Keep the chevron visually above the transparent click target and
                -- retain its own click handler as well.
                GroupboxCollapseArrow.ZIndex = 6
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            Groupbox:Resize()
            Tab.Groupboxes[Info.Name] = Groupbox
            if Tab.SideContentCount then
                local side = (Info.Side == 1) and 1 or 2
                Tab.SideContentCount[side] = Tab.SideContentCount[side] + 1
            end

            if WindowInfo.PreserveSingleLineGroupboxTitles ~= false then
                -- Ensure the already-created window satisfies its new limit.
                -- In older versions this only happened when manually dragged.
                EnsureSingleLineWindowWidth()
                Tab:RefreshSides()
                task.defer(function()
                    if not Groupbox.Destroyed and MainFrame and MainFrame.Parent then
                        EnsureSingleLineWindowWidth()
                        Tab:RefreshSides()
                    end
                end)
            end

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then return end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.TabHover,
                BackgroundTransparency = Hovering and 0 or 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = Hovering and 0.82 or 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = Hovering and LayeredStyle.MainText or LayeredStyle.SecondaryText,
                TextTransparency = Hovering and 0.05 or 0.22,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.08 or 0.38,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.TabSelected,
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 0.58,
            }):Play()
            TweenService:Create(TabRail, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = LayeredStyle.MainText,
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library:PlayTabAnimation(TabCanvas, true)
            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.TabHover,
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()
            TweenService:Create(TabRail, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = LayeredStyle.SecondaryText,
                TextTransparency = 0.22,
            }):Play()

            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.38,
                }):Play()
            end

            Library:PlayTabAnimation(TabCanvas, false)
            Window:HideTabInfo()

            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        function Tab:SetOrder(Order: number)
            TabButton.LayoutOrder = Order
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            if TabCanvas then
                TabCanvas:Destroy()
            elseif TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabLabel
        local TabIcon
        local TabStroke

        local TabCanvas
        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = LayeredStyle.TabHover,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                Parent = Tabs,
            })
            New("UICorner", { CornerRadius = UDim.new(0, 0), Parent = TabButton })
            TabStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = "AccentColor",
                Thickness = 1,
                Transparency = 1,
                Parent = TabButton,
            })
            local ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsCompact and 6 or 11),
                PaddingLeft = UDim.new(0, IsCompact and 6 or 12),
                PaddingRight = UDim.new(0, IsCompact and 6 or 12),
                PaddingTop = UDim.new(0, IsCompact and 6 or 11),
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextColor3 = LayeredStyle.SecondaryText,
                TextSize = 16,
                TextTransparency = 0.22,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    Image = Icon.Url,
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageRectOffset = Icon.ImageRectOffset,
                    ImageRectSize = Icon.ImageRectSize,
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = IsCompact and Enum.SizeConstraint.RelativeXY or Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            table.insert(Library.TabButtons, {
                Button = TabButton,
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
                Stroke = TabStroke,
            })

            --// Tab Canvas \\--
            TabCanvas = New("CanvasGroup", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                GroupTransparency = 0,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = true,
                Parent = TabCanvas,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsKeyTab = true,

            Elements = {},

            Window = Window,
            Canvas = TabCanvas
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabCanvas then
                TabCanvas:Destroy()
            elseif TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                TabButton:Destroy()
            end

            Library.Tabs[Name] = nil
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then return end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.TabHover,
                BackgroundTransparency = Hovering and 0 or 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = Hovering and 0.72 or 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = Hovering and LayeredStyle.MainText or LayeredStyle.SecondaryText,
                TextTransparency = Hovering and 0.05 or 0.22,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.08 or 0.38,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.TabSelected,
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 0.35,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = LayeredStyle.MainText,
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end

            Library:PlayTabAnimation(TabCanvas, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundColor3 = LayeredStyle.TabHover,
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextColor3 = LayeredStyle.SecondaryText,
                TextTransparency = 0.22,
            }):Play()

            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.38,
                }):Play()
            end

            Library:PlayTabAnimation(TabCanvas, false)
            Window:HideTabInfo()

            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 9001,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 9002,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 9002,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                local _IconImg = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(16, 16),
                    Image = ParsedIcon.Url,
                    ImageColor3 = Info.TitleColor or "AccentColor",
                    ImageRectOffset = ParsedIcon.ImageRectOffset,
                    ImageRectSize = ParsedIcon.ImageRectSize,
                    LayoutOrder = 1,
                    ZIndex = 9002,
                    Parent = TitleRow,
                })
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 9002,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "FontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 9002,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 9002,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 9002,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
        }

        function Dialog:Resize()
            local MaxWidth = MainFrame.AbsoluteSize.X * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 9002,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 9002,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 9002,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    local GuiProperties = { "BackgroundTransparency" }
    local ImageProperties = { "BackgroundTransparency", "ImageTransparency" }
    local TextProperties = { "BackgroundTransparency", "TextTransparency" }
    local StrokeProperties = { "Transparency" }

    local function FadeInstance(Desc, Properties)
        local Cache = TransparencyCache[Desc]
        if not Cache then
            Cache = {}
            TransparencyCache[Desc] = Cache
        end

        for _, Prop in Properties do
            if not Library.Toggled then
                Cache[Prop] = Desc[Prop]
            end

            if Cache[Prop] ~= nil and Cache[Prop] ~= 1 then
                TweenService:Create(Desc, Library.WindowAnimationInfo, {
                    [Prop] = Library.Toggled and Cache[Prop] or 1,
                }):Play()
            end
        end
    end

    function Window:Toggle(Value: boolean?)
        -- During the multi-group startup, never show an unfinished window.
        if Library.ZanjiStartupGate == true and Value ~= false then
            return
        end
        if Fading then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        if Library.Animations and Library.Animations.ToggleWindow == true then
            local FadeTime = Library.WindowAnimationInfo.Time
            Fading = true

            if Library.Toggled then
                MainFrame.Visible = true
            end

            if Library.Toggled then
                FadeInstance(MainFrame, { "BackgroundTransparency" })
                task.wait(FadeTime / 2)
            else
                task.delay(FadeTime / 2, FadeInstance, MainFrame, { "BackgroundTransparency" })
            end

            for _, Instance in MainFrame:GetDescendants() do
                if Instance == TopBar then
                    continue
                end

                if Instance:IsA("GuiObject") then
                    local ClassName = Instance.ClassName
                    if ClassName == "ImageLabel" or ClassName == "ImageButton" then
                        FadeInstance(Instance, ImageProperties)
                    elseif ClassName == "TextLabel" or ClassName == "TextBox" or ClassName == "TextButton" then
                        FadeInstance(Instance, TextProperties)
                    else
                        FadeInstance(Instance, GuiProperties)
                    end
                elseif Instance.ClassName == "UIStroke" then
                    FadeInstance(Instance, StrokeProperties)
                end
            end

            task.delay(FadeTime, function()
                MainFrame.Visible = Library.Toggled
                Fading = false
            end)
        else
            MainFrame.Visible = Library.Toggled
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local OldMouseIconEnabled = UserInputService.MouseIconEnabled
            local ShowCursorBinding = Library.ShowCursorBinding
            pcall(function()
                RunService:UnbindFromRenderStep(ShowCursorBinding)
            end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    UserInputService.MouseIconEnabled = OldMouseIconEnabled
                    Cursor.Visible = false
                    RunService:UnbindFromRenderStep(ShowCursorBinding)
                end
            end)
        elseif not Library.Toggled then
            TooltipLabel.Visible = false

            for _, Option in Library.Options do
                if Option.Type == "ColorPicker" then
                    Option.ColorMenu:Close()
                    Option.ContextMenu:Close()
                elseif Option.Type == "Dropdown" or Option.Type == "KeyPicker" then
                    Option.Menu:Close()
                end
            end
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    if WindowInfo.EnableSidebarResize then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    --==================================================
    -- ZANJI UNIVERSAL LOGO TOGGLE
    --==================================================
    do
        if Library.ZanjiToggleGui then
            pcall(function()
                Library.ZanjiToggleGui:Destroy()
            end)
        end

        local ToggleGui = Instance.new("ScreenGui")
        ToggleGui.Name = "ZANJI_UI_TOGGLE"
        ToggleGui.ResetOnSpawn = false
        ToggleGui.IgnoreGuiInset = false
        ToggleGui.DisplayOrder = 2147483647
        ToggleGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        -- Must be disabled *before* parenting to avoid a visible logo flash.
        ToggleGui.Enabled = Library.ZanjiStartupGate ~= true
        ParentUI(ToggleGui)
        SetAlwaysOnTop(ToggleGui, true)
        Library.ZanjiToggleGui = ToggleGui

        local Holder = Instance.new("Frame")
        Holder.Name = "LogoToggleHolder"
        Holder.BackgroundTransparency = 1
        Holder.BorderSizePixel = 0
        Holder.Position = UDim2.fromOffset(6, 6)
        Holder.Size = UDim2.fromOffset(58, 58)
        Holder.Active = true
        Holder.ZIndex = 1000000
        Holder.Parent = ToggleGui

        local Shadow = Instance.new("Frame")
        Shadow.AnchorPoint = Vector2.new(0.5, 0.5)
        Shadow.Position = UDim2.new(0.5, 2, 0.5, 3)
        Shadow.Size = UDim2.fromScale(1, 1)
        Shadow.BackgroundColor3 = Color3.new(0, 0, 0)
        Shadow.BackgroundTransparency = 0.56
        Shadow.BorderSizePixel = 0
        Shadow.ZIndex = 999998
        Shadow.Parent = Holder

        local ShadowCorner = Instance.new("UICorner")
        ShadowCorner.CornerRadius = UDim.new(1, 0)
        ShadowCorner.Parent = Shadow

        local Button = Instance.new("ImageButton")
        Button.Name = "ZanjiLogoToggle"
        -- Keep the original galaxy-style ZANJI artwork. A dark masking stroke
        -- covers the cyan edge baked into that thumbnail, then a thin violet
        -- overlay supplies the visible border.
        Button.BackgroundColor3 = Color3.fromRGB(7, 8, 18)
        Button.BackgroundTransparency = 0
        Button.BorderSizePixel = 0
        Button.ClipsDescendants = true
        Button.Size = UDim2.fromScale(1, 1)
        Button.Image = "rbxthumb://type=Asset&id=100735693340724&w=420&h=420"
        Button.ImageColor3 = Color3.new(1, 1, 1)
        Button.ImageTransparency = 0
        Button.ScaleType = Enum.ScaleType.Fit
        Button.AutoButtonColor = false
        Button.Active = true
        Button.Selectable = false
        Button.ZIndex = 1000000
        Button.Parent = Holder

        local ButtonCorner = Instance.new("UICorner")
        ButtonCorner.CornerRadius = UDim.new(1, 0)
        ButtonCorner.Parent = Button

        local Stroke = Instance.new("UIStroke")
        Stroke.Name = "ZanjiLogoCyanMask"
        Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        Stroke.Color = Color3.fromRGB(7, 8, 18)
        Stroke.Thickness = 4
        Stroke.Transparency = 0
        Stroke.Parent = Button

        -- One thin visible ring. Do not stack another violet stroke on Button.
        local VioletRing = Instance.new("Frame")
        VioletRing.Name = "ZanjiLogoVioletRing"
        VioletRing.AnchorPoint = Vector2.new(0.5, 0.5)
        VioletRing.Position = UDim2.fromScale(0.5, 0.5)
        VioletRing.Size = UDim2.new(1, -1, 1, -1)
        VioletRing.BackgroundTransparency = 1
        VioletRing.BorderSizePixel = 0
        VioletRing.Active = false
        VioletRing.ZIndex = 1000001
        VioletRing.Parent = Holder

        local VioletRingCorner = Instance.new("UICorner")
        VioletRingCorner.CornerRadius = UDim.new(1, 0)
        VioletRingCorner.Parent = VioletRing

        local VioletRingStroke = Instance.new("UIStroke")
        VioletRingStroke.Name = "ZanjiLogoVioletOverlayStroke"
        VioletRingStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        VioletRingStroke.Color = Color3.fromRGB(168, 85, 247)
        VioletRingStroke.Thickness = 1.25
        VioletRingStroke.Transparency = 0
        VioletRingStroke.Parent = VioletRing

        local Scale = Instance.new("UIScale")
        Scale.Scale = 1
        Scale.Parent = Holder

        local function tweenScale(value, duration, style)
            if not Holder.Parent then return end
            TweenService:Create(
                Scale,
                TweenInfo.new(
                    duration or 0.10,
                    style or Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),
                { Scale = value }
            ):Play()
        end

        local function clampToViewport()
            local camera = workspace.CurrentCamera
            if not camera then return end
            local viewport = camera.ViewportSize
            local size = Holder.AbsoluteSize
            local x = math.clamp(
                Holder.Position.X.Offset,
                4,
                math.max(4, viewport.X - size.X - 4)
            )
            local y = math.clamp(
                Holder.Position.Y.Offset,
                4,
                math.max(4, viewport.Y - size.Y - 4)
            )
            Holder.Position = UDim2.fromOffset(x, y)
        end

        local function updateSize()
            local camera = workspace.CurrentCamera
            local viewport = camera and camera.ViewportSize or Vector2.new(900, 600)
            local shortest = math.max(1, math.min(viewport.X, viewport.Y))
            local size = math.floor(math.clamp(shortest * 0.07, 48, 66) + 0.5)
            Holder.Size = UDim2.fromOffset(size, size)
            Stroke.Thickness = 4
            VioletRingStroke.Thickness = 1.25
            task.defer(clampToViewport)
        end

        local hovered = false
        Button.MouseEnter:Connect(function()
            -- Touch taps can fire MouseEnter without a matching MouseLeave.
            -- Never use hover to alter the border, otherwise it stays thick
            -- after opening the window on phones.
            hovered = not UserInputService.TouchEnabled
            if hovered then
                tweenScale(1.04, 0.10)
            end
        end)

        Button.MouseLeave:Connect(function()
            hovered = false
            Stroke.Thickness = 4
            Stroke.Transparency = 0
            VioletRingStroke.Thickness = 1.25
            VioletRingStroke.Transparency = 0
            tweenScale(1, 0.10)
        end)

        local dragging = false
        local moved = false
        local dragInput
        local dragStart
        local dragStartPosition

        local function isPress(input)
            return input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
        end

        Button.InputBegan:Connect(function(input)
            if not isPress(input) then return end
            dragging = true
            moved = false
            dragInput = input
            dragStart = input.Position
            dragStartPosition = Holder.Position
            tweenScale(0.92, 0.06)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(input)
            if not dragging or not dragStart or not dragStartPosition then return end
            local movement =
                input == dragInput
                or input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            if not movement then return end

            local delta = input.Position - dragStart
            if delta.Magnitude >= 5 then
                moved = true
            end

            Holder.Position = UDim2.new(
                dragStartPosition.X.Scale,
                dragStartPosition.X.Offset + delta.X,
                dragStartPosition.Y.Scale,
                dragStartPosition.Y.Offset + delta.Y
            )
            clampToViewport()
        end))

        Library:GiveSignal(UserInputService.InputEnded:Connect(function(input)
            if not dragging or not isPress(input) then return end
            dragging = false
            dragInput = nil

            if moved then
                tweenScale(hovered and 1.04 or 1, 0.12, Enum.EasingStyle.Back)
                return
            end

            Library:Toggle()

            tweenScale(1.12, 0.10, Enum.EasingStyle.Back)
            task.delay(0.10, function()
                if Holder.Parent then
                    Stroke.Thickness = 4
                    VioletRingStroke.Thickness = 1.25
                    tweenScale(hovered and 1.04 or 1, 0.14, Enum.EasingStyle.Back)
                end
            end)
        end))

        local function connectCamera(camera)
            if not camera then return end
            Library:GiveSignal(
                camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSize)
            )
        end

        connectCamera(workspace.CurrentCamera)
        Library:GiveSignal(
            workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
                connectCamera(workspace.CurrentCamera)
                updateSize()
            end)
        )

        task.defer(function()
            updateSize()
            pcall(function()
                game:GetService("ContentProvider"):PreloadAsync({ Button })
            end)
        end)
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    -- The circular ZANJI logo button below is the UI toggle.

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    -- Expose only the concrete ZANJI window pieces needed by the Garden
    -- runtime. This avoids repeated PlayerGui/CoreGui descendant scans during
    -- startup and makes the final reveal noticeably lighter on low-end devices.
    Window.ZanjiMainFrame = MainFrame
    Window.ZanjiTitleHolder = TitleHolder
    Window.ZanjiTitleLabel = WindowTitle
    Window.ZanjiTitleIcon = WindowIcon
    Window.ZanjiUpdateBrandLayout = UpdateBrandLayout
    Window.ZanjiFooterDiscordButton = FooterDiscordButton

    Library.Window = Window
    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        Library:RemoveFromRegistry(Instance)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        local Icon = Library:GetCustomIcon(LoadingInfo.Icon)
        local _WindowIcon = New("ImageLabel", {
            Image = Icon and Icon.Url or "",
            ImageRectOffset = Icon and Icon.ImageRectOffset or Vector2.zero,
            ImageRectSize = Icon and Icon.ImageRectSize or Vector2.zero,
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
    else
        local _WindowIcon = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local TitleX = Library:GetTextBounds(
        LoadingInfo.Title,
        Library.Scheme.Font,
        20,
        TitleHolder.AbsoluteSize.X - (LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0) - 12
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, TitleX, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoaderIcon = Library:GetCustomIcon(LoadingInfo.LoadingIcon)
    local LoadingIcon = New("ImageLabel", {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        Image = LoaderIcon and LoaderIcon.Url or "",
        ImageRectOffset = LoaderIcon and LoaderIcon.ImageRectOffset or Vector2.zero,
        ImageRectSize = LoaderIcon and LoaderIcon.ImageRectSize or Vector2.zero,
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = "DarkColor",
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        LoadingIcon.Image = IconData.Url
        LoadingIcon.ImageRectOffset = IconData.ImageRectOffset
        LoadingIcon.ImageRectSize = IconData.ImageRectSize
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        LoadingIcon.ImageColor3 = Color
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true
    Library:SetStartupScheduler(nil)
    Library.StartupDependencyBatch, Library.StartupDependenciesDirty = nil, nil
    local startupNotice = Library.ZanjiStartupNotice
    if startupNotice and type(startupNotice.Destroy) == "function" then
        pcall(startupNotice.Destroy, startupNotice)
    end
    Library.ZanjiStartupGate, Library.ZanjiStartupTitle, Library.ZanjiStartupNotice = nil, nil, nil

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if Library.ZanjiToggleGui then
        pcall(function()
            Library.ZanjiToggleGui:Destroy()
        end)
        Library.ZanjiToggleGui = nil
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)

    table.clear(Library.Notifications)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(TransparencyCache)
    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil

    getgenv().Library = nil
end

getgenv().Library = Library
Library.ZanjiBuild = "2026-11-23-compact-notifications"
Library.UIHost = "PlayerGui"

return Library
