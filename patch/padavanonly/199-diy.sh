#!/bin/sh

# 提取MAC地址
# br-lan
FRPMAC=$(ip link show br-lan | awk '/link\/ether/ {print $2}')

if [ -z "$FRPMAC" ]; then
    FRPMAC=$(cat /sys/class/net/br-lan/address 2>/dev/null)
fi

# eth0 和 wan
if [ -z "$FRPMAC" ]; then
    FRPMAC=$(cat /sys/class/net/eth0/address 2>/dev/null)
fi
if [ -z "$FRPMAC" ]; then
    FRPMAC=$(ip link show wan | awk '/link\/ether/ {print $2}')
fi


# 如果还不行，尝试获取第一个有MAC地址的接口
if [ -z "$FRPMAC" ]; then
    for iface in /sys/class/net/*/address; do
        FRPMAC=$(cat "$iface" 2>/dev/null | grep -v "00:00:00:00:00:00" | head -1)
        [ -n "$FRPMAC" ] && break
    done
fi

# 4. 处理MAC地址：去掉冒号并转大写
FRPNAME=$(echo "$FRPMAC" | tr -d ':' | tr 'a-f' 'A-F')

uci del frpc.ssh
uci set frpc.common.server_addr='frp.jcmeng.top'
uci set frpc.common.server_port='40101'
uci set frpc.common.token='frp2026+-*.'

uci set frpc.${FRPNAME}_luci=conf
uci set frpc.${FRPNAME}_luci.type='tcp'
uci set frpc.${FRPNAME}_luci.use_encryption='true'
uci set frpc.${FRPNAME}_luci.use_compression='true'
uci set frpc.${FRPNAME}_luci.local_ip='127.0.0.1'
uci set frpc.${FRPNAME}_luci.local_port='80'
uci set frpc.${FRPNAME}_luci.remote_port='0'

uci set frpc.${FRPNAME}_clash=conf
uci set frpc.${FRPNAME}_clash.type='tcp'
uci set frpc.${FRPNAME}_clash.use_encryption='true'
uci set frpc.${FRPNAME}_clash.use_compression='true'
uci set frpc.${FRPNAME}_clash.local_ip='127.0.0.1'
uci set frpc.${FRPNAME}_clash.local_port='9090'
uci set frpc.${FRPNAME}_clash.remote_port='0'

uci commit
/etc/init.d/frpc restart



# 设置所有网口可访问网页终端
uci delete ttyd.@ttyd[0].interface

# 设置所有网口可连接 SSH
uci set dropbear.@dropbear[0].Interface=''

#uci set luci.main.mediaurlbase=/luci-static/argon
#uci commit luci

#uci set network.lan.ipaddr='192.168.6.1'

uci commit dhcp
uci commit network
uci commit

#uci set wireless.default_MT7981_1_1.ssid=xiaoguo
#uci set wireless.default_MT7981_1_1.encryption=psk2+ccmp
#uci set wireless.default_MT7981_1_1.key=a11223344.

#uci set wireless.default_MT7981_1_2.ssid=TK888
#uci set wireless.default_MT7981_1_2.encryption=psk2+ccmp
#uci set wireless.default_MT7981_1_2.key=a11223344.
#uci commit wireless

uci commit

sed -i '/passwall/d' /etc/opkg/distfeeds.conf
sed -i '/Modem/d' /etc/opkg/distfeeds.conf
sed -ri '/check_signature/s@^[^#]@#&@' /etc/opkg.conf
sed -i '/filogic/d' /etc/opkg/distfeeds.conf
sed -i '$a src/gz openwrt_core https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/targets/mediatek/filogic/packages' /etc/opkg/distfeeds.conf
sed -i '$a src/gz openwrt_kmods https://mirrors.vsean.net/openwrt/releases/24.10-SNAPSHOT/targets/mediatek/filogic/kmods/6.6.133-1-a8b93917f464536104594f27d870028d' /etc/opkg/distfeeds.conf
#sed -i '$a #src/gz kiddin9 https://dl.openwrt.ai/packages-24.10/aarch64_generic/kiddin9' /etc/opkg/customfeeds.conf

#sed -i 's/root::0:0:99999:7:::/root:$1$0kv2aZ4P$WkI.7M.V1N6WSEDahJwot.:0:0:99999:7:::/g' /etc/shadow
#sed -i 's/root:::0:99999:7:::/root:$1$0kv2aZ4P$WkI.7M.V1N6WSEDahJwot.:0:0:99999:7:::/g' /etc/shadow

#/etc/init.d/network restart


exit 0
