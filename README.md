## Step One

copy paste the contents from .env.example to .env

and edit .env variables as needed.

## Step Two

prepare `docker/php.ini` and `docker/supervisor.conf`.

If you need to install custom php extensions, edit in `docker/Dockerfile`.

Laravel installer use Vue starter kit. You may want to change it in `docker/Dockerfile`.

## Step Three

run `docker compose up -d --build`

It will create laravel under `project` folder. You can update code there.

In order to run composer install or npm install, you need to run `docker compose exec -it -u saitama app bash`.

Once in bash, switch user to `saitama`.

## Step Four

Once everything is finished, remove `project/` in `.gitignore` to add the laravel in your git repo. Then push.
