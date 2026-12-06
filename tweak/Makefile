TARGET := iphone:clang:latest:15.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = ZUS
ZUS_FILES = Tweak.x ZUSVoice.m ZUSAnon.m ZUSAIR.m
ZUS_FRAMEWORKS = UIKit Foundation LocalAuthentication Photos Security AVFoundation AudioToolbox UniformTypeIdentifiers QuartzCore
ZUS_LIBRARIES = substrate sqlite3 z
ZUS_CFLAGS = -fobjc-arc

include $(THEOS_MAKE_PATH)/tweak.mk
