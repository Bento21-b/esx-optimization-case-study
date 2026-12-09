fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Your Name'
description '[CASE STUDY v1-BUGGY] Legacy ESX Farm Market with intentional performance, security, DB, and NUI issues'
version '1.0.0'

shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/main.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/app.js'
}
