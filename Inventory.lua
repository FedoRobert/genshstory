local inventory_header
local inactive_title_color = Color(152,159,165,255)
local active_title_color = Color(76,154,227,255)
local active_tab

function InitTab(cursor_event)
    cursor_event:AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            active_tab.imageColor = inactive_title_color
            active_tab = script.object:GetChild("title_" .. cursor_event.name)
            active_tab.imageColor = active_title_color
        end
    )
end

function OnInit()

    active_tab = script.object:GetChild("title_equip")

    script.object:AddKeyEventListener(
        Enum.KeyEventType.KeyboardCraftspersonKey16Down,
        function()
            if script.object.visible then
                script.object:SetVisible(false)
            else
                script.object:SetVisible(true)
            end
            return true
        end
    )

    inventory_header = script.object:GetChild("cursor_header")

    inventory_header:AddCursorEventListener(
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

    script.object:GetChild("cursor_close_inventory"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            script.object:SetVisible(false)
        end
    )

    InitTab(script.object:GetChild("equip"))
    InitTab(script.object:GetChild("use"))
    InitTab(script.object:GetChild("setup"))
    InitTab(script.object:GetChild("etc"))
    InitTab(script.object:GetChild("cash"))

end
