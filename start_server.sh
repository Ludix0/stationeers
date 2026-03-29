#!/bin/bash

# Modifier l'UID et le GID de l'utilisateur steam
USER_ID=${PUID:-1000}
GROUP_ID=${PGID:-1000}

echo "Ajustement de l'utilisateur steam vers UID: $USER_ID et GID: $GROUP_ID..."
groupmod -g $GROUP_ID steam
usermod -u $USER_ID -g $GROUP_ID steam

# On s'assure que l'utilisateur steam possède le dossier de destination
chown -R steam:steam /home/steam/stationeers_server


# S'assurer que les dossiers appartiennent au bon utilisateur
chown -R steam:steam /home/steam/


if [ "$UPDATE_ON_START" = "true" ] || [ ! -f "/home/steam/server_data/RustDedicated" ]; then
    echo "--- Mise à jour du serveur stationeers (SteamCMD) ---"
    # Mise à jour du jeu (SteamID Stationeers Dedicated Server : 600760)
    gosu steam /home/steam/steamcmd/steamcmd.sh \
         +force_install_dir ${SERVER_DIR} \
         +login anonymous \
         +app_update 600760 validate +quit
else
    echo "--- Saut de la mise à jour (UPDATE_ON_START=false) ---"
fi


# Lancement du serveur avec les variables d'environnement
# On utilise les variables passées via Docker pour tout gérer
cd ${SERVER_DIR}
exec gosu steam ./rocketstation_DedicatedServer.x86_64 \
-file start "${SAVE_NAME:-MyWorld}" "${MAP_NAME:-Lunar}" "${DIFFICULTY:-Easy}" "${START_DAEMON:-DefaultStart}" "${SPAWN_POINT:-LunarSpawnCraterVesper}" \
    -logFile "./server.log" \
    -settings \
    StartLocalHost true \
    ServerVisible true \
    GamePort ${GAME_PORT:-27016} \
    UpdatePort ${UPDATE_PORT:-27015} \
    UPNPEnabled false \
    ServerName "${SERVER_NAME:-Stationeers Docker}" \
    ServerPassword "${SERVER_PASSWORD:-password}" \
    ServerMaxPlayers ${MAX_PLAYERS:-6} \
    AutoSave true \
    SaveInterval ${SAVE_INTERVAL:-300} \
    ServerAuthSecret "${AUTH_SECRET:-SecretKey123}" \
    AutoPauseServer ${AUTO_PAUSE:-true} \
    UseSteamP2P false \
    LocalIpAddress 0.0.0.0

-file start MyLunarMap Lunar Easy DefaultStart LunarSpawnCraterVesper -logFile "./server.log" -settings StartLocalHost true ServerVisible true GamePort 27016 UPNPEnabled false ServerName "MyLunarServer" ServerPassword "MySuperSecurePassword" ServerMaxPlayers 6 AutoSave true SaveInterval 300 ServerAuthSecret "MySuperSecureSecret" UpdatePort 27015 AutoPauseServer true UseSteamP2P false LocalIpAddress 0.0.0.0
