# studyfuel-laravel

strongly recommended using laragon to host this project.

This project will be using laravel 10.0 and php 8.1.

This project is about admin side of studyfuel and hold the api for the mobile app.
 
 ## Installation
copy and paste the .env.example to .env
 php artisan key:generate
    php artisan migrate
    php artisan db:seed

## Development
donwload the grpc extension from https://pecl.php.net/package/grpc/1.41.0/windows
Or find folder inside this repository which is [Title](php_grpc-1.43.0-8.1-ts-vs16-x64.zip)
    extract the zip file
    copy and paste the php_grpc.dll to D:\laragon\bin\php\php-8.1.10-Win32-vs16-x64\ext(just paste it into the ext folder)

In php.ini which is in environment variable(user variable)
    uncomment the extension=sodium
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


