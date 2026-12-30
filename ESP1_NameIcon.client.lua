local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local TOGGLE_KEY = Enum.KeyCode.K

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local tags = {}
local enabled = true

local function makeLabel(parent, y, height, color)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0, y)
	label.Size = UDim2.fromScale(1, height)
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Parent = parent
	return label
end

local function addPlayer(player)
	if player == localPlayer or tags[player] then
		return
	end

	local gui = Instance.new("BillboardGui")
	gui.Name = "NameIconESP_" .. player.UserId
	gui.AlwaysOnTop = true
	gui.ResetOnSpawn = false
	gui.Size = UDim2.fromOffset(220, 120)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0)
	gui.Enabled = false

	local icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.Position = UDim2.fromScale(0.5, 0)
	icon.Size = UDim2.fromOffset(60, 60)
	icon.Parent = gui

	local displayLabel = makeLabel(gui, 0.52, 0.28, Color3.new(1, 1, 1))
	displayLabel.Text = player.DisplayName
	local nameLabel = makeLabel(gui, 0.80, 0.20, Color3.fromRGB(200, 200, 200))
	nameLabel.Text = "@" .. player.Name

	gui.Parent = playerGui

	local connection = player:GetPropertyChangedSignal("DisplayName"):Connect(function()
		displayLabel.Text = player.DisplayName
	end)
	tags[player] = { gui = gui, connection = connection }

	task.spawn(function()
		local ok, image = pcall(
			Players.GetUserThumbnailAsync,
			Players,
			player.UserId,
			Enum.ThumbnailType.HeadShot,
			Enum.ThumbnailSize.Size100x100
		)
		if ok and icon.Parent then
			icon.Image = image
		end
	end)
end

local function removePlayer(player)
	local tag = tags[player]
	if tag then
		tag.connection:Disconnect()
		tag.gui:Destroy()
		tags[player] = nil
	end
end

Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(removePlayer)
for _, player in Players:GetPlayers() do
	addPlayer(player)
end

UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == TOGGLE_KEY then
		enabled = not enabled
	end
end)

-- Re-resolved every frame so respawns and StreamingEnabled are covered.
RunService.Heartbeat:Connect(function()
	for player, tag in tags do
		local character = player.Character
		local head = character and character:FindFirstChild("Head")
		tag.gui.Adornee = head
		tag.gui.Enabled = enabled and head ~= nil
	end
end)
