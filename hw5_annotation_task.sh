#!/bin/bash
#Согласно условию содаем директорию
mkdir -p terminal_task/results
#mkdir -p data

#В папке data устанавливаем по ссылке аннотацию
#wget -c -P data  https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_41/gencode.v41.basic.annotation.gff3.gz 

# Разархивируем файл 
#gunzip data/gencode.v41.basic.annotation.gff3.gz

# Присваивем переменную к пути для аннотации 
annotation="data/gencode.v41.basic.annotation.gff3"

# Фильтрум данные - оставляем и модифицируем необходимые столбцы по условию 
awk -F '\t' '
BEGIN {OFS="\t"}
$3 == "gene" && $9 ~ /gene_type=unprocessed_pseudogene/ {
print $1, $4, $5, $7, $9}' "$annotation" |
sed 's/ID=.*gene_name=//' |
sed 's/;.*//' |
awk -F '\t' '
BEGIN {OFS="\t"}
{
  if ($4 == "+") {
  $3=$2+1
} else {
  $2=$3
  $3 = $3 + 1
} 
print $0
}' > terminal_task/results/result.tsv

