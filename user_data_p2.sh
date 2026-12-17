#!/bin/bash -xe
export DEBIAN_FRONTEND=noninteractive

apt update -y
apt install -y nodejs unzip wget npm jq mysql-client curl

curl -s "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "/tmp/awscliv2.zip"
unzip -q /tmp/awscliv2.zip -d /tmp
/tmp/aws/install
rm -rf /tmp/aws /tmp/awscliv2.zip

wget -q https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/CUR-TF-200-ACCAP1-1-91571/1-lab-capstone-project-1/code.zip -P /home/ubuntu
cd /home/ubuntu
unzip -o code.zip -x "resources/codebase_partner/node_modules/*"
cd /home/ubuntu/resources/codebase_partner
npm install aws aws-sdk

cat <<'SCRIPT' > /usr/local/bin/start-admissions.sh
#!/bin/bash -e
SECRET=$(aws secretsmanager get-secret-value --secret-id Mydbsecret --region ${aws_region} --query SecretString --output text)
export APP_DB_HOST=$(echo "$SECRET" | jq -r .host)
export APP_DB_USER=$(echo "$SECRET" | jq -r .user)
export APP_DB_PASSWORD=$(echo "$SECRET" | jq -r .password)
export APP_DB_NAME=$(echo "$SECRET" | jq -r .db)
export APP_PORT=${app_port}
export AWS_REGION=${aws_region}
cd /home/ubuntu/resources/codebase_partner
exec /usr/bin/npm start
SCRIPT
chmod +x /usr/local/bin/start-admissions.sh

cat <<'SERVICE' > /etc/systemd/system/admissions-poc.service
[Unit]
Description=Admissions POC Node App (Phase 2 RDS)
After=network.target

[Service]
Type=simple
WorkingDirectory=/home/ubuntu/resources/codebase_partner
ExecStart=/usr/local/bin/start-admissions.sh
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable --now admissions-poc.service