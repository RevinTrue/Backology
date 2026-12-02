local Window = require(script.Window)

local Backolodesign = {}

function Backolodesign:CreateWindow(options)
	return Window.new(options or {})
end

return Backolodesign
