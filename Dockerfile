FROM cm2network/steamcmd:root

# Installation des dépendances pour Stationeers (lib32gcc, etc.)
RUN apt-get update && apt-get install -y --no-install-recommends \
    lib32gcc-s1 \
    lib32stdc++6 \
    libicu-dev \
    libpulse0 \
    gosu \
    && rm -rf /var/lib/apt/lists/*

ENV SERVER_DIR="/home/steam/stationeers_server"
ENV SAVE_DIR="/home/steam/stationeers_saves"

# Copie du script de lancement
COPY --chown=steam:steam  start_server.sh /home/steam/start_server.sh
RUN chmod +x /home/steam/start_server.sh

WORKDIR /home/steam

# Ports par défaut pour Stationeers
EXPOSE 27016/udp 27015/udp

ENTRYPOINT ["/home/steam/start_server.sh"]
