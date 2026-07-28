API ?= 35

# Auto-detect NDK
ifeq ($(OS),Windows_NT)
  NDK_ROOT ?= D:/YuKongA/AndroidSDK/ndk/29.0.14206865
  PREBUILT := windows-x86_64
  CLANG_BASE := aarch64-linux-android$(API)-clang
  NDK_CC := $(NDK_ROOT)/toolchains/llvm/prebuilt/$(PREBUILT)/bin/$(CLANG_BASE).cmd
else
  NDK_ROOT ?= $(or $(ANDROID_NDK_HOME),$(ANDROID_NDK_ROOT))
  PREBUILT := linux-x86_64
  NDK_CC := $(NDK_ROOT)/toolchains/llvm/prebuilt/$(PREBUILT)/bin/aarch64-linux-android$(API)-clang
endif

SRCS := \
  src/core/main.c \
  src/core/util.c \
  src/core/slide.c \
  src/core/fops.c \
  src/core/pipe.c \
  src/core/root.c

# This checkout is dedicated to OPPO Find N5 / PHK110.
TARGET_CONFIG ?= target.h

CFLAGS = -O2 -Wall -Wno-unused-parameter -Wno-sign-compare -Wno-unused-function \
  -Isrc/core -Isrc/devices -DTARGET_CONFIG_H=\"$(TARGET_CONFIG)\"
LDFLAGS := -fPIE -pie -pthread

.PHONY: all clean product findn5

all: ghostlock

ghostlock: $(SRCS)
	@echo "Using NDK compiler: $(NDK_CC)"
	@echo "Target config: $(TARGET_CONFIG)"
	$(NDK_CC) $(CFLAGS) $(LDFLAGS) $^ -o ghostlock

# Build specifically for Find N5 with dedicated target header
findn5: ghostlock
	@echo "Built ghostlock for Find N5 using target.h"
	$(MAKE) product TARGET_CONFIG=$(TARGET_CONFIG)

product: ghostlock
	@echo "=== Find N5 binary ready: ./ghostlock ==="
	@echo "请使用: .\install.ps1"

clean:
	rm -f ghostlock
