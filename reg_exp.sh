#!/bin/bash
 
path=$1
directory=$2
gff_file_name=$3

if [[ $# -ne 3 ]]; then
  echo "Использование: $0 <текстовый файл> <директория> <GFF-файл>"
  exit 1
fi

# 1. Ищем почту с русским доменом .ru
grep -Eo '[a-zA-Z0-9_.-]+@[a-zA-Z0-9_.-]+\.ru\b' "$path"

# 2. Вытаскиваем IP-адреса пользователей
grep -Eo '\b[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\b' "$path"

# 3. Ищем файлы в директории
find "$directory" -type f | grep -E '(genome|GCA)[^/]*$' 

# 4. Ищем гены больше, чем три буквы и на "-" цепи и не на A,Z,H
awk -F '\t' '$3 == "gene" && $7 == "-" && $9 ~ /gene_name=[^AZH;][^;]{3,}/' "$gff_file_name"

