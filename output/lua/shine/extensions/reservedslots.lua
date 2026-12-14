--[[
	Reserved slots.

	The huzzah UWE gave us a proper connection event edition.
]]

local Shine = Shine

local Floor = math.floor
local GetNumClientsTotal = Server.GetNumClientsTotal
local GetNumPlayersTotal = Server.GetNumPlayersTotal
local GetMaxPlayers = Server.GetMaxPlayers
local GetMaxSpectators = Server.GetMaxSpectators
local Max = math.max
local Min = math.min
local tonumber = tonumber

local Plugin = Shine.Plugin( ... )
Plugin.Version = "2.2"

Plugin.HasConfig = true
Plugin.ConfigName = "ReservedSlots.json"

Plugin.SlotType = table.AsEnum{
	"PLAYABLE", "ALL","BYPASS"
}

Plugin.DefaultConfig = {
	-- How many slots?
	Slots = 2,
	-- Should a player with reserved access use up a slot straight away?
	TakeSlotInstantly = true,
	-- Which type(s) of slot should be reserved?
	SlotType = Plugin.SlotType.PLAYABLE,

	DynamicSlot = {
		Count = 0,
		SlotDelta = 2,
	},
    MaxHourByPass = -1,
    ServerStayReservedSeconds = 600,
    WaitPass = {
        Enabled = false,
        SharedFile = "temp://CNPrewarmPass.json",
    },
}

Plugin.CheckConfig = true
Plugin.CheckConfigTypes = true

do
	local Validator = Shine.Validator()
	Validator:AddFieldRule( "SlotType", Validator.InEnum( Plugin.SlotType, Plugin.SlotType.PLAYABLE ) )
	Validator:AddFieldRule( "DynamicSlot",  Validator.IsType( "table", Plugin.DefaultConfig.DynamicSlot  ))
    Validator:AddFieldRule( "MaxHourByPass",  Validator.IsType( "number", Plugin.DefaultConfig.MaxHourByPass  ))
	Validator:AddFieldRule( "WaitPass",  Validator.IsType( "table", Plugin.DefaultConfig.WaitPass ))
	Validator:AddFieldRule( "WaitPass.Enabled",  Validator.IsType( "boolean", Plugin.DefaultConfig.WaitPass.Enabled ))
	Validator:AddFieldRule( "WaitPass.SharedFile",  Validator.IsType( "string", Plugin.DefaultConfig.WaitPass.SharedFile ))
	Plugin.ConfigValidator = Validator
end

function Plugin:Initialise()
	self.Config.Slots = Max( Floor( tonumber( self.Config.Slots ) or 0 ), 0 )
	self:SetReservedSlotCount( self:GetFreeReservedSlots() )

	self:CreateCommands()
	self.Enabled = true
	self.MemberSlotPending = {}
	self.SlotNoticeSent = {}
	self.WaitPass = {}
	self:LoadWaitPass()

	return true
end

function Plugin:OnPlayerCommunityDataReceived(_client,data)
    local clientID = _client:GetUserId()
    if _client:GetIsVirtual() or clientID <= 0 then return end

    if self:GetRealPlayerCount() < GetMaxPlayers() - self.Config.Slots then return end

    -- The community data is broadcast again every time the database is received, so the notice is
    -- limited to once per connection.
    if self.SlotNoticeSent[clientID] then return end

    local _, reason = self:HasReservedSlotAccess( clientID )
    if reason then
        self.SlotNoticeSent[clientID] = true
        Shine:NotifyDualColour( _client, 235, 152, 78, "[预留位]", 255, 255, 255,
                string.format("你因[%s]获得了预留位.", reason) )
    end
end

function Plugin:OnFirstThink()
	self:SetReservedSlotCount( self:GetFreeReservedSlots() )
end

function Plugin:CreateCommands()
	local function SetSlotCount(Client, _slotCount, _dynamicSlotCount)
		self.Config.Slots = _slotCount
		self.Config.DynamicSlot.Count = _dynamicSlotCount
		self:SetReservedSlotCount( self:GetFreeReservedSlots() )
		self:SaveConfig()
		Shine:AdminPrint( Client, "%s set reserved slot count to %i", true,
				Shine.GetClientInfo( Client ), _slotCount)
	end
	self:BindCommand( "sh_setresslots", "resslots", SetSlotCount )
		:AddParam{ Type = "number", Min = 0, Round = true, Error = "Please specify the number of slots to set.", Help = "静态预留位" }
		:AddParam{ Type = "number", Min = 0, Round = true,Default = 0 ,Help = "动态预留位"}
		:Help( "设置服务器的预留位 ,普通位为可玩总数-预留位 - 动态预留位,动态预留位随着服务器内人数自动调整直至归零) 例!resslots 10 16" )
end

function Plugin:PostJoinTeam( Gamerules, Player, OldTeam, NewTeam )
	if OldTeam == kSpectatorIndex or NewTeam == kSpectatorIndex then
		-- Update reserved slot count whenever spectators are added or removed.
		self:SetReservedSlotCount( self:GetFreeReservedSlots() )
	end
end

do
	local function IsSpectator( Client ) return Client:GetIsSpectator() end

	function Plugin:GetNumOccupiedReservedSlots()
        local Count = 0
        local crEnabled, cr = Shine:IsExtensionEnabled( "communityrank" )
        for Client in Shine.IterateClients() do
            local clientID = Client:GetUserId()
            if (clientID > 0 and crEnabled and cr:GetMemberLevel(clientID) > 0)
                or Shine:HasAccess( Client, "sh_reservedslot" )
                or self:IsLongInactive( clientID )
            then
                Count = Count + 1
            end
        end
        
		if self.Config.SlotType == self.SlotType.ALL then
			-- When reserving all slots, the slot type a
			-- reserved player is in doesn't matter.
			return Count
		end

		local NumInSpectate = Shine.Stream( Clients )
								   :Filter( IsSpectator )
								   :GetCount()
		-- For reserved player slots, only count those not in spectator slots.
		return Count - Min( NumInSpectate, self:GetMaxSpectatorSlots() )
	end
    
end

function Plugin:GetFreeReservedSlots()
	-- If considering all slots, then the reserved slot count is offset by the
	-- number of spectator slots to produce the number of reserved playable slots.
	local Offset = self.Config.SlotType == self.SlotType.ALL
			and self:GetMaxSpectatorSlots() or 0

	local slotCount = self.Config.Slots

	local dynamicSlotCount = self.Config.DynamicSlot.Count
	if dynamicSlotCount > 0 then

		local clientsTotal = Server.GetNumClientsTotal()
		local minPlayerCount = GetMaxPlayers() + GetMaxSpectators() - slotCount - dynamicSlotCount
		local delta = clientsTotal - minPlayerCount
		local slotReduction = math.Clamp(delta + self.Config.DynamicSlot.SlotDelta,0,dynamicSlotCount)
		dynamicSlotCount = dynamicSlotCount - slotReduction
		slotCount = slotCount + dynamicSlotCount
	end

	if not self.Config.TakeSlotInstantly then
		return Max( slotCount - Offset, 0 )
	end

	local Count = self:GetNumOccupiedReservedSlots()
	return Max( slotCount - Count - Offset, 0 )
end

--[[
	Set the number of reserved slots for the server browser/NS2 code.
]]
function Plugin:SetReservedSlotCount( NumSlots )
	Server.SetReservedSlotLimit( NumSlots )
end

function Plugin:GetRealPlayerCount()
	-- This includes the connecting player for whatever reason...
	return GetNumPlayersTotal() - 1
end

function Plugin:LoadWaitPass()
	local config = self.Config.WaitPass
	if not config or not config.Enabled then return false end
	if not config.SharedFile or config.SharedFile == "" then return false end

	local file = io.open( config.SharedFile, "r" )
	if not file then
		if not self.WaitPassWarned then
			self.WaitPassWarned = true
			Shared.Message( "[预留位] 无法读取候车室凭证: " .. config.SharedFile )
		end
		return false
	end
	self.WaitPassWarned = nil

	local contents = file:read( "*all" )
	file:close()
	if not contents or contents == "" then return false end

	local shared = json.decode( contents )
	if type( shared ) ~= "table" then return false end

	local now = os.time()
	local waitPass = {}
	for _, section in pairs( shared ) do
		if type( section ) == "table" then
			for id, entry in pairs( section ) do
				local steamId = tonumber( id )
				local expireTime = type( entry ) == "table" and tonumber( entry.expire ) or tonumber( entry )
				if steamId and expireTime and expireTime > now and ( waitPass[ steamId ] or 0 ) < expireTime then
					waitPass[ steamId ] = expireTime
				end
			end
		end
	end
	self.WaitPass = waitPass
	return true
end

function Plugin:ConsumeWaitPass(_clientID)
	if not _clientID or _clientID <= 0 then return end
	self.WaitPass[ _clientID ] = nil

	local config = self.Config.WaitPass
	if not config or not config.Enabled then return end
	if not config.SharedFile or config.SharedFile == "" then return end

	local file = io.open( config.SharedFile, "r" )
	if not file then return end
	local contents = file:read( "*all" )
	file:close()
	if not contents or contents == "" then return end

	local shared = json.decode( contents )
	if type( shared ) ~= "table" then return end

	local idKey = tostring( _clientID )
	local removed = false
	for _, section in pairs( shared ) do
		if type( section ) == "table" and section[ idKey ] ~= nil then
			section[ idKey ] = nil
			removed = true
		end
	end
	if not removed then return end

	file = io.open( config.SharedFile, "w" )
	if not file then
		if not self.WaitPassWarned then
			self.WaitPassWarned = true
			Shared.Message( "[预留位] 无法写入候车室凭证: " .. config.SharedFile )
		end
		return
	end
	file:write( json.encode( shared ) )
	file:close()
end

function Plugin:GetRealClientCount()
	return GetNumClientsTotal() - 1
end

function Plugin:GetMaxPlayers()
	return GetMaxPlayers()
end

function Plugin:GetMaxSpectatorSlots()
	return GetMaxSpectators()
end

function Plugin:IsLongInactive(_clientID)
    if not _clientID or _clientID <= 0 then return false end

    local cpEnabled, communityPrewarm = Shine:IsExtensionEnabled( "communityprewarm" )
    if not cpEnabled or not communityPrewarm or not communityPrewarm.Config then return false end

    local returnReward = communityPrewarm.Config.ReturnReward
    if not returnReward or not returnReward.Enabled then return false end

    local days = tonumber( returnReward.DayOffset ) or 0
    if days <= 0 then return false end

    local crEnabled, cr = Shine:IsExtensionEnabled( "communityrank" )
    if not crEnabled or not cr then return false end

    local communityData = cr:GetCommunityData( _clientID )
    local lastSeen = communityData and communityData.lastSeenTimeStamp
    if not lastSeen or lastSeen <= 0 then return false end

    return ( os.time() - lastSeen ) >= days * 86400
end

function Plugin:HasReservedSlotAccess(_clientID)
    local now = os.time()
    local waitPassExpire = self.WaitPass[ _clientID ]
    if not waitPassExpire or waitPassExpire <= now then
        self:LoadWaitPass()
        waitPassExpire = self.WaitPass[ _clientID ]
    end

    if waitPassExpire and waitPassExpire > now then
        return true, "候车室等待预留"
    end

    if self:IsLongInactive( _clientID ) then
        return true, "回归预留位"
    end

    local cpEnabled, communityPrewarm = Shine:IsExtensionEnabled( "communityprewarm" )
    if cpEnabled then
        if communityPrewarm:HasPrewarmTier(_clientID) then
            return true, "预热贡献者"
        end
        local hasLateGameAward, lateGameReason = communityPrewarm:HasLateGameAward(_clientID)
        if hasLateGameAward then
            return true, lateGameReason or "尾声对局预留位"
        end
        if communityPrewarm:GetOnlineTime(_clientID) >= self.Config.ServerStayReservedSeconds then
            return true, "累计在线预留"
        end
    end

	local crEnabled, cr = Shine:IsExtensionEnabled( "communityrank" )
	if crEnabled and cr and cr:GetMemberLevel(_clientID) > 0 then
		return true, "社员预留位", true
	end

	if self.Config.MaxHourByPass >= 0 then
        local hourRecord = crEnabled and cr and cr:GetCommunityPlayHour(_clientID) or 0
        if self.Config.MaxHourByPass >= hourRecord then
            return true
        end
	end

    if Shine:HasAccess(_clientID, "sh_reservedslot" ) then
        return true, "预留位权限"
    end

	return false
end

function Plugin:ClientConfirmConnect( Client )
	local clientID = Client:GetUserId()
	if clientID <= 0 then return end

	local pendingTime = self.MemberSlotPending[clientID]
	self.MemberSlotPending[clientID] = nil
	if not pendingTime or Shared.GetTime() - pendingTime > 300 then return end

	local crEnabled, cr = Shine:IsExtensionEnabled( "communityrank" )
	if not crEnabled or not cr then return end

	local player = Client:GetControllingPlayer()
	if player then
		cr:MemberValidate( player )
	end
end

function Plugin:ClientConnect( Client )
	self:ConsumeWaitPass( Client:GetUserId() )
	self:SetReservedSlotCount( self:GetFreeReservedSlots() )
end

function Plugin:ClientDisconnect( Client )
	self.MemberSlotPending[Client:GetUserId()] = nil
	self.SlotNoticeSent[Client:GetUserId()] = nil
	self:SetReservedSlotCount( self:GetFreeReservedSlots() )
end

Plugin.ConnectionHandlers = {
	[ Plugin.SlotType.BYPASS ] = function( self, ID )
		return true
	end,
	-- Consumes playable slots only. Spectator slots are handled entirely by the default handler.
	[ Plugin.SlotType.PLAYABLE ] = function( self, ID )
		local NumPlayers = self:GetRealPlayerCount()
		local MaxPlayers = self:GetMaxPlayers()

		local Slots = self.Config.Slots

		-- Deduct reserved slot users from the number of reserved slots empty.
		if self.Config.TakeSlotInstantly then
			Slots = self:GetFreeReservedSlots()
			self:SetReservedSlotCount( Slots )
		end

		-- Allow if there's less players than public slots.
		if NumPlayers < MaxPlayers - Slots then
			return true
		end

		-- Allow if they have reserved access and we're not full.
		if NumPlayers < MaxPlayers then
			local HasAccess, _, ByMember = self:HasReservedSlotAccess( ID )
			if HasAccess then
				if ByMember then
					self.MemberSlotPending[ID] = Shared.GetTime()
				end
				return true
			end
		end

		-- Here either they have reserved slot access but the server is full,
		-- or they don't have reserved slot access and there's no free public slots.
		-- Thus, fall through to the default NS2 behaviour which handles spectator slots.
	end,
	-- Consumes all slots, spectator slots will be blocked if they are reserved.
	[ Plugin.SlotType.ALL ] = function( self, ID )
		local NumClients = self:GetRealClientCount()
		local MaxClients = self:GetMaxPlayers() + self:GetMaxSpectatorSlots()

		local Slots = self.Config.Slots

		-- Deduct reserved slot users from the number of reserved slots empty.
		if self.Config.TakeSlotInstantly then
			self:SetReservedSlotCount( self:GetFreeReservedSlots() )
			-- The reserved slot count only applies to playable slots, this includes
			-- spectator slots.
			Slots = Max( Slots - self:GetNumOccupiedReservedSlots(), 0 )
		end

		-- If only spectator slots are free, then the default handler needs to run
		-- to assign them to a spectator slot properly.
		local ALLOWED
		local ShouldFallThrough = self:GetRealPlayerCount() >= self:GetMaxPlayers()
		if not ShouldFallThrough then
			ALLOWED = true
		end

		-- Allow if all slots have not yet been filled.
		if NumClients < MaxClients - Slots then
			return ALLOWED
		end

		-- Allow if they have reserved access and we're not full.
		local HasSlots = NumClients < MaxClients
		if HasSlots then
			local HasAccess, _, ByMember = self:HasReservedSlotAccess( ID )
			if HasAccess then
				if ByMember then
					self.MemberSlotPending[ID] = Shared.GetTime()
				end
				return ALLOWED
			end
		end

		-- Deny entirely if the server is completely full or they have no
		-- reserved slot access and only reserved slots are left.

		local denyReason = HasSlots and "请获取预留位.\nSlot is reserved." or "服务器已满.\nServer full."

		return false, denyReason
	end
}

--[[
	Checks the given NS2ID to see if it has reserved slot access.

	If they do, or if the server has enough free non-reserved slots, they are allowed in.
	If the client will be assigned to a spectator slot, then this will defer to the default
	handler.
]]
function Plugin:CheckConnectionAllowed( ID )
	return self.ConnectionHandlers[ self.Config.SlotType ]( self, tonumber( ID ) )
end


return Plugin
