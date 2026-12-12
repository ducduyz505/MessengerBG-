TARGET := iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = Messenger
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MessengerBG

MessengerBG_FILES = Tweak.xm
MessengerBG_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
MessengerBG_FRAMEWORKS = UIKit PhotosUI

include $(THEOS_MAKE_PATH)/tweak.mk