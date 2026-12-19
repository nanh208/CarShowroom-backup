FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY server.mjs ./
ENV ZALO_BRIDGE_HOST=0.0.0.0
EXPOSE 8787
CMD ["node", "server.mjs"]
