#!/bin/bash

number=$1
while [[ "$number" -gt 0 ]]
do
  for i in $(seq 1 "$number")
  do
    echo -n "*"
  done
  echo
  sleep 1
  number=$((number-1))
done

