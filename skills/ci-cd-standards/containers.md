# Containers

These rules use Docker terms. They apply to any OCI image builder.

## Base images
- Use Alpine images by default, at their newest release. They are small and pull fast.
- Use a `-slim` (Debian) image when a dependency needs glibc (many Python wheels, some native modules). On Alpine those build from source, which makes the build slower and the image bigger.
- Pin every base image to an exact version, including the OS release: `<runtime>:<version>-alpine<release>`, not `<runtime>:alpine` or `latest`.
- Update the shared OS version for all images in one change.

## Build
- Multi-stage builds. The first stages copy only the dependency manifests (package files, lockfile, schema files the install needs), then install. Dependency layers stay cached until one of those changes. Source code is copied after.
- Use a build cache mount for the package manager store, so rebuilds do not download packages again.
- In a monorepo, build from the repo root so the image can see shared packages and the lockfile: `docker build -f apps/<app>/Dockerfile --target prod .`
- A `.dockerignore` keeps dependencies, `.env` files, generated code and docs out of the build context.
- One Dockerfile per app, with named targets: `dev` (live reload), `migrate` (runs migrations once), `prod`.

## Production image
- Production dependencies and runtime files only. No dev dependencies, no package manager, no build tools.
- Runs as a non-root user. Web servers use a non-root variant.
- Every image has a `HEALTHCHECK`. A service checks its liveness endpoint.
- Settings that a frontend bundler inlines are build arguments. Settings the server reads at start are runtime environment variables.

## Start and stop
- Write `CMD` and `ENTRYPOINT` in exec form (`CMD ["<binary>", "<entry>"]`), never shell form. In shell form `SIGTERM` goes to the shell, not the app, so graceful shutdown never runs.
- The app runs as the main process. If it starts child processes, add an init process (for example `tini`, or `init: true` in compose) so signals reach them and zombies are cleaned up.
- The stop grace period (for example `stop_grace_period` in compose, `terminationGracePeriodSeconds` in Kubernetes) is longer than the app's own shutdown time limit. Otherwise the app is killed mid-shutdown.
- `HEALTHCHECK` checks liveness only. Traffic waits for readiness (see backend-standards, structure.md).
- Services that need another service start after it is healthy (for example `depends_on` with `condition: service_healthy` in compose), not only after it started.

## Migrations
Migrations run in their own target or job before the service starts. Never inside the service process at startup.

## Secrets
No secrets in images, layers or build arguments. Secrets come from the environment at runtime.

## Local stack
- One compose file with profiles: database only (for running apps on the host), full dev stack with live reload, and a production-like stack that runs migrations, then the production images.
- Dev containers sync source edits (compose watch or a bind mount). Changes to dependency manifests rebuild the image.
- Expose each profile as a package script, so nobody has to remember compose flags.
