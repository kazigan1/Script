local p = game.Players.LocalPlayer
local cam = workspace.CurrentCamera
local gui = Instance.new("ScreenGui", p.PlayerGui)
gui.Name, gui.ResetOnSpawn = "AimUI", false

local btn = Instance.new("TextButton", gui)
btn.Size, btn.Position = UDim2.new(0, 140, 0, 45), UDim2.new(0.03, 0, 0.05, 0)
btn.BackgroundColor3, btn.Text, btn.TextColor3, btn.TextSize, btn.Font = Color3.fromRGB(35, 35, 35), "Aimlock: OFF", Color3.new(1, 1, 1), 15, Enum.Font.GothamBold
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

local en, target, hl, drag, startPos, dragStart = false, nil, nil, false, nil, nil

btn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag, dragStart, startPos = true, i.Position, btn.Position
	end
end)

game:GetService("UserInputService").InputChanged:Connect(function(i)
	if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

btn.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		drag = false
		if (i.Position - dragStart).Magnitude < 5 then
			en = not en
			if en then
				local nearest, minD = nil, math.huge
				local center = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
				for _, v in ipairs(game.Players:GetPlayers()) do
					if v ~= p and v.Character and v.Character:FindFirstChild("HumanoidRootPart") and v.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
						local pos, onScreen = cam:WorldToViewportPoint(v.Character.HumanoidRootPart.Position)
						if onScreen then
							local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
							if dist < minD then minD, nearest = dist, v.Character end
						end
					end
				end
				target = nearest
				if target then
					btn.Text, btn.BackgroundColor3 = "Aimlock: ON", Color3.fromRGB(0, 160, 80)
					hl = Instance.new("Highlight", target)
					hl.Name, hl.FillTransparency, hl.OutlineColor = "AimlockOutline", 1, Color3.fromRGB(255, 0, 0)
				else
					en = false
				end
			else
				if hl then hl:Destroy() hl = nil end
				target, btn.Text, btn.BackgroundColor3 = nil, "Aimlock: OFF", Color3.fromRGB(35, 35, 35)
			end
		end
	end
end)

game:GetService("RunService").RenderStepped:Connect(function()
	if en and target then
		local hum, root = target:FindFirstChildOfClass("Humanoid"), target:FindFirstChild("HumanoidRootPart")
		if hum and root and hum.Health > 0 then
			cam.CFrame = CFrame.new(cam.CFrame.Position, root.Position)
		else
			en = false if hl then hl:Destroy() hl = nil end
			target, btn.Text, btn.BackgroundColor3 = nil, "Aimlock: OFF", Color3.fromRGB(35, 35, 35)
		end
	end
end)
