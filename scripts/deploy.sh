#! /bin/bash
# deploy.sh

set -euo pipefail

app_ns=cluster-validation-nodejs

oc apply -k nodejs-postgresql-persistent-app/base

wait_for_build() {
    for build in $(oc get builds -n $app_ns -o json | \
        jq -r '.items[] | .metadata.name'); do
        echo "Waiting for build $build to complete"
        while :; do
            build_phase=$(oc get build -n $app_ns $build -o json | jq -r '.status.phase')
            case "$build_phase" in
                Complete)
                    echo -e "\n$build is complete"
                    break
                    ;;
                Failed|Error|Cancelled)
                    echo -e "\n$build failed with phase: $build_phase" >&2
                    exit 1
                    ;;
                *)
                    echo -n "."
                    sleep 1
                    ;;
            esac
        done
    done
}

wait_for_deploy() {
    for app in postgresql nodejs-postgresql-persistent; do
        oc rollout status deployment/$app -n $app_ns --timeout=5m
    done
}

wait_for_build && \
wait_for_deploy
