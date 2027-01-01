TARGET := iphone:clang:11.4:7.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

SUBPROJECTS += tls daemon tweak
include $(THEOS_MAKE_PATH)/aggregate.mk

APPLICATION_NAME = AirWeb7
AirWeb7_FILES = main.m tweak/AWIconToggle.m
AirWeb7_RESOURCE_DIRS = ../Resources
AirWeb7_RESOURCE_FILES = Info.plist
AirWeb7_FRAMEWORKS = UIKit Foundation
AirWeb7_CFLAGS = -fobjc-arc -fno-objc-exceptions -fno-exceptions -fno-threadsafe-statics -Ishared -Wno-expansion-to-defined -Wno-deprecated-declarations
AirWeb7_LDFLAGS = -Wl,-no_encryption

include $(THEOS_MAKE_PATH)/application.mk
