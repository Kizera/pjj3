local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local UI_Parent = (pcall(function() return CoreGui.Name end) and CoreGui) or LocalPlayer:WaitForChild("PlayerGui")
if UI_Parent:FindFirstChild("ItemRadarGUI") then
	UI_Parent.ItemRadarGUI:Destroy()
end

-- ==========================================
-- 1. ตั้งค่าลิสต์ไอเทม และคำกรองพร็อพ/ฉาก
-- ==========================================
local rareItems = {
	["StandArrow"] = true,
	["DioBone"] = true,
	["RokakakaFruit"] = true,
	["Red Aja"] = true,
	["RequiemPresent"] = true,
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

	-- ถ้าอยู่ในลิสต์ไอเทมเป้าหมาย ให้ผ่านทันที
	if rareItems[obj.Name] then
		return true
	end

	-- กรองโฟลเดอร์ฉากหรือพร็อพของแมพ
	if IsInsideIgnoredFolder(obj) then
		return false
	end

	-- กรองตัวละคร / NPC / สิ่งมีชีวิต
	if obj:FindFirstChildOfClass("Humanoid") or obj:FindFirstChildOfClass("AnimationController") then
		return false
	end
	local modelAncestor = obj:FindFirstAncestorOfClass("Model")
	if modelAncestor and (modelAncestor:FindFirstChildOfClass("Humanoid") or modelAncestor:FindFirstChildOfClass("AnimationController")) then
		return false
	end

	-- กรองชื่อวัตถุและชื่อโฟลเดอร์แม่
	if ContainsIgnoredWord(obj.Name) or (obj.Parent and ContainsIgnoredWord(obj.Parent.Name)) then
		return false
	end

	-- กรองข้อความบนปุ่มกด
	if promptObj and promptObj:IsA("ProximityPrompt") then
		if ContainsIgnoredWord(promptObj.ActionText) or ContainsIgnoredWord(promptObj.ObjectText) then
			return false
		end
	end

	-- ตอนสแกนครั้งแรกในแมพ ให้เข้มงวดขึ้นเพื่อกันพร็อพเก่าค้างลิสต์
	if isInitialScan then
		if obj:IsA("BasePart") and obj.Anchored and not promptObj then
			return false
		end
	end

	return true
end

-- ==========================================
-- 2. สร้าง GUI (ย่อ/ขยายได้ + ลากได้)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ItemRadarGUI"
ScreenGui.Parent = UI_Parent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 240, 0, 280)
MainFrame.Position = UDim2.new(1, -260, 0.5, -140)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 6)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 32)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 6)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Text = "📡 Item Radar (0)"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -30, 0, 3)
MinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -10, 1, -42)
ScrollFrame.Position = UDim2.new(0, 5, 0, 37)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 5)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ScrollFrame

local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		MainFrame:TweenSize(UDim2.new(0, 240, 0, 32), "Out", "Quad", 0.2, true)
		MinBtn.Text = "+"
	else
		MainFrame:TweenSize(UDim2.new(0, 240, 0, 280), "Out", "Quad", 0.2, true)
		MinBtn.Text = "-"
	end
end)

-- ==========================================
-- 3. ระบบจัดการข้อมูล & วาร์ปไปหา
-- ==========================================
local trackedItems = {}

local function UpdateCount()
	local count = 0
	for _ in pairs(trackedItems) do count = count + 1 end
	Title.Text = "📡 Item Radar (" .. count .. ")"
	ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 10)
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
	btn.Parent = ScrollFrame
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

-- ==========================================
-- 4. ตัวสแกนเริ่มต้น + ดักจับของเกิดใหม่
-- ==========================================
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

-- ==========================================
-- 5. GUI TP (วาร์ปทีละครั้งตามจุดที่เลือก)
-- ==========================================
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

local function getEnricoPucchiCFrame()
	local candidates = {
		Workspace:FindFirstChild("Enrico Pucchi", true),
		Workspace:FindFirstChild("EnricoPucchi", true),
		Workspace:FindFirstChild("Pucchi", true),
		Workspace:FindFirstChild("Pucci", true)
	}

	for _, obj in ipairs(candidates) do
		if obj then
			if obj:IsA("Model") then
				local anchorPart = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
				if anchorPart then
					return anchorPart.CFrame * CFrame.new(0, 2, 3)
				end
			elseif obj:IsA("BasePart") then
				return obj.CFrame * CFrame.new(0, 2, 3)
			end
		end
	end

	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("Model") or desc:IsA("BasePart") then
			local n = desc.Name:lower()
			if n:find("pucchi", 1, true) or n:find("pucci", 1, true) then
				local cf = GetItemCFrame(desc)
				if cf then
					return cf * CFrame.new(0, 2, 3)
				end
			end
		end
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
	elseif key == "pucchi" or key == "pucci" or key == "enrico" or key == "enrico_pucchi" then
		targetCF = getEnricoPucchiCFrame()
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
TPMainFrame.Size = UDim2.new(0, 180, 0, 261)
TPMainFrame.Position = UDim2.new(0, 20, 0.5, -130)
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
		TPMainFrame:TweenSize(UDim2.new(0, 180, 0, 261), "Out", "Quad", 0.15, true)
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
	{ label = "Ultimate Dummy", key = "ultimate_dummy" },
	{ label = "Enrico Pucchi", key = "pucchi" }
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
