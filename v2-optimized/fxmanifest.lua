fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Supawit Sukprasert (Ball)'
description 'Case Study v2 (After Refactor): optimized ESX farm market with dynamic sleep, server-side validation, cached oxmysql, and NUI cleanup'
version '2.0.0'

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

dependencies {
    'es_extended',
    'oxmysql'
}
