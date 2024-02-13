To ensure clarity and completeness, let's organize the installation instructions for the studyfuel-laravel project into clear steps:

### Prerequisites:
1. Install Laragon to host the project.
2. Make sure you have Laravel 10.0 and PHP 8.1 installed.

### Installation Steps:

1. **Setup Folders and Environment**:
   - Create a `temp` folder inside `D:\laragon\www\studyfuel-laravel\public\images`. The path should be `D:\laragon\www\studyfuel-laravel\public\images\temp`.
   - Copy `.env.example` to `.env`.
   - Edit `.env` file:
     - Set `DB_DATABASE` to the desired database name.
     - Set `DB_USERNAME` to your MySQL username.
     - Set `DB_PASSWORD` to your MySQL password.
     - Update `APP_URL` in `.env` to `http://{your ip address}:{your port}`. (Can refer to step 2 for more details.)
   - Generate an application key: `php artisan key:generate`.
   - Run migrations: `php artisan migrate`.
   - Seed the database: `php artisan db:seed`.
   - Create a symbolic link to the storage directory: `php artisan storage:link`.
   - Publish SweetAlert assets: `php artisan sweetalert:publish`.
   - Start the scheduler: `php artisan schedule:work`.

2. **Run the Application**:
   - If running locally:
     - Serve the project: `php artisan serve --host {your ip address} --port {your port}`.
     - Update `APP_URL` in `.env` to `http://{your ip address}:{your port}`.
     - Update the mobile app's URL to your IP address and port number.
   - For production deployment, host the project on your server.

3. **GRPC Extension**:
   - Download the GRPC extension from [here](https://pecl.php.net/package/grpc/1.41.0/windows) or use the provided zip file `[Title](php_grpc-1.43.0-8.1-ts-vs16-x64.zip)`.
   - Extract the zip file.
   - Copy `php_grpc.dll` to `D:\laragon\bin\php\php-8.1.10-Win32-vs16-x64\ext` (for Laragon) or `C:\xampp\php\ext` (for XAMPP).

4. **Configure PHP.ini**:
   - Uncomment the `extension=sodium` line.
   - Uncomment the `extension=gd` line.
   - Add a new line: `extension=php_grpc.dll`.

5. **Install Dependencies**:
   - Run `composer install`.
   - Run `npm install`.
   - Install Yarn globally: `npm install --global yarn`.
   - Inside your project directory, run:
     ```
     yarn install
     yarn build
     yarn run dev
     ```
     If CSS is still not working, try:
     ```
     npm run build
     npm run dev
     ```

Following these steps should ensure a clear and successful installation of the studyfuel-laravel project.
