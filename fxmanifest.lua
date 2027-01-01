-- Hex-BallDrop | JustJason Designs
fx_version 'cerulean'
game 'gta5'

name 'Hex-BallDrop'
author 'JustJason-Dev'
description 'Standalone synchronized New Year ball drop with rainbow glitter, configurable fireworks and admin placement tools.'
version '1.0.0'

-- Configuration and runtime
shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

-- Admin interface and celebration overlay
ui_page 'html/index.html'
files {
    'html/index.html'
}
