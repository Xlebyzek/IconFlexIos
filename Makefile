TARGET := iphone:clang:latest:16.0
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = IconFlex
IconFlex_FILES = Tweak.x
IconFlex_CFLAGS = -fobjc-arc
IconFlex_FRAMEWORKS = UIKit QuartzCore

include $(THEOS)/makefiles/tweak.mk
