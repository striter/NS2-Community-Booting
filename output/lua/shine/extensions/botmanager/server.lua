local Plugin = ...

Plugin.HasConfig = true
Plugin.ConfigName = "BotManager.json"
Plugin.DefaultConfig =
{
	MaxBots = 12,
	CommanderBots = false,
	CommanderBotsStartDelay = 180,
	LoginCommanderBotAtLogout = false,
	AllowPlayersToReplaceComBots = true,
	BotTickRate = 10,
	EvenWithBots = true,
}


function Plugin:Initialise()
	self.Enabled = true

	self.MaxBots = self.Config.MaxBots
	self.CommanderBots = self.Config.CommanderBots
	self.EvenWithBots = self.Config.EvenWithBots
	self.dt.AllowPlayersToReplaceComBots = self.CommanderBots and self.Config.AllowPlayersToReplaceComBots
	self.dt.LoginCommanderBotAtLogout = self.CommanderBots and self.Config.LoginCommanderBotAtLogout

	self.oldkPlayerBrainTickrate = kPlayerBrainTickrate
	self.oldkPlayerBrainTickFrametime = kPlayerBrainTickFrametime
	kPlayerBrainTickrate = self.Config.BotTickRate
	-- The frametime is derived from the rate when PlayerBrain loads, so changing the
	-- rate alone leaves the movement smoothing and the target visibility cache behind.
	kPlayerBrainTickFrametime = 1 / self.Config.BotTickRate

	self:CreateCommands()

	return true
end

--Fix shine kicking bots
function Plugin:VerifyCommanderTable()
	for i = #gCommanderBots, 1, -1 do
		local bot = gCommanderBots[i]
		local status = pcall(function() return bot:GetIsPlayerCommanding() end)
		if status == false then
			bot:Disconnect()
		end
	end

	return #gCommanderBots
end

function Plugin:OnFirstThink()
	self:SetMaxBots(self.MaxBots, self.CommanderBots)
end

function Plugin:CheckGameStart( Gamerules )
	local State = Gamerules:GetGameState()

	if State > kGameState.WarmUp then return end

	local NumCommanderBots = self:VerifyCommanderTable()
	local StartDelay = self.Config.CommanderBotsStartDelay or 0
	if StartDelay > 0 and NumCommanderBots > 0 and not self.StartTime then
		self.StartTime = Shared.GetTime() + StartDelay
	end

	if self.StartTime and (NumCommanderBots == 0 or Shared.GetTime() >= self.StartTime) then
		self.StartTime = nil
	end

	return self.StartTime
end

--Filter bots for voterandom
function Plugin:PreShuffleOptimiseTeams ( TeamMembers )
	for i = 1, 2 do
		for j = #TeamMembers[i], 1, -1 do
			local Player = TeamMembers[i][j]
			local Client = Player:GetClient()

			if not Client or Client:GetIsVirtual() then
				--remove the player's entry in the table
				table.remove(TeamMembers[i], j)
			end
		end
	end
end

function Plugin:OnShuffleDone()
	local gamerules = GetGamerules()
	if not gamerules or not gamerules.botTeamController then return end
	
	--codes from botTeamController.lua
	local botTeamController = gamerules.botTeamController
	local team1HumanNum = botTeamController:GetPlayerNumbersForTeam(kTeam1Index, true)
	local team2HumanNum = botTeamController:GetPlayerNumbersForTeam(kTeam2Index, true)
	local humanCount = team1HumanNum + team2HumanNum

	-- Remove all bots if all humans left the playing teams, so servers don't run bots idle
	if humanCount == 0 then
		-- Build 345 clamps every removal to a single step and gates them behind an
		-- interval, so dropping the max is what makes the controller drain the rest on
		-- its rebalance callback. On Build 344 SetMaxBots removes them in one go.
		self:SetMaxBots(0, false)
	else
		botTeamController:UpdateBotsForTeam(kTeam1Index)
		botTeamController:UpdateBotsForTeam(kTeam2Index)

		-- Both can be refused by Build 345's action interval, in which case its callback
		-- runs them once the interval has passed. Absent on Build 344.
		if botTeamController.EnsureRebalanceCallback then
			botTeamController:EnsureRebalanceCallback()
		end
	end
end

function Plugin:SetMaxBots(bots, com)
	local Gamerules = GetGamerules()

	if not Gamerules or not Gamerules.SetMaxBots then return end
	-- An explicit request from here takes the balancing back over from a manual
	-- addbots/removebots that turned the auto-fill off.
	self.AutoFillStopped = false
	Gamerules:SetMaxBots(bots, com)
end

-- Bishop replaces BotTeamController:UpdateBots with a no-op while botManager.manage is on,
-- so anything routed through the gamerules max is dropped and only Bishop's own team
-- targets move the bot count. Returns true when it took the request over. SetVariable is
-- used instead of UpdateSetting on purpose: it broadcasts but never writes Bishop.json,
-- so the shipped plugin config stays untouched. Values go in as strings because that is
-- what Bishop's verifier expects - a real boolean would be read as "not true".
local function BishopTeamSize(number, commander)
	local botManager = Bishop and Bishop.settings and Bishop.settings.botManager
	if not botManager or not botManager.manage then return false end
	if not Bishop.SettingUpdater or not BishopS or not BishopS.Plugin then return false end

	-- A nil number means "leave the sizes alone", so toggling commander bots cannot
	-- silently re-apply this plugin's own max over the sizes Bishop was given elsewhere.
	if number then
		-- The vanilla maxbots is a total for the whole match: BotTeamController takes
		-- math.floor(MaxBots / 2) as the per team limit. Bishop's two settings are per
		-- team sizes, so the total has to be split the same way instead of being handed
		-- to both teams unchanged.
		local perTeam = math.floor(number / 2)
		Bishop.SettingUpdater.SetVariable("botManager", "marineTeamSize", tostring(perTeam))
		Bishop.SettingUpdater.SetVariable("botManager", "alienTeamSize", tostring(perTeam))
	end
	if commander ~= nil then
		Bishop.SettingUpdater.SetVariable("botManager", "marineCommander", tostring(commander))
		Bishop.SettingUpdater.SetVariable("botManager", "alienCommander", tostring(commander))
	end

	return true
end

function Plugin:CreateCommands()

	local function MaxBots(_, _number, _even, _save)

		self.MaxBots = _number
		self.EvenWithBots = _even
		if not BishopTeamSize(_number, nil) then
			self:SetMaxBots(_number, self.Config.CommanderBots )
		end

		if _save then
			self.Config.MaxBots = _number
			self.Config.EvenWithBots = _even
			self:SaveConfig()
		end
	end
	local botsCommand = self:BindCommand( "sh_maxbots", "maxbots", MaxBots )
	botsCommand:AddParam{ Type = "number", Min = 0, Error = "请指定bot最大数量", Help = "最大BOT数量"  }
	botsCommand:AddParam{ Type = "boolean", Default = false, Help = "true = 是否平均", Optional = true  }
	botsCommand:AddParam{ Type = "boolean", Default = false, Help = "true = 保存设置", Optional = true  }
	botsCommand:Help( "设置场内Bot的最大数量." )

	local function ComBots( _, Enable, SaveIntoConfig )

		self.CommanderBots = Enable
		self.dt.AllowPlayersToReplaceComBots = self.CommanderBots and self.Config.AllowPlayersToReplaceComBots
		if not BishopTeamSize(nil, Enable) then
			self:SetMaxBots( self.MaxBots, Enable )
		end

		if SaveIntoConfig then
			self.Config.CommanderBots = Enable
			self:SaveConfig()
		end
	end
	local combotsCommand = self:BindCommand( "sh_enablecombots", "enablecombots", ComBots )
	combotsCommand:AddParam{ Type = "boolean", Error = "Please specify if you want to enable commander bots", Help = "true = add commander bots"  }
	combotsCommand:AddParam{ Type = "boolean", Default = false, Help = "true = save change", Optional = true  }
	combotsCommand:Help( "设置是否生成指挥Bot" )
end

function Plugin:Cleanup()
	-- Switched off up front: Build 345's SetMaxBots runs UpdateBots itself, so the
	-- balancing patch would push the max back up inside this very call.
	self.EvenWithBots = false
	self.AutoFillStopped = false
	self:SetMaxBots(0, false)

	kPlayerBrainTickrate = self.oldkPlayerBrainTickrate
	kPlayerBrainTickFrametime = self.oldkPlayerBrainTickFrametime

	-- Both patches sit on the class, so they have to come back off, otherwise a
	-- reloaded plugin would run on top of the previous one.
	if BotTeamController then
		if BotTeamController.ShineOriginalUpdateBots then
			BotTeamController.UpdateBots = BotTeamController.ShineOriginalUpdateBots
			BotTeamController.ShineOriginalUpdateBots = nil
		end

		if BotTeamController.ShineOriginalStopAutoFill then
			BotTeamController.StopAutoFill = BotTeamController.ShineOriginalStopAutoFill
			BotTeamController.ShineOriginalStopAutoFill = nil
		end
	end

	self.BaseClass.Cleanup( self )
	self.Enabled = false
end

-- Login Commander Bot At Logout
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
-----