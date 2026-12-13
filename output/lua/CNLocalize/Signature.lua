local kSignatureOptionsKey = "CN_Signature"

function PushPlayerSignature(value)
    value = value or ""
    Client.SetOptionString(kSignatureOptionsKey, value)
    if Client.GetIsConnected() then
        Client.SendNetworkMessage("SetSignature", { signature = value }, true)
    end
end

function UpdateSignatureWidget()
    local menu = GetOptionsMenu and GetOptionsMenu()
    local widget = menu and menu:GetOptionWidget("communitySignature")
    if not widget or widget:GetEditing() then return end
    local value = Client.GetOptionString(kSignatureOptionsKey, "")
    if widget:GetValue() == value then return end
    menu.applyingChanges = true
    widget:SetValue(value)
    menu.applyingChanges = false
end
