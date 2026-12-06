#!/bin/bash
# 镜像 H：G 的基础上固化「开机自动灭->亮」治标 + 冷启动取证 + 插桩面板模块
set -e
cd ~/pmos-build
M=h-materials

echo "=== 重建 base.raw ==="
rm -f base.raw
simg2img base.sparse.img base.raw
truncate -s 4400M base.raw
L=$(sudo losetup -f --show base.raw)
echo "loop=$L"

echo "=== 扩根分区 ==="
sudo parted -s "$L" resizepart 2 100%
sudo kpartx -a "$L"
N=$(basename "$L")
sudo e2fsck -fy /dev/mapper/${N}p2
sudo resize2fs /dev/mapper/${N}p2

sudo mkdir -p mboot mroot
sudo mount /dev/mapper/${N}p1 mboot
sudo mount /dev/mapper/${N}p2 mroot

echo "=== boot 四件套（含清理后的 cmdline）==="
sudo cp "$M"/boot/vmlinuz mboot/vmlinuz
sudo cp "$M"/boot/msm8937-xiaomi-prada.dtb mboot/msm8937-xiaomi-prada.dtb
sudo cp "$M"/boot/msm8937-xiaomi-prada.dtb mboot/dtbs/qcom/msm8937-xiaomi-prada.dtb
sudo cp "$M"/boot/initramfs mboot/initramfs
sudo cp "$M"/boot/extlinux/extlinux.conf mboot/extlinux/extlinux.conf
sudo grep append mboot/extlinux/extlinux.conf

echo "=== 全量 7.1.3 模块树（含插桩面板模块）==="
sudo rm -rf mroot/usr/lib/modules/7.1.3-msm89x7
sudo cp -a "$M"/usr/lib/modules/7.1.3-msm89x7 mroot/usr/lib/modules/
echo "modules: $(sudo find mroot/usr/lib/modules/7.1.3-msm89x7 -name '*.ko*' | wc -l)"

echo "=== 治标组件 overlay ==="
sudo mkdir -p mroot/usr/local/bin mroot/etc/systemd/system/graphical.target.wants mroot/root/panel-backup mroot/var/log/prada-boot
sudo install -m 0755 "$M"/usr/local/bin/prada-screen-watch.sh        mroot/usr/local/bin/
sudo install -m 0755 "$M"/usr/local/bin/prada-boot-capture.sh        mroot/usr/local/bin/
sudo install -m 0755 "$M"/usr/local/bin/prada-boot-capture-wrapper.sh mroot/usr/local/bin/
sudo install -m 0644 "$M"/etc/systemd/system/prada-screen-wake.service  mroot/etc/systemd/system/
sudo install -m 0644 "$M"/etc/systemd/system/prada-boot-capture.service mroot/etc/systemd/system/
sudo ln -sfn /etc/systemd/system/prada-screen-wake.service  mroot/etc/systemd/system/graphical.target.wants/prada-screen-wake.service
sudo ln -sfn /etc/systemd/system/prada-boot-capture.service mroot/etc/systemd/system/graphical.target.wants/prada-boot-capture.service
sudo cp -a "$M"/root/panel-backup/. mroot/root/panel-backup/
sudo chmod 755 mroot/var/log/prada-boot

echo "=== momoi 配置（密码 + dconf）==="
sudo python3 - <<'PYEOF'
import re, crypt
p = "mroot/etc/shadow"
s = open(p).read()
h = crypt.crypt("147147", crypt.mksalt(crypt.METHOD_SHA512))
s = re.sub(r"^momoi:[^:]*:", "momoi:%s:" % h, s, flags=re.M)
open(p, "w").write(s)
print("shadow momoi updated")
PYEOF
sudo mkdir -p mroot/home/momoi/.config/dconf
sudo cp "$M"/home/momoi/.config/dconf/user mroot/home/momoi/.config/dconf/user
sudo chown 10000:10000 mroot/home/momoi/.config/dconf/user

echo "=== 固化后自检 ==="
ls -l mroot/usr/local/bin/prada-*
ls -l mroot/etc/systemd/system/graphical.target.wants/
sudo sha256sum mroot/usr/lib/modules/7.1.3-msm89x7/lib/modules/7.1.3-msm89x7/kernel/drivers/gpu/drm/panel/msm89x7-generated/panel-xiaomi-prada-hx8394f-boe.ko.zst
ls -l mroot/root/panel-backup/ | head -3

sync
echo "free:"; df -h mroot | tail -1
sudo umount mboot mroot
sudo e2fsck -fy /dev/mapper/${N}p1 || true
sudo e2fsck -fy /dev/mapper/${N}p2 || true
sudo kpartx -d "$L"
sudo losetup -d "$L"
img2simg base.raw pmos-debugH.sparse.img
ls -lh pmos-debugH.sparse.img
echo BUILD_H_OK
