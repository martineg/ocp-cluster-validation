# helper.bash

set_route() {
    app_route=$(oc get -n cluster-validation-nodejs route nodejs-postgresql-persistent -o template="{{.spec.host}}")
    export app_root=http://${app_route}/api/fruits
}