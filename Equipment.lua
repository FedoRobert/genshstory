function InitEquipment()
    local grid = script.object:GetChild("grid")
    grid:RefreshItems(35, function(control, index) end)
end

function OnInit()

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCharacterSkill1KeyDown,
        function()
            if script.object.visible then
                script.object:SetVisible(false)
            else
                script.object:SetAsLastSibling()
                script.object:SetVisible(true)
            end
            return true
        end
    )

    script.object:GetChild("cursor_header"):AddCursorEventListener(
        Enum.CursorEventType.CursorDrag,
        function(eventData)
            if not eventData.dragging then
                return
            end

            local dx, dy = eventData:GetUIPosDelta()
            local x, y = script.object:GetAnchoredPosition()
            script.object:SetAnchoredPosition(x + dx, y + dy)
        end
    )

    script.object:GetChild("cursor_X"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            script.object:SetVisible(false)
        end
    )

    script.object:GetChild("cursor_background"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            -- NOTHING FOR NOW
        end
    )

    InitEquipment()

end