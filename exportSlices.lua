local sprite = app.activeSprite
if not sprite then app.alert("No active sprite found.") return end
if #sprite.slices == 0 then app.alert("No slices found.") return end

local sep = app.fs.pathSeparator
local defaultPath = ""

if sprite.filename ~= "" then
    defaultPath = app.fs.filePath(sprite.filename) .. sep
else
    defaultPath = app.fs.currentPath .. sep
end

local dlg = Dialog("Export Slices")
dlg:entry{
    id="outFolder",
    label="Output Folder:",
    text=defaultPath,
    focus=true
}

dlg:file{ 
    id="outFolderSelection", 
    label="Browse:", 
    filename=defaultPath, 
    save=true, 
    focus=true, 
    onchange=function()
        local cur = dlg.data.outFolderSelection
        local finalPath = cur
        if app.fs.fileExtension(cur) ~= "" then
            finalPath = app.fs.filePath(cur) .. sep
        elseif string.sub(cur, -1) ~= sep then
            finalPath = cur .. sep
        end
            
        dlg:modify{ id="ok", enabled=(finalPath ~= "") }
        dlg:modify{ id="outFolder", text=finalPath }
    end
}

dlg:combobox{
    id="scale", label="Scale %:", option="100", 
    options={"25", "50", "100", "200", "400", "500", "1000"}
}

dlg:check{ id="del", text="Delete slices after export", selected=false }

dlg:button{ id="ok", text="Export" } 
dlg:button{ id="cancel", text="Cancel" }

dlg:show()

if dlg.data.ok then
    local f = dlg.data.outFolder
    if f == "" then return end
    
    if app.fs.fileExtension(f) ~= "" then f = app.fs.filePath(f) end
    if string.sub(f, -1) ~= sep then f = f .. sep end
    
    local s = (tonumber(dlg.data.scale) or 100) / 100.0

    app.transaction("Export Slices", function()
        for i, sl in ipairs(sprite.slices) do
            local nm = sl.name == "" and "Slice_"..i or sl.name
            local snm = string.gsub(nm, "[\\/:%*%?\"<>|]", "_")
            local ts = Sprite(sprite)
            ts:crop(sl.bounds)
            if s ~= 1.0 then 
                local newW = math.max(1, math.floor(ts.width*s))
                local newH = math.max(1, math.floor(ts.height*s))
                ts:resize(newW, newH) 
            end
            ts:saveCopyAs(f .. snm .. ".png")
            ts:close()
        end
        if dlg.data.del then 
            for i = #sprite.slices, 1, -1 do sprite:deleteSlice(sprite.slices[i]) end 
        end
    end)
    app.alert("Success! Exported to:\n" .. f)
end