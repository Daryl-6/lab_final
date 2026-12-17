#!/bin/bash -xe
export DEBIAN_FRONTEND=noninteractive

apt update -y
apt install -y nodejs unzip wget npm mysql-server

wget -q https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-200-ACCAP1-1-91571/1-lab-capstone-project-1/code.zip -P /home/ubuntu
cd /home/ubuntu
unzip -o code.zip -x "resources/codebase_partner/node_modules/*"
cd /home/ubuntu/resources/codebase_partner
npm install aws aws-sdk

systemctl enable mysql
service mysql restart

mysql -u root -e "CREATE USER IF NOT EXISTS 'nodeapp'@'%' IDENTIFIED WITH mysql_native_password BY 'student12';"
mysql -u root -e "GRANT ALL PRIVILEGES ON *.* TO 'nodeapp'@'%';"
mysql -u root -e "CREATE DATABASE IF NOT EXISTS STUDENTS;"
mysql -u root -e "USE STUDENTS; CREATE TABLE IF NOT EXISTS students(
  id INT NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  address VARCHAR(255) NOT NULL,
  city VARCHAR(255) NOT NULL,
  state VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(100) NOT NULL,
  PRIMARY KEY (id)
);"

sed -i 's/.*bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mysql.conf.d/mysqld.cnf
service mysql restart

LOCAL_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)

cat <<SERVICE > /etc/systemd/system/admissions-poc.service
[Unit]
Description=Admissions POC Node App
After=network.target mysql.service
Requires=mysql.service

[Service]
Type=simple
WorkingDirectory=/home/ubuntu/resources/codebase_partner
Environment=APP_DB_HOST=$LOCAL_IP
Environment=APP_DB_USER=nodeapp
Environment=APP_DB_PASSWORD=student12
Environment=APP_DB_NAME=STUDENTS
Environment=APP_PORT=${app_port}
ExecStart=/usr/bin/npm start
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now admissions-poc.service
