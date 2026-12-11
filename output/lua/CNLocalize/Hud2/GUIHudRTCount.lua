local baseUpdateRTCountText = GUIHudRTCount.UpdateRTCountText
function GUIHudRTCount:UpdateRTCountText()
    baseUpdateRTCountText(self)
    if self.totalRTText then
        self.totalRTText:SetText("")
    end
end

function GUIHudRTCount:GetMaxWidthText()
    return "00"
end
