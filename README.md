# Sample application for end-to-end cluster test

A sample application consisting of a database layer using persistent storage and a Node.js frontend presenting a basic REST API performing CRUD operations to the database.

A validation script is provided to test read and write access to the database through the API for basic application validation.

## Prerequisites

- An OpenShift cluster (4.14 or newer)
- A default storage class defined in the cluster for PV provisioning (required by the PostgreSQL instance)
- [`bats-core` test framework](https://github.com/bats-core/bats-core)
- [`jq`](https://jqlang.github.io/jq/)
- `oc` CLI authenticated against the target cluster

## Deploying and testing the application

With the prerequisite tools installed, run the full validation suite:

```bash
bats validate.bats
```

Expected output:

```
 ✓ deploy validation application
 ✓ initial read from API
 ✓ add an element to the database through API
 ✓ fetch element from database through API
 ✓ delete item from database
 ✓ delete validation application

6 tests, 0 failures
```

## Stack

| Component | Image |
|-----------|-------|
| Node.js builder (S2I) | `registry.access.redhat.com/ubi9/nodejs-20` |
| PostgreSQL | `registry.access.redhat.com/rhel9/postgresql-16` |
| Application source | [`nodeshift-starters/nodejs-rest-http-crud`](https://github.com/nodeshift-starters/nodejs-rest-http-crud) branch `16.x` |

## Cluster use cases tested

- [x] S2I builds
- [x] Push image to internal image registry
- [x] Pull image from external image registry
- [x] PV creation and PVC binding
- [x] Pull image from internal image registry
- [x] Basic deployment rollout
- [x] Pod-to-pod communication through service layer
- [x] Ingress access via application route
- [x] Read and write to persistent volume
