local MX = loadstring(game:HttpGet("https://raw.githubusercontent.com/yuewny/v3/main/Source.lua"))()

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local C = Color3.fromRGB

local session = { stolen = 0, placed = 0, income = 0, lastItem = "--", best = "--", bestValue = 0 }
local joinedAt = os.clock()

local function demo(title, text)
	MX:Info(title, text or "Example only, nothing happens.", 2)
end

local function toolOptions()
	local options, seen = {}, {}
	for _, container in ipairs({ LocalPlayer:FindFirstChildOfClass("Backpack") or false, LocalPlayer.Character or false }) do
		if container then
			for _, item in ipairs(container:GetChildren()) do
				if item:IsA("Tool") and not seen[item.Name] then
					seen[item.Name] = true
					options[#options + 1] = { Name = item.Name, Image = item, Subtitle = item.ToolTip, Group = "Available" }
				end
			end
		end
	end
	return options
end

local function petCount()
	local folder = LocalPlayer:FindFirstChild("Pets")
	return folder and #folder:GetChildren() or 0
end

MX:SetChangelog({
	{
		Version = "1.4", Title = "Update v1.4", Badge = "NEW", Time = os.time(), Author = "MX Hub",
		Text = "New Home page with a moving game banner, a session card and an inventory card. Icons now load by name from the repository, with coloured Roblox style icons for stats and items. Found a bug or have an idea? Join our Discord and report it there.",
		Buttons = { { Title = "Main", Tab = "Main" }, { Title = "Manage", Tab = "Manage" }, { Title = "Events", Tab = "Events" } },
	},
	{
		Version = "1.3", Title = "Update v1.3", Badge = "FIX", Date = "12 Dec 2026", Author = "MX Hub",
		Text = "Dropdowns with many options now open from the right, the steal panel closes to the side, and sliders show Off at zero.",
		Buttons = { { Title = "Settings", Tab = "Settings" } },
	},
})

local Window = MX:CreateWindow({
	Title = "MX HUB",
	Footer = "MX Hub",
	NotifyPosition = "TopRight",
	MobileButton = "Auto",
	Home = {
		Discord = { Title = "MX Discord", Subtitle = "Updates & support", Invite = "discord.gg/example" },
		Stats = {
			{ Title = "Stolen", Icon = "egg", Value = function() return session.stolen end },
			{ Title = "In Pen", Icon = "check", Value = function() return session.placed end },
			{ Title = "Income /s", Icon = "cash", Value = function() return "$" .. session.income .. "/s" end },
		},
		Highlights = {
			{ Title = "Last Item", Icon = "paw", Value = function() return session.lastItem end },
			{ Title = "Best Steal", Icon = "trophy", Value = function() return session.best end },
		},
		Session = {
			{ Title = "Server Time", Icon = "moon-cloud", Value = function()
				local seconds = math.floor(workspace.DistributedGameTime)
				return string.format("%dm %02ds", math.floor(seconds / 60), seconds % 60)
			end },
		},
		Inventory = {
			{ Title = "Egg bag", Icon = "rainbow-egg", Value = function() return #toolOptions(), 100 end, Button = "Open", Callback = function() demo("Egg bag", #toolOptions() .. " tools") end },
			{ Title = "Pet bag", Icon = "paw", Value = function() return petCount(), 250 end, Button = "Open", Callback = function() demo("Pet bag", petCount() .. " pets") end },
		},
	},
	Settings = {
		AutoExecute = 'loadstring(game:HttpGet("https://raw.githubusercontent.com/yuewny/v3/main/Example.lua"))()',
		Webhook = {
			Categories = { "Flying", "Land" },
			Mutations = { "Normal", "Golden", "Rainbow" },
			Events = { "Stolen Items" },
		},
	},
})

local Main = Window:AddTab({ Title = "Main", Icon = "egg" })
local Automation = Main:AddSubTab({ Title = "Automation", Icon = "bot" })
local Predictor = Main:AddSubTab({ Title = "Predictor", Icon = "sparkles" })

local Auto = Automation:AddGroupbox({ Title = "Auto Steal", Icon = "zap", Side = "Left" })
local AutoStats = Auto:AddStatGrid({ Columns = 2, Items = {
	{ Title = "Stolen", Icon = "egg", Value = function() return session.stolen end },
	{ Title = "Status", Icon = "moon", Value = "Idle" },
	{ Title = "Speed", Icon = "boots", Value = 30 },
	{ Title = "Bag", Icon = "egg", Value = function() return #toolOptions() end, Max = 115 },
} })
Auto:AddToggle({ Title = "Auto Steal", Flag = "auto_steal", Keybind = Enum.KeyCode.X, Callback = function(v) AutoStats:Set("Status", v and "Running" or "Idle") end })
Auto:AddDropdown({ Title = "Move To Egg", Flag = "move_to", Values = { "Teleport", "Tween", "Walk" }, Default = "Teleport" })
Auto:AddDropdown({ Title = "Delivery Method", Flag = "delivery", Values = { "Quick Steps", "Direct" }, Default = "Quick Steps" })
Auto:AddSlider({ Title = "Speed", Flag = "move_speed", Min = 16, Max = 120, Default = 30 })

local Filter = Automation:AddGroupbox({ Title = "Filter", Icon = "funnel", Side = "Right" })
Filter:AddDropdown({ Title = "Zones", Flag = "zones", Multi = true, Drawer = true, Search = true, Values = {
	{ Name = "Tundra", Subtitle = "9 eggs", Group = "Zones" },
	{ Name = "Aliens", Subtitle = "11 eggs", Group = "Zones" },
	{ Name = "Enchanted Forest", Subtitle = "8 eggs", Group = "Zones" },
	{ Name = "Angels & Demons", Subtitle = "7 eggs", Group = "Zones" },
} })
Filter:AddDropdown({ Title = "Steal First", Flag = "steal_first", Values = { "Highest Earnings", "Rarest", "Nearest" }, Default = "Highest Earnings" })
Filter:AddDropdown({ Title = "Rarities", Flag = "rarities", Multi = true, Values = { "Common", "Rare", "Epic", "Legendary", "Cosmic" } })
Filter:AddSlider({ Title = "Min $/s", Flag = "min_income", Min = 0, Max = 1000, Default = 0 })
Filter:AddSlider({ Title = "Min KG", Flag = "min_weight", Min = 0, Max = 100, Default = 0 })
Filter:AddNumberInput({ Title = "Keep Amount", Flag = "keep_amount", Min = 0, Max = 500, Default = 25, Increment = 5 })

local Ready = Predictor:AddGroupbox({ Title = "Incubator", Icon = "clock", Side = "Left" })
local Hatch = Ready:AddProgress({ Title = "Golden Egg", Default = 20 })
Ready:AddButton({ Title = "Hatch", Description = "Fills the bar, then notifies", Callback = function()
	for percent = 0, 100, 5 do
		Hatch:Set(percent)
		task.wait(0.05)
	end
	MX:Notify({ Title = "MX Hub", Content = "Hatched Golden Egg", Image = MX:GetIcon("color:golden-egg"), Duration = 4 })
end })

local Manage = Window:AddTab({ Title = "Manage", Icon = "package" })
local Inventory = Manage:AddSubTab({ Title = "Inventory", Icon = "backpack" })
local Tools = Manage:AddSubTab({ Title = "Tools", Icon = "wrench" })

local Equip = Inventory:AddGroupbox({ Title = "Equip Best", Icon = "swords", Side = "Left" })
local Weapons = Equip:AddDropdown({ Title = "Weapons", Flag = "weapons", Multi = true, Drawer = true, Values = toolOptions() })
Equip:AddButton({ Title = "Refresh Weapons", Callback = function() Weapons:Refresh(toolOptions()) end })

local Sell = Inventory:AddGroupbox({ Title = "Sell Pets", Icon = "banknote", Side = "Right" })
Sell:AddDropdown({ Title = "Keep Rarities", Flag = "keep_rarities", Multi = true, Values = { "Epic", "Legendary", "Cosmic" } })
Sell:AddButton({ Title = "Sell", Hold = 1, Description = "Hold to confirm", Callback = function() MX:Success("Sold", "Example only.") end })

local Server = Tools:AddGroupbox({ Title = "Tools", Icon = "wrench", Side = "Left" })
Server:AddTextbox({ Title = "Job ID", Flag = "job_id", Placeholder = "Paste a job id" })
Server:AddPlayerDropdown({ Title = "Player", Flag = "target_player" })
Server:AddKeybind({ Title = "Teleport Key", Flag = "teleport_key", Default = Enum.KeyCode.V, Mode = "Press", Callback = function() demo("Teleport", "Key pressed") end })
Server:AddColorPicker({ Title = "Highlight", Flag = "highlight", Default = C(255, 120, 170) })

local StealPanel = MX:CreatePanel({
	Title = "Steal Panel",
	Visible = false,
	ActionText = "STEAL",
	Footer = "%d targets",
	Position = UDim2.new(1, -70, 0.5, 0),
	Button = { Position = UDim2.new(1, -56, 0.3, 0), Size = 46 },
	Toggles = {
		{ Title = "Auto Steal", Flag = "panel_auto", Callback = function(v) demo("Auto Steal", v and "On" or "Off") end },
		{ Title = "Anti Guard", Flag = "panel_guard", Callback = function(v) demo("Anti Guard", v and "On" or "Off") end },
	},
	Sort = { "Rarity", "Income", "Weight", "Value", "Index" },
	OnAction = function(item)
		session.stolen += 1
		session.lastItem = item.Name
		if item.Order > session.bestValue then
			session.best, session.bestValue = item.Name, item.Order
		end
		MX:PostItem({ Event = "Stolen Items", Name = item.Name, Category = item.Category, Rarity = item.Rarity, Mutation = "Normal", Weight = item.Weight, Value = item.Order, ValueText = item.Value })
		MX:Notify({ Title = item.Name, Rarity = item.Rarity, Value = item.Value, Image = item.Image, Status = "selected", Extra = item.Extra, Duration = 4 })
	end,
	Items = {
		{ Name = "Glacier Walrus", Rarity = "Cosmic", Value = "$62M/s", Order = 62e6, Extra = "x1.02", Category = "Land", Weight = 40, Index = 2, Image = MX:GetIcon("color:paw") },
		{ Name = "Demon Hound", Rarity = "Legendary", Value = "$21.6M/s", Order = 21.6e6, Extra = "x0.92", Category = "Land", Weight = 55, Index = 1, Image = MX:GetIcon("color:golden-egg") },
		{ Name = "Albatross", Rarity = "Epic", Value = "$7.73K/s", Order = 7730, Extra = "x0.87", Category = "Flying", Weight = 12, Index = 3, Image = MX:GetIcon("color:egg") },
	},
})

local Events = Window:AddTab({ Title = "Events", Icon = "gift" })
local Christmas = Events:AddSubTab({ Title = "Christmas", Icon = "bell" })
local Tundra = Events:AddSubTab({ Title = "Tundra", Icon = "snowflake" })

local Advent = Christmas:AddGroupbox({ Title = "Advent Calendar", Icon = "calendar", Side = "Left" })
Advent:AddStatGrid({ Columns = 2, Items = {
	{ Title = "Day", Icon = "star", Value = 2 },
	{ Title = "Claimed", Icon = "clover", Value = 0, Max = 14 },
} })
Advent:AddToggle({ Title = "Auto Claim", Flag = "advent_claim" })

local World = Christmas:AddGroupbox({ Title = "Christmas World", Icon = "globe", Side = "Right" })
World:AddToggle({ Title = "Auto Steal Christmas Eggs", Flag = "christmas_steal" })
World:AddButton({ Title = "Open Steal Panel", Callback = function() StealPanel:Toggle() end })

local Frozen = Tundra:AddGroupbox({ Title = "Frozen Frontier", Icon = "mountain", Side = "Left" })
Frozen:AddToggle({ Title = "Auto Farm Tundra", Flag = "tundra_auto" })
Frozen:AddButton({ Title = "Session Length", Callback = function() demo("Session", math.floor(os.clock() - joinedAt) .. " seconds") end })

Window:AddPlayerTab()
Window:AddVisualsTab()

MX:LoadAutoConfig()
MX:Info("MX HUB", "Loaded. Tap the MX button or press INSERT.")
