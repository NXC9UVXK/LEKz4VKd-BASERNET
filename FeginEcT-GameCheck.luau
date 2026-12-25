-- [Checking By Ro-Netrium Team]
-- [Powered By Zeutron Team]

local UserInputService = game:GetService("UserInputService")
local isMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local isPC = UserInputService.MouseEnabled and not UserInputService.TouchEnabled

if isMobile then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/NXC9UVXK/fJoKiecq-LOCALRNET/refs/heads/main/pBfNLpYT-Keyboard.lua"))()
  task.wait(1)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/NXC9UVXK/LEKz4VKd-BASERNET/refs/heads/main/57agEX9v-Checking.luau"))()
  task.wait(1)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))()
elseif isPC then
    loadstring(game:HttpGet("https://raw.githubusercontent.com/NXC9UVXK/LEKz4VKd-BASERNET/refs/heads/main/57agEX9v-Checking.luau"))()
  task.wait(1)
    loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))()
end
