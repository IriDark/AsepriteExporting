local spr = app.activeSprite
local sel = spr.selection

if not spr then
    return app.alert("No active sprite found")
end

if sel.isEmpty then
    return app.alert("Selection is empty")
end

local tempImage = Image(sel.bounds.width, sel.bounds.height, spr.colorMode)
tempImage:drawSprite(spr, app.activeFrame, -sel.bounds.x, -sel.bounds.y)

local tempSprite = Sprite(tempImage.width, tempImage.height, spr.colorMode)
tempSprite.cels[1].image:drawImage(tempImage)

local filePath = app.fs.filePath(spr.filename)
local fileName = app.fs.fileTitle(spr.filename)
local savePath = filePath .. "/" .. fileName .. "_selection.png"

app.command.SaveFileCopyAs{ filename = savePath }
tempSprite:close()

app.alert("Success! Exported to: " .. savePath)
