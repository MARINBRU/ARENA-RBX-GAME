--!nonstrict

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Roact"))

local COLORS = {
	background = Color3.fromRGB(12, 17, 27),
	surface = Color3.fromRGB(20, 28, 42),
	surfaceRaised = Color3.fromRGB(27, 38, 55),
	surfaceSoft = Color3.fromRGB(31, 44, 63),
	border = Color3.fromRGB(47, 63, 86),
	text = Color3.fromRGB(239, 245, 255),
	muted = Color3.fromRGB(145, 163, 187),
	cyan = Color3.fromRGB(77, 222, 207),
	blue = Color3.fromRGB(111, 151, 255),
	gold = Color3.fromRGB(255, 199, 87),
	green = Color3.fromRGB(104, 222, 144),
	red = Color3.fromRGB(255, 111, 127),
}

local COMMANDS = {
	{ id = "move", label = "MOVE FORWARD", symbol = "↑", tint = COLORS.cyan },
	{ id = "left", label = "TURN LEFT", symbol = "↶", tint = COLORS.blue },
	{ id = "right", label = "TURN RIGHT", symbol = "↷", tint = COLORS.blue },
	{ id = "jump", label = "JUMP", symbol = "⇧", tint = COLORS.gold },
}

local BOARD = {
	"cube", "floor", "coin", "floor", "exit",
	"wall", "void", "floor", "wall", "floor",
	"floor", "floor", "key", "trap", "floor",
	"void", "wall", "floor", "wall", "floor",
	"coin", "floor", "floor", "floor", "floor",
}

local TILE_STYLE = {
	floor = { color = Color3.fromRGB(32, 45, 63), symbol = "", text = COLORS.muted },
	wall = { color = Color3.fromRGB(52, 66, 87), symbol = "■", text = Color3.fromRGB(138, 155, 179) },
	void = { color = Color3.fromRGB(10, 14, 22), symbol = "···", text = Color3.fromRGB(76, 91, 112) },
	coin = { color = Color3.fromRGB(67, 54, 37), symbol = "$", text = COLORS.gold },
	key = { color = Color3.fromRGB(36, 71, 73), symbol = "K", text = COLORS.cyan },
	trap = { color = Color3.fromRGB(77, 42, 54), symbol = "!", text = COLORS.red },
	exit = { color = Color3.fromRGB(42, 77, 61), symbol = "GO", text = COLORS.green },
	cube = { color = Color3.fromRGB(45, 71, 124), symbol = "C", text = COLORS.text },
}

local function label(text: string, size: UDim2, position: UDim2, color: Color3?, textSize: number?, extra: { [string]: any }?)
	local props = {
		BackgroundTransparency = 1,
		Position = position,
		Size = size,
		Font = Enum.Font.Gotham,
		Text = text,
		TextColor3 = color or COLORS.text,
		TextSize = textSize or 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = true,
	}
	if extra then
		for key, value in pairs(extra) do
			props[key] = value
		end
	end
	return Roact.createElement("TextLabel", props)
end

local function rounded(radius: number)
	return Roact.createElement("UICorner", { CornerRadius = UDim.new(0, radius) })
end

local function stroke(color: Color3?, transparency: number?)
	return Roact.createElement("UIStroke", {
		Color = color or COLORS.border,
		Transparency = transparency or 0,
		Thickness = 1,
	})
end

local function panel(position: UDim2, size: UDim2, children: { [string]: any }, extra: { [string]: any }?)
	local props = {
		BackgroundColor3 = COLORS.surface,
		BorderSizePixel = 0,
		Position = position,
		Size = size,
		ClipsDescendants = true,
		ZIndex = 1,
	}
	if extra then
		for key, value in pairs(extra) do
			props[key] = value
		end
	end
	children.Corner = rounded(16)
	children.Stroke = stroke(COLORS.border, 0.12)
	return Roact.createElement("Frame", props, children)
end

local function commandButton(command, onClick)
	return Roact.createElement("TextButton", {
		BackgroundColor3 = COLORS.surfaceRaised,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 48),
		Text = "",
		AutoButtonColor = true,
		Font = Enum.Font.GothamBold,
		[Roact.Event.Activated] = onClick,
	}, {
		Corner = rounded(10),
		Outline = stroke(COLORS.border, 0.18),
		Symbol = Roact.createElement("TextLabel", {
			BackgroundColor3 = COLORS.surfaceSoft,
			BorderSizePixel = 0,
			Position = UDim2.new(0, 7, 0, 7),
			Size = UDim2.new(0, 34, 0, 34),
			Font = Enum.Font.GothamBold,
			Text = command.symbol,
			TextColor3 = command.tint,
			TextSize = 19,
		}, { Corner = rounded(8) }),
		Title = label(command.label, UDim2.new(1, -52, 1, 0), UDim2.new(0, 49, 0, 0), COLORS.text, 11, {
			Font = Enum.Font.GothamBold,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
	})
end

local function boardTile(kind: string, index: number)
	local style = TILE_STYLE[kind]
	local children = {
		Corner = rounded(9),
		Outline = stroke(kind == "cube" and COLORS.blue or style.color, kind == "cube" and 0.15 or 0.48),
		Icon = Roact.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Font = Enum.Font.GothamBold,
			Text = style.symbol,
			TextColor3 = style.text,
			TextSize = kind == "exit" and 13 or (kind == "void" and 10 or 20),
		}),
	}
	return Roact.createElement("Frame", {
		Name = string.format("Tile%02d", index),
		BackgroundColor3 = style.color,
		BorderSizePixel = 0,
		LayoutOrder = index,
	}, children)
end

local App = Roact.Component:extend("CubeboundApp")

function App:init()
	self:setState({
		commands = {},
		status = "Choose a command block to start programming.",
	})
end

function App:addCommand(command)
	self:setState(function(previous)
		if #previous.commands >= 12 then
			return { status = "Sequence full — clear a block to make room." }
		end
		local nextCommands = table.clone(previous.commands)
		table.insert(nextCommands, command)
		return {
			commands = nextCommands,
			status = command.label .. " added to your program.",
		}
	end)
end

function App:removeCommand(index: number)
	self:setState(function(previous)
		local nextCommands = table.clone(previous.commands)
		table.remove(nextCommands, index)
		return { commands = nextCommands, status = "Block removed from the sequence." }
	end)
end

function App:clearProgram()
	self:setState({ commands = {}, status = "Program cleared. Build a new sequence." })
end

function App:runProgram()
	if #self.state.commands == 0 then
		self:setState({ status = "Add a command block before running your program." })
		return
	end
	self:setState({
		status = string.format("%d blocks ready — puzzle execution comes next!", #self.state.commands),
	})
end

function App:render()
	local commandRows = {}
	for index, command in ipairs(self.state.commands) do
		local rowIndex = index
		commandRows["Command" .. index] = Roact.createElement("Frame", {
			BackgroundColor3 = COLORS.surfaceRaised,
			BorderSizePixel = 0,
			LayoutOrder = index,
			Size = UDim2.new(1, -8, 0, 42),
		}, {
			Corner = rounded(9),
			Number = label(string.format("%02d", index), UDim2.new(0, 36, 1, 0), UDim2.new(0, 10, 0, 0), COLORS.muted, 11, {
				Font = Enum.Font.Code,
			}),
			Name = label(command.symbol .. "   " .. command.label, UDim2.new(1, -88, 1, 0), UDim2.new(0, 43, 0, 0), command.tint, 11, {
				Font = Enum.Font.GothamBold,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			Remove = Roact.createElement("TextButton", {
				BackgroundTransparency = 1,
				Position = UDim2.new(1, -34, 0, 0),
				Size = UDim2.new(0, 30, 1, 0),
				Font = Enum.Font.Gotham,
				Text = "×",
				TextColor3 = COLORS.muted,
				TextSize = 20,
				[Roact.Event.Activated] = function()
					self:removeCommand(rowIndex)
				end,
			}),
		})
	end
	if #commandRows == 0 then
		commandRows.Empty = label("Your program is empty.\nAdd blocks from the palette.", UDim2.new(1, -12, 0, 58), UDim2.new(0, 6, 0, 4), COLORS.muted, 12, {
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		})
	end

	local tiles = {}
	for index, kind in ipairs(BOARD) do
		tiles["Tile" .. index] = boardTile(kind, index)
	end

	local paletteButtons = {}
	for index, command in ipairs(COMMANDS) do
		local selectedCommand = command
		paletteButtons["Palette" .. index] = Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 14, 0, 190 + (index - 1) * 56),
			Size = UDim2.new(1, -28, 0, 48),
		}, {
			Button = commandButton(command, function()
				self:addCommand(selectedCommand)
			end),
		})
	end

	return Roact.createElement("ScreenGui", {
		Name = "CubeboundGui",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 10,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Background = Roact.createElement("Frame", {
			Name = "Background",
			BackgroundColor3 = COLORS.background,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 0,
		}, {
			TopGlow = Roact.createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(24, 39, 60),
				BackgroundTransparency = 0.46,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 78),
			}, {
				Gradient = Roact.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
			Header = Roact.createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(15, 21, 33),
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 72),
				ZIndex = 2,
			}, {
				BottomLine = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					BackgroundColor3 = COLORS.border,
					BackgroundTransparency = 0.42,
					BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, 1),
			}),
				BrandMark = Roact.createElement("Frame", {
					BackgroundColor3 = COLORS.cyan,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 28, 0, 17),
					Size = UDim2.new(0, 38, 0, 38),
				}, {
					Corner = rounded(11),
					Mark = Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						Font = Enum.Font.GothamBlack,
						Text = "C",
						TextColor3 = COLORS.background,
						TextSize = 22,
					}),
				}),
				Brand = label("CUBEBOUND", UDim2.new(0, 180, 0, 25), UDim2.new(0, 77, 0, 15), COLORS.text, 17, {
					Font = Enum.Font.GothamBlack,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				BrandSub = label("THINK IN STEPS", UDim2.new(0, 180, 0, 16), UDim2.new(0, 78, 0, 39), COLORS.muted, 9, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				WorldTag = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = COLORS.surfaceRaised,
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(0, 178, 0, 34),
				}, {
					Corner = rounded(17),
					Dot = Roact.createElement("Frame", {
						BackgroundColor3 = COLORS.cyan,
						BorderSizePixel = 0,
						Position = UDim2.new(0, 12, 0.5, -3),
						Size = UDim2.new(0, 6, 0, 6),
					}, { Corner = rounded(3) }),
					Title = label("WORLD 01  /  TRAINING", UDim2.new(1, -32, 1, 0), UDim2.new(0, 26, 0, 0), COLORS.text, 10, {
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
					}),
				}),
				Coins = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					BackgroundColor3 = COLORS.surfaceRaised,
					BorderSizePixel = 0,
					Position = UDim2.new(1, -28, 0.5, 0),
					Size = UDim2.new(0, 118, 0, 38),
				}, {
					Corner = rounded(12),
					Icon = label("$", UDim2.new(0, 28, 1, 0), UDim2.new(0, 10, 0, 0), COLORS.gold, 18, {
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
					}),
					Count = label("000", UDim2.new(0, 52, 1, 0), UDim2.new(0, 46, 0, 0), COLORS.text, 13, {
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				}),
			}),

			PalettePanel = panel(UDim2.new(0, 28, 0, 94), UDim2.new(0, 230, 1, -122), {
				Eyebrow = label("MISSION 01", UDim2.new(1, -32, 0, 18), UDim2.new(0, 16, 0, 18), COLORS.cyan, 10, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Heading = label("Teach the cube\nto think.", UDim2.new(1, -32, 0, 58), UDim2.new(0, 16, 0, 41), COLORS.text, 20, {
					Font = Enum.Font.GothamBold,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Hint = label("Collect the key, avoid the red tile, and find the exit.", UDim2.new(1, -32, 0, 49), UDim2.new(0, 16, 0, 106), COLORS.muted, 12, {
					TextYAlignment = Enum.TextYAlignment.Top,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Section = label("COMMAND BLOCKS", UDim2.new(1, -32, 0, 18), UDim2.new(0, 16, 0, 166), COLORS.muted, 9, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				FooterIcon = Roact.createElement("Frame", {
					BackgroundColor3 = Color3.fromRGB(38, 71, 74),
					BorderSizePixel = 0,
					Position = UDim2.new(0, 16, 1, -76),
					Size = UDim2.new(0, 32, 0, 32),
				}, {
					Corner = rounded(9),
					Text = label("i", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), COLORS.cyan, 16, {
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
					}),
				}),
				Footer = label("Start with a few blocks.\nYou can remove them anytime.", UDim2.new(1, -62, 0, 42), UDim2.new(0, 56, 1, -81), COLORS.muted, 10, {
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Unreached = label("", UDim2.new(0, 0, 0, 0), UDim2.new(0, 0, 0, 0), COLORS.text, 1),
			}),

			BoardPanel = panel(UDim2.new(0, 276, 0, 94), UDim2.new(1, -584, 1, -122), {
				Title = label("CIRCUIT 01", UDim2.new(0, 180, 0, 22), UDim2.new(0, 22, 0, 19), COLORS.text, 14, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				SubTitle = label("THE FIRST ALGORITHM", UDim2.new(0, 220, 0, 16), UDim2.new(0, 22, 0, 43), COLORS.muted, 9, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Difficulty = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = Color3.fromRGB(34, 57, 54),
					BorderSizePixel = 0,
					Position = UDim2.new(1, -20, 0, 20),
					Size = UDim2.new(0, 78, 0, 26),
				}, {
					Corner = rounded(13),
					Text = label("EASY", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), COLORS.green, 9, {
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
					}),
				}),
				GridBoard = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(15, 22, 34),
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 0.53, 0),
					Size = UDim2.new(0.72, 0, 0.72, 0),
				}, {
					Corner = rounded(18),
					Outline = stroke(COLORS.border, 0.35),
					Aspect = Roact.createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
					Padding = Roact.createElement("UIPadding", {
						PaddingTop = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 10),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
					}),
					Grid = Roact.createElement("UIGridLayout", {
						CellPadding = UDim2.new(0, 6, 0, 6),
						CellSize = UDim2.new(0.2, -5, 0.2, -5),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Tiles = Roact.createFragment(tiles),
				}),
				Legend = Roact.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 1, -19),
					Size = UDim2.new(1, -28, 0, 28),
				}, {
					Text = label("C CUBE   $ COIN   K KEY   ! TRAP   ■ WALL   · VOID   GO EXIT", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), COLORS.muted, 9, {
						Font = Enum.Font.GothamBold,
						TextXAlignment = Enum.TextXAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}),
				}),
			}),

			ProgramPanel = panel(UDim2.new(1, -280, 0, 94), UDim2.new(0, 252, 1, -122), {
				Eyebrow = label("YOUR SEQUENCE", UDim2.new(1, -32, 0, 18), UDim2.new(0, 16, 0, 18), COLORS.cyan, 9, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Heading = label("Program", UDim2.new(1, -32, 0, 30), UDim2.new(0, 16, 0, 38), COLORS.text, 20, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Count = label(string.format("%02d / 12 BLOCKS", #self.state.commands), UDim2.new(1, -32, 0, 17), UDim2.new(0, 16, 0, 75), COLORS.muted, 9, {
					Font = Enum.Font.GothamBold,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				CommandList = Roact.createElement("ScrollingFrame", {
					Active = true,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					CanvasSize = UDim2.new(0, 0, 0, 0),
					Position = UDim2.new(0, 12, 0, 108),
					ScrollBarImageColor3 = COLORS.muted,
					ScrollBarThickness = 3,
					Size = UDim2.new(1, -24, 1, -252),
				}, {
					Layout = Roact.createElement("UIListLayout", {
						Padding = UDim.new(0, 7),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Rows = Roact.createFragment(commandRows),
				}),
				Status = label(self.state.status, UDim2.new(1, -32, 0, 42), UDim2.new(0, 16, 1, -132), COLORS.muted, 10, {
					TextXAlignment = Enum.TextXAlignment.Left,
				}),
				Run = Roact.createElement("TextButton", {
					BackgroundColor3 = COLORS.cyan,
					BorderSizePixel = 0,
					Position = UDim2.new(0, 14, 1, -78),
					Size = UDim2.new(1, -28, 0, 42),
					AutoButtonColor = true,
					Font = Enum.Font.GothamBold,
					Text = "▶   RUN PROGRAM",
					TextColor3 = COLORS.background,
					TextSize = 12,
					[Roact.Event.Activated] = function()
						self:runProgram()
					end,
				}, { Corner = rounded(10) }),
				Clear = Roact.createElement("TextButton", {
					BackgroundTransparency = 1,
					Position = UDim2.new(0, 14, 1, -31),
					Size = UDim2.new(1, -28, 0, 22),
					AutoButtonColor = true,
					Font = Enum.Font.GothamBold,
					Text = "CLEAR PROGRAM",
					TextColor3 = COLORS.muted,
					TextSize = 9,
					[Roact.Event.Activated] = function()
						self:clearProgram()
					end,
				}),
			}),
		}),
	})
end

return App
