# IMPORTANT: LaunchDaemon MUST NOT link UIKit.
TARGET := iphone:clang:11.4:7.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TOOL_NAME = airweb7d
airweb7d_FILES = main.m AWWebServer.m AWResourceLoader.m AWHTMLRewriter.m AWURLRouter.m
airweb7d_FRAMEWORKS = Foundation Security
airweb7d_CFLAGS = -fobjc-arc -fobjc-exceptions -fno-threadsafe-statics -I. -I../shared -I../tls -I$(THEOS)/sdks/iPhoneOS11.4.sdk/usr/include/libxml2 -Wno-expansion-to-defined -Wno-deprecated-declarations
airweb7d_LDFLAGS = -Wl,-dead_strip -Wl,-no_encryption -L../tls/build -lxml2 -lz -lairvoice_tls -lmbedtls -lmbedx509 -lmbedcrypto

include $(THEOS_MAKE_PATH)/tool.mk
