#!/bin/bash

directory=$1

#проверяем что это директория
if [[ -d "$directory" ]]; then
  for files in "$directory"/* 
  do
# проверяем файлы ли это
    if [[ -f "$files" ]]; then
     name=$(basename "$files")
# смотрим есть ли расширение у файла 
       if [[ "$name" == *.* ]]; then
         echo "$name" | awk -F '[.]' '{print $NF}'
       else
         echo "У файла нет расширения"
       fi
    fi
  done |
  sort| uniq -c
# 
  du -sh "$directory"
else 
  echo "Укажите существующую директорию"
fi

