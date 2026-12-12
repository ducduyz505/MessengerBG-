TARGET := iphone:clang:latest:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = MessengerBG

MessengerBG_FILES = Tweak.xm BGHelper.m
MessengerBG_CFLAGS = -fobjc-arc -Wno-deprecated-declarations
MessengerBG_FRAMEWORKS = UIKit PhotosUI

include $(THEOS)/makefiles/tweak.mk