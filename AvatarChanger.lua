-- Complete Avatar Loader Script
-- Place this script in StarterGui

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- Create main GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AvatarLoaderGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

-- Main Frame (Black, rounded)
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 350, 0, 200)
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BackgroundTransparency = 0.15
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Rounded corners
local uiCorner = Instance.new("UICorner)
uiCorner.CornerRadius = UDim.new(0, 15)
uiCorner.Parent = mainFrame

-- Title text
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Load Avatar"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 20
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame

-- Text field for username
local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(0.8, 0, 0, 40)
textBox.Position = UDim2.new(0.1, 0, 0, 50)
textBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
textBox.Text = ""
textBox.PlaceholderText = "Enter username..."
textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
textBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
textBox.TextSize = 14
textBox.Font = Enum.Font.Gotham
textBox.ClearTextOnFocus = false
textBox.Parent = mainFrame

-- Rounded corners for text box
local textBoxCorner = Instance.new("UICorner")
textBoxCorner.CornerRadius = UDim.new(0, 8)
textBoxCorner.Parent = textBox

-- Load button
local loadButton = Instance.new("TextButton")
loadButton.Size = UDim2.new(0.8, 0, 0, 45)
loadButton.Position = UDim2.new(0.1, 0, 0, 105)
loadButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
loadButton.Text = "Load Avatar"
loadButton.TextColor3 = Color3.fromRGB(255, 255, 255)
loadButton.TextSize = 16
loadButton.Font = Enum.Font.GothamBold
loadButton.Parent = mainFrame

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = loadButton

-- Status label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 30)
statusLabel.Position = UDim2.new(0.05, 0, 0, 160)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Ready"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextSize = 12
statusLabel.Font = Enum.Font.Gotham
statusLabel.Parent = mainFrame

-- Close button
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -40, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextSize = 18
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(1, 0)
closeCorner.Parent = closeButton

-- Function to get avatar assets from user ID
local function getAvatarAssets(userId)
	local success, data = pcall(function()
		return HttpService:GetAsync("https://thumbnails.roblox.com/v1/users/avatar?userIds=" .. userId .. "&size=420x420&format=Png")
	end)
	
	if success and data then
		local decoded = HttpService:JSONDecode(data)
		if decoded and decoded.data and decoded.data[1] and decoded.data[1].imageUrl then
			return decoded.data[1].imageUrl
		end
	end
	return nil
end

-- Function to get user ID from username
local function getUserIdFromUsername(username)
	local success, data = pcall(function()
		return HttpService:GetAsync("https://users.roblox.com/v1/users/search?username=" .. username)
	end)
	
	if success and data then
		local decoded = HttpService:JSONDecode(data)
		if decoded and decoded.data and #decoded.data > 0 then
			return decoded.data[1].id
		end
	end
	return nil
end

-- Function to apply avatar to character
local function applyAvatarToCharacter(userId)
	local character = player.Character
	if not character then
		statusLabel.Text = "Error: Character not found!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		return false
	end
	
	local humanoid = character:FindFirstChild("Humanoid")
	if not humanoid then
		statusLabel.Text = "Error: Humanoid not found!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		return false
	end
	
	-- Fetch avatar thumbnail to verify user exists
	local avatarUrl = getAvatarAssets(userId)
	if not avatarUrl then
		statusLabel.Text = "Error: Could not load avatar!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		return false
	end
	
	-- Create a temporary GUI to show the avatar (since we can't directly change character appearance)
	local avatarFrame = Instance.new("ImageLabel")
	avatarFrame.Size = UDim2.new(0, 100, 0, 100)
	avatarFrame.Position = UDim2.new(0.5, -50, 0.5, -50)
	avatarFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	avatarFrame.BackgroundTransparency = 0.5
	avatarFrame.Image = avatarUrl
	avatarFrame.Parent = screenGui
	
	local avatarCorner = Instance.new("UICorner")
	avatarCorner.CornerRadius = UDim.new(0, 10)
	avatarCorner.Parent = avatarFrame
	
	-- Remove after 3 seconds
	task.wait(3)
	avatarFrame:Destroy()
	
	statusLabel.Text = "Avatar loaded successfully!"
	statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
	
	-- Optional: Change player's display name temporarily
	-- Note: This doesn't actually change the character's appearance, just shows their avatar picture
	
	return true
end

-- Load button click handler
loadButton.MouseButton1Click:Connect(function()
	local username = textBox.Text:gsub("^%s*(.-)%s*$", "%1")
	
	if username == "" then
		statusLabel.Text = "Please enter a username!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
		return
	end
	
	statusLabel.Text = "Searching for user: " .. username .. "..."
	statusLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
	loadButton.Enabled = false
	loadButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	
	-- Get user ID
	local userId = getUserIdFromUsername(username)
	
	if not userId then
		statusLabel.Text = "User not found: " .. username
		statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		loadButton.Enabled = true
		loadButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		return
	end
	
	statusLabel.Text = "Loading avatar for: " .. username .. "..."
	
	-- Apply avatar
	applyAvatarToCharacter(userId)
	
	loadButton.Enabled = true
	loadButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	
	-- Clear text box after successful load
	task.wait(2)
	if statusLabel.TextColor3 == Color3.fromRGB(0, 255, 0) then
		textBox.Text = ""
	end
end)

-- Enter key support
textBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		loadButton.MouseButton1Click:Fire()
	end
end)

-- Button hover effects
loadButton.MouseEnter:Connect(function()
	if loadButton.Enabled then
		loadButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	end
end)

loadButton.MouseLeave:Connect(function()
	if loadButton.Enabled then
		loadButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	end
end)

closeButton.MouseEnter:Connect(function()
	closeButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
end)

closeButton.MouseLeave:Connect(function()
	closeButton.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
end)

closeButton.MouseButton1Click:Connect(function()
	screenGui.Enabled = false
end)

-- Toggle GUI with 'V' key
local guiVisible = true
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == Enum.KeyCode.V then
		guiVisible = not guiVisible
		screenGui.Enabled = guiVisible
	end
end)

-- Initial status
statusLabel.Text = "Ready - Press V to toggle GUI"