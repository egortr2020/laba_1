#!/bin/bash

DIR="$HOME/LOG"

THRESHOLD=70

USAGE=$(df -h "$DIR" | awk 'NR==2 {print $5}' | sed 's/%//')

echo "Текущее заполнение $DIR: $USAGE%"

if [ "$USAGE" -gt "$THRESHOLD" ]; then
    echo "Папка заполнена более чем на $THRESHOLD%!"
else
    echo "Заполнение ниже чем на $THRESHOLD%."
fi

