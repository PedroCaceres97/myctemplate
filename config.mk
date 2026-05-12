# =====================================
# MySetupProject config.mk template v0.5
# =====================================
# This file simplifies the use of global custom building options
#
# How this works
#	- CVERSION: Full flag that defines the c version to compile (-std=gnu23)
#
#	- EXTRA_CFLAGS: Optional compiler flags
#	- EXTRA_INCLUDES: Optional include directories without -I flag
#	
#	- TESTS_LIBS: Optional libraries to be link againts all tests without -l flag
#	- TESTS_LIBS_PATH: The path where each optional library to be link againts all tests lives without -L flag
#	- TESTS_INCLUDES: Optional includes path of all tests without -I flag
#	
#	- PRE_BUILD: Command to run before target build
#	- POST_BUILD: Commant to run after target build
#
#	- ENABLE_LTO: Set to 1 to enable -flto
#	- ENABLE_SANITIZERS: Set to 1 to enable -fsanitize=address,undefined
#	- ENABLE_WARNINGS_AS_ERRORS: Set to 1 to enable -Werror
#
# =====================================
# EDIT WITH LOW PRECAUTION.
# =====================================

CVERSION := -std=gnu23

EXTRA_CFLAGS :=
EXTRA_INCLUDES :=

TESTS_LIBS :=
TESTS_LIBS_PATH := lib
TESTS_INCLUDES :=

PRE_BUILD :=
POST_BUILD :=

ENABLE_LTO := 0
ENABLE_SANITIZERS := 0
ENABLE_WARNINGS_AS_ERRORS := 0