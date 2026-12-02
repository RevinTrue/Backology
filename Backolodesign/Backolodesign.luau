local defaultTheme = (function()
	return table.freeze({
		Background = Color3.fromRGB(21, 22, 27),
		Surface = Color3.fromRGB(29, 30, 37),
		Border = Color3.fromRGB(57, 59, 71),
		Text = Color3.fromRGB(243, 244, 249),
		MutedText = Color3.fromRGB(164, 168, 186),
		Accent = Color3.fromRGB(165, 146, 255),
		Radius = UDim.new(0, 12),
		TitleFont = Enum.Font.GothamBold,
		BodyFont = Enum.Font.Gotham,
	})
end)()

local attachDrag = (function()
	local UserInputService = game:GetService("UserInputService")

	local function attach(handle, move, connect)
		local pointer
		local previous

		connect(handle.InputBegan, function(input)
			if pointer or (input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch) then
				return
			end

			pointer = input
			previous = input.Position
		end)

		connect(UserInputService.InputChanged, function(input)
			if not pointer then
				return
			end

			local mouse = pointer.UserInputType == Enum.UserInputType.MouseButton1
			if (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) or (not mouse and input == pointer) then
				local delta = input.Position - previous
				previous = input.Position
				move(Vector2.new(delta.X, delta.Y))
			end
		end)

		connect(UserInputService.InputEnded, function(input)
			if input == pointer then
				pointer = nil
			end
		end)

		connect(UserInputService.WindowFocusReleased, function()
			pointer = nil
		end)
	end

	return attach
end)()

local Window = (function()
	local Players = game:GetService("Players")
	local UserInputService = game:GetService("UserInputService")


	local Window = {}
	Window.__index = Window

	local function create(className, name, parent, properties)
		local object = Instance.new(className)
		object.Name = name
		for property, value in pairs(properties) do
			object[property] = value
		end
		object.Parent = parent
		return object
	end

	function Window.new(options)
		local parent = options.Parent
		if not parent then
			local player = assert(Players.LocalPlayer, "CreateWindow requires a client or an explicit Parent")
			parent = player:WaitForChild("PlayerGui")
		end

		local theme = table.clone(defaultTheme)
		for name, value in pairs(options.Theme or {}) do
			theme[name] = value
		end

		local requestedSize = options.Size or Vector2.new(640, 420)
		local subtitle = options.Subtitle or ""
		local headerHeight = if subtitle == "" then 54 else 66
		local toggleKey = options.ToggleKey
		if toggleKey == nil then
			toggleKey = Enum.KeyCode.RightShift
		end

		local gui = create("ScreenGui", options.GuiName or "Backolodesign", nil, {
			ResetOnSpawn = false,
			ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
			DisplayOrder = options.DisplayOrder or 10,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})

		local viewport = create("Frame", "Viewport", gui, {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		})

		local panel = create("Frame", "Window", viewport, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = theme.Background,
			BorderSizePixel = 0,
		})
		create("UICorner", "Corner", panel, { CornerRadius = theme.Radius })
		create("UIStroke", "Outline", panel, { Color = theme.Border })

		local header = create("Frame", "Header", panel, {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, headerHeight),
		})
		local handle = create("Frame", "DragHandle", header, {
			Active = true,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, if options.ShowCloseButton == false then 0 else -56, 1, 0),
		})

		create("Frame", "Accent", handle, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 16, 0.5, 0),
			Size = UDim2.fromOffset(3, if subtitle == "" then 20 else 30),
			BackgroundColor3 = theme.Accent,
			BorderSizePixel = 0,
		})

		local title = create("TextLabel", "Title", handle, {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(29, if subtitle == "" then 0 else 10),
			Size = UDim2.new(1, -39, 0, if subtitle == "" then headerHeight else 25),
			Font = theme.TitleFont,
			Text = options.Name or "Backolodesign",
			TextColor3 = theme.Text,
			TextSize = 17,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextXAlignment = Enum.TextXAlignment.Left,
		})

		if subtitle ~= "" then
			create("TextLabel", "Subtitle", handle, {
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(29, 35),
				Size = UDim2.new(1, -39, 0, 19),
				Font = theme.BodyFont,
				Text = subtitle,
				TextColor3 = theme.MutedText,
				TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
			})
		end

		local content = create("Frame", "Content", panel, {
			Position = UDim2.fromOffset(10, headerHeight),
			Size = UDim2.new(1, -20, 1, -headerHeight - 10),
			BackgroundColor3 = theme.Surface,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		})
		create("UICorner", "Corner", content, { CornerRadius = theme.Radius })

		local connections = {}
		local self = setmetatable({
			Gui = gui,
			Content = content,
			_title = title,
			_connections = connections,
		}, Window)

		local function connect(signal, callback)
			table.insert(connections, signal:Connect(callback))
		end

		local offset = Vector2.zero
		local function layout()
			local available = viewport.AbsoluteSize
			local width = math.clamp(available.X - 24, 0, math.max(0, requestedSize.X))
			local height = math.clamp(available.Y - 24, 0, math.max(0, requestedSize.Y))
			local limitX = math.max(0, (available.X - width) / 2 - 12)
			local limitY = math.max(0, (available.Y - height) / 2 - 12)
			offset = Vector2.new(math.clamp(offset.X, -limitX, limitX), math.clamp(offset.Y, -limitY, limitY))
			panel.Size = UDim2.fromOffset(width, height)
			panel.Position = UDim2.new(0.5, offset.X, 0.5, offset.Y)
		end

		connect(viewport:GetPropertyChangedSignal("AbsoluteSize"), layout)
		if options.Draggable ~= false then
			attachDrag(handle, function(delta)
				offset += delta
				layout()
			end, connect)
		end

		if options.ShowCloseButton ~= false then
			local close = create("TextButton", "Close", header, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.fromOffset(44, 44),
				BackgroundColor3 = theme.Surface,
				BorderSizePixel = 0,
				Font = theme.BodyFont,
				Text = "×",
				TextColor3 = theme.Text,
				TextSize = 24,
			})
			create("UICorner", "Corner", close, { CornerRadius = theme.Radius })
			connect(close.Activated, function()
				if toggleKey then
					self:Hide()
				else
					self:Destroy()
				end
			end)
		end

		if toggleKey then
			connect(UserInputService.InputBegan, function(input, processed)
				if not processed and not UserInputService:GetFocusedTextBox() and input.KeyCode == toggleKey then
					self:Toggle()
				end
			end)
		end

		connect(gui.Destroying, function()
			self:_disconnect()
		end)
		gui.Parent = parent
		layout()
		return self
	end

	function Window:SetTitle(title)
		if not self._destroyed then
			self._title.Text = title
		end
	end

	function Window:Show()
		if not self._destroyed then
			self.Gui.Enabled = true
		end
	end

	function Window:Hide()
		if not self._destroyed then
			self.Gui.Enabled = false
		end
	end

	function Window:Toggle()
		if not self._destroyed then
			self.Gui.Enabled = not self.Gui.Enabled
		end
	end

	function Window:_disconnect()
		self._destroyed = true
		for _, connection in ipairs(self._connections) do
			connection:Disconnect()
		end
		table.clear(self._connections)
	end

	function Window:Destroy()
		if not self._destroyed then
			self:_disconnect()
			self.Gui:Destroy()
		end
	end

	return Window
end)()

local Backolodesign = {}

function Backolodesign:CreateWindow(options)
	return Window.new(options or {})
end

return Backolodesign
