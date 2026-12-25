ARG NODE_VERSION=undefined

FROM node:${NODE_VERSION}-bookworm-slim AS builder
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
WORKDIR /app

RUN npm i -g corepack && corepack enable

ARG PNPM_VERSION=undefined
RUN : "${NODE_VERSION:?NODE_VERSION build arg is required}" \
    && : "${PNPM_VERSION:?PNPM_VERSION build arg is required}" \
    && corepack prepare "pnpm@${PNPM_VERSION}" --activate

COPY ui/package.json ui/pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

COPY ui/ ./
COPY config/ /config/

ENV NEXT_TELEMETRY_DISABLED=1
RUN pnpm build

FROM node:${NODE_VERSION}-bookworm-slim AS runner
SHELL ["/bin/bash", "-euo", "pipefail", "-c"]
WORKDIR /app

RUN groupadd -g 65532 nonroot \
    && useradd -u 65532 -g nonroot -s /bin/bash -m nonroot

ENV NODE_ENV=production
ENV APP_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV HOSTNAME="0.0.0.0"
ENV PORT=3000

COPY --from=builder --chown=nonroot:nonroot /app/public ./public
COPY --from=builder --chown=nonroot:nonroot /app/.next/standalone ./
COPY --from=builder --chown=nonroot:nonroot /app/.next/static ./.next/static
COPY --from=builder --chown=nonroot:nonroot /config ./config

USER nonroot:nonroot
EXPOSE 3000

CMD ["node", "server.js"]
