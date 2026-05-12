# =====================================
# MySetupProject targets.mk template v0.5
# =====================================
# This file defines the targets to be compiled.
# 
# How this works
# 	TARGETS should hold all the Makefile targets title.
#	For each target there MUST be a:
#		- [target]_DIR: Directory where all source files lives (Allows subdirs).
#		- [target]_TYPE: Either 'executable' or 'static' in lower case.
#
#	For each target there MAY be a:
#		- [target]_LIBS: Libraries to be linked against without -l flag (when [target]_TYPE == 'executable')
#		- [target]_LIBS_PATH: The path where each library to be linked against lives without -L flag (when [target]_TYPE == 'executable')
#
#	Since v0.5 makefile template each file founded in tests/ is compiled as an executable
#	into bin/tests, each test works similar to a target, the exact file name must be used.
#	For each test there MAY be a:
#		- test_[filename]_LIBS: Libraries to be linked against without -l flag
# 		- test_[filename]_LIBS_PATH: The path where each library to be linked against lives without -L flag
#
#	WARNING: 
#		Dependencies beetwen targets are not automatically handled.
#		If MyApp depends in MyLib to link against, MyLib should appear first in TARGETS
#
# Example
#
#	TARGETS := MyLib MyApp
#
#	MyApp_DIR := src/MyApp
#	MyApp_TYPE := executable
# 	MyApp_LIBS := -lcurl
# 	MyApp_LIBS += -lMyLib
#	MyApp_LIBS_PATH := -Lpath/to/curl
#	MyApp_LIBS_PATH += -Llib or -Ldebug/lib
#
#	MyLib_DIR := src/MyLib
#	MyLib_TYPE := static
#
# Individual test variables:
#	test_[filename]_LIBS
#	test_[filename]_LIBS_PATH
#	
# =====================================
# EDIT WITH MEDIUM PRECAUTION.
# =====================================

TARGETS := $(notdir $(CURDIR))

$(notdir $(CURDIR))_DIR  := src
$(notdir $(CURDIR))_TYPE := executable
