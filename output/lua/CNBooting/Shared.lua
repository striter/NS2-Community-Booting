Script.Load("lua/CNBooting/ModPanel.lua")

local kRedirect =
{
    ip = "string (25)"
}

Shared.RegisterNetworkMessage("Redirect", kRedirect)

if not CN_SetSignatureMessageRegistered then
    Shared.RegisterNetworkMessage("SetSignature", { signature = "string (80)" })
    CN_SetSignatureMessageRegistered = true
end

if Client then
    local function OnClientRedirect(message)
        Shared.Message("[CNCE] Connect Message Received:" .. message.ip)
        JoinServer(message.ip,nil)
    end
    Client.HookNetworkMessage("Redirect", OnClientRedirect)
    
end