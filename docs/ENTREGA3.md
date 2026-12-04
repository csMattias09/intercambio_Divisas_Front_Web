# Entrega 3 — Operación y entrega final (frontend)

| Archivo | Para qué sirve |
|---|---|
| `.github/workflows/imagen.yml` | Construye la imagen del frontend, la escanea con Trivy (bloquea si hay vulnerabilidades CRITICAL con parche), la publica en GHCR (`ghcr.io/csmattias09/xchang-frontend`, etiquetas `X.Y.Z` y `sha-<commit>`) y, tras el despliegue de Vercel, comprueba que el sitio responde 200 y sirve la SPA. |
| `Dockerfile` | Etiquetas OCI (`version`, `revision`, `source`), `HEALTHCHECK` sobre `/health` y nginx-unprivileged 1.31 con `apk upgrade`. |
| `docker-compose.yml` | Imagen versionada con `IMAGE_TAG` (por defecto `latest`). |
| `docs/diagrama-arquitectura.png` | Diagrama de despliegue de producción (Vercel + Railway + Supabase + CI/CD + observabilidad). |

En producción el sitio lo publica **Vercel** al hacer push a `master` (`vercel.json`: `quasar build` → `dist/spa`). La imagen Docker es para ejecución local y como artefacto versionado en el registro.

## Variables del repositorio en GitHub (Settings → Secrets and variables → Actions → Variables)

| Variable | Valor | Efecto |
|---|---|---|
| `API_URL` | `https://nginx-production-2603.up.railway.app/api` | URL de la API que se "hornea" en la imagen publicada (por defecto `http://localhost:5198/api`). |
| `WEB_URL` | `https://xchang-theta.vercel.app` | Activa el job `verificar-despliegue`. |

## Rollback

Vercel → proyecto → **Deployments** → ⋮ del despliegue anterior → **Instant Rollback** (o *Promote to Production*). Después, `GET https://xchang-theta.vercel.app/` debe responder 200 con la SPA.

Reproducir la imagen en local: `IMAGE_TAG=1.0.0 docker compose build && docker compose up -d` → http://localhost:9200 (necesita el backend en `http://localhost:5198`).
