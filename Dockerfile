FROM php:8.3-apache

RUN docker-php-ext-install mysqli

# Sessão com cookie HttpOnly/SameSite e uploads de até 10 MB
RUN printf '%s\n' \
      'session.cookie_httponly=1' \
      'session.cookie_samesite=Lax' \
      'session.use_strict_mode=1' \
      'expose_php=Off' \
      'display_errors=Off' \
      'log_errors=On' \
      'upload_max_filesize=10M' \
      'post_max_size=12M' \
    > /usr/local/etc/php/conf.d/portal.ini

# Sem listagem de diretórios, SQL inacessível e nada executa em uploads/
RUN printf '%s\n' \
      'ServerTokens Prod' \
      '<Directory /var/www/html>' \
      '    Options -Indexes' \
      '</Directory>' \
      '<Directory /var/www/html/persistencia>' \
      '    Require all denied' \
      '</Directory>' \
      '<Directory /var/www/html/uploads>' \
      '    php_admin_flag engine off' \
      '    Options -ExecCGI' \
      '    Header set X-Content-Type-Options nosniff' \
      '    <FilesMatch "\.(php|phtml|phar|pl|py|cgi|sh)$">' \
      '        Require all denied' \
      '    </FilesMatch>' \
      '</Directory>' \
    > /etc/apache2/conf-enabled/portal.conf \
 && a2enmod headers

COPY . /var/www/html/
RUN chown -R www-data:www-data /var/www/html/uploads

HEALTHCHECK --interval=5s --timeout=3s --retries=20 \
  CMD curl -fs http://localhost/view/formlogin.php > /dev/null || exit 1
