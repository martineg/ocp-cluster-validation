#! /usr/bin/env bats

load scripts/helper

setup() {
    set_route || true
}

@test "deploy validation application" {
    run scripts/deploy.sh
    [ "$status" -eq 0 ]
}

@test "initial read from API" {
    run curl -sf --max-time 10 "$app_root"
    [ "$status" -eq 0 ]
}

@test "add an element to the database through API" {
    run curl -sf --max-time 10 -X POST \
        --header "Content-Type: application/json" \
        --data '{"name":"Banana", "stock": 11}' \
        "$app_root"
    [ "$status" -eq 0 ]
}

@test "fetch element from database through API" {
    run curl -sf --max-time 10 "$app_root"
    [ "$status" -eq 0 ]
    echo "$output" | jq -e '.[] | select(.name == "Banana")'
}

@test "delete item from database" {
    run curl -sf --max-time 10 "$app_root"
    [ "$status" -eq 0 ]
    item_id=$(echo "$output" | jq '.[] | select(.name == "Banana") | .id')
    run curl -sf --max-time 10 -X DELETE "$app_root/$item_id"
    [ "$status" -eq 0 ]
}

@test "delete validation application" {
    run scripts/destroy.sh
    [ "$status" -eq 0 ]
}
