local Globals = require("Globals")


function OnInit()

    script.object:GetChild("cursor_header"):AddCursorEventListener(
        Enum.CursorEventType.CursorDrag,
        function(eventData)
            local target_script = script.object.parent:GetScripts()[1]
            if target_script and target_script.DragWindow then
                target_script:DragWindow()
            end

            if not eventData.dragging then
                return
            end

            local dx, dy = eventData:GetUIPosDelta()
            local x, y = script.object.parent:GetAnchoredPosition()
            script.object.parent:SetAnchoredPosition(x + dx, y + dy)
        end
    )

    script.object:GetChild("cursor_X"):AddCursorEventListener(
        Enum.CursorEventType.CursorClick,
        function(eventData)
            local target_script = script.object.parent:GetScripts()[1]
            if target_script and target_script.OpenCloseWindow then
                target_script:OpenCloseWindow()
            end
        end
    )

end