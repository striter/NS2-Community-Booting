--[[
    Shine BotManager
]]
local Plugin = Shine.Plugin( ... )
Plugin.Version = "0.2"

function Plugin:SetupDataTable()
	self:AddDTVar( "boolean", "AllowPlayersToReplaceComBots", true )
	self:AddDTVar( "boolean", "LoginCommanderBotAtLogout", false )
end

Plugin.EnabledGamemodes = Shine.kPvPEnabledGameMode

function Plugin:Initialise()
	self.Enabled = true
	return true
end

if Server then
	-- Captured once: Shine re-runs this file on every plugin load cycle, and a second
	-- capture would chain the patched function into itself.
	local baseUpdateBots = BotTeamController.ShineOriginalUpdateBots or BotTeamController.UpdateBots
	BotTeamController.ShineOriginalUpdateBots = baseUpdateBots

	-- Build 345 drops MaxBots to 0 to hand control over to a host who added or removed
	-- bots by hand. Without taking that over, the balancing below would turn the
	-- auto-fill straight back on. The method is absent on Build 344.
	if BotTeamController.StopAutoFill and not BotTeamController.ShineOriginalStopAutoFill then
		BotTeamController.ShineOriginalStopAutoFill = BotTeamController.StopAutoFill

		function BotTeamController:StopAutoFill()
			Plugin.AutoFillStopped = true
			return BotTeamController.ShineOriginalStopAutoFill( self )
		end
	end

	function BotTeamController:UpdateBots()
		if Plugin.EvenWithBots and not Plugin.AutoFillStopped then
			local team1HumanNum = self:GetPlayerNumbersForTeam(kTeam1Index, true)
			local team2HumanNum = self:GetPlayerNumbersForTeam(kTeam2Index, true)
			
			local mostHumans = math.max(team1HumanNum, team2HumanNum)
			-- need a minimum of 2 since the update code "optimizes" if max is 0
			local maxBots = math.max(mostHumans * 2, Plugin.MaxBots, 2)

			-- Assigned straight onto the class instead of going through SetMaxBots: on
			-- Build 345 that would also collapse the per team commander flags onto one
			-- value and call back into UpdateBots, and the base call below already
			-- re-arms the rebalance callback that runs the balancing out.
			if self.MaxBots ~= maxBots then
				self.MaxBots = maxBots
			end
		end

		return baseUpdateBots(self)
	end
end

function Plugin:OnFirstThink()
	if Server then
		Shine.Hook.SetupClassHook("NS2Gamerules", "OnCommanderLogin", "PreOnCommanderLogin", "PassivePre")
	end

	Shine.Hook.SetupClassHook("GameInfo", "GetRookieMode", "GetRookieMode", "ActivePre")
	Shine.Hook.SetupClassHook("GameInfo", "GetRookieMode", "PostGetRookieMode", "PassivePost")
end


function Plugin:PreOnCommanderLogin()
	self.OverrideRookieMode = true
end

function Plugin:PreOnCommanderLogout()
	self.OverrideRookieMode = self.dt.LoginCommanderBotAtLogout
end

function Plugin:GetRookieMode(GameInfo)
	if self.OverrideRookieMode and self.dt.AllowPlayersToReplaceComBots ~= GameInfo.rookieMode then
		return true
	end
end

function Plugin:PostGetRookieMode()
	self.OverrideRookieMode = false
end

return Plugin
