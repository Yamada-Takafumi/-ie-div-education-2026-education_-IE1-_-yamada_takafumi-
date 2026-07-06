#!/bin/bash

system=$(echo $TF_VAR_system)
if [ -z "$system" ]; then
  echo "Error: 環境変数 TF_VAR_systemが設定されていません"
  exit 1
fi

env=$(echo $TF_VAR_env)
if [ -z "$env" ]; then
  echo "Error: 環境変数 TF_VAR_envが設定されていません"
  exit 1
fi

target=$1
if [ -z "$target" ]; then
  echo "Error: 引数 targetが設定されていません"
  exit 1
fi

region=$(echo $TF_VAR_region)
if [ -z "$region" ]; then
  echo "Error: 環境変数 TF_VAR_regionが設定されていません"
  exit 1
fi

service=$2

if [ "$service" == "role" ] || [ "$service" == "policy"]; then
  result="${system}-${env}-${target}-${service}"
  result=$(echo "$result" | tr '[:upper:]' '[:lower:]')
else
  result="${system}-${env}-${target}-${region}"
  result=$(echo "$result" | tr '[:upper:]' '[:lower:]')
fi

echo "{\"name\": \"$result\"}"
