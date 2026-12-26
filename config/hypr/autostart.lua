hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c 'command -v udiskie >/dev/null && exec udiskie --notify'")
    hl.exec_cmd("canberra-gtk-play -i service-login")
end)
