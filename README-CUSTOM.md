git clone git@github.com:gabviv73/rclone.git rclone-gabviv73
git remote add upstream https://github.com/rclone/rclone
git fetch upstream --tags
git push origin --tags
git checkout -b v1.73.1-IBMiSeries v1.73.1

docker build . -t rclone-v1.73.1-ibmiseries

docker run --rm rclone-v1.73.1-ibmiseries:latest lsf --smb-host=192.168.73.101 --smb-user=samba --smb-pass=$(rclone obscure "secret") :smb:DATA
docker run --rm rclone-v1.73.1-ibmiseries:latest lsf --smb-host=192.168.3.102  --smb-user=TRASFRAD --smb-pass=$(rclone obscure "TRASFRAD") :smb:TRASFERIMENT
