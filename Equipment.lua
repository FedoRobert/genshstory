local Globals = require("Globals")

function InitEquipment()
    local grid = script.object:GetChild("grid")
    if grid then
        grid:RefreshItems(35, function(control, index) end)
    end
end

function OpenCloseWindow()
    if script.object.visible then
        script.object:SetVisible(false)
        Globals.audio("ui_window")
    else
        script.object:SetAsLastSibling()
        script.object:SetVisible(true)
        Globals.audio("ui_window")
    end
end

function OnInit()

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
        function()
            OpenCloseWindow()
            return true
        end
    )

    --[[script.object:GetChild("cursor_background"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            -- NOTHING FOR NOW
        end
    )]]

    InitEquipment()

end