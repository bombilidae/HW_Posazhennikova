#!/bin/bash

tsv_file="$1"
threshold="$2"

awk -F '\t' -v min_grade="$threshold" '($2 > min_grade) {print $0}' "$tsv_file" | sort 
