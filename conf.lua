-- LÖVE Configuration
function love.conf(t)
    t.title = "Simple Roguelike"
    t.version = "11.4"
    t.window.width = 0  -- Use native resolution in fullscreen
    t.window.height = 0
    t.window.resizable = false
    t.window.fullscreen = true
    t.window.fullscreentype = "desktop"
    t.window.vsync = 1
    t.window.msaa = 0
    t.console = false
end
