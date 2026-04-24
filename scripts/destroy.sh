#! /bin/bash
# destroy.sh

set -euo pipefail

oc delete -k nodejs-postgresql-persistent-app/base
