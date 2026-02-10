
local ClickGUI = {}
ClickGUI.__index = ClickGUI

-- Constants
local MAIN_COLOR = Color3.fromRGB(145, 61, 226)
local SECONDARY_COLOR = Color3.fromRGB(35, 35, 35)
local TEXT_COLOR = Color3.fromRGB(255, 255, 255)
local HOVER_COLOR = Color3.fromRGB(165, 81, 246)

-- Utility Functions
local function CreateElement(className, properties)
	local element = Instance.new(className)
	for prop, value in pairs(properties) do
		pcall(function()
			element[prop] = value
		end)
	end
	return element
end

local function Tween(object, tweenInfo, properties)
	local tweenService = game:GetService("TweenService")
	local tween = tweenService:Create(object, tweenInfo, properties)
	tween:Play()
	return tween
end

-- Main GUI Class
function ClickGUI.new(name)
	local self = setmetatable({}, ClickGUI)
	
	self.Name = name
	self.Tabs = {}
	self.Visible = true
	self.CanDrag = true
	self.Position = UDim2.new(0.08, 0, 0.13, 0)
	
	-- Create main ScreenGui
	self.ScreenGui = CreateElement("ScreenGui", {
		Name = name,
		Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui"),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		ResetOnSpawn = false,
	})
	
	-- Create main container
	self.MainContainer = CreateElement("Frame", {
		Name = "MainContainer",
		Parent = self.ScreenGui,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 1324, 0, 734),
		ZIndex = 999,
	})
	
	-- Create tab holder
	self.TabHolder = CreateElement("Frame", {
		Name = "TabHolder",
		Parent = self.MainContainer,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 200, 0, 734),
		ZIndex = 999,
	})
	
	-- Drag functionality
	self:SetupDragging()
	
	return self
end

function ClickGUI:SetupDragging()
	local UserInputService = game:GetService("UserInputService")
	local dragging = false
	local dragStart = nil
	local startPos = nil
	
	self.MainContainer.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = self.MainContainer.Position
		end
	end)
	
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - dragStart
			local newPos = startPos + UDim2.new(0, delta.X, 0, delta.Y)
			self.MainContainer.Position = newPos
		end
	end)
	
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

function ClickGUI:AddTab(name)
	local tab = Tab.new(name, self.TabHolder, self.MainContainer)
	table.insert(self.Tabs, tab)
	return tab
end

function ClickGUI:Show()
	self.ScreenGui.Enabled = true
	self.Visible = true
end

function ClickGUI:Hide()
	self.ScreenGui.Enabled = false
	self.Visible = false
end

function ClickGUI:Destroy()
	self.ScreenGui:Destroy()
end

function ClickGUI:SetPosition(x, y)
	self.MainContainer.Position = UDim2.new(0, x, 0, y)
end

function ClickGUI:SetSize(width, height)
	self.MainContainer.Size = UDim2.new(0, width, 0, height)
end

-- Tab Class
local Tab = {}
Tab.__index = Tab

function Tab.new(name, tabHolder, mainContainer)
	local self = setmetatable({}, Tab)
	
	self.Name = name
	self.Elements = {}
	self.Opened = false
	self.YOffset = 0
	
	-- Create tab button
	self.TabButton = CreateElement("Frame", {
		Name = "Tab_" .. name,
		Parent = tabHolder,
		BackgroundColor3 = MAIN_COLOR,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 0, #tabHolder:GetChildren() * 30),
		Size = UDim2.new(1, 0, 0, 28),
	})
	
	-- Create tab title
	local tabTitle = CreateElement("TextLabel", {
		Name = "Title",
		Parent = self.TabButton,
		BackgroundTransparency = 1,
		TextColor3 = TEXT_COLOR,
		TextSize = 14,
		Font = Enum.Font.JosefinSans,
		Text = name,
		Size = UDim2.new(1, -25, 1, 0),
	})
	
	-- Create expand button
	local expandBtn = CreateElement("ImageButton", {
		Name = "ExpandBtn",
		Parent = self.TabButton,
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -20, 0, 4),
		Size = UDim2.new(0, 20, 0, 20),
		Image = "rbxassetid://76831402724001",
		ImageColor3 = TEXT_COLOR,
	})
	
	-- Create content container
	self.ContentFrame = CreateElement("Frame", {
		Name = "Content",
		Parent = mainContainer,
		BackgroundColor3 = SECONDARY_COLOR,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 200, 0, 0),
		Size = UDim2.new(1, -200, 1, 0),
		Visible = false,
		ClipsDescendants = true,
	})
	
	-- Create scroll frame for content
	self.ScrollFrame = CreateElement("ScrollingFrame", {
		Name = "Scroll",
		Parent = self.ContentFrame,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		ScrollBarThickness = 6,
		BottomImage = "",
		TopImage = "",
		MidImage = "",
	})
	
	local UIListLayout = CreateElement("UIListLayout", {
		Parent = self.ScrollFrame,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
	})
	
	-- Hover effect
	self.TabButton.MouseEntered:Connect(function()
		if not self.Opened then
			Tween(self.TabButton, TweenInfo.new(0.2), {BackgroundColor3 = HOVER_COLOR})
		end
	end)
	
	self.TabButton.MouseLeft:Connect(function()
		if not self.Opened then
			Tween(self.TabButton, TweenInfo.new(0.2), {BackgroundColor3 = MAIN_COLOR})
		end
	end)
	
	-- Toggle tab
	expandBtn.MouseButton1Click:Connect(function()
		self:Toggle()
	end)
	
	tabTitle.MouseButton1Click:Connect(function()
		self:Toggle()
	end)
	
	self.TabButton.MouseButton1Click:Connect(function()
		self:Toggle()
	end)
	
	return self
end

function Tab:Toggle()
	self.Opened = not self.Opened
	self.ContentFrame.Visible = self.Opened
	
	if self.Opened then
		Tween(self.TabButton, TweenInfo.new(0.2), {BackgroundColor3 = HOVER_COLOR})
	else
		Tween(self.TabButton, TweenInfo.new(0.2), {BackgroundColor3 = MAIN_COLOR})
	end
end

function Tab:AddToggle(name, default, callback)
	local toggle = Toggle.new(name, default, self.ScrollFrame, callback)
	table.insert(self.Elements, toggle)
	return toggle
end

function Tab:AddSlider(name, min, max, default, callback)
	local slider = Slider.new(name, min, max, default, self.ScrollFrame, callback)
	table.insert(self.Elements, slider)
	return slider
end

function Tab:AddButton(name, callback)
	local button = Button.new(name, self.ScrollFrame, callback)
	table.insert(self.Elements, button)
	return button
end

function Tab:AddLabel(text)
	local label = Label.new(text, self.ScrollFrame)
	table.insert(self.Elements, label)
	return label
end

function Tab:AddColorPicker(name, default, callback)
	local colorPicker = ColorPicker.new(name, default, self.ScrollFrame, callback)
	table.insert(self.Elements, colorPicker)
	return colorPicker
end

function Tab:AddDropdown(name, options, default, callback)
	local dropdown = Dropdown.new(name, options, default, self.ScrollFrame, callback)
	table.insert(self.Elements, dropdown)
	return dropdown
end

-- Toggle Class
local Toggle = {}
Toggle.__index = Toggle

function Toggle.new(name, default, parent, callback)
	local self = setmetatable({}, Toggle)
	
	self.Name = name
	self.Value = default
	self.Callback = callback
	
	self.Container = CreateElement("Frame", {
		Name = "Toggle_" .. name,
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(50, 50, 50),
		BorderSizePixel = 0,
		Size = UDim2.new(1, -10, 0, 30),
	})
	
	local label = CreateElement("TextLabel", {
		Name = "Label",
		Parent = self.Container,
		BackgroundTransparency = 1,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
		Text = name,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -40, 1, 0),
	})
	
	self.ToggleBox = CreateElement("Frame", {
		Name = "ToggleBox",
		Parent = self.Container,
		BackgroundColor3 = default and MAIN_COLOR or Color3.fromRGB(100, 100, 100),
		BorderSizePixel = 0,
		Position = UDim2.new(1, -35, 0.5, -8),
		Size = UDim2.new(0, 30, 0, 16),
	})
	
	local corner = CreateElement("UICorner", {
		Parent = self.ToggleBox,
		CornerRadius = UDim.new(0, 4),
	})
	
	-- Hover effect
	self.Container.MouseEntered:Connect(function()
		Tween(self.Container, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(70, 70, 70)})
	end)
	
	self.Container.MouseLeft:Connect(function()
		Tween(self.Container, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 50, 50)})
	end)
	
	self.Container.MouseButton1Click:Connect(function()
		self:SetValue(not self.Value)
	end)
	
	return self
end

function Toggle:SetValue(value)
	self.Value = value
	Tween(self.ToggleBox, TweenInfo.new(0.2), {
		BackgroundColor3 = value and MAIN_COLOR or Color3.fromRGB(100, 100, 100)
	})
	if self.Callback then
		self.Callback(value)
	end
end

function Toggle:GetValue()
	return self.Value
end

-- Slider Class
local Slider = {}
Slider.__index = Slider

function Slider.new(name, min, max, default, parent, callback)
	local self = setmetatable({}, Slider)
	
	self.Name = name
	self.Min = min
	self.Max = max
	self.Value = default
	self.Callback = callback
	
	self.Container = CreateElement("Frame", {
		Name = "Slider_" .. name,
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(50, 50, 50),
		BorderSizePixel = 0,
		Size = UDim2.new(1, -10, 0, 50),
	})
	
	local label = CreateElement("TextLabel", {
		Name = "Label",
		Parent = self.Container,
		BackgroundTransparency = 1,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
		Text = name .. ": " .. tostring(default),
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -10, 0, 20),
		Position = UDim2.new(0, 5, 0, 0),
	})
	
	self.ValueLabel = label
	
	self.SliderBar = CreateElement("Frame", {
		Name = "SliderBar",
		Parent = self.Container,
		BackgroundColor3 = Color3.fromRGB(80, 80, 80),
		BorderSizePixel = 0,
		Position = UDim2.new(0, 5, 0, 25),
		Size = UDim2.new(1, -10, 0, 8),
	})
	
	local corner = CreateElement("UICorner", {
		Parent = self.SliderBar,
		CornerRadius = UDim.new(0, 4),
	})
	
	self.SliderFill = CreateElement("Frame", {
		Name = "Fill",
		Parent = self.SliderBar,
		BackgroundColor3 = MAIN_COLOR,
		BorderSizePixel = 0,
		Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
	})
	
	local corner2 = CreateElement("UICorner", {
		Parent = self.SliderFill,
		CornerRadius = UDim.new(0, 4),
	})
	
	-- Input
	local dragging = false
	
	self.SliderBar.MouseButton1Down:Connect(function()
		dragging = true
		self:UpdateFromMouse()
	end)
	
	game:GetService("UserInputService").InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			self:UpdateFromMouse()
		end
	end)
	
	game:GetService("UserInputService").InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	
	return self
end

function Slider:UpdateFromMouse()
	local mouse = game.Players.LocalPlayer:GetMouse()
	local barPos = self.SliderBar.AbsolutePosition.X
	local barSize = self.SliderBar.AbsoluteSize.X
	local mousePos = mouse.X
	
	local percentage = math.clamp((mousePos - barPos) / barSize, 0, 1)
	local value = math.floor(self.Min + (self.Max - self.Min) * percentage)
	
	self:SetValue(value)
end

function Slider:SetValue(value)
	self.Value = math.clamp(value, self.Min, self.Max)
	local percentage = (self.Value - self.Min) / (self.Max - self.Min)
	
	self.SliderFill.Size = UDim2.new(percentage, 0, 1, 0)
	self.ValueLabel.Text = self.Name .. ": " .. tostring(self.Value)
	
	if self.Callback then
		self.Callback(self.Value)
	end
end

function Slider:GetValue()
	return self.Value
end

-- Button Class
local Button = {}
Button.__index = Button

function Button.new(name, parent, callback)
	local self = setmetatable({}, Button)
	
	self.Name = name
	self.Callback = callback
	
	self.Container = CreateElement("TextButton", {
		Name = "Button_" .. name,
		Parent = parent,
		BackgroundColor3 = MAIN_COLOR,
		BorderSizePixel = 0,
		Size = UDim2.new(1, -10, 0, 30),
		Text = name,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
	})
	
	local corner = CreateElement("UICorner", {
		Parent = self.Container,
		CornerRadius = UDim.new(0, 4),
	})
	
	self.Container.MouseEntered:Connect(function()
		Tween(self.Container, TweenInfo.new(0.2), {BackgroundColor3 = HOVER_COLOR})
	end)
	
	self.Container.MouseLeft:Connect(function()
		Tween(self.Container, TweenInfo.new(0.2), {BackgroundColor3 = MAIN_COLOR})
	end)
	
	self.Container.MouseButton1Click:Connect(function()
		if callback then
			callback()
		end
	end)
	
	return self
end

-- Label Class
local Label = {}
Label.__index = Label

function Label.new(text, parent)
	local self = setmetatable({}, Label)
	
	self.Container = CreateElement("TextLabel", {
		Name = "Label",
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(50, 50, 50),
		BorderSizePixel = 0,
		Size = UDim2.new(1, -10, 0, 25),
		Text = text,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	
	return self
end

-- Color Picker Class
local ColorPicker = {}
ColorPicker.__index = ColorPicker

function ColorPicker.new(name, default, parent, callback)
	local self = setmetatable({}, ColorPicker)
	
	self.Name = name
	self.Value = default
	self.Callback = callback
	
	self.Container = CreateElement("Frame", {
		Name = "ColorPicker_" .. name,
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(50, 50, 50),
		BorderSizePixel = 0,
		Size = UDim2.new(1, -10, 0, 40),
	})
	
	local label = CreateElement("TextLabel", {
		Name = "Label",
		Parent = self.Container,
		BackgroundTransparency = 1,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
		Text = name,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -45, 0, 20),
	})
	
	self.ColorBox = CreateElement("Frame", {
		Name = "ColorBox",
		Parent = self.Container,
		BackgroundColor3 = default,
		BorderSizePixel = 0,
		Position = UDim2.new(1, -40, 0, 5),
		Size = UDim2.new(0, 35, 0, 30),
	})
	
	local corner = CreateElement("UICorner", {
		Parent = self.ColorBox,
		CornerRadius = UDim.new(0, 4),
	})
	
	self.Container.MouseButton1Click:Connect(function()
		self:OpenColorPicker()
	end)
	
	return self
end

function ColorPicker:OpenColorPicker()
	-- Simple color picker - in production you'd use a more advanced one
	local colors = {
		Color3.fromRGB(255, 0, 0),
		Color3.fromRGB(0, 255, 0),
		Color3.fromRGB(0, 0, 255),
		Color3.fromRGB(255, 255, 0),
		Color3.fromRGB(255, 0, 255),
		Color3.fromRGB(0, 255, 255),
	}
	
	self:SetValue(colors[math.random(#colors)])
end

function ColorPicker:SetValue(color)
	self.Value = color
	self.ColorBox.BackgroundColor3 = color
	if self.Callback then
		self.Callback(color)
	end
end

function ColorPicker:GetValue()
	return self.Value
end

-- Dropdown Class
local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.new(name, options, default, parent, callback)
	local self = setmetatable({}, Dropdown)
	
	self.Name = name
	self.Options = options
	self.Value = default
	self.Callback = callback
	self.Opened = false
	
	self.Container = CreateElement("Frame", {
		Name = "Dropdown_" .. name,
		Parent = parent,
		BackgroundColor3 = Color3.fromRGB(50, 50, 50),
		BorderSizePixel = 0,
		Size = UDim2.new(1, -10, 0, 30),
	})
	
	local label = CreateElement("TextLabel", {
		Name = "Label",
		Parent = self.Container,
		BackgroundTransparency = 1,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
		Text = name .. ": " .. tostring(default),
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -30, 1, 0),
	})
	
	self.Label = label
	
	self.DropdownBtn = CreateElement("TextButton", {
		Name = "DropdownBtn",
		Parent = self.Container,
		BackgroundTransparency = 1,
		TextColor3 = TEXT_COLOR,
		TextSize = 12,
		Font = Enum.Font.JosefinSans,
		Text = "▼",
		Position = UDim2.new(1, -25, 0, 0),
		Size = UDim2.new(0, 25, 1, 0),
	})
	
	self.OptionsList = CreateElement("Frame", {
		Name = "OptionsList",
		Parent = self.Container,
		BackgroundColor3 = SECONDARY_COLOR,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, #options * 25),
		Visible = false,
		ClipsDescendants = true,
	})
	
	for i, option in ipairs(options) do
		local optionBtn = CreateElement("TextButton", {
			Name = "Option_" .. option,
			Parent = self.OptionsList,
			BackgroundColor3 = Color3.fromRGB(70, 70, 70),
			BorderSizePixel = 0,
			Position = UDim2.new(0, 0, 0, (i-1) * 25),
			Size = UDim2.new(1, 0, 0, 25),
			Text = option,
			TextColor3 = TEXT_COLOR,
			TextSize = 12,
			Font = Enum.Font.JosefinSans,
		})
		
		optionBtn.MouseButton1Click:Connect(function()
			self:SetValue(option)
			self:Toggle()
		end)
	end
	
	self.Container.MouseButton1Click:Connect(function()
		self:Toggle()
	end)
	
	return self
end

function Dropdown:Toggle()
	self.Opened = not self.Opened
	self.OptionsList.Visible = self.Opened
end

function Dropdown:SetValue(value)
	self.Value = value
	self.Label.Text = self.Name .. ": " .. tostring(value)
	if self.Callback then
		self.Callback(value)
	end
end

function Dropdown:GetValue()
	return self.Value
end

return ClickGUI
