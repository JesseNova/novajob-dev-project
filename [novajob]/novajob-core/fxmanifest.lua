
fx_version('cerulean')
games({ 'gta5' })


ui_page {
    'html/tablet.html',
}

files {
    'html/tablet.html',
    'html/tablestyle.css',
    'html/tabletscript.js',
    'html/files/*.png',
    'html/files/holder.png'
}


shared_script('shared/config.lua');

server_scripts({
'server/server.lua'
});

client_scripts({
'@PolyZone/client.lua',
'@PolyZone/BoxZone.lua',
'@PolyZone/EntityZone.lua',
'@PolyZone/CircleZone.lua',
'@PolyZone/ComboZone.lua',
'client/client.lua',
});


