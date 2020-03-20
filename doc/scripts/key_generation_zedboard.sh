#! /bin/bash
printf 'Device xc7z020;\nKey 0 ' >> zedboard_key.nky
aes_key="$(openssl enc -aes-256-cbc-hmac-sha1 -k secret -P)"
printf "${aes_key:26:64}" >> zedboard_key.nky
printf ';\nKey StartCBC ' >> zedboard_key.nky
printf "${aes_key:95:32}" >> zedboard_key.nky
printf ';\nKey HMAC ' >> zedboard_key.nky
hmac_key="$(openssl enc -aes-256-cbc-hmac-sha1 -k secret -P)"
printf "${hmac_key:26:64}" >> zedboard_key.nky
printf ';' >> zedboard_key.nky
