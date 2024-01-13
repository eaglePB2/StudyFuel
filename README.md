# studyfuel-laravel

strongly recommended using laragon to host this project.

This project will be using laravel 10.0 and php 8.1.

This project is about admin side of studyfuel and hold the api for the mobile app.(but the api for mobile app need to adjust url based on different environment)

## Installation

create an temp folder inside the D:\laragon\www\studyfuel-laravel\public\images become D:\laragon\www\studyfuel-laravel\public\images\temp
copy and paste the .env.example to .env
create the database in mysql based on the name in .env file
    DB_DATABASE=studyfuel (if you want to change the database name, you need to change the name in .env file)
    DB_USERNAME=root
    DB_PASSWORD=
 php artisan key:generate
    php artisan migrate
    php artisan db:seed
    php artisan storage:link
    php artisan sweetalert:publish
    php artisan schedule:work

    php artisan serve --host {your ip address} --port {your port} (if you want to run the project in your local machine)
    change the env file APP_URL=http://{your ip address}:{your port} (if you want to run the project in your local machine)
    then change the url in the mobile app to your ip address and port number (if you want to run the project in your local machine)

donwload the grpc extension from <https://pecl.php.net/package/grpc/1.41.0/windows>
Or find folder inside this repository which is [Title](php_grpc-1.43.0-8.1-ts-vs16-x64.zip)
    extract the zip file
    copy and paste the php_grpc.dll to D:\laragon\bin\php\php-8.1.10-Win32-vs16-x64\ext(just paste it into the ext folder)
    for xammpp user, paste the php_grpc.dll to C:\xampp\php\ext

In php.ini which is in environment variable(user variable)
    uncomment the extension=sodium(remove the ';' infront of the extension=sodium)
    uncomment the extension=gd(remove the ';' infront of the exetension=gd)
    add line extension=php_grpc.dll
 composer install
    npm install
    npm install --global yarn
        yarn install
            yarn build
            yarn run dev

        if the CSS still not working, try to run this command
        npm run build
        npm run dev
