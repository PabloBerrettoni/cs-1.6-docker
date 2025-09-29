# ==========================
# CS 1.6 + AMX Mod X Docker
# ==========================

FROM debian:bullseye-slim

# ---------- 1. Install dependencies (32-bit libraries for HLDS + utils) ----------
RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get -y install \
      lib32gcc-s1 lib32stdc++6 lib32z1 lib32ncurses6 lib32tinfo6 \
      libbz2-1.0:i386 lib32tiff5 lib32jpeg62-turbo lib32png16-16 \
      lib32fontconfig1 lib32freetype6 \
      curl wget unzip tar bzip2 ca-certificates \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# ---------- 2. Install SteamCMD ----------
RUN mkdir -p /root/Steam && \
    curl -sqL "https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz" \
    | tar zxf - -C /root/Steam

# ---------- 3. Install HLDS (Counter-Strike 1.6) ----------
RUN /root/Steam/steamcmd.sh +login anonymous \
    +force_install_dir /hlds \
    +app_set_config 90 mod cstrike \
    +app_update 90 validate \
    +quit

# ---------- 4. Fix steamclient.so for HLDS ----------
RUN mkdir -p /root/.steam/sdk32 && \
    ln -s /root/Steam/linux32/steamclient.so /root/.steam/sdk32/steamclient.so

# ---------- 5. Install AMX Mod X ----------
RUN mkdir -p /hlds/cstrike/addons/amxmodx/configs /hlds/cstrike/addons/amxmodx/plugins && \
    curl -fsSL "https://www.amxmodx.org/release/amxmodx-1.8.2-base-linux.tar.gz" -o /tmp/amx-base.tgz && \
    tar -xzf /tmp/amx-base.tgz -C /hlds/cstrike && \
    curl -fsSL "https://www.amxmodx.org/release/amxmodx-1.8.2-cstrike-linux.tar.gz" -o /tmp/amx-cs.tgz && \
    tar -xzf /tmp/amx-cs.tgz -C /hlds/cstrike && \
    rm -f /tmp/amx-base.tgz /tmp/amx-cs.tgz && \
    # enable admin plugin so AMX commands work
    printf "admin.amxx\n" > /hlds/cstrike/addons/amxmodx/configs/plugins.ini || true

# ---------- 6. Copy config templates ----------
COPY server.cfg.template /server.cfg.template
COPY users.ini.template /users.ini.template

# ---------- 7. Working dir and exposed port ----------
WORKDIR /hlds
EXPOSE 27015/udp

# ---------- 8. Entrypoint ----------
# Generates server.cfg & users.ini from ENV variables, then runs HLDS
ENTRYPOINT ["/bin/sh", "-c", "\
  : \"${SERVER_NAME:=CS 1.6 Docker Server}\"; \
  : \"${RCON_PASSWORD:=changeme}\"; \
  : \"${ADMIN_STEAM_ID:=STEAM_0:1:12345678}\"; \
  mkdir -p /hlds/cstrike/addons/amxmodx/configs; \
  sed 's/{{SERVER_NAME}}/'\"$SERVER_NAME\"'/g; s/{{RCON_PASSWORD}}/'\"$RCON_PASSWORD\"'/g' /server.cfg.template > /hlds/cstrike/server.cfg; \
  sed 's/{{ADMIN_STEAM_ID}}/'\"$ADMIN_STEAM_ID\"'/g' /users.ini.template > /hlds/cstrike/addons/amxmodx/configs/users.ini; \
  exec ./hlds_run -game cstrike -console -port 27015 +map de_dust2 +maxplayers 16 \
"]
