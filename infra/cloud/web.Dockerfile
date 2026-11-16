FROM docker.m.daocloud.io/library/node:22-bookworm-slim
WORKDIR /app
COPY package.json package-lock.json ./
COPY apps/web/package.json apps/web/package.json
RUN npm ci --no-audit --no-fund
COPY apps/web/ apps/web/
ENV API_PORT=8092 NEXT_TELEMETRY_DISABLED=1 NODE_OPTIONS=--max-old-space-size=512
RUN npm run build
ENV NODE_ENV=production NODE_OPTIONS=--max-old-space-size=160
CMD ["node", "node_modules/next/dist/bin/next", "start", "apps/web", "--hostname", "127.0.0.1", "--port", "3102"]
