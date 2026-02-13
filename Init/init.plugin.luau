--!optimize 2
if not plugin then return nil end

-- Services
local ScriptEditorService = game:GetService("ScriptEditorService")

-- Setup dockwidget
local widgetInfo: DockWidgetPluginGuiInfo = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 350, 700, 100, 100)

local Toolbar: PluginToolbar = plugin:CreateToolbar("<Startup+/>")
local ToggleButton: PluginToolbarButton = Toolbar:CreateButton("Toggle Edit", "Toggle window to edit startup scripts", "rbxassetid://81740240249308")
ToggleButton.ClickableWhenViewportHidden = true

local Dockwidget: DockWidgetPluginGui = plugin:CreateDockWidgetPluginGui("startupPlus_widget", widgetInfo)
Dockwidget.Name = "StarupPlus_Widget"
Dockwidget.Title = "<Startup+/>"
Dockwidget.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Library
local Iris = require("@self/Iris@v2.5.0")
local DefaultStartup = require("@self/DefaultStartup")
local FormatList = require("@self/Format")
local _VERSION = require("@self/Version")
local Input = require("@self/UserInputService")
Input.SinkFrame.Parent = Dockwidget

-- Main
local CurrentStartup = {
	Script = plugin:GetSetting("Script") or DefaultStartup.Script,
	LocalScript = plugin:GetSetting("LocalScript") or DefaultStartup.LocalScript,
	ModuleScript = plugin:GetSetting("ModuleScript") or DefaultStartup.ModuleScript
}

local EnablePlugin = true
local EnableFormat = true

local ScriptAddedConnection = nil
local ThemeUpdated = false

local IrisEnabled = false
Iris.Internal._utility.UserInputService = Input
Iris.UpdateGlobalConfig({
    UseScreenGUIs = false,
})
Iris.Disabled = true
Iris.Init(Dockwidget)

-- Funcs
function ApplyFormatToSource(appliedStartupScript: string): string
	if not EnableFormat then return appliedStartupScript end
	
	local newScr = appliedStartupScript
	
	for formatstr, info in pairs(FormatList) do
		if not info.no_format then
			local returnstr = info.func(appliedStartupScript)
			local escapedPattern = string.gsub(formatstr, "([%%%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
			newScr = string.gsub(newScr, escapedPattern, returnstr)
		end
	end
	
	return newScr
end

-- Connect
Iris:Connect(function()
	local Window = Iris.Window({
		[Iris.Args.Window.NoClose] = true,
		[Iris.Args.Window.NoMove] = true,
		[Iris.Args.Window.NoResize] = true,
		[Iris.Args.Window.NoCollapse] = true,
		[Iris.Args.Window.NoTitleBar] = true
	})
	
	Window.state.size:set(Dockwidget.AbsoluteSize)
	Window.state.position:set(Vector2.zero)
	
	Iris.Text({_VERSION, false, Color3.fromRGB(100,100,100), true})

		-- Script
		Iris.SeparatorText({"Script"})
		
		local _texthint = Iris.State(CurrentStartup.Script)
		local _text = Iris.State("")
		
		local InputText = Iris.InputText({_text:get(), _texthint:get(), false, true}, {text = CurrentStartup.Script})
		if InputText.state.text:get() ~= _texthint:get() then
			_text:set("(UNSAVED)")
		else
			_text:set("ok!")
		end

		Iris.SameLine()
		do
		if InputText.state.text:get() ~= _texthint:get() then
				if Iris.Button{"Cancel", UDim2.fromOffset(60, 25)}.clicked() then
					InputText.state.text:set(plugin:GetSetting("Script"))
				end
			end
			if Iris.Button{"Apply", UDim2.fromOffset(60, 25)}.clicked() then
				plugin:SetSetting("Script", tostring(InputText.state.text:get()))
				_texthint:set(plugin:GetSetting("Script"))
			end
			if Iris.Button{"Default", UDim2.fromOffset(60, 25)}.clicked() then
				InputText.state.text:set(DefaultStartup.Script)
			end
		end
		Iris.End()
		
		Iris.Separator()
		
		-- LocalScript
		Iris.SeparatorText({"LocalScript"})

		local _texthint = Iris.State(CurrentStartup.LocalScript)
		local _text = Iris.State("")
		
	local InputText = Iris.InputText({_text:get(), _texthint:get(), false, true}, {text = CurrentStartup.LocalScript})
		if InputText.state.text:get() ~= _texthint:get() then
			_text:set("(UNSAVED)")
		else
			_text:set("ok!")
		end

		Iris.SameLine()
		do
		if InputText.state.text:get() ~= _texthint:get() then
				if Iris.Button{"Cancel", UDim2.fromOffset(60, 25)}.clicked() then
				InputText.state.text:set(plugin:GetSetting("LocalScript"))
				end
			end
			if Iris.Button{"Apply", UDim2.fromOffset(60, 25)}.clicked() then
				plugin:SetSetting("LocalScript", tostring(InputText.state.text:get()))
				_texthint:set(plugin:GetSetting("LocalScript"))
			end
			if Iris.Button{"Default", UDim2.fromOffset(60, 25)}.clicked() then
				InputText.state.text:set(DefaultStartup.LocalScript)
			end
		end
		Iris.End()

		Iris.Separator()
		
		-- ModuleScript
		Iris.SeparatorText({"ModuleScript"})

		local _texthint = Iris.State(CurrentStartup.ModuleScript)
		local _text = Iris.State("")
		
	local InputText = Iris.InputText({_text:get(), _texthint:get(), false, true}, {text = CurrentStartup.ModuleScript})
		if InputText.state.text:get() ~= _texthint:get() then
			_text:set("(UNSAVED)")
		else
			_text:set("ok!")
		end

		Iris.SameLine()
		do
			if InputText.state.text:get() ~= _texthint:get() then
				if Iris.Button{"Cancel", UDim2.fromOffset(60, 25)}.clicked() then
				InputText.state.text:set(plugin:GetSetting("ModuleScript"))
				end
			end
			if Iris.Button{"Apply", UDim2.fromOffset(60, 25)}.clicked() then
				plugin:SetSetting("ModuleScript", tostring(InputText.state.text:get()))
				_texthint:set(plugin:GetSetting("ModuleScript"))
			end
			if Iris.Button{"Default", UDim2.fromOffset(60, 25)}.clicked() then
				InputText.state.text:set(DefaultStartup.ModuleScript)
			end
		end
		Iris.End()

		Iris.Separator()
		--
		
		Iris.Text({""})
		
		---
		
		Iris.SeparatorText({"Settings"})
		
		local enableCheckboxState = Iris.State("Enabled Plugin")
		local isCheckedState = Iris.State(typeof(plugin:GetSetting("EnablePlugin")) == "nil" and true or plugin:GetSetting("EnablePlugin"))
		
		local EnableCheckbox = Iris.Checkbox({enableCheckboxState:get()}, {isChecked = isCheckedState}) 
		if EnableCheckbox.checked() then
			EnablePlugin = true
			plugin:SetSetting("EnablePlugin", true)
			enableCheckboxState:set("Enabled Plugin")
		elseif EnableCheckbox.unchecked() then
			EnablePlugin = false
			plugin:SetSetting("EnablePlugin", false)
			enableCheckboxState:set("Disabled Plugin")
		end
		
		local formatCheckboxState = Iris.State("Enabled Format")
		local isCheckedState = Iris.State(typeof(plugin:GetSetting("EnableFormat")) == "nil" and true or plugin:GetSetting("EnableFormat"))

		local FormatCheckbox = Iris.Checkbox({formatCheckboxState:get()}, {isChecked = isCheckedState}) 
		if FormatCheckbox.checked() then
			EnableFormat = true
			plugin:SetSetting("EnableFormat", true)
			formatCheckboxState:set("Enabled Format")
		elseif FormatCheckbox.unchecked() then
			EnableFormat = false
			plugin:SetSetting("EnableFormat", false)
			formatCheckboxState:set("Disabled Format")
		end

		Iris.Tree({"Format List"})
		do
			for formatstr, info in FormatList do
				Iris.Button({
					string.format("%s -> %s", formatstr, info.returnstr)
				})
			end
		end
		Iris.End()
		
		local themeState = Iris.State(plugin:GetSetting("Theme") or "Dark")
		
		if not ThemeUpdated then
			ThemeUpdated = true
			if themeState:get() == "Dark" then
				Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorDark)
			elseif themeState:get() == "Light" then
				Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorLight)
			end
		end
		if Iris.ComboArray({ "Theme" }, { index = themeState }, {"Dark", "Light"}).closed() then
			if themeState.value == "Dark" then
				plugin:SetSetting("Theme", "Dark")
				Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorDark)
			elseif themeState.value == "Light" then
				plugin:SetSetting("Theme", "Light")
				Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorLight)
			end
		end
		
		---
		
		Iris.SeparatorText({"Infomation"})

		Iris.Text({"Blueguy Games community!"})
		local BlueguyGamesCommunity = Iris.InputText({"", "", true, true})
		BlueguyGamesCommunity.state.text:set("https://www.roblox.com/share/g/16930098")
		
		---
		Iris.Separator()
		
		Iris.Text({string.format("© 2025 Blueguy Games"), false, Color3.fromRGB(100,100,100), true})

	Iris.End()
end)

Dockwidget:BindToClose(function()
    IrisEnabled = false
    Dockwidget.Enabled = false
    Iris.Disabled = true
    ToggleButton:SetActive(false)
end)

ToggleButton.Click:Connect(function()
    IrisEnabled = not IrisEnabled
	Dockwidget.Enabled = IrisEnabled
    Iris.Disabled = not IrisEnabled
    ToggleButton:SetActive(IrisEnabled)
end)

if Dockwidget.Enabled then
	IrisEnabled = true
    Iris.Disabled = false
    ToggleButton:SetActive(true)
end

-- Listener
ScriptAddedConnection = game.DescendantAdded:Connect(function(inst)
	if not EnablePlugin then return nil end
	if inst.ClassName == "Script" then
		if ScriptEditorService:GetEditorSource(inst) == DefaultStartup.Script then
			inst.Source = ApplyFormatToSource(plugin:GetSetting("Script"))
		end
	elseif inst.ClassName == "LocalScript" then
		if ScriptEditorService:GetEditorSource(inst) == DefaultStartup.LocalScript then
			inst.Source = ApplyFormatToSource(plugin:GetSetting("LocalScript"))
		end
	elseif inst.ClassName == "ModuleScript" then
		if ScriptEditorService:GetEditorSource(inst) == DefaultStartup.ModuleScript then
			inst.Source = ApplyFormatToSource(plugin:GetSetting("ModuleScript"))
		end
	end
end)

-- Plugin Unloading
plugin.Unloading:Connect(function()
	Iris.Shutdown()
	
	ScriptAddedConnection:Disconnect()
    Input:DisconnectAll()
    Input.SinkFrame:Destroy()

    IrisEnabled = false
    Dockwidget.Enabled = false
	Iris.Disabled = true
	
    ToggleButton:SetActive(false)
end)