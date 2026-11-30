set working-directory := '..'

check:
    oxfmt --check .

fix:
    oxfmt --write .
