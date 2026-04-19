-----------------------------------------------------------------------------------------
--
-- main.lua
--
-----------------------------------------------------------------------------------------

display.setStatusBar(display.HiddenStatusBar)

local CX, CY = display.contentCenterX, display.contentCenterY
local W, H = display.contentWidth, display.contentHeight
math.randomseed(os.time())

local fondo = display.newImageRect("bosque.jpg", W, H)
fondo.x, fondo.y = CX, CY

local biteSound = audio.loadSound("Bite.mp3")

local minSide = math.min(W, H)
local SAFE_MARGIN = math.floor(minSide * 0.06)

local birdSize = math.floor(minSide * 0.22)
local appleSize = math.floor(minSide * 0.16)

local HIT_PAD = math.floor(minSide * 0.02)

local score = 0
local scoreTxt = display.newText({
    text = "Manzanas: 0",
    x = SAFE_MARGIN,
    y = SAFE_MARGIN,
    font = native.systemFontBold,
    fontSize = math.floor(minSide * 0.05)
})
scoreTxt.anchorX, scoreTxt.anchorY = 0, 0
scoreTxt:setFillColor(1)

local function updateScores()
    scoreTxt.text = "Manzanas: " .. score
end

local birdGroup = display.newGroup()
birdGroup.x, birdGroup.y = CX, CY

local birdA = display.newImageRect(birdGroup, "parrot-a.png", birdSize, birdSize)
local birdB = display.newImageRect(birdGroup, "parrot-b.png", birdSize, birdSize)
birdB.alpha = 0

local flapState = false
timer.performWithDelay(160, function()
    flapState = not flapState
    transition.cancel(birdA)
    transition.cancel(birdB)

    if flapState then
        transition.to(birdA, { time = 120, alpha = 1 })
        transition.to(birdB, { time = 120, alpha = 0 })
    else
        transition.to(birdA, { time = 120, alpha = 0 })
        transition.to(birdB, { time = 120, alpha = 1 })
    end
end, 0)

local apple = display.newImageRect("apple.png", appleSize, appleSize)

local function randomApplePosition()
    apple.x = math.random(SAFE_MARGIN, W - SAFE_MARGIN)
    apple.y = math.random(SAFE_MARGIN * 2, H - SAFE_MARGIN)
end
randomApplePosition()

local function hit(a, b)
    local A, B = a.contentBounds, b.contentBounds
    return not (
        (A.xMax + HIT_PAD) < (B.xMin - HIT_PAD) or
        (A.xMin - HIT_PAD) > (B.xMax + HIT_PAD) or
        (A.yMax + HIT_PAD) < (B.yMin - HIT_PAD) or
        (A.yMin - HIT_PAD) > (B.yMax + HIT_PAD)
    )
end

local function biteApple()
    if appleBusy then return end
    appleBusy = true

    score = score + 1
    updateScores()

    audio.play(biteSound)
    apple.fill = { type = "image", filename = "apple2.png" }

    timer.performWithDelay(500, function()
        apple.fill = { type = "image", filename = "apple.png" }
        randomApplePosition()
        appleBusy = false
    end)
end

local targetX, targetY = CX, CY

local function onTouch(event)
    if event.phase == "began" or event.phase == "moved" then
        targetX, targetY = event.x, event.y
    end
end
Runtime:addEventListener("touch", onTouch)

Runtime:addEventListener("enterFrame", function()
    local SMOOTH, BOB_SPEED, BOB_AMP, TILT_MAX = 0.1, 2, 5, 15
    local t = system.getTimer() / 1000

    local dx = targetX - birdGroup.x
    local dy = targetY - birdGroup.y

    birdGroup.x = birdGroup.x + dx * SMOOTH
    birdGroup.y = birdGroup.y + dy * SMOOTH
    birdGroup.y = birdGroup.y + math.sin(t * BOB_SPEED) * BOB_AMP
    birdGroup.rotation = math.max(-TILT_MAX, math.min(dx * 0.25, TILT_MAX))

    if not appleBusy and hit(birdGroup, apple) then
        biteApple()
    end
end)
