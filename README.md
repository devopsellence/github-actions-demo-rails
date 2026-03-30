# github-actions-demo-rails

Rails 8 reference app for [`devopsellence/deploy-action`](https://github.com/devopsellence/deploy-action).

Fork it, create a deploy token at [devopsellence.com/setup/github-actions](https://www.devopsellence.com/setup/github-actions), add the token to your fork, and push to `main`.

It demonstrates:

- GitHub-managed env vars
- GitHub-managed secrets
- a separate `worker` service
- a shared volume mounted at `/rails/storage`

## What the app demonstrates

The dashboard shows:

- env vars visible to the `web` process
- secret presence plus fingerprints, never raw secret values
- a button that queues a background job
- artifacts written by the `worker` into mounted storage

The worker writes JSON reports into `storage/demo/reports`. Because both services mount the same volume, the `web` app can immediately list and download those files after the job completes.

## Deploy Your Fork

1. Fork this repository.
2. Open [devopsellence.com/setup/github-actions](https://www.devopsellence.com/setup/github-actions), create your project, and generate a deploy token.
3. Update [`devopsellence.yml`](./devopsellence.yml) with your `organization` and `project` values from the setup flow.
4. In your fork, add repository secret `DEVOPSELLENCE_TOKEN` with the token from setup.
5. Add `DEVOPSELLENCE_SECRETS` with at least `SECRET_KEY_BASE`, then optionally add the other values shown below.
6. Push to `main`.

The included workflow in [`.github/workflows/deploy.yml`](./.github/workflows/deploy.yml) will deploy from your fork and reads the app identity from `devopsellence.yml`.

## GitHub Runtime Values

Add these in GitHub under `Settings -> Secrets and variables -> Actions`.

### Variable: `DEVOPSELLENCE_ENV_VARS`

```json
{
  "all": {
    "BANNER_TEXT": "public demo via GitHub Actions",
    "DEMO_MODE": "github",
    "APP_REGION": "global"
  },
  "worker": {
    "REPORT_KIND": "volume-backed-report",
    "WORKER_LABEL": "github-actions-worker"
  }
}
```

### Secret: `DEVOPSELLENCE_SECRETS`

```json
{
  "all": {
    "SECRET_KEY_BASE": "generate-a-long-random-string",
    "DEMO_SIGNING_KEY": "replace-with-a-long-random-value"
  },
  "worker": {
    "WORKER_MARKER_SECRET": "worker-only-secret"
  }
}
```

`SECRET_KEY_BASE` is required for forked deploys. The demo-specific values are optional. All of these values are synced at deploy time, and the `worker` scope only applies to the worker service.

## Runtime Shape

`devopsellence.yml` keeps the runtime topology committed:

- `web` serves the Rails app
- `worker` runs `./bin/jobs`
- both mount `app_storage` at `/rails/storage`

That mounted path holds:

- SQLite production databases
- Solid Queue tables
- generated demo artifacts

## Local Development

```bash
bin/setup
bin/rails db:prepare
bin/dev
```

In a second terminal:

```bash
bin/jobs
```

Optional local demo env:

```bash
export BANNER_TEXT="local demo"
export DEMO_MODE="local"
export APP_REGION="laptop"
export REPORT_KIND="manual-run"
export WORKER_LABEL="local-worker"
export DEMO_SIGNING_KEY="replace-me"
export WORKER_MARKER_SECRET="worker-only"
```

## Test

```bash
bin/rails test
```
