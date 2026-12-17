local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local UI_Parent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================================
-- 1. AUTO QUEST (Experience Is Power)
-- ============================================================================
getgenv().AutoQuest_ExperienceIsPower = true
local clickDelay = 1.5

local function getExperienceClickDetector()
	local questModel = Workspace:FindFirstChild("Experience Is Power")
	if not questModel then return nil end

	local clickPart = questModel:FindFirstChild("ClickPart")
	if not clickPart then return nil end

	return clickPart:FindFirstChildOfClass("ClickDetector")
end

task.spawn(function()
	while task.wait(clickDelay) do
		if not getgenv().AutoQuest_ExperienceIsPower then continue end
		if type(fireclickdetector) ~= "function" then
			warn("[AutoQuest] Executor ไม่รองรับ fireclickdetector")
			break
		end

		local detector = getExperienceClickDetector()
		if detector then
			pcall(function()
				fireclickdetector(detector, 100)
			end)
		end
	end
end)

-- ============================================================================
-- 2. QUICK TP (วาร์ปทีละครั้งตามจุดที่เลือก)
-- ============================================================================
local TeleportCoords = {
	fuse = Vector3.new(1587, 951, -1466),
	kira = Vector3.new(1106, 875, -1092),
	quest = Vector3.new(1895, 875, -214),
	ultimate_dummy = Vector3.new(833, 1031, -1228)
}

local function getExperienceQuestCFrame()
	local questModel = Workspace:FindFirstChild("Experience Is Power")
	if not questModel then return nil end

	local clickPart = questModel:FindFirstChild("ClickPart")
	if clickPart and clickPart:IsA("BasePart") then
		return clickPart.CFrame * CFrame.new(0, 2, 0)
	end
	return nil
end

getgenv().TP = function(targetName)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return false end

	local key = tostring(targetName):lower()
	local targetCF = nil

	if key == "exp_quest" or key == "experience" then
		targetCF = getExperienceQuestCFrame()
	elseif TeleportCoords[key] then
		targetCF = CFrame.new(TeleportCoords[key] + Vector3.new(0, 2, 0))
	end

	if targetCF then
		root.CFrame = targetCF
		return true
	end
	return false
end

if UI_Parent:FindFirstChild("QuickTP_GUI") then
	UI_Parent.QuickTP_GUI:Destroy()
end

local QuickTPGui = Instance.new("ScreenGui")
QuickTPGui.Name = "QuickTP_GUI"
QuickTPGui.Parent = UI_Parent

local TPMainFrame = Instance.new("Frame")
TPMainFrame.Size = UDim2.new(0, 180, 0, 225)
TPMainFrame.Position = UDim2.new(0, 20, 0.5, -110)
TPMainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
TPMainFrame.BorderSizePixel = 0
TPMainFrame.Active = true
TPMainFrame.Draggable = true
TPMainFrame.ClipsDescendants = true
TPMainFrame.Parent = QuickTPGui
Instance.new("UICorner", TPMainFrame).CornerRadius = UDim.new(0, 6)

local TPTopBar = Instance.new("Frame")
TPTopBar.Size = UDim2.new(1, 0, 0, 30)
TPTopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
TPTopBar.BorderSizePixel = 0
TPTopBar.Parent = TPMainFrame
Instance.new("UICorner", TPTopBar).CornerRadius = UDim.new(0, 6)

local TPTitle = Instance.new("TextLabel")
TPTitle.Size = UDim2.new(1, -36, 1, 0)
TPTitle.Position = UDim2.new(0, 10, 0, 0)
TPTitle.BackgroundTransparency = 1
TPTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
TPTitle.Text = "📍 Quick TP"
TPTitle.Font = Enum.Font.GothamBold
TPTitle.TextSize = 12
TPTitle.TextXAlignment = Enum.TextXAlignment.Left
TPTitle.Parent = TPTopBar

local TPMinBtn = Instance.new("TextButton")
TPMinBtn.Size = UDim2.new(0, 24, 0, 24)
TPMinBtn.Position = UDim2.new(1, -27, 0, 3)
TPMinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
TPMinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TPMinBtn.Text = "-"
TPMinBtn.Font = Enum.Font.GothamBold
TPMinBtn.TextSize = 14
TPMinBtn.Parent = TPTopBar
Instance.new("UICorner", TPMinBtn).CornerRadius = UDim.new(0, 4)

local tpMinimized = false
TPMinBtn.MouseButton1Click:Connect(function()
	tpMinimized = not tpMinimized
	if tpMinimized then
		TPMainFrame:TweenSize(UDim2.new(0, 180, 0, 30), "Out", "Quad", 0.15, true)
		TPMinBtn.Text = "+"
	else
		TPMainFrame:TweenSize(UDim2.new(0, 180, 0, 225), "Out", "Quad", 0.15, true)
		TPMinBtn.Text = "-"
	end
end)

local TPListHolder = Instance.new("Frame")
TPListHolder.Size = UDim2.new(1, -12, 1, -38)
TPListHolder.Position = UDim2.new(0, 6, 0, 34)
TPListHolder.BackgroundTransparency = 1
TPListHolder.Parent = TPMainFrame

local TPLayout = Instance.new("UIListLayout")
TPLayout.Padding = UDim.new(0, 4)
TPLayout.SortOrder = Enum.SortOrder.LayoutOrder
TPLayout.Parent = TPListHolder

local TPButtons = {
	{ label = "Fuse", key = "fuse" },
	{ label = "Kira", key = "kira" },
	{ label = "Quest", key = "quest" },
	{ label = "Exp Quest (ClickPart)", key = "exp_quest" },
	{ label = "Ultimate Dummy", key = "ultimate_dummy" }
}

for i, info in ipairs(TPButtons) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.LayoutOrder = i
	btn.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = "TP: " .. info.label
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.Parent = TPListHolder
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	btn.MouseButton1Click:Connect(function()
		getgenv().TP(info.key)
	end)
end

-- ============================================================================
-- 3. ITEM RADAR (สแกนไอเทม + กรองพร็อพ/NPC + วาร์ปไปหา)
-- ============================================================================
if UI_Parent:FindFirstChild("ItemRadarGUI") then
	UI_Parent.ItemRadarGUI:Destroy()
end

local rareItems = {
	["StandArrow"] = true,
	["DioBone"] = true,
	["RokakakaFruit"] = true,
	["Red Aja"] = true,
	["RequiemPresent"] = true,
	["Present"] = true,
	["MoneyBag"] = true
}

local ignoredWords = {
	"door", "gate", "npc", "shop", "quest", "sell", "buy", "bank", "atm",
	"chair", "spawn", "kill", "lava", "damage", "hitbox", "teleport", "portal",
	"seat", "talk", "speak", "dialogue", "interact", "mission", "vendor",
	"merchant", "trainer", "prop", "props", "decor", "decoration", "building",
	"buildings", "tree", "trees", "rock", "rocks", "lamp", "light", "bench",
	"table", "wall", "floor", "ground", "fence", "sign", "crate", "box", "barrel"
}

local ignoredAncestors = {
	"props", "decor", "decoration", "environment", "buildings", "map", "terrain", "foliage"
}

local function ContainsIgnoredWord(text)
	if not text or text == "" then return false end
	local lower = text:lower()
	for _, word in ipairs(ignoredWords) do
		if lower:find(word, 1, true) then
			return true
		end
	end
	return false
end

local function IsInsideIgnoredFolder(obj)
	local current = obj.Parent
	while current and current ~= Workspace do
		local nameLower = current.Name:lower()
		for _, folderWord in ipairs(ignoredAncestors) do
			if nameLower == folderWord or nameLower:find(folderWord, 1, true) then
				return true
			end
		end
		current = current.Parent
	end
	return false
end

local function GetItemCFrame(item)
	if item:IsA("BasePart") then
		return item.CFrame
	elseif item:IsA("Model") then
		local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
		if part then return part.CFrame end
	end
	return nil
end

local function IsValidItem(obj, promptObj, isInitialScan)
	if not obj or not obj.Parent then return false end

	if rareItems[obj.Name] then
		return true
	end

	if IsInsideIgnoredFolder(obj) then
		return false
	end

	if obj:FindFirstChildOfClass("Humanoid") or obj:FindFirstChildOfClass("AnimationController") then
		return false
	end
	local modelAncestor = obj:FindFirstAncestorOfClass("Model")
	if modelAncestor and (modelAncestor:FindFirstChildOfClass("Humanoid") or modelAncestor:FindFirstChildOfClass("AnimationController")) then
		return false
	end

	if ContainsIgnoredWord(obj.Name) or (obj.Parent and ContainsIgnoredWord(obj.Parent.Name)) then
		return false
	end

	if promptObj and promptObj:IsA("ProximityPrompt") then
		if ContainsIgnoredWord(promptObj.ActionText) or ContainsIgnoredWord(promptObj.ObjectText) then
			return false
		end
	end

	if isInitialScan then
		if obj:IsA("BasePart") and obj.Anchored and not promptObj then
			return false
		end
	end

	return true
end

local RadarGui = Instance.new("ScreenGui")
RadarGui.Name = "ItemRadarGUI"
RadarGui.Parent = UI_Parent

local RadarMainFrame = Instance.new("Frame")
RadarMainFrame.Size = UDim2.new(0, 240, 0, 280)
RadarMainFrame.Position = UDim2.new(1, -260, 0.5, -140)
RadarMainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
RadarMainFrame.BorderSizePixel = 0
RadarMainFrame.Active = true
RadarMainFrame.Draggable = true
RadarMainFrame.ClipsDescendants = true
RadarMainFrame.Parent = RadarGui
Instance.new("UICorner", RadarMainFrame).CornerRadius = UDim.new(0, 6)

local RadarTopBar = Instance.new("Frame")
RadarTopBar.Size = UDim2.new(1, 0, 0, 32)
RadarTopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
RadarTopBar.BorderSizePixel = 0
RadarTopBar.Parent = RadarMainFrame
Instance.new("UICorner", RadarTopBar).CornerRadius = UDim.new(0, 6)

local RadarTitle = Instance.new("TextLabel")
RadarTitle.Size = UDim2.new(1, -40, 1, 0)
RadarTitle.Position = UDim2.new(0, 10, 0, 0)
RadarTitle.BackgroundTransparency = 1
RadarTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
RadarTitle.Text = "📡 Item Radar (0)"
RadarTitle.Font = Enum.Font.GothamBold
RadarTitle.TextSize = 12
RadarTitle.TextXAlignment = Enum.TextXAlignment.Left
RadarTitle.Parent = RadarTopBar

local RadarMinBtn = Instance.new("TextButton")
RadarMinBtn.Size = UDim2.new(0, 26, 0, 26)
RadarMinBtn.Position = UDim2.new(1, -30, 0, 3)
RadarMinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
RadarMinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
RadarMinBtn.Text = "-"
RadarMinBtn.Font = Enum.Font.GothamBold
RadarMinBtn.TextSize = 14
RadarMinBtn.Parent = RadarTopBar
Instance.new("UICorner", RadarMinBtn).CornerRadius = UDim.new(0, 4)

local RadarScrollFrame = Instance.new("ScrollingFrame")
RadarScrollFrame.Size = UDim2.new(1, -10, 1, -42)
RadarScrollFrame.Position = UDim2.new(0, 5, 0, 37)
RadarScrollFrame.BackgroundTransparency = 1
RadarScrollFrame.ScrollBarThickness = 4
RadarScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
RadarScrollFrame.Parent = RadarMainFrame

local RadarListLayout = Instance.new("UIListLayout")
RadarListLayout.Padding = UDim.new(0, 5)
RadarListLayout.SortOrder = Enum.SortOrder.LayoutOrder
RadarListLayout.Parent = RadarScrollFrame

local radarMinimized = false
RadarMinBtn.MouseButton1Click:Connect(function()
	radarMinimized = not radarMinimized
	if radarMinimized then
		RadarMainFrame:TweenSize(UDim2.new(0, 240, 0, 32), "Out", "Quad", 0.2, true)
		RadarMinBtn.Text = "+"
	else
		RadarMainFrame:TweenSize(UDim2.new(0, 240, 0, 280), "Out", "Quad", 0.2, true)
		RadarMinBtn.Text = "-"
	end
end)

local trackedItems = {}

local function UpdateCount()
	local count = 0
	for _ in pairs(trackedItems) do count = count + 1 end
	RadarTitle.Text = "📡 Item Radar (" .. count .. ")"
	RadarScrollFrame.CanvasSize = UDim2.new(0, 0, 0, RadarListLayout.AbsoluteContentSize.Y + 10)
end

local function RemoveItemUI(itemObj)
	if trackedItems[itemObj] then
		trackedItems[itemObj]:Destroy()
		trackedItems[itemObj] = nil
		UpdateCount()
	end
end

local function RegisterItem(itemObj, promptObj, isInitialScan)
	if trackedItems[itemObj] or not IsValidItem(itemObj, promptObj, isInitialScan) then return end

	local cf = GetItemCFrame(itemObj)
	if not cf then return end

	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "✨ พบไอเทมเกิดใหม่!",
			Text = itemObj.Name,
			Duration = 4
		})
	end)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 32)
	btn.BackgroundColor3 = rareItems[itemObj.Name] and Color3.fromRGB(180, 110, 30) or Color3.fromRGB(40, 40, 48)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = "  📍 " .. itemObj.Name
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 11
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Parent = RadarScrollFrame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)

	trackedItems[itemObj] = btn
	UpdateCount()

	btn.MouseButton1Click:Connect(function()
		local currentCF = GetItemCFrame(itemObj)
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")

		if currentCF and root then
			root.CFrame = currentCF * CFrame.new(0, 1.5, 0)
		else
			RemoveItemUI(itemObj)
		end
	end)

	itemObj.AncestryChanged:Connect(function(_, parent)
		if not parent then
			RemoveItemUI(itemObj)
		end
	end)
end

local function CheckDescendant(desc, isInitialScan)
	local itemModel = desc.Parent
	if not itemModel or itemModel == Workspace then return end

	if itemModel.Parent and itemModel.Parent:IsA("Model") and itemModel.Parent ~= Workspace then
		itemModel = itemModel.Parent
	end

	if desc:IsA("ProximityPrompt") then
		RegisterItem(itemModel, desc, isInitialScan)
	elseif desc:IsA("ClickDetector") then
		RegisterItem(itemModel, nil, isInitialScan)
	elseif desc:IsA("TouchTransmitter") then
		local part = desc.Parent
		if (part and part:IsA("BasePart") and not part.Anchored) or rareItems[itemModel.Name] then
			RegisterItem(itemModel, nil, isInitialScan)
		end
	elseif rareItems[desc.Name] and (desc:IsA("Model") or desc:IsA("BasePart")) then
		RegisterItem(desc, nil, isInitialScan)
	end
end

for _, desc in ipairs(Workspace:GetDescendants()) do
	CheckDescendant(desc, true)
end

Workspace.DescendantAdded:Connect(function(desc)
	task.wait(0.1)
	CheckDescendant(desc, false)
end)
