local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local flying = false
local speed = 60

local bodyVelocity
local bodyGyro

-- ========== FLY SYSTEM ==========

local function startFlying(character)
	local hrp = character:WaitForChild("HumanoidRootPart")

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = hrp

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bodyGyro.CFrame = hrp.CFrame
	bodyGyro.Parent = hrp
end

local function stopFlying()
	if bodyVelocity then bodyVelocity:Destroy() end
	if bodyGyro then bodyGyro:Destroy() end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == Enum.KeyCode.F then
		flying = not flying
		
		local character = player.Character
		if not character then return end
		
		if flying then
			startFlying(character)
		else
			stopFlying()
		end
	end
end)

RunService.RenderStepped:Connect(function()
	if flying and bodyVelocity and player.Character then
		local camera = workspace.CurrentCamera
		local direction = Vector3.zero
		
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then
			direction += camera.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then
			direction -= camera.CFrame.LookVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then
			direction -= camera.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then
			direction += camera.CFrame.RightVector
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			direction += Vector3.new(0,1,0)
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
			direction -= Vector3.new(0,1,0)
		end
		
		if direction.Magnitude > 0 then
			bodyVelocity.Velocity = direction.Unit * speed
		else
			bodyVelocity.Velocity = Vector3.zero
		end
	end
end)

-- ========== NAMETAG SYSTEM ==========

local function createNameTag(otherPlayer)
	if otherPlayer == player then return end
	
	otherPlayer.CharacterAdded:Connect(function(character)
		local head = character:WaitForChild("Head")
		local hrp = character:WaitForChild("HumanoidRootPart")
		
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "NameTag"
		billboard.Adornee = head
		billboard.Size = UDim2.new(0, 200, 0, 50)
		billboard.StudsOffset = Vector3.new(0, 2.5, 0)
		billboard.AlwaysOnTop = true
		billboard.Parent = head
		
		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.new(1, 0, 1, 0)
		textLabel.BackgroundTransparency = 1
		textLabel.TextScaled = true
		textLabel.Font = Enum.Font.SourceSansBold
		textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		textLabel.TextStrokeTransparency = 0
		textLabel.Parent = billboard
		
		RunService.RenderStepped:Connect(function()
			if character and character.Parent and player.Character then
				local distance = (player.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
				textLabel.Text = otherPlayer.Name .. "\n" .. math.floor(distance) .. " Studs"
			end
		end)
	end)
end

for _, p in pairs(Players:GetPlayers()) do
	createNameTag(p)
end

Players.PlayerAdded:Connect(createNameTag)