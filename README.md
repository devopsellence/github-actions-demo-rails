# github-actions-demo-rails

Public Rails 8 demo for deploying with `devopsellence/deploy-action` and showcasing:

- GitHub-managed env vars
- GitHub-managed secrets
- a dedicated `worker` service
- a shared mounted volume at `/rails/storage`

## What the app demonstrates

The home page shows:

- env vars visible to the `web` process
- secret presence plus short fingerprints, never raw secret values
- a button that queues a background job
- artifacts written by the `worker` into mounted storage

The worker writes JSON reports into `storage/demo/reports`. Because both runtime services mount the same volume, the `web` app can immediately list and download those files after the job completes.

## Local development

```bash
bin/setup
bin/rails db:prepare
bin/dev
```

In a second terminal, start the worker:

```bash
bin/jobs
```

Optional demo env:

```bash
export BANNER_TEXT="local demo"
export DEMO_MODE="local"
export APP_REGION="laptop"
export REPORT_KIND="manual-run"
export WORKER_LABEL="local-worker"
export DEMO_SIGNING_KEY="replace-me"
export WORKER_MARKER_SECRET="worker-only"
```

## GitHub Actions deploy

The repo ships with `.github/workflows/deploy.yml` and deploys with [`devopsellence/deploy-action`](https://github.com/devopsellence/deploy-action). Add these repository values in GitHub:

### Secret: `DEVOPSELLENCE_TOKEN`

Deploy token from the `devopsellence` setup flow.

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
    "DEMO_SIGNING_KEY": "replace-with-a-long-random-value"
  },
  "worker": {
    "WORKER_MARKER_SECRET": "worker-only-secret"
  }
}
```

Push to `main`, then the workflow will sync those values and deploy the app.

## Runtime config

`devopsellence.yml` keeps the runtime topology committed:

- `web` serves the Rails app
- `worker` runs `./bin/jobs`
- both mount `app_storage` at `/rails/storage`

That same mounted path holds:

- SQLite production databases
- Solid Queue tables
- generated demo artifacts

## Test

```bash
bin/rails test
```
