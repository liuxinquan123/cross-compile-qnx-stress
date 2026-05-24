#!/bin/bash
# stress-ng 交叉编译脚本 - ARM64 QNX
# QNX SDP 8.0.0

# QNX 环境变量
export QNX_BASE=~/qnx800
export QNX_HOST=$QNX_BASE/host/linux/x86_64
export QNX_TARGET=$QNX_BASE/target/qnx

# 交叉编译工具链
CROSS_PREFIX=aarch64-unknown-nto-qnx8.0.0
export CC=$QNX_HOST/usr/bin/${CROSS_PREFIX}-gcc
export CXX=$QNX_HOST/usr/bin/${CROSS_PREFIX}-g++
export AR=$QNX_HOST/usr/bin/${CROSS_PREFIX}-ar
export RANLIB=$QNX_HOST/usr/bin/${CROSS_PREFIX}-ranlib
export STRIP=$QNX_HOST/usr/bin/${CROSS_PREFIX}-strip

# 目标架构
export ARCH=aarch64

# QNX 目标库和头文件路径
QNX_SYSROOT=$QNX_TARGET/aarch64le

# 编译标志
export CFLAGS="-Wall -Wextra -O2 -pipe --sysroot=$QNX_SYSROOT -I$QNX_SYSROOT/usr/include"
export CXXFLAGS="$CFLAGS"
export LDFLAGS="--sysroot=$QNX_SYSROOT -L$QNX_SYSROOT/usr/lib -L$QNX_SYSROOT/lib"

# 禁用一些在 QNX 上不可用的功能
export CFLAGS="$CFLAGS -DNO_LIB_AIO -DNO_LIB_APPARMOR -DNO_LIB_BSD -DNO_LIB_CAP"
export CFLAGS="$CFLAGS -DNO_LIB_KMOD -DNO_LIB_SCTP -DNO_LIB_JUDY"
export CFLAGS="$CFLAGS -DNO_LIB_IPSEC_MB -DNO_LIB_MPFR -DNO_LIB_GMP"
export CFLAGS="$CFLAGS -DNO_LIB_ACL -DNO_LIB_XXHASH -DNO_LIB_EGL"
export CFLAGS="$CFLAGS -DNO_LIB_GLES2 -DNO_LIB_GBM -DNO_LIB_MD"

# QNX 特定定义
export CFLAGS="$CFLAGS -DHAVE_QNX"

# 设置编译器检测字符串，让 Makefile.config 能识别 QNX
# 使用 ntoaarch64-gcc 作为 CC 名称的一部分，Makefile.config 会检测 nto-qnx

echo "=== QNX 交叉编译环境 ==="
echo "CC: $CC"
echo "CXX: $CXX"
echo "CFLAGS: $CFLAGS"
echo "LDFLAGS: $LDFLAGS"
echo "SYSROOT: $QNX_SYSROOT"
echo ""

# 检查编译器是否存在
if [ ! -f "$CC" ]; then
    echo "错误: 编译器不存在: $CC"
    exit 1
fi

# 显示编译器版本
echo "=== 编译器版本 ==="
$CC --version
echo ""

# 进入 stress-ng 目录
cd stress-ng || exit 1

# 清理之前的编译
echo "=== 清理旧编译文件 ==="
make clean 2>/dev/null || true
rm -f config config.h core-config.c configs/* 2>/dev/null

# 编译
echo ""
echo "=== 开始编译 stress-ng ==="
echo ""

# 使用 VERBOSE=1 显示编译命令
make \
    CC="$CC" \
    CXX="$CXX" \
    AR="$AR" \
    RANLIB="$RANLIB" \
    STRIP="$STRIP" \
    CFLAGS="$CFLAGS" \
    CXXFLAGS="$CXXFLAGS" \
    LDFLAGS="$LDFLAGS" \
    STATIC=0 \
    VERBOSE=1 \
    -j$(nproc)

if [ $? -eq 0 ]; then
    echo ""
    echo "=== 编译成功 ==="
    echo "二进制文件: $(pwd)/stress-ng"
    file stress-ng
    ls -lh stress-ng
else
    echo ""
    echo "=== 编译失败 ==="
    exit 1
fi
