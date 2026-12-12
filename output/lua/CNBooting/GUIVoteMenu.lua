local function Vote(self,prefer)
    self.votedYes = prefer
    self.timeLastVoted = Shared.GetTime()
    SendVoteChoice(prefer)
end


local kTipsColors =
{
    Color(0.25, 0.9, 0.25, 1),
    Color(1, 0.62, 0.1, 1),
    Color(1, 0.28, 0.28, 1)
}

local function UpdateSizeOfUI(self, screenWidth, screenHeight)
    local titleFontName = Fonts.kAgencyFB_Small
    for i = 1, #self.tipsLines do
        local tipsLine = self.tipsLines[i]
        tipsLine:SetFontName(titleFontName)
        tipsLine:SetScale(GetScaledVector())
    end
end

local function UpdateTipsText(self, _tipsText)
    local tipsLines = self.tipsLines
    local lineCount = 0
    if _tipsText then
        for line in _tipsText:gmatch("[^\n]+") do
            lineCount = lineCount + 1
            if lineCount > #tipsLines then
                break
            end
            tipsLines[lineCount]:SetText(line)
        end
    end

    local y = GUIScale(14)
    for i = 1, #tipsLines do
        local tipsLine = tipsLines[i]
        if i <= lineCount then
            tipsLine:SetPosition(Vector(GUIScale(4), y, 0))
            tipsLine:SetIsVisible(true)
            y = y + tipsLine:GetTextHeight(tipsLine:GetText()) * tipsLine:GetScale().y
        else
            tipsLine:SetIsVisible(false)
        end
    end
end

local baseOnInitialize = GUIVoteMenu.Initialize
function GUIVoteMenu:Initialize()
    baseOnInitialize(self)

    self.tipsLines = {}
    for i = 1, #kTipsColors do
        local tipsLine = GUIManager:CreateTextItem()
        tipsLine:SetColor(kTipsColors[i])
        tipsLine:SetAnchor(GUIItem.Left, GUIItem.Center)
        tipsLine:SetTextAlignmentX(GUIItem.Align_Min)
        tipsLine:SetTextAlignmentY(GUIItem.Align_Min)
        tipsLine:SetText("")
        tipsLine:SetIsVisible(false)
        self.noBackground:AddChild(tipsLine)
        self.tipsLines[i] = tipsLine
    end

    UpdateSizeOfUI(self, Client.GetScreenWidth(), Client.GetScreenHeight())
end


local baseOnUninitialize = GUIVoteMenu.Uninitialize
function GUIVoteMenu:Uninitialize()
    for i = 1, #self.tipsLines do
        GUI.DestroyItem(self.tipsLines[i])
    end
    self.tipsLines = nil
    self.lastTipsText = nil
    baseOnUninitialize(self)
end

function GUIVoteMenu:SendKeyEvent(key, down)

    --if down and self.votedYes == nil and voteId ~= self.lastVotedId and voteId > 0 then

    local currentVoteId = GetCurrentVoteId()

    if currentVoteId <= 0 then return false end

    --if self.votedYes == nil and GetOnlyAcceptedResults() then
    --    local team = Client.GetLocalPlayer():GetTeamNumber()
    --    if team ~= kTeam1Index and team ~=kTeam2Index then
    --        Vote(self,true)
    --        return false
    --    end
    --end

    if down then
        if self.timeLastVoted and Shared.GetTime() - self.timeLastVoted < 0.5 then
            return false
        end

        if GetIsBinding(key, "VoteYes") then
            Vote(self,true)
            return true
        elseif GetIsBinding(key, "VoteNo") then
            Vote(self,false)
            return true
        end
    end

    return false
end

local baseUpdate = GUIVoteMenu.Update
function GUIVoteMenu:Update(deltaTime)

    PROFILE("GUIVoteMenu:Update")
    baseUpdate(self,deltaTime)

    if self.visible and GetCurrentVoteQuery() ~= nil then
        local data = GetActiveVoteData()
        local tipsText = nil
        if data.onlyAccepted then
            if self.yesText and self.noText then

                if data.failReward ~= nil and data.failReward > 0 then
                    local yes, no, required = GetVoteResults()
                    local failReward = math.ceil(data.failReward * 10) / 10
                    self.yesText:SetText(string.format(Locale.ResolveString("VOTE_AFFECT_ACCEPTED_FAIL_REWARD_YES"),  GetPrettyInputName("VoteYes"),failReward ))
                    self.noText:SetText(string.format(Locale.ResolveString("VOTE_AFFECT_ACCEPTED_FAIL_REWARD_NO"), GetPrettyInputName("VoteNo") ))
                    if not self.votedYes then
                        self.yesCount:SetText(string.format(Locale.ResolveString("VOTE_AFFECT_ACCEPTED_FAIL_REWARD_REQUIREMENT"), required))
                    end
                    tipsText = string.format(Locale.ResolveString("VOTE_AFFECT_ACCEPTED_FAIL_REWARD_TIPS"), failReward)
                else
                    self.yesText:SetText(StringReformat(Locale.ResolveString("VOTE_AFFECT_ACCEPTED_YES"), { key = GetPrettyInputName("VoteYes") }))
                    self.noText:SetText(StringReformat(Locale.ResolveString("VOTE_AFFECT_ACCEPTED_NO"), { key = GetPrettyInputName("VoteNo") }))
                end
            end
            
        end
        self.noCount:SetIsVisible(not data.onlyAccepted)
        if self.tipsLines and self.lastTipsText ~= tipsText then
            self.lastTipsText = tipsText
            UpdateTipsText(self, tipsText)
        end
    end
end