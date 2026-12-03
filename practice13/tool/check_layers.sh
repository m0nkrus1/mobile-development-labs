#!/bin/sh
cd "$(dirname "$0")/.." || exit 1
a=$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart)
b=$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api)
c=$(grep -rn "HttpUserRepository(" lib/ | grep -v -e lib/main.dart -e lib/features/users/user_repository.dart)
out="$a$b$c"
if [ -n "$out" ]; then
  [ -n "$a" ] && echo "$a"
  [ -n "$b" ] && echo "$b"
  [ -n "$c" ] && echo "$c"
  exit 1
fi
