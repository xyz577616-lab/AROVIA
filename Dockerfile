# AROVIA production image, built in two stages:
#   1. build the React front-end with Vite
#   2. run it together with the dependency-free Node server
# The server has no npm dependencies at runtime, so the final image stays small.
FROM node:24-alpine AS build
WORKDIR /app
COPY package.json ./
RUN npm install --no-audit --no-fund
COPY index.html vite.config.js ./
COPY src ./src
COPY shared ./shared
RUN npm run build

FROM node:24-alpine
ENV NODE_ENV=production
ENV PORT=3000
WORKDIR /app

COPY package.json ./
COPY server ./server
COPY shared ./shared
COPY --from=build /app/dist ./dist

RUN addgroup -S app && adduser -S app -G app && chown -R app:app /app
USER app

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:3000/api/health > /dev/null || exit 1

CMD ["node", "server/index.js"]
