# Local course demo. No production credentials or .env files in the build context.
FROM node:24-bookworm-slim AS dependencies
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

FROM dependencies AS migrate
COPY db ./db
COPY lib ./lib
USER node
CMD ["node", "--import", "tsx", "db/cli.ts", "migrate"]

FROM dependencies AS build
COPY . .
ENV NEXT_TELEMETRY_DISABLED=1 APP_ENV=development APP_ORIGIN=http://localhost:3000 AIDIS_LOCAL_IMAGE=1
RUN npm run build && test -s .next/standalone/server.js && test -s .next/standalone/.next/BUILD_ID

FROM node:24-bookworm-slim AS web
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 HOSTNAME=0.0.0.0 PORT=3000
COPY --from=build --chown=node:node /app/.next/standalone ./
COPY --from=build --chown=node:node /app/.next/static ./.next/static
COPY --from=build --chown=node:node /app/public ./public
USER node
EXPOSE 3000
CMD ["node", "server.js"]
