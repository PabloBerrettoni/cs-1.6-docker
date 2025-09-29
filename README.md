Counter-Strike 1.6 Docker Server

This Docker image runs a basic Counter-Strike 1.6 server with AMX Mod X installed. You can configure the server name, admin SteamID, and RCON password at runtime without storing secrets in the repo.

---
Build the Docker image

Clone your repository (or your local folder containing the Dockerfile and templates):
git clone <your-repo-url>
cd counter-strike1.6

Build the Docker image locally:
docker build -t user/cs16:latest .

Run the server

You can inject the server configuration using environment variables:
docker run -d --name cs16 \
  -e SERVER_NAME="Server_Name" \
  -e ADMIN_STEAM_ID="STEAM_0:1:12345678" \
  -e RCON_PASSWORD="SuperSecretPass" \
  -p 27015:27015/udp \
  user/cs16:latest

Environment variables
| Variable         | Default value        | Description                                     |
| ---------------- | -------------------- | ----------------------------------------------- |
| `SERVER_NAME`    | CS 1.6 Docker Server | Name of your server visible in the server list. |
| `ADMIN_STEAM_ID` | STEAM_0:1:12345678   | Steam ID of the server admin.                   |
| `RCON_PASSWORD`  | changeme             | Password for remote server administration.      |


---
Server templates

server.cfg.template – template for the server config. Values are replaced at runtime.
users.ini.template – template for AMX Mod X admin. Values are replaced at runtime.

Example server.cfg.template:
hostname "{{SERVER_NAME}}"
rcon_password "{{RCON_PASSWORD}}"
sv_lan 0
mp_autokick 0
mp_autoteambalance 1

Example users.ini.template:
"{{ADMIN_STEAM_ID}}" "" "abcdefghijklmnopqrstu" "ce"

Notes

The server exposes UDP port 27015 by default. Adjust with -p if needed.
No sensitive info is stored in the repo — everything is injected at runtime.
You can customize maps, plugins, and other server configs by editing the templates.
