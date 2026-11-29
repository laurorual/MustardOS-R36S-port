include $(sort $(wildcard $(BR2_EXTERNAL_MUOS_R35S_PATH)/package/*/*.mk))

# M16 T3: Buildroot builds SDL2_mixer with --disable-music-mp3; upstream's
# credits music (and PortMaster ports) play MP3. dr_mp3 is built into
# SDL2_mixer (no extra library); CONF_OPTS is expanded late, so the later
# --enable wins over the recipe's --disable.
SDL2_MIXER_CONF_OPTS += --enable-music-mp3 --enable-music-mp3-drmp3 --disable-music-mp3-mpg123
