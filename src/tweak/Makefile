TARGET := iphone:clang:11.4:7.0
ARCHS := arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = AirWebTweak
AirWebTweak_FILES = Tweak.m AWIconToggle.m ../safari/AWSafariNavigation.m ../safari/AWURLRouter.m
AirWebTweak_FRAMEWORKS = UIKit Foundation
AirWebTweak_CFLAGS = -Oz -fvisibility=hidden -fobjc-arc -fobjc-exceptions -I../shared -Wno-expansion-to-defined -Wno-deprecated-declarations
AirWebTweak_LDFLAGS = -Wl,-dead_strip -Wl,-no_encryption

include $(THEOS_MAKE_PATH)/tweak.mk
