local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")

local env = type(getgenv) == "function" and getgenv() or _G

if not game:IsLoaded() then
    game.Loaded:Wait()
end

repeat
    task.wait()
until Players.LocalPlayer

local localPlayer = Players.LocalPlayer

if type(env.MeowXExplorer) == "table" and type(env.MeowXExplorer.destroy) == "function" then
    env.MeowXExplorer.destroy()
end

local ROW_HEIGHT = 28
local HEADER_HEIGHT = 30
local TAB_HEIGHT = 28
local TOOLBAR_HEIGHT = 34
local NAV_HEIGHT = 30
local CHIP_HEIGHT = 26
local STATUS_HEIGHT = 22
local DETAIL_TAB_HEIGHT = 28
local MIN_WIDTH = 340
local MIN_HEIGHT = 320
local SIDEBAR_WIDTH = 190
local LONG_PRESS_SECONDS = 0.45
local DOUBLE_TAP_SECONDS = 0.35
local DRAG_THRESHOLD = 10
local PAGE_SIZE = 24000
local DEEP_SEARCH_LIMIT = 20000
local SECURITY_SCAN_LIMIT = 30000
local DEEP_SCRIPT_LIMIT = 150
local TREE_CHILD_LIMIT = 300
local MONITOR_LOG_LIMIT = 300
local REFRESH_DELAY = 0.4
local YIELD_EVERY = 400
local OUTPUT_FOLDER = "DUMP MX/Explorer"
local NIL_ROOT = "nil"

local THEME = {
    window = Color3.fromRGB(22, 22, 28),
    panel = Color3.fromRGB(28, 28, 36),
    panelAlt = Color3.fromRGB(34, 34, 44),
    button = Color3.fromRGB(46, 46, 60),
    buttonActive = Color3.fromRGB(104, 76, 200),
    accent = Color3.fromRGB(150, 110, 255),
    text = Color3.fromRGB(232, 232, 240),
    muted = Color3.fromRGB(140, 140, 162),
    selected = Color3.fromRGB(70, 56, 130),
    suspicious = Color3.fromRGB(255, 160, 80),
    danger = Color3.fromRGB(255, 96, 96),
    ok = Color3.fromRGB(110, 220, 150),
    stroke = Color3.fromRGB(64, 58, 100),
}

local ICON_COLORS = {
    folder = Color3.fromRGB(240, 200, 90),
    model = Color3.fromRGB(120, 190, 255),
    part = Color3.fromRGB(150, 220, 150),
    script = Color3.fromRGB(255, 140, 120),
    remote = Color3.fromRGB(255, 120, 220),
    gui = Color3.fromRGB(130, 220, 230),
    value = Color3.fromRGB(220, 180, 255),
    service = Color3.fromRGB(190, 190, 210),
    other = Color3.fromRGB(150, 150, 170),
}

local CLASS_ICONS = {
    Folder = { "Fo", ICON_COLORS.folder },
    Configuration = { "Cf", ICON_COLORS.folder },
    Model = { "Md", ICON_COLORS.model },
    Script = { "Sc", ICON_COLORS.script },
    LocalScript = { "Ls", ICON_COLORS.script },
    ModuleScript = { "Ms", ICON_COLORS.script },
    RemoteEvent = { "Re", ICON_COLORS.remote },
    RemoteFunction = { "Rf", ICON_COLORS.remote },
    UnreliableRemoteEvent = { "Ru", ICON_COLORS.remote },
    BindableEvent = { "Be", ICON_COLORS.remote },
    BindableFunction = { "Bf", ICON_COLORS.remote },
    ProximityPrompt = { "Pp", ICON_COLORS.gui },
    ClickDetector = { "Cd", ICON_COLORS.gui },
    Humanoid = { "Hu", ICON_COLORS.model },
    Tool = { "To", ICON_COLORS.model },
    Camera = { "Ca", ICON_COLORS.other },
    Sound = { "So", ICON_COLORS.other },
    Attachment = { "At", ICON_COLORS.other },
    MeshPart = { "Mp", ICON_COLORS.part },
}

local REMOTE_CLASSES = {
    RemoteEvent = true,
    RemoteFunction = true,
    UnreliableRemoteEvent = true,
    BindableEvent = true,
    BindableFunction = true,
}

local LUA_KEYWORDS = {}
for _, word in ipairs({
    "and", "break", "do", "else", "elseif", "end", "false", "for", "function", "if", "in",
    "local", "nil", "not", "or", "repeat", "return", "then", "true", "until", "while", "continue",
}) do
    LUA_KEYWORDS[word] = true
end

local app = {
    alive = true,
    connections = {},
    tabs = {},
    activeTab = nil,
    viewMode = "All",
    sortMode = "Name",
    chip = "All",
    deep = false,
    multi = false,
    sidebarVisible = true,
    detailMode = "half",
    detailTab = "Properties",
    clipboard = {},
    clipboardCut = false,
    targets = {},
    targetSet = {},
    treeExpanded = {},
    listItems = {},
    searchResults = nil,
    searchToken = 0,
    refreshPending = false,
    locationConnections = {},
    suspicion = setmetatable({}, { __mode = "k" }),
    deepScores = setmetatable({}, { __mode = "k" }),
    scriptCache = setmetatable({}, { __mode = "k" }),
    confirmKey = nil,
    confirmUntil = 0,
    messageToken = 0,
    highlights = {},
    lastTap = { item = nil, time = 0 },
}

local util = {}
local widgets = {}
local gesture = {}
local dnd = {}
local ui = {}
local nav = {}
local filters = {}
local security = {}
local listView = {}
local treeView = {}
local props = {}
local scriptTools = {}
local scriptView = {}
local monitor = {}
local generator = {}
local remotePanel = {}
local actions = {}
local menu = {}
local dialog = {}
local detail = {}

function util.connect(signal, callback)
    local connection = signal:Connect(callback)
    app.connections[#app.connections + 1] = connection
    return connection
end

function util.globalFn(name)
    local value = env[name]
    if value ~= nil then
        return value
    end
    local ok, scope = pcall(getfenv)
    if ok and type(scope) == "table" then
        return scope[name]
    end
    return nil
end

function util.dump()
    local dump = env.MeowXDump
    if type(dump) == "table" then
        return dump
    end
    return nil
end

function util.dumpFindings()
    local dump = util.dump()
    return dump and dump.Findings or nil
end

function util.isInstance(value)
    return typeof(value) == "Instance"
end

function util.fullName(inst)
    local ok, name = pcall(inst.GetFullName, inst)
    return ok and name or tostring(inst)
end

function util.indexSuffix(name)
    if name:match("^[%a_][%w_]*$") and not LUA_KEYWORDS[name] then
        return "." .. name
    end
    return "[" .. string.format("%q", name) .. "]"
end

function util.luaPath(inst)
    if inst == game then
        return "game"
    end
    local chain, current = {}, inst
    while current and current ~= game do
        table.insert(chain, 1, current)
        current = current.Parent
    end
    if current ~= game or #chain == 0 then
        return "nil"
    end
    local first = chain[1]
    local expression, startIndex
    if first == workspace then
        expression, startIndex = "workspace", 2
    elseif first == Players and chain[2] == localPlayer then
        expression, startIndex = 'game:GetService("Players").LocalPlayer', 3
    else
        expression, startIndex = 'game:GetService("' .. first.ClassName .. '")', 2
    end
    for index = startIndex, #chain do
        expression = expression .. util.indexSuffix(chain[index].Name)
    end
    return expression
end

function util.trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

function util.timestamp()
    return os.date("%H:%M:%S")
end

function util.randomName()
    return (HttpService:GenerateGUID(false):gsub("-", ""))
end

function util.childCount(inst)
    local ok, count = pcall(function()
        return #inst:GetChildren()
    end)
    return ok and count or 0
end

function util.callWithTimeout(timeout, callback, ...)
    local arguments = table.pack(...)
    local finished, success, results = false, false, nil
    task.spawn(function()
        local packed = table.pack(pcall(callback, table.unpack(arguments, 1, arguments.n)))
        success = packed[1]
        results = table.pack(table.unpack(packed, 2, packed.n))
        finished = true
    end)
    local startedAt = os.clock()
    while not finished and os.clock() - startedAt < timeout do
        task.wait(0.05)
    end
    return finished, success, results
end

function util.setClipboard(text)
    local setter = util.globalFn("setclipboard") or util.globalFn("toclipboard")
    if type(setter) ~= "function" then
        app.notify("clipboard is not available in this executor")
        return false
    end
    local ok = pcall(setter, text)
    if ok then
        app.notify("copied " .. #text .. " characters")
    end
    return ok
end

function util.writeFile(name, content)
    local writer = util.globalFn("writefile")
    if type(writer) ~= "function" then
        return nil
    end
    local makeFolder = util.globalFn("makefolder")
    if type(makeFolder) == "function" then
        pcall(makeFolder, "DUMP MX")
        pcall(makeFolder, OUTPUT_FOLDER)
    end
    local path = OUTPUT_FOLDER .. "/" .. name
    local ok = pcall(writer, path, content)
    return ok and path or nil
end

function util.splitWords(name)
    local spaced = tostring(name):gsub("(%l)(%u)", "%1 %2"):gsub("(%u)(%u%l)", "%1 %2"):gsub("[^%w]+", " ")
    local words = {}
    for word in spaced:lower():gmatch("%S+") do
        words[#words + 1] = word
    end
    return words
end

function util.wordSet(list)
    local set = {}
    for _, word in ipairs(list) do
        set[word] = true
    end
    return set
end

function util.firstWord(name, set)
    local words = util.splitWords(name)
    for _, word in ipairs(words) do
        if set[word] then
            return word
        end
    end
    local joined = table.concat(words)
    if set[joined] then
        return joined
    end
    return nil
end

function util.looksRandom(name)
    if name:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-") then
        return true
    end
    return #name >= 16 and name:find("%d") ~= nil and name:find("%a") ~= nil and not name:find("[%s_%-]")
end

function util.icon(inst)
    local exact = CLASS_ICONS[inst.ClassName]
    if exact then
        return exact[1], exact[2]
    end
    if inst:IsA("LuaSourceContainer") then
        return "Sc", ICON_COLORS.script
    end
    if inst:IsA("BasePart") then
        return "Pt", ICON_COLORS.part
    end
    if inst:IsA("GuiObject") or inst:IsA("LayerCollector") then
        return "Gu", ICON_COLORS.gui
    end
    if inst:IsA("ValueBase") then
        return "Va", ICON_COLORS.value
    end
    if inst.Parent == game then
        return inst.ClassName:sub(1, 2), ICON_COLORS.service
    end
    return inst.ClassName:sub(1, 2), ICON_COLORS.other
end

function util.label(item)
    if item == NIL_ROOT then
        return "nil"
    end
    return item.Name
end

function util.contains(gui, position)
    local origin, size = gui.AbsolutePosition, gui.AbsoluteSize
    return position.X >= origin.X and position.X <= origin.X + size.X and position.Y >= origin.Y and position.Y <= origin.Y + size.Y
end

function util.functionOwner(callback)
    if type(callback) ~= "function" then
        return nil
    end
    local checker = util.globalFn("isexecutorclosure") or util.globalFn("checkclosure")
    if type(checker) == "function" then
        local ok, owned = pcall(checker, callback)
        if ok and owned then
            return nil
        end
    end
    local okSource, source = pcall(debug.info, callback, "s")
    local okLine, line = pcall(debug.info, callback, "l")
    local okName, name = pcall(debug.info, callback, "n")
    return {
        source = okSource and tostring(source) or "?",
        line = okLine and tonumber(line) or 0,
        name = (okName and type(name) == "string" and name ~= "") and name or "anonymous",
    }
end

function util.connectionOwners(signal, limit)
    local getter = util.globalFn("getconnections")
    if type(getter) ~= "function" then
        return nil, "getconnections is not available"
    end
    local ok, list = pcall(getter, signal)
    if not ok or type(list) ~= "table" then
        return nil, "getconnections failed"
    end
    local result = { owners = {}, total = 0, unreadable = 0 }
    for _, connection in ipairs(list) do
        local okFn, callback = pcall(function()
            return connection.Function
        end)
        local info = okFn and util.functionOwner(callback)
        if info then
            result.total = result.total + 1
            if #result.owners < limit then
                result.owners[#result.owners + 1] = info
            end
        elseif not okFn or type(callback) ~= "function" then
            result.unreadable = result.unreadable + 1
        end
    end
    return result
end

function widgets.create(className, properties, parent)
    local instance = Instance.new(className)
    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
    end
    if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
        instance.Font = Enum.Font.Gotham
        instance.TextSize = 12
        instance.TextColor3 = THEME.text
    end
    if instance:IsA("TextLabel") then
        instance.BackgroundTransparency = 1
    end
    for key, value in pairs(properties) do
        instance[key] = value
    end
    instance.Parent = parent
    return instance
end

function widgets.corner(instance, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 6)
    corner.Parent = instance
end

function widgets.listLayout(parent, direction, padding)
    local layout = Instance.new("UIListLayout")
    layout.FillDirection = direction or Enum.FillDirection.Vertical
    layout.Padding = UDim.new(0, padding or 4)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.Parent = parent
    return layout
end

function widgets.button(parent, text, width, callback)
    local button = widgets.create("TextButton", {
        Size = UDim2.new(0, width, 1, -6),
        BackgroundColor3 = THEME.button,
        Text = text,
    }, parent)
    widgets.corner(button, 5)
    util.connect(button.Activated, callback)
    return button
end

function widgets.strip(parent, size, position)
    local strip = widgets.create("ScrollingFrame", {
        Size = size,
        Position = position,
        BackgroundColor3 = THEME.panel,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.X,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.X,
    }, parent)
    widgets.listLayout(strip, Enum.FillDirection.Horizontal, 4)
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 4)
    padding.Parent = strip
    return strip
end

function widgets.textArea(parent, editable)
    local scroller = widgets.create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.window,
        ScrollBarThickness = 5,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.XY,
        ScrollingDirection = Enum.ScrollingDirection.XY,
    }, parent)
    local box = widgets.create("TextBox", {
        Size = UDim2.new(0, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        Text = "",
        Font = Enum.Font.Code,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = false,
        MultiLine = true,
        ClearTextOnFocus = false,
        TextEditable = editable == true,
    }, scroller)
    return scroller, box
end

function widgets.createRow(parent)
    local frame = widgets.create("Frame", {
        Size = UDim2.new(1, -6, 0, ROW_HEIGHT),
        BackgroundColor3 = THEME.panel,
    }, parent)
    local arrow = widgets.create("TextLabel", {
        Size = UDim2.new(0, 16, 1, 0),
        TextColor3 = THEME.muted,
        Text = "",
    }, frame)
    local icon = widgets.create("TextLabel", {
        Size = UDim2.new(0, 24, 0, 18),
        Position = UDim2.new(0, 16, 0.5, -9),
        BackgroundTransparency = 0,
        BackgroundColor3 = THEME.button,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        Text = "",
    }, frame)
    widgets.corner(icon, 4)
    local name = widgets.create("TextLabel", {
        Position = UDim2.new(0, 46, 0, 0),
        Size = UDim2.new(1, -46, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
    }, frame)
    local info = widgets.create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -26, 0, 0),
        Size = UDim2.new(0, 0, 1, 0),
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextSize = 11,
        Text = "",
    }, frame)
    local badge = widgets.create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -4, 0.5, 0),
        Size = UDim2.new(0, 20, 0, 16),
        Font = Enum.Font.GothamBold,
        TextColor3 = THEME.suspicious,
        Text = "",
    }, frame)
    local button = widgets.create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
    }, frame)
    return { frame = frame, arrow = arrow, icon = icon, name = name, info = info, badge = badge, button = button }
end

function widgets.fillRow(row, item, depth, infoText, arrowText)
    local offset = depth * 12
    local infoWidth = infoText and 120 or 0
    row.arrow.Position = UDim2.new(0, offset, 0, 0)
    row.arrow.Text = arrowText or ""
    row.icon.Position = UDim2.new(0, offset + 16, 0.5, -9)
    row.name.Position = UDim2.new(0, offset + 46, 0, 0)
    row.info.Size = UDim2.new(0, infoWidth, 1, 0)
    row.info.Text = infoText or ""
    row.name.Size = UDim2.new(1, -(offset + 46 + infoWidth + 30), 1, 0)
    if not util.isInstance(item) then
        row.icon.Text = "ni"
        row.icon.TextColor3 = THEME.muted
        row.name.Text = "nil (getnilinstances)"
        row.name.TextColor3 = THEME.text
        row.badge.Text = ""
        return
    end
    local iconText, iconColor = util.icon(item)
    row.icon.Text = iconText
    row.icon.TextColor3 = iconColor
    row.name.Text = item.Name
    local score = security.quick(item)
    row.name.TextColor3 = score >= 5 and THEME.danger or (score >= 3 and THEME.suspicious or THEME.text)
    row.badge.Text = score >= 5 and "!!" or (score >= 3 and "!" or "")
    row.badge.TextColor3 = score >= 5 and THEME.danger or THEME.suspicious
end

function widgets.virtualList(parent, createRow, bindRow)
    local scroller = widgets.create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.panel,
        ScrollBarThickness = 5,
        CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y,
    }, parent)
    local list = { scroller = scroller, items = {}, pool = {} }
    function list.render()
        local viewHeight = scroller.AbsoluteSize.Y
        local first = math.floor(scroller.CanvasPosition.Y / ROW_HEIGHT) + 1
        local count = math.ceil(viewHeight / ROW_HEIGHT) + 2
        for slot = 1, count do
            local row = list.pool[slot]
            if not row then
                row = createRow(scroller)
                list.pool[slot] = row
            end
            local index = first + slot - 1
            local item = list.items[index]
            if item ~= nil then
                row.frame.Position = UDim2.new(0, 0, 0, (index - 1) * ROW_HEIGHT)
                row.frame.Visible = true
                row.index = index
                row.item = item
                bindRow(row, item, index)
            else
                row.frame.Visible = false
                row.item = nil
            end
        end
        for slot = count + 1, #list.pool do
            list.pool[slot].frame.Visible = false
            list.pool[slot].item = nil
        end
    end
    function list.setItems(items)
        list.items = items
        scroller.CanvasSize = UDim2.new(0, 0, 0, #items * ROW_HEIGHT)
        list.render()
    end
    function list.rowAt(position)
        for _, row in ipairs(list.pool) do
            if row.item ~= nil and row.frame.Visible and util.contains(row.frame, position) then
                return row
            end
        end
        return nil
    end
    util.connect(scroller:GetPropertyChangedSignal("CanvasPosition"), list.render)
    util.connect(scroller:GetPropertyChangedSignal("AbsoluteSize"), list.render)
    return list
end

gesture.current = nil
gesture.offsetY = 0

function gesture.calibrate(button, input)
    local inset = GuiService:GetGuiInset()
    local center = button.AbsolutePosition.Y + button.AbsoluteSize.Y / 2
    local raw = input.Position.Y
    if math.abs(raw + inset.Y - center) < math.abs(raw - center) then
        gesture.offsetY = inset.Y
    else
        gesture.offsetY = 0
    end
end

function gesture.point(input)
    return Vector2.new(input.Position.X, input.Position.Y + gesture.offsetY)
end

function gesture.attach(button, handlers)
    util.connect(button.InputBegan, function(input)
        local kind = input.UserInputType
        if kind == Enum.UserInputType.MouseButton2 then
            gesture.calibrate(button, input)
            handlers.context(gesture.point(input))
            return
        end
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
            return
        end
        gesture.calibrate(button, input)
        local press = {
            input = input,
            start = gesture.point(input),
            position = gesture.point(input),
            armed = false,
            dragging = false,
            cancelled = false,
            handlers = handlers,
            touch = kind == Enum.UserInputType.Touch,
        }
        gesture.current = press
        task.delay(LONG_PRESS_SECONDS, function()
            if gesture.current ~= press or press.cancelled or press.dragging then
                return
            end
            press.armed = true
            if handlers.lock then
                handlers.lock(true)
            end
        end)
    end)
end

function gesture.install()
    util.connect(UserInputService.InputChanged, function(input)
        local press = gesture.current
        if not press or press.cancelled then
            return
        end
        local kind = input.UserInputType
        local matches = (kind == Enum.UserInputType.MouseMovement and not press.touch) or input == press.input
        if not matches then
            return
        end
        press.position = gesture.point(input)
        if press.dragging then
            dnd.update(press.position)
            return
        end
        if (press.position - press.start).Magnitude < DRAG_THRESHOLD then
            return
        end
        if press.touch and not press.armed then
            press.cancelled = true
            gesture.current = nil
            return
        end
        local items = press.handlers.dragItems and press.handlers.dragItems()
        if not items or #items == 0 then
            press.cancelled = true
            return
        end
        press.dragging = true
        dnd.begin(items, press.position)
    end)
    util.connect(UserInputService.InputEnded, function(input)
        local press = gesture.current
        if not press then
            return
        end
        local matches = input == press.input or (input.UserInputType == Enum.UserInputType.MouseButton1 and not press.touch)
        if not matches then
            return
        end
        gesture.current = nil
        if press.handlers.lock then
            press.handlers.lock(false)
        end
        if press.cancelled then
            return
        end
        if press.dragging then
            dnd.finish(press.position)
            return
        end
        if press.armed then
            press.handlers.context(press.position)
            return
        end
        press.handlers.tap(press.position)
    end)
end

dnd.items = nil
dnd.providers = {}

function dnd.begin(items, position)
    dnd.items = items
    ui.ghost.Visible = true
    dnd.update(position)
end

function dnd.update(position)
    local origin = ui.gui.AbsolutePosition
    ui.ghost.Position = UDim2.fromOffset(position.X - origin.X + 14, position.Y - origin.Y + 14)
    local target = dnd.targetAt(position)
    local first = dnd.items[1]
    local name = util.isInstance(first) and first.Name or tostring(first)
    local suffix = #dnd.items > 1 and (" +" .. (#dnd.items - 1)) or ""
    ui.ghost.Text = name .. suffix .. (target and (" -> " .. target.label) or "")
    ui.ghost.BackgroundColor3 = target and THEME.buttonActive or THEME.button
end

function dnd.targetAt(position)
    for _, provider in ipairs(dnd.providers) do
        local zone = provider(position)
        if zone then
            return zone
        end
    end
    return nil
end

function dnd.finish(position)
    local target = dnd.targetAt(position)
    local items = dnd.items
    dnd.items = nil
    ui.ghost.Visible = false
    if target and items then
        target.drop(items)
    end
end
security.strong = util.wordSet({
    "anticheat", "antiexploit", "antihack", "exploit", "exploits", "exploiter", "cheat", "cheats", "cheater",
    "security", "sentinel", "watchdog", "integrity", "tamper", "honeypot", "adonis", "hdadmin", "violation", "banlist",
})
security.weak = util.wordSet({
    "ban", "banned", "kick", "flag", "flagged", "guard", "detect", "detector", "detection", "verify", "validator",
    "validate", "protect", "protection", "shield", "sanity", "report", "secure", "hack", "hacker", "heartbeat",
    "handshake", "token", "nonce", "checksum", "telemetry",
})
security.flagValues = util.wordSet({
    "banned", "flagged", "cheater", "strikes", "warnings", "suspicion", "violations", "exploiter", "kicked",
})

function security.quick(inst)
    local cached = app.suspicion[inst]
    if cached then
        return cached.score, cached.reasons
    end
    local score, reasons = 0, {}
    local function add(points, text)
        score = score + points
        reasons[#reasons + 1] = text
    end
    local name = inst.Name
    local strong = util.firstWord(name, security.strong)
    local weak = not strong and util.firstWord(name, security.weak)
    if strong then
        add(3, "name contains '" .. strong .. "'")
    elseif weak then
        add(1, "name contains '" .. weak .. "'")
    end
    local isRemote = REMOTE_CLASSES[inst.ClassName] == true
    if (isRemote or inst:IsA("LuaSourceContainer")) and util.looksRandom(name) then
        add(2, "randomized name")
    end
    if isRemote and (strong or weak) then
        add(1, "remote with a security-like name")
    end
    if inst:IsA("ValueBase") and util.firstWord(name, security.flagValues) then
        add(2, "flag-like value object")
    end
    if inst.Parent == nil then
        add(2, "parent is nil")
    end
    local findings = util.dumpFindings()
    if findings and findings.acScripts and inst:IsA("LuaSourceContainer") then
        local record = findings.acScripts[util.fullName(inst)]
        if record and record.confidence and record.confidence ~= "LOW" then
            add(record.confidence == "HIGH" and 4 or 2, "dump anti-cheat analysis: " .. record.confidence)
        end
    end
    local deep = app.deepScores[inst]
    if deep then
        add(deep.score, deep.text)
    end
    app.suspicion[inst] = { score = score, reasons = reasons }
    return score, reasons
end

function security.resetCache()
    app.suspicion = setmetatable({}, { __mode = "k" })
end

filters.chips = {
    { "All", function()
        return true
    end },
    { "Scripts", function(inst)
        return inst:IsA("LuaSourceContainer")
    end },
    { "Remotes", function(inst)
        return REMOTE_CLASSES[inst.ClassName] == true
    end },
    { "Parts", function(inst)
        return inst:IsA("BasePart")
    end },
    { "GUI", function(inst)
        return inst:IsA("GuiObject") or inst:IsA("LayerCollector")
    end },
    { "Values", function(inst)
        return inst:IsA("ValueBase")
    end },
    { "Models", function(inst)
        return inst:IsA("Model") or inst:IsA("Folder")
    end },
    { "Prompts", function(inst)
        return inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") or inst:IsA("TouchTransmitter")
    end },
    { "Suspicious", function(inst)
        return security.quick(inst) >= 3
    end },
}

function filters.parse(query)
    local spec = { terms = {}, classes = {}, names = {}, tags = {}, attrs = {}, props = {}, empty = true }
    for token in tostring(query):gmatch("%S+") do
        spec.empty = false
        local key, value = token:match("^(%a+):(.+)$")
        key = key and key:lower()
        if key == "class" or key == "c" then
            spec.classes[#spec.classes + 1] = value
        elseif key == "name" or key == "n" then
            spec.names[#spec.names + 1] = value:lower()
        elseif key == "tag" then
            spec.tags[#spec.tags + 1] = value
        elseif key == "attr" then
            spec.attrs[#spec.attrs + 1] = value
        elseif key == "prop" then
            local propName, propValue = value:match("^([%w_]+)=(.*)$")
            if propName then
                spec.props[#spec.props + 1] = { propName, propValue:lower() }
            end
        else
            spec.terms[#spec.terms + 1] = token:lower()
        end
    end
    return spec
end

function filters.matches(inst, spec)
    if spec.empty then
        return true
    end
    local lowered = inst.Name:lower()
    for _, term in ipairs(spec.terms) do
        if not lowered:find(term, 1, true) then
            return false
        end
    end
    for _, term in ipairs(spec.names) do
        if not lowered:find(term, 1, true) then
            return false
        end
    end
    for _, className in ipairs(spec.classes) do
        local byName = inst.ClassName:lower():find(className:lower(), 1, true) ~= nil
        local okIsA, isA = pcall(inst.IsA, inst, className)
        if not (byName or (okIsA and isA)) then
            return false
        end
    end
    for _, tag in ipairs(spec.tags) do
        if not CollectionService:HasTag(inst, tag) then
            return false
        end
    end
    for _, attribute in ipairs(spec.attrs) do
        if inst:GetAttribute(attribute) == nil then
            return false
        end
    end
    for _, pair in ipairs(spec.props) do
        local ok, value = pcall(function()
            return inst[pair[1]]
        end)
        if not ok or tostring(value):lower() ~= pair[2] then
            return false
        end
    end
    return true
end

function filters.isClientSide(inst)
    if inst.Parent == nil or inst == localPlayer or inst == CoreGui then
        return true
    end
    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui and inst:IsDescendantOf(playerGui) then
        return true
    end
    local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
    if playerScripts and inst:IsDescendantOf(playerScripts) then
        return true
    end
    if inst:IsDescendantOf(CoreGui) then
        return true
    end
    local camera = workspace.CurrentCamera
    return camera ~= nil and (inst == camera or inst:IsDescendantOf(camera))
end

function filters.viewAllows(inst)
    if app.viewMode == "All" then
        return true
    end
    local client = filters.isClientSide(inst)
    if app.viewMode == "Client" then
        return client
    end
    return not client
end

function filters.accepts(inst, spec)
    if not filters.viewAllows(inst) then
        return false
    end
    for _, chip in ipairs(filters.chips) do
        if chip[1] == app.chip then
            if not chip[2](inst) then
                return false
            end
            break
        end
    end
    return filters.matches(inst, spec)
end

function nav.children(location)
    if location == NIL_ROOT then
        local getter = util.globalFn("getnilinstances")
        if type(getter) ~= "function" then
            return {}
        end
        local ok, list = pcall(getter)
        return ok and type(list) == "table" and list or {}
    end
    local ok, list = pcall(function()
        return location:GetChildren()
    end)
    return ok and list or {}
end

function nav.services()
    local list = {}
    for _, service in ipairs(game:GetChildren()) do
        list[#list + 1] = service
    end
    table.sort(list, function(a, b)
        local aFirst, bFirst = a == workspace, b == workspace
        if aFirst ~= bFirst then
            return aFirst
        end
        return a.Name:lower() < b.Name:lower()
    end)
    return list
end

function nav.descendants(location, limit)
    local cap = limit or DEEP_SEARCH_LIMIT
    local result = {}
    if location == NIL_ROOT then
        return nav.children(NIL_ROOT)
    end
    local roots = location == game and nav.services() or { location }
    for _, root in ipairs(roots) do
        local ok, list = pcall(function()
            return root:GetDescendants()
        end)
        if ok then
            if location == game then
                result[#result + 1] = root
            end
            for _, inst in ipairs(list) do
                result[#result + 1] = inst
                if #result >= cap then
                    return result
                end
            end
        end
    end
    return result
end

function nav.sort(items)
    local mode = app.sortMode
    if mode == "Raw" then
        return
    end
    local function nameOf(item)
        return util.isInstance(item) and item.Name:lower() or "~"
    end
    if mode == "Class" then
        table.sort(items, function(a, b)
            local classA = util.isInstance(a) and a.ClassName or "~"
            local classB = util.isInstance(b) and b.ClassName or "~"
            if classA ~= classB then
                return classA < classB
            end
            return nameOf(a) < nameOf(b)
        end)
        return
    end
    if mode == "Kids" then
        local counts = {}
        for _, item in ipairs(items) do
            counts[item] = util.isInstance(item) and util.childCount(item) or -1
        end
        table.sort(items, function(a, b)
            if counts[a] ~= counts[b] then
                return counts[a] > counts[b]
            end
            return nameOf(a) < nameOf(b)
        end)
        return
    end
    table.sort(items, function(a, b)
        return nameOf(a) < nameOf(b)
    end)
end

function nav.items(tab)
    local location = tab.current
    local spec = filters.parse(tab.query)
    local items = {}
    if location == game then
        local clientServices = { Players = true, CoreGui = true, Workspace = true }
        for _, service in ipairs(nav.services()) do
            local allowed = true
            if app.viewMode == "Client" then
                allowed = clientServices[service.ClassName] == true
            elseif app.viewMode == "Server" then
                allowed = service ~= CoreGui
            end
            if allowed and filters.matches(service, spec) then
                items[#items + 1] = service
            end
        end
        if spec.empty or ("nil"):find(spec.terms[1] or "", 1, true) then
            items[#items + 1] = NIL_ROOT
        end
        return items
    end
    for _, child in ipairs(nav.children(location)) do
        if filters.accepts(child, spec) then
            items[#items + 1] = child
        end
    end
    nav.sort(items)
    return items
end

function nav.title(location)
    if location == game then
        return "game"
    end
    return util.label(location)
end

function nav.chain(location)
    local chain = { game }
    if location == game then
        return chain
    end
    if location == NIL_ROOT then
        chain[2] = NIL_ROOT
        return chain
    end
    local reversed, current = {}, location
    while current and current ~= game do
        reversed[#reversed + 1] = current
        current = current.Parent
    end
    if current ~= game then
        chain[2] = NIL_ROOT
    end
    for index = #reversed, 1, -1 do
        chain[#chain + 1] = reversed[index]
    end
    return chain
end

function nav.go(tab, location, historyMove)
    if tab.current == location then
        return
    end
    if not historyMove then
        tab.back[#tab.back + 1] = tab.current
        tab.forward = {}
    end
    tab.current = location
    tab.selected = {}
    tab.primary = nil
    tab.anchor = nil
    tab.query = ""
    app.searchResults = nil
    app.searchToken = app.searchToken + 1
    app.refresh()
end

function nav.back(tab)
    local target = table.remove(tab.back)
    if not target then
        return
    end
    tab.forward[#tab.forward + 1] = tab.current
    nav.go(tab, target, true)
end

function nav.forward(tab)
    local target = table.remove(tab.forward)
    if not target then
        return
    end
    tab.back[#tab.back + 1] = tab.current
    nav.go(tab, target, true)
end

function nav.up(tab)
    local location = tab.current
    if location == game then
        return
    end
    if location == NIL_ROOT then
        nav.go(tab, game)
        return
    end
    nav.go(tab, location.Parent or NIL_ROOT)
end

function app.newTab(location)
    local tab = { current = location or game, back = {}, forward = {}, selected = {}, primary = nil, anchor = nil, query = "" }
    app.tabs[#app.tabs + 1] = tab
    return tab
end

function app.closeTab(tab)
    if #app.tabs <= 1 then
        return
    end
    for index, candidate in ipairs(app.tabs) do
        if candidate == tab then
            table.remove(app.tabs, index)
            break
        end
    end
    if app.activeTab == tab then
        app.activeTab = app.tabs[#app.tabs]
    end
    app.refresh()
end

function app.selectedInstances()
    local tab = app.activeTab
    local result = {}
    for item in pairs(tab.selected) do
        if util.isInstance(item) then
            result[#result + 1] = item
        end
    end
    table.sort(result, function(a, b)
        return util.fullName(a) < util.fullName(b)
    end)
    return result
end

function app.primaryInstance()
    local primary = app.activeTab and app.activeTab.primary
    if util.isInstance(primary) then
        return primary
    end
    return nil
end

function app.modifiers()
    return {
        multi = app.multi or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl),
        range = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift),
    }
end

function app.select(item, index, modifiers)
    local tab = app.activeTab
    if modifiers.range and tab.anchor and index then
        local from, to = math.min(tab.anchor, index), math.max(tab.anchor, index)
        if not modifiers.multi then
            tab.selected = {}
        end
        for position = from, to do
            local candidate = app.listItems[position]
            if candidate ~= nil then
                tab.selected[candidate] = true
            end
        end
        tab.primary = item
    elseif modifiers.multi then
        if tab.selected[item] then
            tab.selected[item] = nil
            if tab.primary == item then
                tab.primary = next(tab.selected)
            end
        else
            tab.selected[item] = true
            tab.primary = item
        end
        tab.anchor = index
    else
        tab.selected = { [item] = true }
        tab.primary = item
        tab.anchor = index
    end
    app.onSelectionChanged()
end

function app.selectOnly(item)
    local tab = app.activeTab
    tab.selected = { [item] = true }
    tab.primary = item
    app.onSelectionChanged()
end

function app.onSelectionChanged()
    listView.list.render()
    treeView.list.render()
    detail.refresh()
    app.updateStatus()
end

function app.notify(text)
    app.messageToken = app.messageToken + 1
    local token = app.messageToken
    if ui.message then
        ui.message.Text = text
    end
    task.delay(4, function()
        if app.messageToken == token and ui.message then
            ui.message.Text = ""
        end
    end)
end

function app.countDescendants(location)
    if not util.isInstance(location) then
        return nil
    end
    local ok, count = pcall(function()
        return #location:GetDescendants()
    end)
    return ok and count or nil
end

function app.updateStatus()
    local tab = app.activeTab
    if not tab or not ui.statusText then
        return
    end
    local selectedCount = 0
    for _ in pairs(tab.selected) do
        selectedCount = selectedCount + 1
    end
    local suspicious = 0
    for index = 1, math.min(#app.listItems, 2000) do
        local item = app.listItems[index]
        if util.isInstance(item) and security.quick(item) >= 3 then
            suspicious = suspicious + 1
        end
    end
    local parts = {
        string.format("%d items", #app.listItems),
        string.format("%d selected", selectedCount),
        app.descendantCount and string.format("%d inside", app.descendantCount) or nil,
        string.format("view %s", app.viewMode),
        suspicious > 0 and string.format("%d suspicious", suspicious) or nil,
        #app.clipboard > 0 and string.format("clip %d%s", #app.clipboard, app.clipboardCut and " (cut)" or "") or nil,
        #app.targets > 0 and string.format("targets %d", #app.targets) or nil,
        monitor.active and "monitor on" or nil,
    }
    local visible = {}
    for index = 1, 8 do
        if parts[index] then
            visible[#visible + 1] = parts[index]
        end
    end
    ui.statusText.Text = table.concat(visible, "  |  ")
end

function app.watchLocation()
    for _, connection in ipairs(app.locationConnections) do
        connection:Disconnect()
    end
    app.locationConnections = {}
    local location = app.activeTab.current
    if not util.isInstance(location) then
        return
    end
    app.locationConnections[1] = location.ChildAdded:Connect(app.requestRefresh)
    app.locationConnections[2] = location.ChildRemoved:Connect(app.requestRefresh)
end

function app.requestRefresh()
    if app.refreshPending or not app.alive then
        return
    end
    app.refreshPending = true
    task.delay(REFRESH_DELAY, function()
        if app.refreshPending then
            app.refresh()
        end
    end)
end

function app.refresh()
    app.refreshPending = false
    local tab = app.activeTab
    if not tab or not app.alive then
        return
    end
    if app.descendantLocation ~= tab.current then
        app.descendantLocation = tab.current
        app.descendantCount = tab.current ~= game and app.countDescendants(tab.current) or nil
    end
    ui.renderTabs()
    ui.renderBreadcrumb()
    ui.syncSearch()
    ui.syncToolbar()
    listView.refresh()
    treeView.refresh()
    app.watchLocation()
    detail.refresh()
    app.updateStatus()
end

function listView.items(tab)
    if app.searchResults then
        return app.searchResults
    end
    return nav.items(tab)
end

function listView.refresh()
    local tab = app.activeTab
    app.listItems = listView.items(tab)
    listView.list.setItems(app.listItems)
end

function listView.bind(row, item, index)
    local tab = app.activeTab
    local selected = tab.selected[item] == true
    row.frame.BackgroundColor3 = selected and THEME.selected or (index % 2 == 0 and THEME.panelAlt or THEME.panel)
    local infoText, arrowText
    if util.isInstance(item) then
        local kids = util.childCount(item)
        infoText = item.ClassName .. (kids > 0 and (" (" .. kids .. ")") or "")
        if app.searchResults then
            infoText = item.Parent and item.Parent.Name or "nil"
        end
        arrowText = kids > 0 and ">" or ""
    else
        arrowText = ">"
    end
    if ui.main.AbsoluteSize.X < 300 then
        infoText = nil
    end
    widgets.fillRow(row, item, 0, infoText, arrowText)
end

function listView.dragItems(row)
    local tab = app.activeTab
    if row.item == nil then
        return nil
    end
    if not tab.selected[row.item] then
        app.selectOnly(row.item)
    end
    local items = app.selectedInstances()
    return #items > 0 and items or nil
end

function listView.createRow(parent)
    local row = widgets.createRow(parent)
    gesture.attach(row.button, {
        tap = function()
            listView.tap(row)
        end,
        context = function(position)
            listView.context(row, position)
        end,
        dragItems = function()
            return listView.dragItems(row)
        end,
        lock = function(locked)
            listView.list.scroller.ScrollingEnabled = not locked
        end,
    })
    return row
end

function listView.tap(row)
    local item = row.item
    if item == nil then
        return
    end
    local now = os.clock()
    local last = app.lastTap
    if last.item == item and now - last.time < DOUBLE_TAP_SECONDS then
        app.lastTap = { item = nil, time = 0 }
        actions.open(item)
        return
    end
    app.lastTap = { item = item, time = now }
    app.select(item, row.index, app.modifiers())
end

function listView.context(row, position)
    local item = row.item
    if item == nil then
        return
    end
    if not app.activeTab.selected[item] then
        app.selectOnly(item)
    end
    menu.show(actions.entries(), position)
end

function listView.dropAt(position)
    if not ui.main.Visible or not util.contains(ui.main, position) then
        return nil
    end
    local row = listView.list.rowAt(position)
    if row and util.isInstance(row.item) then
        local target = row.item
        return {
            label = target.Name,
            drop = function(items)
                actions.moveInto(items, target)
            end,
        }
    end
    local current = app.activeTab.current
    if util.isInstance(current) then
        return {
            label = current.Name,
            drop = function(items)
                actions.moveInto(items, current)
            end,
        }
    end
    return nil
end

function listView.deepSearch(tab)
    app.searchToken = app.searchToken + 1
    local token = app.searchToken
    local spec = filters.parse(tab.query)
    if spec.empty or not app.deep then
        app.searchResults = nil
        app.refresh()
        return
    end
    app.searchResults = {}
    app.refresh()
    task.spawn(function()
        local results = {}
        local source = nav.descendants(tab.current)
        for index, inst in ipairs(source) do
            if app.searchToken ~= token or not app.alive then
                return
            end
            if filters.accepts(inst, spec) then
                results[#results + 1] = inst
            end
            if index % YIELD_EVERY == 0 then
                app.searchResults = results
                listView.refresh()
                task.wait()
            end
        end
        app.searchResults = results
        listView.refresh()
        app.updateStatus()
        app.notify(string.format("search finished: %d results from %d objects", #results, #source))
    end)
end

function app.searchChanged(text)
    local tab = app.activeTab
    if tab.query == text then
        return
    end
    tab.query = text
    app.searchToken = app.searchToken + 1
    local token = app.searchToken
    task.delay(0.18, function()
        if app.searchToken ~= token or not app.alive then
            return
        end
        if app.deep then
            listView.deepSearch(tab)
            return
        end
        app.searchResults = nil
        listView.refresh()
        app.updateStatus()
    end)
end

function treeView.build()
    local entries = {}
    local function visit(node, depth)
        entries[#entries + 1] = { node = node, depth = depth }
        if not app.treeExpanded[node] then
            return
        end
        local children = nav.children(node)
        table.sort(children, function(a, b)
            return a.Name:lower() < b.Name:lower()
        end)
        local shown = 0
        for _, child in ipairs(children) do
            if filters.viewAllows(child) and util.childCount(child) > 0 then
                shown = shown + 1
                if shown > TREE_CHILD_LIMIT then
                    entries[#entries + 1] = { more = #children, depth = depth + 1 }
                    break
                end
                visit(child, depth + 1)
            end
        end
    end
    for _, service in ipairs(nav.services()) do
        if app.viewMode ~= "Server" or service ~= CoreGui then
            visit(service, 0)
        end
    end
    visit(NIL_ROOT, 0)
    return entries
end

function treeView.expandPath(location)
    if not util.isInstance(location) then
        return
    end
    local current = location.Parent
    while current and current ~= game do
        app.treeExpanded[current] = true
        current = current.Parent
    end
end

function treeView.refresh()
    local tab = app.activeTab
    treeView.expandPath(tab.current)
    local entries = treeView.build()
    treeView.entries = entries
    treeView.list.setItems(entries)
    for index, entry in ipairs(entries) do
        if entry.node == tab.current then
            local scroller = treeView.list.scroller
            local top = (index - 1) * ROW_HEIGHT
            if top < scroller.CanvasPosition.Y or top > scroller.CanvasPosition.Y + scroller.AbsoluteSize.Y - ROW_HEIGHT then
                scroller.CanvasPosition = Vector2.new(0, math.max(0, top - ROW_HEIGHT * 2))
            end
            break
        end
    end
end

function treeView.bind(row, entry, index)
    local tab = app.activeTab
    if entry.more then
        row.frame.BackgroundColor3 = THEME.panel
        row.arrow.Text = ""
        row.icon.Text = ""
        row.icon.BackgroundTransparency = 1
        row.name.Position = UDim2.new(0, entry.depth * 12 + 46, 0, 0)
        row.name.Text = "... " .. entry.more .. " children, open to see all"
        row.name.TextColor3 = THEME.muted
        row.info.Text = ""
        row.badge.Text = ""
        return
    end
    row.icon.BackgroundTransparency = 0
    local node = entry.node
    local current = node == tab.current
    row.frame.BackgroundColor3 = current and THEME.selected or THEME.panel
    local expandable = node == NIL_ROOT or util.childCount(node) > 0
    local arrow = ""
    if expandable then
        arrow = app.treeExpanded[node] and "v" or ">"
    end
    widgets.fillRow(row, node, entry.depth, nil, arrow)
end

function treeView.createRow(parent)
    local row = widgets.createRow(parent)
    gesture.attach(row.button, {
        tap = function(position)
            local entry = row.item
            if not entry or entry.more then
                return
            end
            local node = entry.node
            local arrowLimit = row.frame.AbsolutePosition.X + entry.depth * 12 + 18
            if position.X <= arrowLimit then
                app.treeExpanded[node] = not app.treeExpanded[node]
                treeView.refresh()
                return
            end
            app.treeExpanded[node] = true
            nav.go(app.activeTab, node)
        end,
        context = function(position)
            local entry = row.item
            if not entry or entry.more or not util.isInstance(entry.node) then
                return
            end
            app.selectOnly(entry.node)
            menu.show(actions.entries(), position)
        end,
        dragItems = function()
            local entry = row.item
            if entry and util.isInstance(entry.node) then
                return { entry.node }
            end
            return nil
        end,
        lock = function(locked)
            treeView.list.scroller.ScrollingEnabled = not locked
        end,
    })
    return row
end

function treeView.dropAt(position)
    if not ui.sidebar.Visible or not util.contains(ui.sidebar, position) then
        return nil
    end
    local row = treeView.list.rowAt(position)
    if row and row.item and not row.item.more and util.isInstance(row.item.node) then
        local target = row.item.node
        return {
            label = target.Name,
            drop = function(items)
                actions.moveInto(items, target)
            end,
        }
    end
    return nil
end
function widgets.smallButton(parent, text, width, callback)
    local button = widgets.create("TextButton", {
        Size = UDim2.new(0, width, 1, -6),
        BackgroundColor3 = THEME.button,
        Text = text,
    }, parent)
    widgets.corner(button, 5)
    button.Activated:Connect(callback)
    return button
end

props.groups = {
    { "Instance", { "Name", "ClassName", "Parent", "Archivable" } },
    { "BasePart", { "Position", "Orientation", "Size", "CFrame", "Anchored", "CanCollide", "CanTouch", "CanQuery", "Transparency", "Color", "Material", "Massless", "Locked", "CastShadow", "Reflectance", "AssemblyLinearVelocity", "AssemblyAngularVelocity", "CollisionGroup" } },
    { "Part", { "Shape" } },
    { "MeshPart", { "MeshId", "TextureID" } },
    { "Model", { "PrimaryPart", "WorldPivot" } },
    { "Humanoid", { "Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "HipHeight", "UseJumpPower", "AutoRotate", "Sit", "PlatformStand", "DisplayName", "RigType" } },
    { "ValueBase", { "Value" } },
    { "BaseScript", { "Disabled", "Enabled", "RunContext" } },
    { "ProximityPrompt", { "ActionText", "ObjectText", "HoldDuration", "MaxActivationDistance", "Enabled", "RequiresLineOfSight", "KeyboardKeyCode", "GamepadKeyCode", "Exclusivity", "Style" } },
    { "ClickDetector", { "MaxActivationDistance", "CursorIcon" } },
    { "GuiObject", { "Visible", "Position", "Size", "AnchorPoint", "BackgroundColor3", "BackgroundTransparency", "ZIndex", "LayoutOrder", "Active", "AbsolutePosition", "AbsoluteSize" } },
    { "TextLabel", { "Text", "TextColor3", "TextSize", "Font", "TextTransparency" } },
    { "TextButton", { "Text", "TextColor3", "TextSize", "Font", "TextTransparency" } },
    { "TextBox", { "Text", "PlaceholderText", "TextColor3", "TextSize", "Font" } },
    { "ImageLabel", { "Image", "ImageColor3", "ImageTransparency" } },
    { "ImageButton", { "Image", "ImageColor3", "ImageTransparency" } },
    { "LayerCollector", { "Enabled" } },
    { "ScreenGui", { "DisplayOrder", "ResetOnSpawn", "IgnoreGuiInset" } },
    { "Sound", { "SoundId", "Volume", "Playing", "Looped", "PlaybackSpeed", "TimePosition" } },
    { "Attachment", { "Position", "WorldPosition", "CFrame" } },
    { "Tool", { "Enabled", "CanBeDropped", "RequiresHandle", "ToolTip", "Grip" } },
    { "Light", { "Brightness", "Color", "Enabled", "Range" } },
    { "Decal", { "Texture", "Color3", "Transparency", "Face" } },
    { "BodyVelocity", { "Velocity", "MaxForce", "P" } },
    { "BodyPosition", { "Position", "MaxForce", "D", "P" } },
    { "BodyGyro", { "CFrame", "MaxTorque", "D", "P" } },
    { "BodyForce", { "Force" } },
    { "LinearVelocity", { "VectorVelocity", "MaxForce", "Enabled" } },
    { "Player", { "DisplayName", "UserId", "Team", "TeamColor", "AccountAge", "Character", "RespawnLocation", "Neutral" } },
    { "Camera", { "CFrame", "FieldOfView", "CameraType", "CameraSubject", "Focus" } },
    { "Lighting", { "Ambient", "Brightness", "ClockTime", "FogEnd", "FogStart", "GlobalShadows", "OutdoorAmbient", "TimeOfDay" } },
    { "Workspace", { "Gravity", "FallenPartsDestroyHeight", "StreamingEnabled", "CurrentCamera" } },
    { "WeldConstraint", { "Part0", "Part1", "Enabled" } },
    { "Constraint", { "Enabled", "Attachment0", "Attachment1" } },
    { "Highlight", { "FillColor", "OutlineColor", "FillTransparency", "OutlineTransparency", "Enabled", "Adornee" } },
    { "Animation", { "AnimationId" } },
}

props.readOnly = { ClassName = true, AbsolutePosition = true, AbsoluteSize = true, AccountAge = true, UserId = true, RigType = true }

function props.number(value)
    if value == math.floor(value) and math.abs(value) < 1e15 then
        return string.format("%d", value)
    end
    return (string.format("%.4f", value):gsub("0+$", ""):gsub("%.$", ""))
end

function props.numbers(text)
    local list = {}
    for token in text:gmatch("-?%d+%.?%d*") do
        list[#list + 1] = tonumber(token)
    end
    return list
end

function props.format(value)
    local kind = typeof(value)
    if kind == "nil" then
        return "nil"
    elseif kind == "string" then
        return value
    elseif kind == "number" then
        return props.number(value)
    elseif kind == "boolean" then
        return tostring(value)
    elseif kind == "Instance" then
        return util.fullName(value)
    elseif kind == "Vector3" then
        return string.format("%s, %s, %s", props.number(value.X), props.number(value.Y), props.number(value.Z))
    elseif kind == "Vector2" then
        return string.format("%s, %s", props.number(value.X), props.number(value.Y))
    elseif kind == "Color3" then
        return string.format("%d, %d, %d", math.round(value.R * 255), math.round(value.G * 255), math.round(value.B * 255))
    elseif kind == "UDim2" then
        return string.format("%s, %s, %s, %s", props.number(value.X.Scale), props.number(value.X.Offset), props.number(value.Y.Scale), props.number(value.Y.Offset))
    elseif kind == "UDim" then
        return string.format("%s, %s", props.number(value.Scale), props.number(value.Offset))
    elseif kind == "CFrame" then
        local rx, ry, rz = value:ToOrientation()
        return string.format(
            "%s, %s, %s | %s, %s, %s",
            props.number(value.X), props.number(value.Y), props.number(value.Z),
            props.number(math.deg(rx)), props.number(math.deg(ry)), props.number(math.deg(rz))
        )
    elseif kind == "BrickColor" then
        return value.Name
    elseif kind == "NumberRange" then
        return string.format("%s, %s", props.number(value.Min), props.number(value.Max))
    end
    return tostring(value)
end

function props.parse(old, text)
    local kind = typeof(old)
    if kind == "string" then
        return text
    elseif kind == "number" then
        return tonumber(text)
    elseif kind == "boolean" then
        local lowered = text:lower()
        if lowered == "true" or lowered == "1" or lowered == "yes" then
            return true
        end
        if lowered == "false" or lowered == "0" or lowered == "no" then
            return false
        end
        return nil
    elseif kind == "EnumItem" then
        local wanted = text:match("([%w_]+)%s*$")
        for _, item in ipairs(old.EnumType:GetEnumItems()) do
            if item.Name == wanted or tostring(item.Value) == wanted then
                return item
            end
        end
        return nil
    elseif kind == "BrickColor" then
        local ok, color = pcall(BrickColor.new, text)
        return ok and color or nil
    end
    local numbers = props.numbers(text)
    if kind == "Vector3" and #numbers >= 3 then
        return Vector3.new(numbers[1], numbers[2], numbers[3])
    elseif kind == "Vector2" and #numbers >= 2 then
        return Vector2.new(numbers[1], numbers[2])
    elseif kind == "Color3" and #numbers >= 3 then
        local scale = (numbers[1] > 1 or numbers[2] > 1 or numbers[3] > 1) and 255 or 1
        return Color3.new(numbers[1] / scale, numbers[2] / scale, numbers[3] / scale)
    elseif kind == "UDim2" and #numbers >= 4 then
        return UDim2.new(numbers[1], numbers[2], numbers[3], numbers[4])
    elseif kind == "UDim" and #numbers >= 2 then
        return UDim.new(numbers[1], numbers[2])
    elseif kind == "NumberRange" and #numbers >= 2 then
        return NumberRange.new(numbers[1], numbers[2])
    elseif kind == "CFrame" then
        if #numbers >= 12 then
            return CFrame.new(table.unpack(numbers, 1, 12))
        elseif #numbers >= 6 then
            return CFrame.new(numbers[1], numbers[2], numbers[3]) * CFrame.Angles(math.rad(numbers[4]), math.rad(numbers[5]), math.rad(numbers[6]))
        elseif #numbers >= 3 then
            return CFrame.new(numbers[1], numbers[2], numbers[3]) * old.Rotation
        end
    end
    return nil
end

function props.resolvePath(text)
    local trimmed = util.trim(text)
    if trimmed == "" or trimmed:lower() == "nil" then
        return nil, true
    end
    local resolved = scriptTools.resolveExpression(trimmed, nil, {})
    if util.isInstance(resolved) then
        return resolved, true
    end
    local current = game
    for segment in trimmed:gmatch("[^%.]+") do
        if not (segment == "game" and current == game) then
            local child = current:FindFirstChild(segment)
            if not child and current == game then
                local ok, service = pcall(game.GetService, game, segment)
                child = ok and service or nil
            end
            if not child then
                return nil, false
            end
            current = child
        end
    end
    return current, current ~= game
end

function props.collect(inst)
    local names, seen = {}, {}
    for _, group in ipairs(props.groups) do
        local okIsA, isA = pcall(inst.IsA, inst, group[1])
        if okIsA and isA then
            for _, name in ipairs(group[2]) do
                if not seen[name] then
                    seen[name] = true
                    names[#names + 1] = name
                end
            end
        end
    end
    local getter = util.globalFn("getproperties")
    if type(getter) == "function" then
        local ok, map = pcall(getter, inst)
        if ok and type(map) == "table" then
            local extra = {}
            for name in pairs(map) do
                if type(name) == "string" and not seen[name] then
                    extra[#extra + 1] = name
                end
            end
            table.sort(extra)
            for _, name in ipairs(extra) do
                seen[name] = true
                names[#names + 1] = name
            end
        end
    end
    local rows = {}
    for _, name in ipairs(names) do
        local ok, value = pcall(function()
            return inst[name]
        end)
        if ok then
            rows[#rows + 1] = { name = name, value = value }
        end
    end
    return rows
end

function props.apply(name, text)
    local targets = app.selectedInstances()
    local primary = app.primaryInstance()
    if not primary or #targets == 0 then
        return
    end
    local okRead, old = pcall(function()
        return primary[name]
    end)
    if not okRead then
        return
    end
    local value, valid
    if util.isInstance(old) or old == nil then
        value, valid = props.resolvePath(text)
    else
        value = props.parse(old, text)
        valid = value ~= nil
    end
    if not valid then
        app.notify("invalid value for " .. name)
        return
    end
    local changed = 0
    for _, inst in ipairs(targets) do
        local ok = pcall(function()
            inst[name] = value
        end)
        if ok then
            changed = changed + 1
        end
    end
    app.notify(changed > 0 and string.format("%s set on %d object(s)", name, changed) or ("could not set " .. name))
    if name == "Name" or name == "Parent" then
        security.resetCache()
        app.requestRefresh()
    end
end

function props.clear()
    for _, child in ipairs(ui.propsList:GetChildren()) do
        if not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

function props.section(text)
    widgets.create("TextLabel", {
        Size = UDim2.new(1, -8, 0, 22),
        Text = text,
        Font = Enum.Font.GothamBold,
        TextColor3 = THEME.accent,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, ui.propsList)
end

function props.message(text)
    widgets.create("TextLabel", {
        Size = UDim2.new(1, -8, 0, 40),
        Text = text,
        TextColor3 = THEME.muted,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, ui.propsList)
end

function props.row(name, valueText, editable, onCommit, onTap)
    local frame = widgets.create("Frame", {
        Size = UDim2.new(1, -8, 0, 28),
        BackgroundColor3 = THEME.panelAlt,
    }, ui.propsList)
    widgets.create("TextLabel", {
        Size = UDim2.new(0.38, 0, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        Text = name,
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, frame)
    if onTap then
        local button = widgets.create("TextButton", {
            Size = UDim2.new(0.62, -8, 1, -6),
            Position = UDim2.new(0.38, 0, 0, 3),
            BackgroundColor3 = THEME.button,
            Text = valueText,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, frame)
        widgets.corner(button, 4)
        button.Activated:Connect(onTap)
        return frame
    end
    local box = widgets.create("TextBox", {
        Size = UDim2.new(0.62, -8, 1, -6),
        Position = UDim2.new(0.38, 0, 0, 3),
        BackgroundColor3 = editable and THEME.button or THEME.window,
        Text = valueText,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        TextEditable = editable,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, frame)
    widgets.corner(box, 4)
    if editable and onCommit then
        box.FocusLost:Connect(function(enterPressed)
            if enterPressed then
                onCommit(box.Text)
            else
                box.Text = valueText
            end
        end)
    end
    return frame
end

function props.attributeRows(primary)
    props.section("Attributes")
    local attributes = primary:GetAttributes()
    local names = {}
    for name in pairs(attributes) do
        names[#names + 1] = name
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local old = attributes[name]
        props.row(name, props.format(old), true, function(text)
            local value = props.parse(old, text)
            if value == nil then
                app.notify("invalid attribute value")
                return
            end
            for _, inst in ipairs(app.selectedInstances()) do
                inst:SetAttribute(name, value)
            end
            props.rebuild()
        end)
    end
    local frame = widgets.create("Frame", {
        Size = UDim2.new(1, -8, 0, 28),
        BackgroundColor3 = THEME.panelAlt,
    }, ui.propsList)
    local nameBox = widgets.create("TextBox", {
        Size = UDim2.new(0.34, 0, 1, -6),
        Position = UDim2.new(0, 4, 0, 3),
        BackgroundColor3 = THEME.button,
        PlaceholderText = "attribute",
        Text = "",
        ClearTextOnFocus = false,
    }, frame)
    local valueBox = widgets.create("TextBox", {
        Size = UDim2.new(0.34, 0, 1, -6),
        Position = UDim2.new(0.34, 8, 0, 3),
        BackgroundColor3 = THEME.button,
        PlaceholderText = "value",
        Text = "",
        ClearTextOnFocus = false,
    }, frame)
    local addButton = widgets.create("TextButton", {
        Size = UDim2.new(0.3, -16, 1, -6),
        Position = UDim2.new(0.68, 12, 0, 3),
        BackgroundColor3 = THEME.buttonActive,
        Text = "Add",
    }, frame)
    widgets.corner(nameBox, 4)
    widgets.corner(valueBox, 4)
    widgets.corner(addButton, 4)
    addButton.Activated:Connect(function()
        local name = util.trim(nameBox.Text)
        if name == "" then
            return
        end
        local text = util.trim(valueBox.Text)
        local value = tonumber(text)
        if value == nil then
            value = text:lower() == "true" and true or (text:lower() == "false" and false or text)
        end
        for _, inst in ipairs(app.selectedInstances()) do
            inst:SetAttribute(name, value)
        end
        props.rebuild()
    end)
end

function props.tagRow(primary)
    props.section("Tags")
    local tags = CollectionService:GetTags(primary)
    table.sort(tags)
    props.row("Tags", table.concat(tags, ", "), true, function(text)
        local wanted = {}
        for tag in text:gmatch("[^,%s]+") do
            wanted[tag] = true
        end
        for _, inst in ipairs(app.selectedInstances()) do
            for _, tag in ipairs(CollectionService:GetTags(inst)) do
                if not wanted[tag] then
                    CollectionService:RemoveTag(inst, tag)
                end
            end
            for tag in pairs(wanted) do
                CollectionService:AddTag(inst, tag)
            end
        end
        props.rebuild()
    end)
end

function props.infoRows(primary)
    props.section("Info")
    props.row("Full name", util.fullName(primary), false)
    props.row("Lua path", util.luaPath(primary), false)
    props.row("Children", tostring(util.childCount(primary)), false)
    props.row("Descendants", tostring(app.countDescendants(primary) or "?"), false)
    local score, reasons = security.quick(primary)
    props.row("Suspicion", string.format("%d  %s", score, table.concat(reasons, "; ")), false)
end

function props.rebuild()
    props.clear()
    local primary = app.primaryInstance()
    if not primary then
        local hint = app.activeTab.primary == NIL_ROOT and "container of instances with a nil parent" or "select an object to see its properties"
        props.message(hint)
        return
    end
    local count = #app.selectedInstances()
    props.section(string.format("Properties - %s%s", primary.ClassName, count > 1 and string.format(" (editing %d objects)", count) or ""))
    for _, entry in ipairs(props.collect(primary)) do
        local name, value = entry.name, entry.value
        local editable = not props.readOnly[name]
        if util.isInstance(value) then
            props.row(name, props.format(value), false, nil, function()
                actions.reveal(value)
            end)
        else
            props.row(name, props.format(value), editable, function(text)
                props.apply(name, text)
                task.defer(props.rebuild)
            end)
        end
    end
    props.attributeRows(primary)
    props.tagRow(primary)
    props.infoRows(primary)
end

scriptTools.safeProperties = { Parent = true, LocalPlayer = true, Character = true, CurrentCamera = true, PrimaryPart = true }

function scriptTools.resolveExpression(expression, scriptInstance, variables)
    local text = util.trim(expression):gsub(";%s*$", "")
    local rootName = text:match("^([%a_][%w_]*)")
    if not rootName then
        return nil
    end
    local current
    if rootName == "game" then
        current = game
    elseif rootName == "workspace" or rootName == "Workspace" then
        current = workspace
    elseif rootName == "script" then
        current = scriptInstance
    else
        current = variables[rootName]
    end
    if not util.isInstance(current) then
        return nil
    end
    local position = #rootName + 1
    while position <= #text do
        local rest = text:sub(position)
        local name, consumed
        local service = rest:match("^:GetService%(%s*[\"']([^\"']+)[\"']%s*%)")
        if service then
            local ok, found = pcall(game.GetService, game, service)
            current = current == game and ok and found or nil
            consumed = #rest:match("^:GetService%b()")
        else
            local method, argument = rest:match("^:(%a+)%(%s*[\"']([^\"']+)[\"']")
            if method == "WaitForChild" or method == "FindFirstChild" then
                current = current:FindFirstChild(argument)
                consumed = #rest:match("^:%a+%b()")
            elseif method == "FindFirstChildOfClass" or method == "FindFirstChildWhichIsA" then
                current = current:FindFirstChildWhichIsA(argument)
                consumed = #rest:match("^:%a+%b()")
            else
                local bracket = rest:match("^%[%s*[\"']([^\"']+)[\"']%s*%]")
                if bracket then
                    name = bracket
                    consumed = #rest:match("^%b[]")
                else
                    name = rest:match("^%.([%a_][%w_]*)")
                    consumed = name and #name + 1 or nil
                end
                if name then
                    if scriptTools.safeProperties[name] then
                        local ok, value = pcall(function()
                            return current[name]
                        end)
                        current = ok and value or nil
                    else
                        local child = current:FindFirstChild(name)
                        if not child and current == game then
                            local ok, found = pcall(game.GetService, game, name)
                            child = ok and found or nil
                        end
                        current = child
                    end
                end
            end
        end
        if not consumed or not util.isInstance(current) then
            return nil
        end
        position = position + consumed
    end
    return current
end

function scriptTools.detectVariables(scriptInstance, source)
    local variables, results = {}, {}
    for line in (source .. "\n"):gmatch("([^\n]*)\n") do
        local name, expression = line:match("^%s*local%s+([%a_][%w_]*)%s*=%s*(.-)%s*$")
        if name and expression ~= "" then
            local resolved = scriptTools.resolveExpression(expression, scriptInstance, variables)
            if resolved then
                variables[name] = resolved
                results[#results + 1] = { name = name, instance = resolved, expression = expression }
            end
        end
    end
    local samples = {}
    for line in (source .. "\n"):gmatch("([^\n]*)\n") do
        local name, method, arguments = line:match("([%a_][%w_]*):(%a+Server)%((.*)%)")
        if name and variables[name] and not samples[name] then
            samples[name] = { method = method, arguments = arguments }
        end
    end
    for _, entry in ipairs(results) do
        entry.sample = samples[entry.name]
    end
    return results
end

function scriptTools.segments(source)
    local segments = {}
    local length = #source
    local codeStart, cursor = 1, 1
    local function push(kind, from, to)
        if to >= from then
            segments[#segments + 1] = { kind = kind, text = source:sub(from, to) }
        end
    end
    while true do
        local position = source:find("[\"'%[%-]", cursor)
        if not position then
            break
        end
        local char = source:sub(position, position)
        if char == "-" then
            if source:sub(position, position + 1) == "--" then
                push("code", codeStart, position - 1)
                local level = source:match("^%-%-%[(=*)%[", position)
                local finish
                if level then
                    local _, closeEnd = source:find("]" .. level .. "]", position, true)
                    finish = closeEnd or length
                else
                    finish = (source:find("\n", position, true) or length + 1) - 1
                end
                push("comment", position, finish)
                cursor = finish + 1
                codeStart = cursor
            else
                cursor = position + 1
            end
        elseif char == "[" then
            local level = source:match("^%[(=*)%[", position)
            if level then
                push("code", codeStart, position - 1)
                local _, closeEnd = source:find("]" .. level .. "]", position, true)
                local finish = closeEnd or length
                push("string", position, finish)
                cursor = finish + 1
                codeStart = cursor
            else
                cursor = position + 1
            end
        else
            push("code", codeStart, position - 1)
            local scan = position + 1
            while scan <= length do
                local current = source:sub(scan, scan)
                if current == "\\" then
                    scan = scan + 2
                elseif current == char or current == "\n" then
                    break
                else
                    scan = scan + 1
                end
            end
            local finish = math.min(scan, length)
            push("string", position, finish)
            cursor = finish + 1
            codeStart = cursor
        end
    end
    push("code", codeStart, length)
    return segments
end

function scriptTools.decodeString(literal)
    local quoteChar = literal:sub(1, 1)
    if quoteChar ~= '"' and quoteChar ~= "'" then
        return literal
    end
    local body = literal:sub(2, -2)
    if not body:find("\\%d") and not body:find("\\x") then
        return literal
    end
    local output, index = {}, 1
    while index <= #body do
        local char = body:sub(index, index)
        if char ~= "\\" then
            output[#output + 1] = char
            index = index + 1
        else
            local digits = body:match("^%d%d?%d?", index + 1)
            local hex = body:match("^x(%x%x)", index + 1)
            local code = digits and tonumber(digits) or (hex and tonumber(hex, 16))
            if code and code >= 32 and code <= 126 and code ~= 34 and code ~= 39 and code ~= 92 then
                output[#output + 1] = string.char(code)
            elseif digits then
                output[#output + 1] = "\\" .. digits
            elseif hex then
                output[#output + 1] = "\\x" .. hex
            else
                output[#output + 1] = body:sub(index, index + 1)
            end
            index = index + 1 + (digits and #digits or (hex and 3 or 1))
        end
    end
    return quoteChar .. table.concat(output) .. quoteChar
end

function scriptTools.isObfuscatedName(word)
    if LUA_KEYWORDS[word] or #word < 3 then
        return false
    end
    if word:match("^_0x%x+$") then
        return true
    end
    return not word:find("[^IlO01_]") and word:find("[Il]") ~= nil
end

function scriptTools.deobfuscate(source)
    local segments = scriptTools.segments(source)
    local stats = { strings = 0, chars = 0, joins = 0, hex = 0, names = 0 }
    local literals = {}
    for _, segment in ipairs(segments) do
        if segment.kind == "string" then
            literals[#literals + 1] = segment.text
        end
    end
    local literalText = table.concat(literals, "\n")
    local renames = {}
    for _, segment in ipairs(segments) do
        if segment.kind == "code" then
            for word in segment.text:gmatch("[%a_][%w_]*") do
                if not renames[word] and scriptTools.isObfuscatedName(word) and not literalText:find(word, 1, true) then
                    stats.names = stats.names + 1
                    renames[word] = "obf" .. stats.names
                end
            end
        end
    end
    local output = {}
    for index, segment in ipairs(segments) do
        local text = segment.text
        if segment.kind == "string" then
            local replaced = scriptTools.decodeString(text)
            if replaced ~= text then
                stats.strings = stats.strings + 1
            end
            text = replaced
        elseif segment.kind == "code" then
            text = text:gsub("string%.char%(([%d%s,]+)%)", function(list)
                local chars = {}
                for number in list:gmatch("%d+") do
                    local code = tonumber(number)
                    if code < 32 or code > 126 then
                        return nil
                    end
                    chars[#chars + 1] = string.char(code)
                end
                if #chars == 0 then
                    return nil
                end
                stats.chars = stats.chars + 1
                local body = table.concat(chars):gsub("[\\\"]", "\\%0")
                return '"' .. body .. '"'
            end)
            text = text:gsub("%f[%w_]0[xX](%x+)%f[^%w_]", function(hex)
                stats.hex = stats.hex + 1
                return tostring(tonumber(hex, 16))
            end)
            if next(renames) then
                text = text:gsub("[%a_][%w_]*", function(word)
                    return renames[word]
                end)
            end
        end
        output[index] = text
        if index % 4000 == 0 then
            task.wait()
        end
    end
    local result = table.concat(output)
    for _ = 1, 200 do
        local replaced, count = result:gsub('"([^"\\\n]*)"%s*%.%.%s*"([^"\\\n]*)"', function(first, second)
            return '"' .. first .. second .. '"'
        end)
        if count == 0 then
            break
        end
        result = replaced
        stats.joins = stats.joins + count
    end
    return result, stats
end

function scriptTools.maskLine(line)
    local masked = line:gsub('"[^"]*"', '""'):gsub("'[^']*'", "''")
    masked = masked:gsub("%-%-.*$", "")
    return masked
end

function scriptTools.beautify(source)
    local depth, output = 0, {}
    for rawLine in (source:gsub("\r", "") .. "\n"):gmatch("([^\n]*)\n") do
        local line = util.trim(rawLine)
        if line == "" then
            output[#output + 1] = ""
        else
            local masked = scriptTools.maskLine(line)
            local first = masked:match("^[%a_]+")
            local net = 0
            for word in masked:gmatch("[%a_][%w_]*") do
                if word == "function" or word == "then" or word == "do" or word == "repeat" then
                    net = net + 1
                elseif word == "end" or word == "until" then
                    net = net - 1
                end
            end
            if first == "elseif" then
                net = net - 1
            end
            local _, openCount = masked:gsub("[%({]", "")
            local _, closeCount = masked:gsub("[%)}]", "")
            net = net + openCount - closeCount
            local pre = 0
            if first == "end" or first == "until" or first == "else" or first == "elseif" or masked:match("^[%)}]") then
                pre = 1
            end
            output[#output + 1] = string.rep("    ", math.max(0, depth - pre)) .. line
            depth = math.max(0, depth + net)
        end
        if #output % 3000 == 0 then
            task.wait()
        end
    end
    return table.concat(output, "\n")
end

security.sourceRules = {
    { "Kick and ban", 5, { "kick(", "banasync", "permban", "tempban", "game:shutdown" } },
    { "Executor detection", 5, { "identifyexecutor", "getexecutorname", "isexecutorclosure", "checkclosure", "syn.", "krnl", "fluxus", "remotespy", "simplespy", "hydroxide" } },
    { "Hook and tamper detection", 4, { "checkcaller", "islclosure", "iscclosure", "newcclosure", "hookfunction", "hookmetamethod", "getrawmetatable", "debug.getinfo", "debug.info", "getnamecallmethod" } },
    { "Memory scan", 4, { "getgc", "getreg", "getconnections", "getsenv", "getrenv", "getgenv", "getupvalues", "getconstants", "filtergc" } },
    { "Remote integrity", 4, { "handshake", "nonce", "hmac", "checksum", "sha256", "md5", "crc32", "sessionkey", "encrypt", "decrypt", "signature" } },
    { "Explicit anti-cheat markers", 4, { "anticheat", "anti_cheat", "antiexploit", "antihack", "cheater", "exploiter", "honeypot", "suspicious", "violation", "tamper" } },
    { "Foreign GUI detection", 3, { "coregui", "gethui", "game.descendantadded", "playergui.childadded", "playergui.descendantadded" } },
    { "Log and telemetry", 3, { "logservice", "messageout", "scriptcontext", "postasync", "requestasync", "webhook" } },
    { "Interaction validation", 3, { "maxactivationdistance", "holdduration", "requireslineofsight" } },
    { "Character monitor", 2, { "walkspeed", "jumppower", "hipheight", "platformstand", "assemblylinearvelocity" } },
}

function security.scanSource(source)
    local lowered = source:lower()
    local active = {}
    for _, rule in ipairs(security.sourceRules) do
        for _, pattern in ipairs(rule[3]) do
            if lowered:find(pattern, 1, true) then
                active[#active + 1] = { rule = rule, pattern = pattern }
            end
        end
    end
    local result = { categories = {}, order = {}, score = 0, confidence = "NONE" }
    if #active == 0 then
        return result
    end
    local lineNumber = 0
    for line in (lowered .. "\n"):gmatch("([^\n]*)\n") do
        lineNumber = lineNumber + 1
        if #line <= 600 then
            for _, entry in ipairs(active) do
                if line:find(entry.pattern, 1, true) then
                    local name = entry.rule[1]
                    local category = result.categories[name]
                    if not category then
                        category = { severity = entry.rule[2], count = 0, samples = {} }
                        result.categories[name] = category
                        result.order[#result.order + 1] = name
                    end
                    category.count = category.count + 1
                    if #category.samples < 3 then
                        category.samples[#category.samples + 1] = string.format("L%d: %s", lineNumber, util.trim(line):sub(1, 140))
                    end
                end
            end
        end
        if lineNumber % 3000 == 0 then
            task.wait()
        end
    end
    local strongCategories, mediumCategories = 0, 0
    for _, name in ipairs(result.order) do
        local category = result.categories[name]
        result.score = result.score + math.min(category.count, 3) * category.severity
        if category.severity >= 4 then
            strongCategories = strongCategories + 1
        elseif category.severity == 3 then
            mediumCategories = mediumCategories + 1
        end
    end
    if strongCategories >= 1 then
        result.confidence = "HIGH"
    elseif mediumCategories >= 1 then
        result.confidence = "MEDIUM"
    else
        result.confidence = "LOW"
    end
    return result
end

function scriptTools.analyze(source)
    local lines = {}
    local function count(pattern)
        local _, total = source:gsub(pattern, "")
        return total
    end
    local lowered = source:lower()
    lines[#lines + 1] = string.format("size: %d characters", #source)
    lines[#lines + 1] = string.format("loadstring: %d | require(number): %d | HttpGet/Async: %d | getfenv/setfenv: %d", count("loadstring"), count("require%s*%(%s*%d+"), count("HttpGet") + count("GetAsync") + count("PostAsync") + count("RequestAsync"), count("getfenv") + count("setfenv"))
    lines[#lines + 1] = string.format("decimal escapes: %d | hex escapes: %d | string.char: %d", count("\\%d%d?%d?"), count("\\x%x%x"), count("string%.char"))
    local urls, seenUrls = {}, {}
    for url in source:gmatch("https?://[%w%.%-_/%%:?=&#@~]+") do
        if not seenUrls[url] and #urls < 15 then
            seenUrls[url] = true
            urls[#urls + 1] = url
        end
    end
    if #urls > 0 then
        lines[#lines + 1] = "urls:"
        for _, url in ipairs(urls) do
            lines[#lines + 1] = "  " .. url
        end
    end
    local encoded = {}
    for literal in source:gmatch("[\"']([A-Za-z0-9+/=]+)[\"']") do
        if #literal >= 40 and #encoded < 5 then
            encoded[#encoded + 1] = literal:sub(1, 60) .. (#literal > 60 and "..." or "")
        end
    end
    if #encoded > 0 then
        lines[#lines + 1] = "encoded-looking strings:"
        for _, text in ipairs(encoded) do
            lines[#lines + 1] = "  " .. text
        end
    end
    local result = security.scanSource(source)
    lines[#lines + 1] = string.format("anti-cheat markers: confidence %s, score %d", result.confidence, result.score)
    for _, name in ipairs(result.order) do
        local category = result.categories[name]
        lines[#lines + 1] = string.format("  [%s] severity %d, %d lines", name, category.severity, category.count)
        for _, sample in ipairs(category.samples) do
            lines[#lines + 1] = "      " .. sample
        end
    end
    if lowered:find("require%s*%(%s*%d+") then
        lines[#lines + 1] = "warning: require(number) loads a remote asset, a common backdoor pattern"
    end
    return table.concat(lines, "\n"), result
end

scriptView.state = { instance = nil, source = nil, original = nil, pages = {}, page = 1, view = "source", report = "", busy = false }

function scriptView.paginate(text)
    local pages, buffer, size = {}, {}, 0
    for line in (text .. "\n"):gmatch("([^\n]*)\n") do
        buffer[#buffer + 1] = line
        size = size + #line + 1
        if size >= PAGE_SIZE then
            pages[#pages + 1] = table.concat(buffer, "\n")
            buffer, size = {}, 0
        end
    end
    if #buffer > 0 or #pages == 0 then
        pages[#pages + 1] = table.concat(buffer, "\n")
    end
    return pages
end

function scriptView.show()
    local state = scriptView.state
    if state.view == "report" then
        ui.scriptBox.Text = state.report
        ui.scriptInfo.Text = "report"
        return
    end
    local text = state.pages[state.page] or ""
    ui.scriptBox.Text = text
    ui.scriptScroller.CanvasPosition = Vector2.new(0, 0)
    local name = state.instance and state.instance.Name or "no script"
    ui.scriptInfo.Text = string.format("%s | page %d/%d | %d chars", name, state.page, math.max(1, #state.pages), state.source and #state.source or 0)
end

function scriptView.setSource(source)
    local state = scriptView.state
    state.source = source
    state.pages = scriptView.paginate(source)
    state.page = 1
    state.view = "source"
    scriptView.show()
end

function scriptView.fetch(inst)
    if app.scriptCache[inst] then
        return app.scriptCache[inst]
    end
    local decompiler = util.globalFn("decompile")
    if type(decompiler) == "function" then
        local finished, success, results = util.callWithTimeout(25, decompiler, inst)
        if finished and success and type(results[1]) == "string" then
            app.scriptCache[inst] = results[1]
            return results[1]
        end
    end
    local ok, source = pcall(function()
        return inst.Source
    end)
    if ok and type(source) == "string" and #source > 0 then
        app.scriptCache[inst] = source
        return source
    end
    return nil
end

function scriptView.load(inst)
    local state = scriptView.state
    state.instance = inst
    state.busy = true
    ui.scriptInfo.Text = "decompiling " .. inst.Name .. "..."
    task.spawn(function()
        local source = scriptView.fetch(inst)
        state.busy = false
        if state.instance ~= inst then
            return
        end
        if not source then
            state.source, state.original, state.pages = nil, nil, {}
            ui.scriptBox.Text = ""
            ui.scriptInfo.Text = "decompile is not available or failed for " .. inst.Name
            return
        end
        state.original = source
        scriptView.setSource(source)
    end)
end

function scriptView.sync()
    local primary = app.primaryInstance()
    local state = scriptView.state
    if primary and primary:IsA("LuaSourceContainer") then
        if state.instance ~= primary then
            scriptView.load(primary)
        end
        return
    end
    if not state.instance then
        ui.scriptInfo.Text = "select a Script, LocalScript or ModuleScript"
    end
end

function scriptView.requireSource()
    local state = scriptView.state
    if not state.source then
        app.notify("no script source loaded")
        return nil
    end
    return state.source
end

function scriptView.transform(label, callback)
    local state = scriptView.state
    local source = scriptView.requireSource()
    if not source or state.busy then
        return
    end
    state.busy = true
    ui.scriptInfo.Text = label .. "..."
    task.spawn(function()
        local ok, result, extra = pcall(callback, source)
        state.busy = false
        if not ok then
            app.notify(label .. " failed")
            return
        end
        scriptView.setSource(result)
        if extra then
            state.report = string.format(
                "deobfuscation result\nstrings decoded: %d\nstring.char folded: %d\nconcatenations joined: %d\nhex literals converted: %d\nnames renamed: %d",
                extra.strings, extra.chars, extra.joins, extra.hex, extra.names
            )
            app.notify(string.format("%d strings, %d char folds, %d joins, %d names", extra.strings, extra.chars, extra.joins, extra.names))
        end
    end)
end

function scriptView.analyze()
    local state = scriptView.state
    local source = scriptView.requireSource()
    if not source or state.busy then
        return
    end
    state.busy = true
    task.spawn(function()
        local text, result = scriptTools.analyze(source)
        state.busy = false
        state.report = text
        state.view = "report"
        scriptView.show()
        if state.instance and result.confidence ~= "NONE" and result.confidence ~= "LOW" then
            app.deepScores[state.instance] = { score = result.confidence == "HIGH" and 4 or 2, text = "script analysis: " .. result.confidence }
            security.resetCache()
            app.requestRefresh()
        end
    end)
end

function scriptView.constantsReport()
    local state = scriptView.state
    if not state.instance then
        return
    end
    local closureGetter = util.globalFn("getscriptclosure")
    local constantGetter = util.globalFn("getconstants")
    local lines = {}
    if type(closureGetter) == "function" and type(constantGetter) == "function" then
        local okClosure, closure = pcall(closureGetter, state.instance)
        if okClosure and type(closure) == "function" then
            local okConstants, constants = pcall(constantGetter, closure)
            if okConstants and type(constants) == "table" then
                for index, value in pairs(constants) do
                    if type(value) == "string" then
                        lines[#lines + 1] = string.format("[%s] %q", tostring(index), value:sub(1, 200))
                    end
                end
                table.sort(lines)
            end
        end
    end
    if #lines == 0 then
        lines[1] = "no constants available (getscriptclosure or getconstants missing, or the script failed)"
    end
    state.report = "constants of the main closure\n" .. table.concat(lines, "\n")
    state.view = "report"
    scriptView.show()
end

function scriptView.environmentReport()
    local state = scriptView.state
    if not state.instance then
        return
    end
    local getter = util.globalFn("getsenv")
    local lines = {}
    if type(getter) == "function" then
        local ok, environment = pcall(getter, state.instance)
        if ok and type(environment) == "table" then
            local keys = {}
            for key in pairs(environment) do
                keys[#keys + 1] = key
            end
            table.sort(keys, function(a, b)
                return tostring(a) < tostring(b)
            end)
            for index, key in ipairs(keys) do
                if index > 300 then
                    lines[#lines + 1] = "..."
                    break
                end
                local value = environment[key]
                local kind = typeof(value)
                local detailText = kind == "function" and (function()
                    local owner = util.functionOwner(value)
                    return owner and string.format("%s:%d", owner.source, owner.line) or ""
                end)() or props.format(value):sub(1, 80)
                lines[#lines + 1] = string.format("%-26s %-10s %s", tostring(key), kind, detailText)
            end
        end
    end
    if #lines == 0 then
        lines[1] = "environment is not available (getsenv missing, or the script is not running)"
    end
    state.report = "script environment\n" .. table.concat(lines, "\n")
    state.view = "report"
    scriptView.show()
end

function scriptView.page(delta)
    local state = scriptView.state
    if state.view ~= "source" then
        state.view = "source"
    else
        state.page = math.clamp(state.page + delta, 1, math.max(1, #state.pages))
    end
    scriptView.show()
end

function scriptView.restore()
    local state = scriptView.state
    if state.original then
        scriptView.setSource(state.original)
    end
end

function scriptView.copy()
    local state = scriptView.state
    if state.view == "report" then
        util.setClipboard(state.report)
    elseif state.source then
        util.setClipboard(state.source)
    end
end

function scriptView.save()
    local state = scriptView.state
    local text = state.view == "report" and state.report or state.source
    if not text or not state.instance then
        return
    end
    local suffix = state.view == "report" and "_report.txt" or ".lua"
    local path = util.writeFile(string.format("%s_%d%s", state.instance.Name:gsub("[^%w_%-]", "_"), os.time(), suffix), text)
    app.notify(path and ("saved " .. path) or "writefile is not available")
end

function scriptView.exportVariables()
    local state = scriptView.state
    if not state.instance or not state.source then
        app.notify("load a script first")
        return
    end
    local found = scriptTools.detectVariables(state.instance, state.source)
    if #found == 0 then
        app.notify("no resolvable instance variables found")
        return
    end
    local instances = {}
    for _, entry in ipairs(found) do
        instances[#instances + 1] = entry.instance
        generator.hints[entry.instance] = { name = entry.name, sample = entry.sample }
    end
    generator.addTargets(instances)
    app.notify(string.format("%d variables exported to the generator", #found))
    detail.select("Generator")
end
security.state = { results = {}, token = 0, scanning = false, deepScripts = false }

function security.createRow(parent)
    local row = widgets.createRow(parent)
    gesture.attach(row.button, {
        tap = function()
            local entry = row.item
            if not entry then
                return
            end
            ui.securityDetail.Text = string.format("%s\n%s", util.fullName(entry.inst), table.concat(entry.reasons, "; "))
            actions.reveal(entry.inst)
        end,
        context = function(position)
            local entry = row.item
            if entry then
                app.selectOnly(entry.inst)
                menu.show(actions.entries(), position)
            end
        end,
        lock = function(locked)
            security.list.scroller.ScrollingEnabled = not locked
        end,
    })
    return row
end

function security.bind(row, entry, index)
    row.frame.BackgroundColor3 = index % 2 == 0 and THEME.panelAlt or THEME.panel
    widgets.fillRow(row, entry.inst, 0, "score " .. entry.score, "")
end

function security.roots(selectedOnly)
    local tab = app.activeTab
    if selectedOnly then
        local list = app.selectedInstances()
        return #list > 0 and list or nil
    end
    return { tab.current }
end

function security.scan(selectedOnly)
    local state = security.state
    local roots = security.roots(selectedOnly)
    if not roots then
        app.notify("select an object first")
        return
    end
    state.token = state.token + 1
    local token = state.token
    state.scanning = true
    ui.securitySummary.Text = "scanning..."
    task.spawn(function()
        local results, scanned, scriptsRead = {}, 0, 0
        for _, root in ipairs(roots) do
            local source = nav.descendants(root, SECURITY_SCAN_LIMIT)
            if util.isInstance(root) then
                table.insert(source, 1, root)
            end
            for _, inst in ipairs(source) do
                if state.token ~= token or not app.alive then
                    return
                end
                scanned = scanned + 1
                if state.deepScripts and inst:IsA("LuaSourceContainer") and scriptsRead < DEEP_SCRIPT_LIMIT then
                    scriptsRead = scriptsRead + 1
                    local text = scriptView.fetch(inst)
                    if text then
                        local result = security.scanSource(text)
                        if result.confidence == "HIGH" or result.confidence == "MEDIUM" then
                            app.deepScores[inst] = { score = result.confidence == "HIGH" and 4 or 2, text = "source scan: " .. result.confidence }
                            app.suspicion[inst] = nil
                        end
                    end
                end
                local score, reasons = security.quick(inst)
                if score >= 3 then
                    results[#results + 1] = { inst = inst, score = score, reasons = reasons }
                end
                if scanned % YIELD_EVERY == 0 then
                    ui.securitySummary.Text = string.format("scanning... %d objects, %d findings", scanned, #results)
                    task.wait()
                end
            end
        end
        table.sort(results, function(a, b)
            if a.score ~= b.score then
                return a.score > b.score
            end
            return util.fullName(a.inst) < util.fullName(b.inst)
        end)
        state.results = results
        state.scanning = false
        security.list.setItems(results)
        ui.securitySummary.Text = string.format("%d objects scanned, %d suspicious, %d scripts read", scanned, #results, scriptsRead)
        app.requestRefresh()
    end)
end

function security.saveReport()
    local results = security.state.results
    if #results == 0 then
        app.notify("nothing to save, run a scan first")
        return
    end
    local lines = { string.format("security report %s, %d findings", os.date("%Y-%m-%d %H:%M:%S"), #results) }
    for _, entry in ipairs(results) do
        lines[#lines + 1] = string.format("[%d] %s %s | %s", entry.score, entry.inst.ClassName, util.fullName(entry.inst), table.concat(entry.reasons, "; "))
    end
    local path = util.writeFile("security_" .. os.time() .. ".txt", table.concat(lines, "\n"))
    app.notify(path and ("saved " .. path) or "writefile is not available")
end

monitor.active = false
monitor.lines = {}
monitor.dirty = false
monitor.connections = {}
monitor.windowStart = 0
monitor.windowCount = 0

function monitor.log(text)
    local now = os.clock()
    if now - monitor.windowStart > 1 then
        monitor.windowStart = now
        monitor.windowCount = 0
    end
    monitor.windowCount = monitor.windowCount + 1
    if monitor.windowCount > 40 then
        return
    end
    monitor.lines[#monitor.lines + 1] = util.timestamp() .. "  " .. text
    if #monitor.lines > MONITOR_LOG_LIMIT then
        table.remove(monitor.lines, 1)
    end
    monitor.dirty = true
end

function monitor.disconnect()
    for _, connection in ipairs(monitor.connections) do
        connection:Disconnect()
    end
    monitor.connections = {}
end

function monitor.syncSelection()
    if monitor.selectedConnection then
        monitor.selectedConnection:Disconnect()
        monitor.selectedConnection = nil
    end
    local primary = app.primaryInstance()
    if not primary or not monitor.active then
        return
    end
    monitor.selectedConnection = primary.Changed:Connect(function(property)
        local ok, value = pcall(function()
            return primary[property]
        end)
        monitor.log(string.format("~ %s.%s = %s", primary.Name, property, ok and props.format(value):sub(1, 80) or "?"))
    end)
end

function monitor.stop()
    monitor.active = false
    monitor.disconnect()
    if monitor.selectedConnection then
        monitor.selectedConnection:Disconnect()
        monitor.selectedConnection = nil
    end
    if ui.monitorToggle then
        ui.monitorToggle.Text = "Start"
    end
    app.updateStatus()
end

function monitor.start()
    monitor.stop()
    local location = app.activeTab.current
    local root = util.isInstance(location) and location or workspace
    monitor.active = true
    monitor.log("watching " .. util.fullName(root))
    monitor.connections[1] = root.DescendantAdded:Connect(function(inst)
        monitor.log("+ " .. inst.ClassName .. " " .. util.fullName(inst))
    end)
    monitor.connections[2] = root.DescendantRemoving:Connect(function(inst)
        monitor.log("- " .. inst.ClassName .. " " .. util.fullName(inst))
    end)
    monitor.syncSelection()
    ui.monitorToggle.Text = "Stop"
    app.updateStatus()
    task.spawn(function()
        while monitor.active and app.alive do
            task.wait(0.3)
            if monitor.dirty then
                monitor.dirty = false
                ui.monitorBox.Text = table.concat(monitor.lines, "\n")
                ui.monitorScroller.CanvasPosition = Vector2.new(0, ui.monitorScroller.AbsoluteCanvasSize.Y)
            end
        end
    end)
end

function monitor.toggle()
    if monitor.active then
        monitor.stop()
    else
        monitor.start()
    end
end

function monitor.clear()
    monitor.lines = {}
    ui.monitorBox.Text = ""
end

function monitor.save()
    if #monitor.lines == 0 then
        app.notify("monitor log is empty")
        return
    end
    local path = util.writeFile("monitor_" .. os.time() .. ".txt", table.concat(monitor.lines, "\n"))
    app.notify(path and ("saved " .. path) or "writefile is not available")
end

generator.hints = setmetatable({}, { __mode = "k" })
generator.options = { wait = true, helpers = true, loop = false }
generator.selected = {}

function generator.addTargets(instances)
    for _, inst in ipairs(instances) do
        if util.isInstance(inst) and not app.targetSet[inst] then
            app.targetSet[inst] = true
            app.targets[#app.targets + 1] = inst
        end
    end
    generator.refreshTargets()
    app.updateStatus()
end

function generator.removeTargets(instances)
    local drop = {}
    for _, inst in ipairs(instances) do
        drop[inst] = true
        app.targetSet[inst] = nil
        generator.selected[inst] = nil
    end
    local kept = {}
    for _, inst in ipairs(app.targets) do
        if not drop[inst] then
            kept[#kept + 1] = inst
        end
    end
    app.targets = kept
    generator.refreshTargets()
    app.updateStatus()
end

function generator.selectedTargets()
    local list = {}
    for inst in pairs(generator.selected) do
        list[#list + 1] = inst
    end
    return list
end

function generator.clearTargets()
    app.targets = {}
    app.targetSet = {}
    generator.selected = {}
    generator.refreshTargets()
    app.updateStatus()
end

function generator.createRow(parent)
    local row = widgets.createRow(parent)
    gesture.attach(row.button, {
        tap = function()
            local inst = row.item
            if inst == nil then
                return
            end
            generator.selected[inst] = not generator.selected[inst] or nil
            ui.targetList.render()
        end,
        context = function()
            local inst = row.item
            if inst ~= nil then
                actions.reveal(inst)
            end
        end,
        lock = function(locked)
            ui.targetList.scroller.ScrollingEnabled = not locked
        end,
    })
    return row
end

function generator.bind(row, inst, index)
    local selected = generator.selected[inst] == true
    row.frame.BackgroundColor3 = selected and THEME.selected or (index % 2 == 0 and THEME.panelAlt or THEME.panel)
    local hint = generator.hints[inst]
    widgets.fillRow(row, inst, 0, hint and hint.name or inst.ClassName, "")
end

function generator.identifier(name)
    local words = {}
    for word in name:gmatch("%w+") do
        words[#words + 1] = word
    end
    if #words == 0 then
        return "target"
    end
    local result = words[1]:sub(1, 1):lower() .. words[1]:sub(2)
    for index = 2, #words do
        result = result .. words[index]:sub(1, 1):upper() .. words[index]:sub(2)
    end
    if result:match("^%d") then
        result = "object" .. result
    end
    if LUA_KEYWORDS[result] then
        result = result .. "Object"
    end
    return result
end

function generator.capitalize(text)
    return text:sub(1, 1):upper() .. text:sub(2)
end

function generator.chain(inst)
    local chain, current = {}, inst
    while current and current ~= game do
        table.insert(chain, 1, current)
        current = current.Parent
    end
    if current ~= game or #chain == 0 then
        return nil
    end
    return chain
end

function generator.expression(chain, services, needs)
    local first = chain[1]
    local expression, startIndex
    if first == workspace then
        expression, startIndex = "workspace", 2
    elseif first == Players and chain[2] == localPlayer then
        expression, startIndex = "localPlayer", 3
        needs.localPlayer = true
    else
        services[first.ClassName] = true
        expression, startIndex = generator.identifier(first.ClassName), 2
    end
    for index = startIndex, #chain do
        local name = chain[index].Name
        if generator.options.wait then
            expression = expression .. ":WaitForChild(" .. string.format("%q", name) .. ")"
        else
            expression = expression .. util.indexSuffix(name)
        end
    end
    return expression
end

function generator.helper(entry, needs)
    local inst, name, hint = entry.inst, entry.name, entry.hint
    local suffix = generator.capitalize(name)
    if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") then
        local call = name .. ":FireServer(...)"
        if hint and hint.sample and hint.sample.arguments ~= "" then
            return {
                "local function fire" .. suffix .. "(...)",
                '    local arguments = select("#", ...) > 0 and table.pack(...) or table.pack(' .. hint.sample.arguments .. ")",
                "    " .. name .. ":FireServer(table.unpack(arguments, 1, arguments.n))",
                "end",
            }, "fire" .. suffix .. "()"
        end
        return { "local function fire" .. suffix .. "(...)", "    " .. call, "end" }, "fire" .. suffix .. "()"
    elseif inst:IsA("RemoteFunction") then
        return { "local function invoke" .. suffix .. "(...)", "    return " .. name .. ":InvokeServer(...)", "end" }, nil
    elseif inst:IsA("ProximityPrompt") then
        return { "local function trigger" .. suffix .. "()", "    fireproximityprompt(" .. name .. ")", "end" }, "trigger" .. suffix .. "()"
    elseif inst:IsA("ClickDetector") then
        return { "local function click" .. suffix .. "()", "    fireclickdetector(" .. name .. ")", "end" }, "click" .. suffix .. "()"
    elseif inst:IsA("ValueBase") then
        return { "local function read" .. suffix .. "()", "    return " .. name .. ".Value", "end" }, nil
    elseif inst:IsA("Tool") then
        needs.localPlayer = true
        return {
            "local function equip" .. suffix .. "()",
            "    local character = localPlayer.Character",
            '    local humanoid = character and character:FindFirstChildOfClass("Humanoid")',
            "    if humanoid then",
            "        humanoid:EquipTool(" .. name .. ")",
            "    end",
            "end",
        }, nil
    elseif inst:IsA("BasePart") or inst:IsA("Model") then
        needs.root = true
        local lines = {
            "local function goTo" .. suffix .. "()",
            "    local root = getRootPart()",
            "    if not root then",
            "        return",
            "    end",
            "    root.CFrame = " .. name .. ":GetPivot() * CFrame.new(0, 3, 0)",
            "end",
        }
        if inst:IsA("BasePart") and inst:FindFirstChildOfClass("TouchTransmitter") then
            local extra = {
                "",
                "local function touch" .. suffix .. "()",
                "    local root = getRootPart()",
                "    if not root then",
                "        return",
                "    end",
                "    firetouchinterest(root, " .. name .. ", 0)",
                "    firetouchinterest(root, " .. name .. ", 1)",
                "end",
            }
            for _, line in ipairs(extra) do
                lines[#lines + 1] = line
            end
        end
        return lines, nil
    end
    return nil, nil
end

function generator.generate()
    local services, needs, used = {}, {}, {}
    local entries = {}
    for _, inst in ipairs(app.targets) do
        local chain = generator.chain(inst)
        if chain then
            local hint = generator.hints[inst]
            local base = generator.identifier(hint and hint.name or inst.Name)
            used[base] = (used[base] or 0) + 1
            local name = used[base] > 1 and (base .. used[base]) or base
            entries[#entries + 1] = { inst = inst, name = name, expression = generator.expression(chain, services, needs), hint = hint }
        end
    end
    local helperBlocks, calls = {}, {}
    if generator.options.helpers then
        for _, entry in ipairs(entries) do
            local lines, call = generator.helper(entry, needs)
            if lines then
                helperBlocks[#helperBlocks + 1] = table.concat(lines, "\n")
                if call then
                    calls[#calls + 1] = call
                end
            end
        end
    end
    if needs.localPlayer or needs.root then
        needs.localPlayer = true
        services.Players = true
    end
    local output = {}
    local serviceNames = {}
    for className in pairs(services) do
        serviceNames[#serviceNames + 1] = className
    end
    table.sort(serviceNames)
    for _, className in ipairs(serviceNames) do
        output[#output + 1] = string.format('local %s = game:GetService("%s")', generator.identifier(className), className)
    end
    if needs.localPlayer then
        output[#output + 1] = "local localPlayer = players.LocalPlayer"
    end
    if #output > 0 then
        output[#output + 1] = ""
    end
    for _, entry in ipairs(entries) do
        output[#output + 1] = string.format("local %s = %s", entry.name, entry.expression)
    end
    if needs.root then
        output[#output + 1] = ""
        output[#output + 1] = "local function getRootPart()"
        output[#output + 1] = "    local character = localPlayer.Character"
        output[#output + 1] = '    return character and character:FindFirstChild("HumanoidRootPart")'
        output[#output + 1] = "end"
    end
    for _, block in ipairs(helperBlocks) do
        output[#output + 1] = ""
        output[#output + 1] = block
    end
    if generator.options.loop and #calls > 0 then
        output[#output + 1] = ""
        output[#output + 1] = "local running = true"
        output[#output + 1] = ""
        output[#output + 1] = "task.spawn(function()"
        output[#output + 1] = "    while running do"
        for _, call in ipairs(calls) do
            output[#output + 1] = "        " .. call
        end
        output[#output + 1] = "        task.wait(1)"
        output[#output + 1] = "    end"
        output[#output + 1] = "end)"
    end
    return table.concat(output, "\n")
end

function generator.refreshTargets()
    if not ui.targetList then
        return
    end
    ui.targetList.setItems(app.targets)
    ui.generatorBox.Text = #app.targets > 0 and generator.generate() or ""
    ui.generatorInfo.Text = string.format("%d targets | wait: %s | helpers: %s | loop: %s", #app.targets, generator.options.wait and "WaitForChild" or "direct", generator.options.helpers and "on" or "off", generator.options.loop and "on" or "off")
end

function generator.dropAt(position)
    if app.detailTab ~= "Generator" or not ui.detailArea.Visible or not util.contains(ui.targetPanel, position) then
        return nil
    end
    return {
        label = "generator targets",
        drop = function(items)
            generator.addTargets(items)
        end,
    }
end

function generator.copy()
    util.setClipboard(ui.generatorBox.Text)
end

function generator.save()
    if ui.generatorBox.Text == "" then
        app.notify("generate something first")
        return
    end
    local path = util.writeFile("generated_" .. os.time() .. ".lua", ui.generatorBox.Text)
    app.notify(path and ("saved " .. path) or "writefile is not available")
end

function remotePanel.splitArguments(text)
    local parts, depth, quoteChar, start, index = {}, 0, nil, 1, 1
    while index <= #text do
        local char = text:sub(index, index)
        if quoteChar then
            if char == "\\" then
                index = index + 1
            elseif char == quoteChar then
                quoteChar = nil
            end
        elseif char == '"' or char == "'" then
            quoteChar = char
        elseif char == "(" or char == "{" then
            depth = depth + 1
        elseif char == ")" or char == "}" then
            depth = depth - 1
        elseif char == "," and depth == 0 then
            parts[#parts + 1] = text:sub(start, index - 1)
            start = index + 1
        end
        index = index + 1
    end
    if util.trim(text:sub(start)) ~= "" then
        parts[#parts + 1] = text:sub(start)
    end
    return parts
end

function remotePanel.parseValue(token)
    local text = util.trim(token)
    if text == "nil" then
        return true, nil
    elseif text == "true" then
        return true, true
    elseif text == "false" then
        return true, false
    elseif text == "{}" then
        return true, {}
    end
    local number = tonumber(text)
    if number then
        return true, number
    end
    local quoted = text:match('^"(.*)"$') or text:match("^'(.*)'$")
    if quoted then
        return true, (quoted:gsub("\\(.)", function(char)
            return char == "n" and "\n" or char
        end))
    end
    local constructor, list = text:match("^([%w%.]+)%((.*)%)$")
    if constructor then
        local numbers = props.numbers(list)
        if constructor == "Vector3.new" and #numbers >= 3 then
            return true, Vector3.new(numbers[1], numbers[2], numbers[3])
        elseif constructor == "Vector2.new" and #numbers >= 2 then
            return true, Vector2.new(numbers[1], numbers[2])
        elseif constructor == "CFrame.new" and #numbers >= 3 then
            return true, CFrame.new(numbers[1], numbers[2], numbers[3])
        elseif constructor == "Color3.fromRGB" and #numbers >= 3 then
            return true, Color3.fromRGB(numbers[1], numbers[2], numbers[3])
        elseif constructor == "Color3.new" and #numbers >= 3 then
            return true, Color3.new(numbers[1], numbers[2], numbers[3])
        end
    end
    local resolved = scriptTools.resolveExpression(text, nil, {})
    if resolved then
        return true, resolved
    end
    return false, nil
end

function remotePanel.parseArguments(text)
    local packed = { n = 0 }
    for _, token in ipairs(remotePanel.splitArguments(text)) do
        local ok, value = remotePanel.parseValue(token)
        if not ok then
            return nil, util.trim(token)
        end
        packed.n = packed.n + 1
        packed[packed.n] = value
    end
    return packed
end

function remotePanel.describe(value)
    if type(value) == "table" then
        local parts = {}
        for key, entry in pairs(value) do
            if #parts >= 12 then
                parts[#parts + 1] = "..."
                break
            end
            parts[#parts + 1] = tostring(key) .. "=" .. props.format(entry)
        end
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return props.format(value)
end

function remotePanel.current()
    local primary = app.primaryInstance()
    if primary and (primary:IsA("RemoteEvent") or primary:IsA("RemoteFunction") or primary:IsA("UnreliableRemoteEvent")) then
        return primary
    end
    return nil
end

function remotePanel.sync()
    local remote = remotePanel.current()
    if not remote then
        ui.remoteInfo.Text = "select a RemoteEvent or RemoteFunction"
        return
    end
    local lines = {
        remote.ClassName .. " " .. remote.Name,
        util.luaPath(remote),
    }
    if remote:IsA("RemoteFunction") then
        lines[#lines + 1] = "callback owner: " .. (function()
            local ok, callback = pcall(function()
                return remote.OnClientInvoke
            end)
            local owner = ok and util.functionOwner(callback)
            return owner and string.format("%s:%d", owner.source, owner.line) or "none readable"
        end)()
    else
        local result, reason = util.connectionOwners(remote.OnClientEvent, 6)
        if result then
            lines[#lines + 1] = string.format("client handlers: %d", result.total)
            for _, owner in ipairs(result.owners) do
                lines[#lines + 1] = string.format("  %s:%d function<%s>", owner.source, owner.line, owner.name)
            end
        else
            lines[#lines + 1] = "client handlers: " .. reason
        end
    end
    local dump = util.dump()
    local spy = dump and dump.Spy
    local sent = spy and spy.counters["C>S"][remote]
    if sent and sent.n > 0 then
        lines[#lines + 1] = string.format("spy: sent %d times", sent.n)
        if sent.sample then
            lines[#lines + 1] = "sample: " .. sent.sample
        end
    end
    local received = spy and spy.counters["S>C"][remote]
    if received and received.n > 0 then
        lines[#lines + 1] = string.format("spy: received %d times", received.n)
    end
    local info = dump and dump.RemoteInfo and dump.RemoteInfo(remote)
    if info then
        if #info.acReasons > 0 then
            lines[#lines + 1] = "anti-cheat: " .. table.concat(info.acReasons, "; ")
        end
        for index, use in ipairs(info.modules) do
            if index > 3 then
                break
            end
            lines[#lines + 1] = "module: " .. use.path
        end
        for index, use in ipairs(info.scripts) do
            if index > 3 then
                break
            end
            lines[#lines + 1] = "script: " .. use.path
        end
    end
    ui.remoteInfo.Text = table.concat(lines, "\n")
end

function remotePanel.fire()
    local remote = remotePanel.current()
    if not remote then
        app.notify("select a remote first")
        return
    end
    local arguments, failed = remotePanel.parseArguments(ui.remoteArgs.Text)
    if not arguments then
        ui.remoteOutput.Text = "cannot parse argument: " .. failed
        return
    end
    if remote:IsA("RemoteFunction") then
        task.spawn(function()
            local finished, success, results = util.callWithTimeout(10, function()
                return remote:InvokeServer(table.unpack(arguments, 1, arguments.n))
            end)
            if not finished then
                ui.remoteOutput.Text = "timeout"
            elseif not success then
                ui.remoteOutput.Text = "error: " .. tostring(results[1])
            else
                local parts = {}
                for index = 1, results.n do
                    parts[index] = remotePanel.describe(results[index])
                end
                ui.remoteOutput.Text = "returned: " .. (#parts > 0 and table.concat(parts, ", ") or "nothing")
            end
        end)
        return
    end
    local ok, err = pcall(function()
        remote:FireServer(table.unpack(arguments, 1, arguments.n))
    end)
    ui.remoteOutput.Text = ok and "fired" or ("error: " .. tostring(err))
end

function remotePanel.copyCode()
    local remote = remotePanel.current()
    if not remote then
        return
    end
    local method = remote:IsA("RemoteFunction") and ":InvokeServer(" or ":FireServer("
    util.setClipboard(util.luaPath(remote) .. method .. ui.remoteArgs.Text .. ")")
end

function actions.reveal(inst)
    if not util.isInstance(inst) then
        return
    end
    local tab = app.activeTab
    local parent = inst.Parent
    nav.go(tab, parent or NIL_ROOT)
    app.selectOnly(inst)
end

function actions.open(item)
    local tab = app.activeTab
    if item == NIL_ROOT then
        nav.go(tab, NIL_ROOT)
        return
    end
    if not util.isInstance(item) then
        return
    end
    if util.childCount(item) > 0 then
        nav.go(tab, item)
        return
    end
    app.selectOnly(item)
    if item:IsA("LuaSourceContainer") then
        detail.select("Script")
    elseif REMOTE_CLASSES[item.ClassName] and not item:IsA("BindableEvent") and not item:IsA("BindableFunction") then
        detail.select("Remote")
    else
        detail.select("Properties")
    end
end

function actions.openNewTab(item)
    local location = util.isInstance(item) and util.childCount(item) > 0 and item or app.activeTab.current
    local tab = app.newTab(location)
    app.activeTab = tab
    app.refresh()
end

function actions.copy(cut)
    local items = app.selectedInstances()
    if #items == 0 then
        app.notify("nothing selected")
        return
    end
    app.clipboard = items
    app.clipboardCut = cut == true
    app.notify(string.format("%d object(s) %s", #items, cut and "cut" or "copied"))
    app.updateStatus()
end

function actions.paste()
    local target = app.activeTab.current
    if not util.isInstance(target) then
        app.notify("open a folder first")
        return
    end
    local done = 0
    for _, source in ipairs(app.clipboard) do
        local ok
        if app.clipboardCut then
            ok = pcall(function()
                source.Parent = target
            end)
        else
            ok = pcall(function()
                local clone = source:Clone()
                clone.Parent = target
            end)
        end
        if ok then
            done = done + 1
        end
    end
    if app.clipboardCut then
        app.clipboard = {}
        app.clipboardCut = false
    end
    app.notify(string.format("%d object(s) pasted", done))
    app.refresh()
end

function actions.confirm(key, text)
    local now = os.clock()
    if app.confirmKey == key and now < app.confirmUntil then
        app.confirmKey = nil
        return true
    end
    app.confirmKey = key
    app.confirmUntil = now + 3
    app.notify(text)
    return false
end

function actions.delete()
    local items = app.selectedInstances()
    if #items == 0 then
        return
    end
    if not actions.confirm("delete", string.format("tap Delete again within 3 seconds to destroy %d object(s)", #items)) then
        return
    end
    local done = 0
    for _, inst in ipairs(items) do
        if pcall(inst.Destroy, inst) then
            done = done + 1
        end
    end
    app.activeTab.selected = {}
    app.activeTab.primary = nil
    app.notify(string.format("%d object(s) destroyed", done))
    app.refresh()
end

function actions.rename()
    local primary = app.primaryInstance()
    if not primary then
        return
    end
    dialog.prompt("Rename", primary.Name, function(text)
        if text ~= "" then
            props.apply("Name", text)
            app.refresh()
        end
    end)
end

function actions.newFolder()
    local target = app.activeTab.current
    if not util.isInstance(target) then
        app.notify("open a folder first")
        return
    end
    dialog.prompt("New folder name", "Folder", function(text)
        local folder = Instance.new("Folder")
        folder.Name = text ~= "" and text or "Folder"
        local ok = pcall(function()
            folder.Parent = target
        end)
        app.notify(ok and "folder created" or "could not create folder here")
        app.refresh()
    end)
end

function actions.moveInto(items, target)
    local moved = 0
    for _, inst in ipairs(items) do
        if inst ~= target and not target:IsDescendantOf(inst) then
            local ok = pcall(function()
                inst.Parent = target
            end)
            if ok then
                moved = moved + 1
            end
        end
    end
    app.notify(string.format("%d object(s) moved into %s", moved, target.Name))
    app.refresh()
end

function actions.copyText(kind)
    local items = app.selectedInstances()
    local parts = {}
    for _, inst in ipairs(items) do
        if kind == "path" then
            parts[#parts + 1] = util.luaPath(inst)
        elseif kind == "full" then
            parts[#parts + 1] = util.fullName(inst)
        elseif kind == "name" then
            parts[#parts + 1] = inst.Name
        else
            parts[#parts + 1] = inst.ClassName
        end
    end
    if #parts > 0 then
        util.setClipboard(table.concat(parts, "\n"))
    end
end

function actions.copyVariable()
    local parts = {}
    for _, inst in ipairs(app.selectedInstances()) do
        parts[#parts + 1] = string.format("local %s = %s", generator.identifier(inst.Name), util.luaPath(inst))
    end
    if #parts > 0 then
        util.setClipboard(table.concat(parts, "\n"))
    end
end

function actions.locate(inst)
    local adornee = inst
    if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") or inst:IsA("Attachment") then
        adornee = inst.Parent
    end
    if not adornee or not (adornee:IsA("BasePart") or adornee:IsA("Model")) then
        app.notify("this object cannot be highlighted")
        return
    end
    local highlight = Instance.new("Highlight")
    highlight.Name = util.randomName()
    highlight.FillColor = THEME.suspicious
    highlight.OutlineColor = Color3.new(1, 1, 1)
    highlight.FillTransparency = 0.5
    highlight.Adornee = adornee
    highlight.Parent = ui.guiParent
    app.highlights[#app.highlights + 1] = highlight
    task.delay(8, function()
        highlight:Destroy()
    end)
end

function actions.teleport(inst)
    local target = inst
    if inst:IsA("ProximityPrompt") or inst:IsA("ClickDetector") or inst:IsA("Attachment") then
        target = inst.Parent
    end
    local character = localPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or not target or not (target:IsA("BasePart") or target:IsA("Model")) then
        app.notify("cannot teleport to this object")
        return
    end
    root.CFrame = target:GetPivot() * CFrame.new(0, 3, 0)
end

function actions.dumpSubtree(inst)
    app.notify("dumping " .. inst.Name .. "...")
    task.spawn(function()
        local lines, count = {}, 0
        local function visit(node, depth)
            count = count + 1
            lines[#lines + 1] = string.rep("  ", depth) .. node.ClassName .. " " .. string.format("%q", node.Name)
            if count % YIELD_EVERY == 0 then
                task.wait()
            end
            if count >= 100000 then
                return
            end
            for _, child in ipairs(node:GetChildren()) do
                visit(child, depth + 1)
            end
        end
        visit(inst, 0)
        local path = util.writeFile(string.format("tree_%s_%d.txt", inst.Name:gsub("[^%w_%-]", "_"), os.time()), table.concat(lines, "\n"))
        app.notify(path and string.format("saved %d objects to %s", count, path) or "writefile is not available")
    end)
end

function actions.goToPath()
    dialog.prompt("Go to path", "", function(text)
        local inst, valid = props.resolvePath(text)
        if valid and inst then
            actions.reveal(inst)
        else
            app.notify("path not found")
        end
    end)
end

function actions.selectAll()
    local tab = app.activeTab
    tab.selected = {}
    for _, item in ipairs(app.listItems) do
        tab.selected[item] = true
        tab.primary = item
    end
    app.onSelectionChanged()
end

function actions.selectChildren()
    local primary = app.primaryInstance()
    if not primary then
        return
    end
    nav.go(app.activeTab, primary)
    actions.selectAll()
end

function actions.entries()
    local items = app.selectedInstances()
    local primary = app.primaryInstance()
    local entries = {}
    local function add(label, callback, condition)
        if condition == nil or condition then
            entries[#entries + 1] = { label = label, callback = callback }
        end
    end
    local hasItems = #items > 0
    local isScript = primary and primary:IsA("LuaSourceContainer")
    local isRemote = primary and remotePanel.current() ~= nil
    local isWorld = primary and (primary:IsA("BasePart") or primary:IsA("Model") or primary:IsA("ProximityPrompt") or primary:IsA("ClickDetector") or primary:IsA("Attachment"))
    add("Open", function()
        actions.open(app.activeTab.primary)
    end)
    add("Open in new tab", function()
        actions.openNewTab(primary)
    end, primary ~= nil)
    add("Properties", function()
        detail.select("Properties")
    end, hasItems)
    add("View script", function()
        detail.select("Script")
    end, isScript)
    add("Remote tools", function()
        detail.select("Remote")
    end, isRemote)
    add("Security scan selection", function()
        detail.select("Security")
        security.scan(true)
    end, hasItems)
    add("Add to generator targets", function()
        generator.addTargets(items)
        app.notify(string.format("%d added to generator", #items))
    end, hasItems)
    add("Monitor this object", function()
        detail.select("Monitor")
        monitor.start()
    end, primary ~= nil)
    add("Copy", function()
        actions.copy(false)
    end, hasItems)
    add("Cut", function()
        actions.copy(true)
    end, hasItems)
    add("Paste here", actions.paste, #app.clipboard > 0)
    add("Rename", actions.rename, primary ~= nil)
    add("Delete", actions.delete, hasItems)
    add("Copy Lua path", function()
        actions.copyText("path")
    end, hasItems)
    add("Copy full name", function()
        actions.copyText("full")
    end, hasItems)
    add("Copy name", function()
        actions.copyText("name")
    end, hasItems)
    add("Copy class", function()
        actions.copyText("class")
    end, hasItems)
    add("Copy as variable", actions.copyVariable, hasItems)
    add("Select children", actions.selectChildren, primary ~= nil and util.childCount(primary) > 0)
    add("Locate in world", function()
        actions.locate(primary)
    end, isWorld)
    add("Teleport to", function()
        actions.teleport(primary)
    end, isWorld)
    add("Dump subtree to file", function()
        actions.dumpSubtree(primary)
    end, primary ~= nil)
    add("New folder here", actions.newFolder)
    add("Select all", actions.selectAll)
    add("Go to path", actions.goToPath)
    add("Refresh", function()
        security.resetCache()
        app.refresh()
    end)
    return entries
end

function menu.close()
    if menu.overlay then
        menu.overlay:Destroy()
        menu.overlay = nil
    end
end

function menu.show(entries, position)
    menu.close()
    if #entries == 0 then
        return
    end
    local overlay = widgets.create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 50,
        AutoButtonColor = false,
    }, ui.gui)
    menu.overlay = overlay
    overlay.Activated:Connect(menu.close)
    local width = 220
    local screen = ui.gui.AbsoluteSize
    local height = math.min(#entries * 30 + 8, screen.Y - 16, 360)
    local origin = ui.gui.AbsolutePosition
    local x = math.clamp(position.X - origin.X, 4, math.max(4, screen.X - width - 4))
    local y = math.clamp(position.Y - origin.Y, 4, math.max(4, screen.Y - height - 4))
    local panel = widgets.create("ScrollingFrame", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = THEME.panelAlt,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 4,
        Active = true,
    }, overlay)
    widgets.corner(panel, 8)
    local stroke = Instance.new("UIStroke")
    stroke.Color = THEME.stroke
    stroke.Parent = panel
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 2)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.Parent = panel
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 4)
    padding.Parent = panel
    for _, entry in ipairs(entries) do
        local button = widgets.create("TextButton", {
            Size = UDim2.new(1, -8, 0, 28),
            BackgroundColor3 = THEME.button,
            Text = "  " .. entry.label,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, panel)
        widgets.corner(button, 5)
        button.Activated:Connect(function()
            menu.close()
            entry.callback()
        end)
    end
end

function dialog.close()
    if dialog.overlay then
        dialog.overlay:Destroy()
        dialog.overlay = nil
    end
end

function dialog.prompt(title, defaultText, onSubmit)
    dialog.close()
    local overlay = widgets.create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.5,
        ZIndex = 55,
        Active = true,
    }, ui.gui)
    dialog.overlay = overlay
    local panel = widgets.create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.4),
        Size = UDim2.new(0, 280, 0, 112),
        BackgroundColor3 = THEME.panelAlt,
    }, overlay)
    widgets.corner(panel, 8)
    widgets.create("TextLabel", {
        Size = UDim2.new(1, -16, 0, 24),
        Position = UDim2.fromOffset(8, 6),
        Text = title,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, panel)
    local box = widgets.create("TextBox", {
        Size = UDim2.new(1, -16, 0, 30),
        Position = UDim2.fromOffset(8, 34),
        BackgroundColor3 = THEME.button,
        Text = defaultText,
        ClearTextOnFocus = false,
    }, panel)
    widgets.corner(box, 5)
    local function submit()
        local text = util.trim(box.Text)
        dialog.close()
        onSubmit(text)
    end
    local ok = widgets.create("TextButton", {
        Size = UDim2.new(0.5, -12, 0, 30),
        Position = UDim2.new(0, 8, 1, -38),
        BackgroundColor3 = THEME.buttonActive,
        Text = "OK",
    }, panel)
    local cancel = widgets.create("TextButton", {
        Size = UDim2.new(0.5, -12, 0, 30),
        Position = UDim2.new(0.5, 4, 1, -38),
        BackgroundColor3 = THEME.button,
        Text = "Cancel",
    }, panel)
    widgets.corner(ok, 5)
    widgets.corner(cancel, 5)
    ok.Activated:Connect(submit)
    cancel.Activated:Connect(dialog.close)
    box.FocusLost:Connect(function(enterPressed)
        if enterPressed and dialog.overlay == overlay then
            submit()
        end
    end)
    box:CaptureFocus()
end

detail.names = { "Properties", "Script", "Security", "Monitor", "Generator", "Remote" }

function detail.select(name)
    app.detailTab = name
    if app.detailMode == "hidden" then
        app.detailMode = "half"
        ui.layout()
    end
    for key, page in pairs(ui.pages) do
        page.Visible = key == name
    end
    for key, button in pairs(ui.detailButtons) do
        button.BackgroundColor3 = key == name and THEME.buttonActive or THEME.button
    end
    detail.refresh()
end

function detail.refresh()
    if monitor.active then
        monitor.syncSelection()
    end
    if app.detailMode == "hidden" then
        return
    end
    local name = app.detailTab
    if name == "Properties" then
        props.rebuild()
    elseif name == "Script" then
        scriptView.sync()
    elseif name == "Remote" then
        remotePanel.sync()
    elseif name == "Generator" then
        generator.refreshTargets()
    end
end
function ui.verticalLayout(parent, padding)
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, padding or 2)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = parent
    local order = 0
    parent.ChildAdded:Connect(function(child)
        if child:IsA("GuiObject") then
            order = order + 1
            child.LayoutOrder = order
        end
    end)
    return layout
end

function ui.makeDraggable(handle)
    local dragging, lastPosition
    util.connect(handle.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = input
            lastPosition = input.Position
        end
    end)
    util.connect(UserInputService.InputChanged, function(input)
        if not dragging then
            return
        end
        local mouseMove = dragging.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
        if input ~= dragging and not mouseMove then
            return
        end
        local delta = input.Position - lastPosition
        lastPosition = input.Position
        local position = ui.window.Position
        ui.window.Position = UDim2.new(position.X.Scale, position.X.Offset + delta.X, position.Y.Scale, position.Y.Offset + delta.Y)
    end)
    util.connect(UserInputService.InputEnded, function(input)
        if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = nil
        end
    end)
end

function ui.makeResizable(grip)
    local resizing, lastPosition
    util.connect(grip.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = input
            lastPosition = input.Position
        end
    end)
    util.connect(UserInputService.InputChanged, function(input)
        if not resizing then
            return
        end
        local mouseMove = resizing.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
        if input ~= resizing and not mouseMove then
            return
        end
        local delta = input.Position - lastPosition
        lastPosition = input.Position
        local size = ui.window.Size
        local screen = ui.gui.AbsoluteSize
        ui.window.Size = UDim2.fromOffset(
            math.clamp(size.X.Offset + delta.X, MIN_WIDTH, screen.X),
            math.clamp(size.Y.Offset + delta.Y, MIN_HEIGHT, screen.Y)
        )
    end)
    util.connect(UserInputService.InputEnded, function(input)
        if resizing and (input == resizing or input.UserInputType == Enum.UserInputType.MouseButton1) then
            resizing = nil
        end
    end)
end

function ui.layout()
    local height = ui.body.AbsoluteSize.Y
    local mode = app.detailMode
    local detailHeight = mode == "hidden" and 0 or (mode == "full" and height or math.floor(height * 0.5))
    local listHeight = height - detailHeight
    ui.listArea.Size = UDim2.new(1, 0, 0, listHeight)
    ui.listArea.Visible = listHeight > 40
    ui.detailArea.Position = UDim2.new(0, 0, 0, listHeight)
    ui.detailArea.Size = UDim2.new(1, 0, 0, detailHeight)
    ui.detailArea.Visible = detailHeight > 0
    local width = ui.listArea.AbsoluteSize.X
    local sidebarWidth = app.sidebarVisible and math.min(SIDEBAR_WIDTH, math.floor(width * 0.45)) or 0
    ui.sidebar.Size = UDim2.new(0, sidebarWidth, 1, 0)
    ui.sidebar.Visible = sidebarWidth > 0
    ui.main.Position = UDim2.new(0, sidebarWidth, 0, 0)
    ui.main.Size = UDim2.new(1, -sidebarWidth, 1, 0)
end

function ui.renderTabs()
    for _, child in ipairs(ui.tabBar:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
    for _, tab in ipairs(app.tabs) do
        local active = tab == app.activeTab
        local holder = widgets.create("Frame", {
            Size = UDim2.new(0, 120, 1, -6),
            BackgroundColor3 = active and THEME.buttonActive or THEME.button,
        }, ui.tabBar)
        widgets.corner(holder, 5)
        local label = widgets.create("TextButton", {
            Size = UDim2.new(1, -22, 1, 0),
            BackgroundTransparency = 1,
            Text = nav.title(tab.current),
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, holder)
        label.Activated:Connect(function()
            if app.activeTab ~= tab then
                app.activeTab = tab
                app.searchResults = nil
                app.refresh()
            end
        end)
        if #app.tabs > 1 then
            local close = widgets.create("TextButton", {
                Size = UDim2.new(0, 22, 1, 0),
                Position = UDim2.new(1, -22, 0, 0),
                BackgroundTransparency = 1,
                Text = "x",
                TextColor3 = THEME.muted,
            }, holder)
            close.Activated:Connect(function()
                app.closeTab(tab)
            end)
        end
    end
    local add = widgets.create("TextButton", {
        Size = UDim2.new(0, 30, 1, -6),
        BackgroundColor3 = THEME.button,
        Text = "+",
        Font = Enum.Font.GothamBold,
    }, ui.tabBar)
    widgets.corner(add, 5)
    add.Activated:Connect(function()
        local tab = app.newTab(app.activeTab.current)
        app.activeTab = tab
        app.refresh()
    end)
end

function ui.renderBreadcrumb()
    for _, child in ipairs(ui.breadcrumb:GetChildren()) do
        if child:IsA("GuiObject") then
            child:Destroy()
        end
    end
    ui.breadcrumbZones = {}
    local chain = nav.chain(app.activeTab.current)
    for index, location in ipairs(chain) do
        local text = location == game and "game" or util.label(location)
        local button = widgets.create("TextButton", {
            Size = UDim2.new(0, math.max(34, #text * 7 + 14), 1, -6),
            BackgroundColor3 = index == #chain and THEME.buttonActive or THEME.button,
            Text = text,
        }, ui.breadcrumb)
        widgets.corner(button, 5)
        button.Activated:Connect(function()
            nav.go(app.activeTab, location)
        end)
        ui.breadcrumbZones[#ui.breadcrumbZones + 1] = { gui = button, location = location }
        if index < #chain then
            widgets.create("TextLabel", {
                Size = UDim2.new(0, 10, 1, 0),
                Text = ">",
                TextColor3 = THEME.muted,
            }, ui.breadcrumb)
        end
    end
    task.defer(function()
        if ui.breadcrumb.Parent then
            ui.breadcrumb.CanvasPosition = Vector2.new(ui.breadcrumb.AbsoluteCanvasSize.X, 0)
        end
    end)
end

function ui.breadcrumbDrop(position)
    for _, zone in ipairs(ui.breadcrumbZones) do
        if util.isInstance(zone.location) and zone.gui.Parent and util.contains(zone.gui, position) then
            local target = zone.location
            return {
                label = target.Name,
                drop = function(items)
                    actions.moveInto(items, target)
                end,
            }
        end
    end
    return nil
end

function ui.syncSearch()
    local tab = app.activeTab
    if ui.search:IsFocused() or ui.search.Text == tab.query then
        return
    end
    ui.updatingSearch = true
    ui.search.Text = tab.query
    ui.updatingSearch = false
end

function ui.syncToolbar()
    local tab = app.activeTab
    local buttons = ui.toolbarButtons
    buttons.Back.BackgroundColor3 = #tab.back > 0 and THEME.button or THEME.window
    buttons.Fwd.BackgroundColor3 = #tab.forward > 0 and THEME.button or THEME.window
    buttons.Multi.BackgroundColor3 = app.multi and THEME.buttonActive or THEME.button
    buttons.View.Text = "View: " .. app.viewMode
    buttons.Sort.Text = "Sort: " .. app.sortMode
    buttons.Deep.Text = "Deep: " .. (app.deep and "On" or "Off")
    buttons.Deep.BackgroundColor3 = app.deep and THEME.buttonActive or THEME.button
    buttons.Tree.BackgroundColor3 = app.sidebarVisible and THEME.buttonActive or THEME.button
    for name, button in pairs(ui.chipButtons) do
        button.BackgroundColor3 = name == app.chip and THEME.buttonActive or THEME.button
    end
end

function ui.cycle(list, current)
    for index, value in ipairs(list) do
        if value == current then
            return list[index % #list + 1]
        end
    end
    return list[1]
end

function ui.buildToolbar()
    local specs = {
        { "Back", 44, function()
            nav.back(app.activeTab)
        end },
        { "Fwd", 44, function()
            nav.forward(app.activeTab)
        end },
        { "Up", 38, function()
            nav.up(app.activeTab)
        end },
        { "Refresh", 60, function()
            security.resetCache()
            app.refresh()
        end },
        { "Copy", 46, function()
            actions.copy(false)
        end },
        { "Cut", 40, function()
            actions.copy(true)
        end },
        { "Paste", 48, actions.paste },
        { "Delete", 52, actions.delete },
        { "Rename", 58, actions.rename },
        { "NewDir", 56, actions.newFolder },
        { "Go", 36, actions.goToPath },
        { "Multi", 52, function()
            app.multi = not app.multi
            ui.syncToolbar()
            app.notify(app.multi and "multi-select on: tap to add or remove objects" or "multi-select off")
        end },
        { "View", 78, function()
            app.viewMode = ui.cycle({ "All", "Server", "Client" }, app.viewMode)
            app.refresh()
        end },
        { "Sort", 86, function()
            app.sortMode = ui.cycle({ "Name", "Class", "Kids", "Raw" }, app.sortMode)
            app.refresh()
        end },
        { "Deep", 72, function()
            app.deep = not app.deep
            listView.deepSearch(app.activeTab)
            ui.syncToolbar()
        end },
        { "Panel", 52, function()
            app.detailMode = ui.cycle({ "half", "full", "hidden" }, app.detailMode)
            ui.layout()
            detail.refresh()
        end },
        { "Tree", 42, function()
            app.sidebarVisible = not app.sidebarVisible
            ui.layout()
            ui.syncToolbar()
        end },
        { "Menu", 48, function()
            local button = ui.toolbarButtons.Menu
            menu.show(actions.entries(), Vector2.new(button.AbsolutePosition.X, button.AbsolutePosition.Y + button.AbsoluteSize.Y))
        end },
    }
    ui.toolbarButtons = {}
    for _, spec in ipairs(specs) do
        ui.toolbarButtons[spec[1]] = widgets.button(ui.toolbar, spec[1], spec[2], spec[3])
    end
end

function ui.buildChips()
    ui.chipButtons = {}
    for _, chip in ipairs(filters.chips) do
        local name = chip[1]
        ui.chipButtons[name] = widgets.button(ui.chips, name, #name * 7 + 20, function()
            app.chip = name
            if app.deep then
                listView.deepSearch(app.activeTab)
            else
                app.refresh()
            end
        end)
    end
end

function ui.buildPropertiesPage(page)
    ui.propsList = widgets.create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.panel,
        ScrollBarThickness = 5,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, page)
    ui.verticalLayout(ui.propsList, 2)
end

function ui.buildScriptPage(page)
    local strip = widgets.strip(page, UDim2.new(1, 0, 0, 34), UDim2.new())
    local items = {
        { "Reload", 56, function()
            local state = scriptView.state
            if state.instance then
                app.scriptCache[state.instance] = nil
                scriptView.load(state.instance)
            end
        end },
        { "Deobf", 52, function()
            scriptView.transform("deobfuscating", scriptTools.deobfuscate)
        end },
        { "Beautify", 62, function()
            scriptView.transform("formatting", scriptTools.beautify)
        end },
        { "Raw", 40, scriptView.restore },
        { "Analyze", 60, scriptView.analyze },
        { "Consts", 54, scriptView.constantsReport },
        { "Env", 40, scriptView.environmentReport },
        { "Vars", 44, scriptView.exportVariables },
        { "Copy", 46, scriptView.copy },
        { "Save", 46, scriptView.save },
        { "Prev", 44, function()
            scriptView.page(-1)
        end },
        { "Next", 44, function()
            scriptView.page(1)
        end },
    }
    for _, spec in ipairs(items) do
        widgets.button(strip, spec[1], spec[2], spec[3])
    end
    ui.scriptInfo = widgets.create("TextLabel", {
        Position = UDim2.fromOffset(6, 34),
        Size = UDim2.new(1, -12, 0, 18),
        Text = "select a script",
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 11,
    }, page)
    local holder = widgets.create("Frame", {
        Position = UDim2.fromOffset(0, 52),
        Size = UDim2.new(1, 0, 1, -52),
        BackgroundColor3 = THEME.window,
    }, page)
    ui.scriptScroller, ui.scriptBox = widgets.textArea(holder, false)
end

function ui.buildSecurityPage(page)
    local strip = widgets.strip(page, UDim2.new(1, 0, 0, 34), UDim2.new())
    widgets.button(strip, "Scan Here", 72, function()
        security.scan(false)
    end)
    widgets.button(strip, "Scan Selected", 92, function()
        security.scan(true)
    end)
    ui.securityDeep = widgets.button(strip, "Deep scripts: Off", 120, function()
        security.state.deepScripts = not security.state.deepScripts
        ui.securityDeep.Text = "Deep scripts: " .. (security.state.deepScripts and "On" or "Off")
        ui.securityDeep.BackgroundColor3 = security.state.deepScripts and THEME.buttonActive or THEME.button
    end)
    widgets.button(strip, "Save Report", 84, security.saveReport)
    ui.securitySummary = widgets.create("TextLabel", {
        Position = UDim2.fromOffset(6, 34),
        Size = UDim2.new(1, -12, 0, 18),
        Text = "run a scan to find suspicious objects",
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 11,
    }, page)
    local holder = widgets.create("Frame", {
        Position = UDim2.fromOffset(0, 52),
        Size = UDim2.new(1, 0, 1, -104),
        BackgroundColor3 = THEME.panel,
    }, page)
    security.list = widgets.virtualList(holder, security.createRow, security.bind)
    ui.securityDetail = widgets.create("TextLabel", {
        Position = UDim2.new(0, 6, 1, -50),
        Size = UDim2.new(1, -12, 0, 48),
        Text = "tap a finding to see why it was flagged",
        TextColor3 = THEME.muted,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextSize = 11,
    }, page)
end

function ui.buildMonitorPage(page)
    local strip = widgets.strip(page, UDim2.new(1, 0, 0, 34), UDim2.new())
    ui.monitorToggle = widgets.button(strip, "Start", 56, monitor.toggle)
    widgets.button(strip, "Clear", 50, monitor.clear)
    widgets.button(strip, "Save", 46, monitor.save)
    local holder = widgets.create("Frame", {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 1, -34),
        BackgroundColor3 = THEME.window,
    }, page)
    ui.monitorScroller, ui.monitorBox = widgets.textArea(holder, false)
    ui.monitorBox.Text = "start the monitor to watch the current folder (added and removed objects) and property changes of the selected object"
end

function ui.buildGeneratorPage(page)
    local strip = widgets.strip(page, UDim2.new(1, 0, 0, 34), UDim2.new())
    widgets.button(strip, "Add Selected", 86, function()
        local items = app.selectedInstances()
        if #items == 0 then
            app.notify("select objects first")
            return
        end
        generator.addTargets(items)
    end)
    widgets.button(strip, "Remove", 56, function()
        generator.removeTargets(generator.selectedTargets())
    end)
    widgets.button(strip, "Clear", 48, generator.clearTargets)
    widgets.button(strip, "Wait", 46, function()
        generator.options.wait = not generator.options.wait
        generator.refreshTargets()
    end)
    widgets.button(strip, "Helpers", 60, function()
        generator.options.helpers = not generator.options.helpers
        generator.refreshTargets()
    end)
    widgets.button(strip, "Loop", 46, function()
        generator.options.loop = not generator.options.loop
        generator.refreshTargets()
    end)
    widgets.button(strip, "Copy", 46, generator.copy)
    widgets.button(strip, "Save", 46, generator.save)
    ui.generatorInfo = widgets.create("TextLabel", {
        Position = UDim2.fromOffset(6, 34),
        Size = UDim2.new(1, -12, 0, 18),
        Text = "",
        TextColor3 = THEME.muted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextSize = 11,
    }, page)
    ui.targetPanel = widgets.create("Frame", {
        Position = UDim2.fromOffset(0, 52),
        Size = UDim2.new(1, 0, 0.34, 0),
        BackgroundColor3 = THEME.panel,
    }, page)
    ui.targetList = widgets.virtualList(ui.targetPanel, generator.createRow, generator.bind)
    local holder = widgets.create("Frame", {
        Position = UDim2.new(0, 0, 0.34, 54),
        Size = UDim2.new(1, 0, 0.66, -54),
        BackgroundColor3 = THEME.window,
    }, page)
    ui.generatorScroller, ui.generatorBox = widgets.textArea(holder, false)
end

function ui.buildRemotePage(page)
    local scroller = widgets.create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = THEME.panel,
        ScrollBarThickness = 5,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, page)
    ui.verticalLayout(scroller, 4)
    ui.remoteInfo = widgets.create("TextLabel", {
        Size = UDim2.new(1, -12, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = "select a RemoteEvent or RemoteFunction",
        TextColor3 = THEME.text,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, scroller)
    ui.remoteArgs = widgets.create("TextBox", {
        Size = UDim2.new(1, -12, 0, 30),
        BackgroundColor3 = THEME.button,
        PlaceholderText = 'arguments: 1, "text", true, Vector3.new(0, 5, 0), game.Workspace.Part',
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, scroller)
    widgets.corner(ui.remoteArgs, 5)
    local row = widgets.create("Frame", {
        Size = UDim2.new(1, -12, 0, 32),
        BackgroundTransparency = 1,
    }, scroller)
    local fire = widgets.create("TextButton", {
        Size = UDim2.new(0.5, -4, 1, 0),
        BackgroundColor3 = THEME.buttonActive,
        Text = "Fire / Invoke",
    }, row)
    local copy = widgets.create("TextButton", {
        Size = UDim2.new(0.5, -4, 1, 0),
        Position = UDim2.new(0.5, 4, 0, 0),
        BackgroundColor3 = THEME.button,
        Text = "Copy code",
    }, row)
    widgets.corner(fire, 5)
    widgets.corner(copy, 5)
    util.connect(fire.Activated, remotePanel.fire)
    util.connect(copy.Activated, remotePanel.copyCode)
    ui.remoteOutput = widgets.create("TextLabel", {
        Size = UDim2.new(1, -12, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = "",
        TextColor3 = THEME.ok,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, scroller)
end

function ui.build()
    local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
    local width = math.clamp(viewport.X - 20, MIN_WIDTH, 780)
    local height = math.clamp(viewport.Y - 40, MIN_HEIGHT, 540)
    local hui = util.globalFn("gethui")
    ui.guiParent = type(hui) == "function" and hui() or CoreGui
    local gui = Instance.new("ScreenGui")
    gui.Name = util.randomName()
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 998
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local protect = util.globalFn("protect_gui")
    if type(protect) == "function" then
        pcall(protect, gui)
    end
    gui.Parent = ui.guiParent
    ui.gui = gui

    local window = widgets.create("Frame", {
        Name = util.randomName(),
        Position = UDim2.fromOffset(10, 40),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = THEME.window,
        ClipsDescendants = true,
        Active = true,
    }, gui)
    widgets.corner(window, 8)
    local stroke = Instance.new("UIStroke")
    stroke.Color = THEME.stroke
    stroke.Parent = window
    ui.window = window

    local header = widgets.create("Frame", {
        Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
        BackgroundColor3 = THEME.panelAlt,
        Active = true,
    }, window)
    widgets.create("TextLabel", {
        Size = UDim2.new(1, -120, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        Text = "Explorer",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, header)
    local function headerButton(text, offset)
        local button = widgets.create("TextButton", {
            Size = UDim2.new(0, 34, 1, -6),
            Position = UDim2.new(1, offset, 0, 3),
            BackgroundColor3 = THEME.button,
            Text = text,
            Font = Enum.Font.GothamBold,
        }, header)
        widgets.corner(button, 5)
        return button
    end
    local minimize = headerButton("-", -114)
    local maximize = headerButton("[]", -76)
    local close = headerButton("X", -38)
    ui.makeDraggable(header)

    ui.tabBar = widgets.strip(window, UDim2.new(1, 0, 0, TAB_HEIGHT), UDim2.fromOffset(0, HEADER_HEIGHT))
    ui.toolbar = widgets.strip(window, UDim2.new(1, 0, 0, TOOLBAR_HEIGHT), UDim2.fromOffset(0, HEADER_HEIGHT + TAB_HEIGHT))
    ui.toolbar.BackgroundColor3 = THEME.panelAlt
    ui.buildToolbar()

    local navTop = HEADER_HEIGHT + TAB_HEIGHT + TOOLBAR_HEIGHT
    ui.breadcrumb = widgets.strip(window, UDim2.new(0.58, 0, 0, NAV_HEIGHT), UDim2.fromOffset(0, navTop))
    ui.search = widgets.create("TextBox", {
        Position = UDim2.new(0.58, 4, 0, navTop + 3),
        Size = UDim2.new(0.42, -8, 0, NAV_HEIGHT - 6),
        BackgroundColor3 = THEME.button,
        PlaceholderText = "search  class:Part tag:x attr:x prop:Anchored=true",
        PlaceholderColor3 = THEME.muted,
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, window)
    widgets.corner(ui.search, 5)
    util.connect(ui.search:GetPropertyChangedSignal("Text"), function()
        if not ui.updatingSearch then
            app.searchChanged(ui.search.Text)
        end
    end)

    local chipTop = navTop + NAV_HEIGHT
    ui.chips = widgets.strip(window, UDim2.new(1, 0, 0, CHIP_HEIGHT), UDim2.fromOffset(0, chipTop))
    ui.buildChips()

    local bodyTop = chipTop + CHIP_HEIGHT
    ui.body = widgets.create("Frame", {
        Position = UDim2.fromOffset(0, bodyTop),
        Size = UDim2.new(1, 0, 1, -(bodyTop + STATUS_HEIGHT)),
        BackgroundColor3 = THEME.window,
    }, window)
    ui.listArea = widgets.create("Frame", { Size = UDim2.new(1, 0, 0.5, 0), BackgroundTransparency = 1 }, ui.body)
    ui.sidebar = widgets.create("Frame", { Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0), BackgroundColor3 = THEME.panel }, ui.listArea)
    ui.main = widgets.create("Frame", {
        Position = UDim2.new(0, SIDEBAR_WIDTH, 0, 0),
        Size = UDim2.new(1, -SIDEBAR_WIDTH, 1, 0),
        BackgroundColor3 = THEME.panel,
    }, ui.listArea)
    treeView.list = widgets.virtualList(ui.sidebar, treeView.createRow, treeView.bind)
    listView.list = widgets.virtualList(ui.main, listView.createRow, listView.bind)

    ui.detailArea = widgets.create("Frame", {
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0.5, 0),
        BackgroundColor3 = THEME.window,
    }, ui.body)
    local detailStrip = widgets.strip(ui.detailArea, UDim2.new(1, 0, 0, DETAIL_TAB_HEIGHT), UDim2.new())
    detailStrip.BackgroundColor3 = THEME.panelAlt
    ui.detailButtons, ui.pages = {}, {}
    local pageHolder = widgets.create("Frame", {
        Position = UDim2.fromOffset(0, DETAIL_TAB_HEIGHT),
        Size = UDim2.new(1, 0, 1, -DETAIL_TAB_HEIGHT),
        BackgroundColor3 = THEME.panel,
    }, ui.detailArea)
    local builders = {
        Properties = ui.buildPropertiesPage,
        Script = ui.buildScriptPage,
        Security = ui.buildSecurityPage,
        Monitor = ui.buildMonitorPage,
        Generator = ui.buildGeneratorPage,
        Remote = ui.buildRemotePage,
    }
    for _, name in ipairs(detail.names) do
        ui.detailButtons[name] = widgets.button(detailStrip, name, #name * 8 + 22, function()
            detail.select(name)
        end)
        local page = widgets.create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = THEME.panel,
            Visible = false,
        }, pageHolder)
        ui.pages[name] = page
        builders[name](page)
    end

    local statusBar = widgets.create("Frame", {
        Position = UDim2.new(0, 0, 1, -STATUS_HEIGHT),
        Size = UDim2.new(1, 0, 0, STATUS_HEIGHT),
        BackgroundColor3 = THEME.panelAlt,
    }, window)
    ui.statusText = widgets.create("TextLabel", {
        Position = UDim2.fromOffset(8, 0),
        Size = UDim2.new(0.62, -8, 1, 0),
        Text = "",
        TextColor3 = THEME.muted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, statusBar)
    ui.message = widgets.create("TextLabel", {
        Position = UDim2.new(0.62, 0, 0, 0),
        Size = UDim2.new(0.38, -30, 1, 0),
        Text = "",
        TextColor3 = THEME.ok,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, statusBar)

    local grip = widgets.create("TextButton", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.fromScale(1, 1),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "//",
        TextColor3 = THEME.muted,
        ZIndex = 30,
    }, window)
    ui.makeResizable(grip)

    ui.ghost = widgets.create("TextLabel", {
        Size = UDim2.new(0, 0, 0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 0,
        BackgroundColor3 = THEME.button,
        Visible = false,
        ZIndex = 60,
        Text = "",
    }, gui)
    widgets.corner(ui.ghost, 5)
    local ghostPadding = Instance.new("UIPadding")
    ghostPadding.PaddingLeft = UDim.new(0, 8)
    ghostPadding.PaddingRight = UDim.new(0, 8)
    ghostPadding.Parent = ui.ghost

    local restored
    util.connect(minimize.Activated, function()
        if restored then
            window.Size = restored
            restored = nil
        else
            restored = window.Size
            window.Size = UDim2.new(window.Size.X.Scale, window.Size.X.Offset, 0, HEADER_HEIGHT)
        end
    end)
    local previous
    util.connect(maximize.Activated, function()
        if previous then
            window.Size, window.Position = previous[1], previous[2]
            previous = nil
        else
            previous = { window.Size, window.Position }
            local screen = gui.AbsoluteSize
            window.Position = UDim2.fromOffset(4, 4)
            window.Size = UDim2.fromOffset(screen.X - 8, screen.Y - 8)
        end
    end)
    util.connect(close.Activated, function()
        gui.Enabled = false
    end)
    util.connect(window:GetPropertyChangedSignal("AbsoluteSize"), ui.layout)
    ui.layout()
end

function app.start()
    gesture.install()
    ui.build()
    dnd.providers = { listView.dropAt, treeView.dropAt, ui.breadcrumbDrop, generator.dropAt }
    local tab = app.newTab(game)
    app.activeTab = tab
    detail.select("Properties")
    app.refresh()
    app.notify("explorer ready")
end

function app.destroy()
    app.alive = false
    monitor.stop()
    menu.close()
    dialog.close()
    for _, connection in ipairs(app.connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    for _, connection in ipairs(app.locationConnections) do
        connection:Disconnect()
    end
    for _, highlight in ipairs(app.highlights) do
        pcall(function()
            highlight:Destroy()
        end)
    end
    if ui.gui then
        ui.gui:Destroy()
    end
    env.MeowXExplorer = nil
end

env.MeowXExplorer = {
    open = function()
        ui.gui.Enabled = true
        app.refresh()
    end,
    close = function()
        ui.gui.Enabled = false
    end,
    toggle = function()
        ui.gui.Enabled = not ui.gui.Enabled
    end,
    destroy = app.destroy,
}

app.start()
