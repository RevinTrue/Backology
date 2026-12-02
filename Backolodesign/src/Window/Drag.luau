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
