# syntax=docker/dockerfile:1
# Setu signaling server. Node 26 runs the TypeScript sources directly (type stripping): no build step.
FROM node:26.14.0-alpine

WORKDIR /app
ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts && npm cache clean --force

COPY src ./src

ENV SETU_HOST=0.0.0.0 \
    SETU_PORT=8080
EXPOSE 8080
USER node

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1

CMD ["node", "src/server.ts"]
