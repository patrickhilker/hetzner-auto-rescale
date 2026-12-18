FROM node:26-alpine AS builder
WORKDIR /app

RUN npm install --global corepack@latest && corepack enable

COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

COPY tsconfig.json ./
COPY src ./src
RUN pnpm run generate && pnpm run build

FROM node:26-alpine AS runtime
WORKDIR /app
ENV NODE_ENV=production

RUN npm install --global corepack@latest && corepack enable

COPY package.json pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --prod && \
    pnpm store prune

COPY --from=builder /app/dist ./dist

USER node
CMD ["node", "dist/index.js"]
