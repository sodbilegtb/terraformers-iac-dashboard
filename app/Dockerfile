# Kleines, schnelles Image auf Alpine-Basis
FROM node:20-alpine

WORKDIR /app

# Erst nur package.json kopieren, damit Docker den npm-install-Layer cachen kann
COPY package.json ./
RUN npm install --omit=dev

COPY src ./src

# App laeuft als unprivilegierter User auf Port 3000
USER node
EXPOSE 3000

CMD ["node", "src/server.js"]
