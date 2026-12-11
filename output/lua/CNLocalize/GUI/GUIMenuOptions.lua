local baseDisplay = GUIMenuOptions.Display
function GUIMenuOptions:Display(immediate)
    local widget = self:GetOptionWidget("communitySignature")
    if widget then
        local connected = Client.GetIsConnected()
        local labelKey = connected and "COMMUNITY_SIGNATURE_LABEL" or "COMMUNITY_SIGNATURE_LABEL_OFFLINE"
        widget:SetLabel(Locale.ResolveString(labelKey)..": ")
        local value = connected and Client.GetOptionString("CN_Signature", "") or ""
        if widget:GetValue() ~= value then
            self.applyingChanges = true
            widget:SetValue(value)
            self.applyingChanges = false
        end
    end
    baseDisplay(self, immediate)
end
