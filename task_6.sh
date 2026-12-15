#!/bin/bash

for hostik in "$@"
do
  if ping -c 1 "$hostik"; then
    echo "$hostik ответил"
  else
    echo "$hostik не ответил"
  fi
done

