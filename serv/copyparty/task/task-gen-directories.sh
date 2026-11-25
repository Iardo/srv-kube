#!/bin/bash
set -e
set -o pipefail

fullpath=$(dirname "$0")
datapath=$fullpath/../data

for folder in cfg w; do
  if [ ! -d $datapath/$folder ]; then
    echo "Creating: /data/$folder ..."
    mkdir -p $datapath/$folder
  fi
done
