# IMPORTANT: LaunchDaemon MUST NOT link UIKit.
TARGET := iphone:clang:11.4:7.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TOOL_NAME = airweb7d
airweb7d_FILES = main.m
airweb7d_FRAMEWORKS = Foundation
airweb7d_CFLAGS = -fobjc-arc -fobjc-exceptions -fno-threadsafe-statics -I. -I../shared -Wno-expansion-to-defined -Wno-deprecated-declarations
airweb7d_LDFLAGS = -Wl,-dead_strip -Wl,-no_encryption

include $(THEOS_MAKE_PATH)/tool.mk
