FROM node:18-slim

RUN apt-get update && apt-get install -y \
    python3 \
    build-essential \
    findutils \
    grep \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash crew

WORKDIR /app
COPY web/package*.json ./
RUN npm install
COPY web/ ./

COPY ctf-setup/setup.sh /ctf-setup.sh
RUN chmod +x /ctf-setup.sh && /ctf-setup.sh

EXPOSE 3000
CMD ["node", "server.js"]
