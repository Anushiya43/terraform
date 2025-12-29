#! /bin/bash

apt-get update -y
apt-get install -y apache2

systemctl start apache2
systemctl enable apache2

echo "welcome to weserver2" > /var/www/html/index.html

mkdir /var/www/html/webserver2

echo "welcome to surya for webserver2" > /var/www/html/webserver2/index.html