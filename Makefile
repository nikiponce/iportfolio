SERVICE_NAME=front
HOST_UID=$(shell id -u)
HOST_GID=$(shell id -g)

add: ## Agrega paquetes con pnpm dentro del contenedor, e.g., make add vue-router@next axios
	@docker compose -f docker-compose.dev.yml run --rm $(SERVICE_NAME) pnpm add $(filter-out $@,$(MAKECMDGOALS))

remove: ## Elimina paquetes con pnpm dentro del contenedor, e.g., make remove vue-router@next axios
	@docker compose -f docker-compose.dev.yml run --rm $(SERVICE_NAME) pnpm remove $(filter-out $@,$(MAKECMDGOALS))

create: ## Crea un nuevo proyecto Vite con Vue 3 y TypeScript dentro del contenedor
	@docker compose -f docker-compose.dev.yml run --rm $(SERVICE_NAME) sh -c "pnpm create vite . --template vue-ts && \
	printf \"import { defineConfig } from \\\"vite\\\";\\nimport vue from \\\"@vitejs/plugin-vue\\\";\\nimport path from \\\"path\\\";\\nimport { fileURLToPath } from 'url';\\n\\nconst __dirname = path.dirname(fileURLToPath(import.meta.url));\\n\\nexport default defineConfig({\\n  plugins: [vue()],\\n  resolve: {\\n    alias: {\\n      \\\"@\\\": path.resolve(__dirname, \\\"src\\\"),\\n    },\\n  },\\n  server: {\\n    host: true,\\n    port: 3000,\\n  }\\n})\" > vite.config.ts && \
	pnpm add -D eslint @types/node&& \
	chown -R $(HOST_UID):$(HOST_GID) ."

build:
	docker compose -f docker-compose.dev.yml build

sh:
	@docker compose -f docker-compose.dev.yml run --rm $(SERVICE_NAME) sh

install: ## Instala dependencias con pnpm dentro del contenedor
	@docker compose -f docker-compose.dev.yml run --rm $(SERVICE_NAME) sh -c "pnpm install && chown -R $(HOST_UID):$(HOST_GID) ."

reinstall: ## Reinstala dependencias con pnpm dentro del contenedor
	@docker compose -f docker-compose.dev.yml run --rm $(SERVICE_NAME) sh -c "rm -rf node_modules pnpm-lock.yaml && pnpm install && chown -R $(HOST_UID):$(HOST_GID) ."

up:
	docker compose -f docker-compose.dev.yml up

%:
	@: