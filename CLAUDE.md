# ocp-cluster-validation

End-to-end cluster validation tool. Deploys a Node.js + PostgreSQL application onto an OpenShift cluster, exercises the full stack through a REST API, then tears it down. Covers S2I builds, image registry, persistent storage, services, and routes in a single test run.

## Repository structure

```
validate.bats                            # bats test suite — entry point
scripts/
  deploy.sh                             # apply kustomize base, wait for build + deploy
  destroy.sh                            # delete kustomize base
  helper.bash                           # bats helper: set_route() resolves the app route
nodejs-postgresql-persistent-app/
  base/                                 # single kustomize base, sole source of manifests
    00-cluster-validation-nodejs-ns.yaml
    00-imagestream-nodejs-postgresql-persistent.yaml  # output imagestream for the built app
    10-buildconfig-nodejs-postgresql-persistent.yaml
    20-pvc-cluster-validation-nodejs.yaml
    30-service-postgresql.yaml
    31-service-nodejs-postgresql-persistent.yaml
    40-route-nodejs-postgresql-persistent.yaml
    50-secret-nodejs-postgresql-persistent-template.yaml
    60-deployment-postgresql.yaml
    61-deployment-nodejs-postgresql-persistent.yaml
    kustomization.yaml
```

## Key conventions

- All manifests live in `nodejs-postgresql-persistent-app/base/`. Do not add parallel flat directories.
- `deploy.sh` and `destroy.sh` use `oc apply/delete -k nodejs-postgresql-persistent-app/base` — no `oc apply -f`.
- Only the app output ImageStream (`nodejs-postgresql-persistent`) is defined explicitly — the build controller requires it to exist before pushing. Builder and runtime images are referenced by direct registry URL; do not add imagestream wrappers for them.
- The Node.js Deployment uses `image.openshift.io/triggers` to roll out automatically when the S2I build completes. The PostgreSQL Deployment references `registry.redhat.io/rhel9/postgresql-16:latest` directly. Do not reintroduce `apps.openshift.io/v1 DeploymentConfig`.
- The PostgreSQL volume mount is `/var/lib/pgsql/data` (Red Hat image convention). Do not use `/var/lib/postgresql/data`.
- The `wait_for_build` loop in `deploy.sh` exits non-zero on `Failed|Error|Cancelled` build phases — do not remove this.
- `wait_for_deploy` uses `oc rollout status --timeout=5m` — do not replace with a polling loop.
- All `curl` calls in `validate.bats` use `--fail` and `--max-time 10` so HTTP errors and hangs surface as test failures. Keep these flags on any new curl invocations.

## Running the tests

```bash
bats validate.bats
```

Requires `oc` authenticated to a cluster and `jq` installed. The suite deploys, tests, and cleans up in sequence — no separate setup step needed.

## Secret

`50-secret-nodejs-postgresql-persistent-template.yaml` contains hardcoded credentials. These are intentional for a throwaway validation namespace; do not copy this pattern to production workloads.
