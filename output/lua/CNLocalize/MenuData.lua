local kSignatureEntry =
{
    name = "communitySignature",
    class = OP_TT_Text,
    params =
    {
        optionPath = "CN_Signature",
        optionType = "string",
        default = "",
    },
    properties =
    {
        {"Label", Locale.ResolveString("COMMUNITY_SIGNATURE_LABEL")..": "},
        {"MaxCharacterCount", 20},
    },
    postInit =
    {
        function(self)
            self:SetTooltip(Locale.ResolveString("COMMUNITY_SIGNATURE_TOOLTIP"))
            local labelKey = Client.GetIsConnected() and "COMMUNITY_SIGNATURE_LABEL" or "COMMUNITY_SIGNATURE_LABEL_OFFLINE"
            self:SetLabel(Locale.ResolveString(labelKey)..": ")
            local baseSetEditing = self.SetEditing
            self.SetEditing = function(self2, state)
                if state and not Client.GetIsConnected() then return end
                baseSetEditing(self2, state)
            end
            self:HookEvent(self, "OnEditEnd", function(self2)
                PushPlayerSignature(self2:GetValue())
            end)
        end,
    },
}

local function InsertSignatureEntry()

    local general = MenuData.Config.OptionsMenu.General
    local list = general and general.children and general.children[1]
    local regularSection = list and list.children and list.children[2]
    if not regularSection then return end

    for i = 1, #regularSection.children do
        local group = regularSection.children[i]
        if group.name == "nicknameOptionGroup" then
            for j = 1, #group.children do
                if group.children[j].name == "communitySignature" then return end
            end
            table.insert(group.children, kSignatureEntry)
            return
        end
    end

end

InsertSignatureEntry()
