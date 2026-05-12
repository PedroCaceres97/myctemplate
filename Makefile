# =====================================
# MySetupProject Makefile template v0.5
#
# Update logs v0.5:
#	- Changed project layout:
#		~ Release binaries lives in bin/ obj/ lib/
#		~ Debug binaries lives in debug/bin/ debug/obj/ debug/lib/
#	- Build commands now are sumarized using echo:
#		~ Object prints compiler and src file
#		~ Executable prints compiler and output file
#		~ Library prints linker and output file
#	- Cleaner structure
#	- CVERSION moved to config.mk
#	- Deleted USER_LIBS and USER_LIB_PATHS, read targets.mk for more info
#	- Renamed USER_CFLAGS and USER_INCLUDES to EXTRA_CFLAGS and EXTRA_INCLUDES
#	- Deleted USER_ prefix for USER_PRE_BUILD, USER_POST_BUILD and USER_ENABLE_*
#	- Added documentation in targets.mk and config.mk
#	- Each .c file in test folder is compiled as an executable into bin/test, read targets.mk for more info
#	- INCLUDES, LIBS and LIBS_PATH dont require manual -I, -l and -L prefix
#	- Added debug, tests and tests-debug phonies
#	- TODO: Add shared libraries compilation
#	
# Update logs v0.4:
#	- Update logs were introduced
#	- Toolchain variables now are setted with ?=
#	- RELEASE_CFLAGS uses -O2 instead of -O3
#	- Standard build mode changed to release
#	- Now is possible to compile multiple targets:
#		Targets are generated dynamically, to implement a new target
#		open targets.mk and add the target name into zTARGETS
#		then you must generate [target]_DIR wich contains the root directory
#		of the source files (admits subdirs) and [target]_TYPE := (executable / static)
#	- TODO: Add shared libraries compilation
#
# =====================================
# EDIT WITH HIGH PRECAUTION.
# =====================================

# --------------------------------------------------------------------------
# Crossplatform Functions
# --------------------------------------------------------------------------

ifeq ($(OS),Windows_NT)
    MKDIR = mkdir "$(1)" 2>nul || exit 0
    RMDIR = if exist "$(1)" rmdir /S /Q "$(1)"
else
    MKDIR = mkdir -p "$(1)"
    RMDIR = rm -rf "$(1)"
endif

# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------

rwildcard = $(filter $(subst *,%,$2),$(wildcard $1/$2)) $(foreach d,$(wildcard $1/*),$(call rwildcard,$d,$2))

expand_libs 	 = $(addprefix -l,$(1))
expand_libs_path = $(addprefix -L,$(1))
expand_includes	 = $(addprefix -I,$(1))

# --------------------------------------------------------------------------
# Project Folders
# --------------------------------------------------------------------------

SRC_FOLDER := src
OBJ_FOLDER := obj
BIN_FOLDER := bin
LIB_FOLDER := lib
TESTS_FOLDER := tests
DEBUG_FOLDER := debug

# --------------------------------------------------------------------------
# Build Tools
# --------------------------------------------------------------------------

AS := nasm
CC := gcc
AR := ar
CFLAGS := -Wall -Wextra -MMD -MP

MODE ?= release
ifeq ($(MODE),release)
	CFLAGS 		+= -O2 -DNDEBUG
	LIB_PATH 	:= $(LIB_FOLDER)
	BIN_PATH 	:= $(BIN_FOLDER)
	OBJ_PATH 	:= $(OBJ_FOLDER)
else
	CFLAGS 		+= -g -O0 -DDEBUG
	LIB_PATH 	:= $(DEBUG_FOLDER)/$(LIB_FOLDER)
	BIN_PATH 	:= $(DEBUG_FOLDER)/$(BIN_FOLDER)
	OBJ_PATH 	:= $(DEBUG_FOLDER)/$(OBJ_FOLDER)
endif

TESTS := $(patsubst $(TESTS_FOLDER)/%.c,%,$(wildcard $(TESTS_FOLDER)/*.c))

# --------------------------------------------------------------------------
# Custom Configuration
# --------------------------------------------------------------------------

-include config.mk

CVERSION ?= -std=gnu23

EXTRA_CFLAGS ?=
EXTRA_INCLUDES ?=

PRE_BUILD ?=
POST_BUILD ?=

ENABLE_LTO ?= 0
ENABLE_SANITIZERS ?= 0
ENABLE_WARNINGS_AS_ERRORS ?= 0

ifeq ($(ENABLE_LTO),1)
	CFLAGS += -flto
endif

ifeq ($(ENABLE_SANITIZERS),1)
	CFLAGS += -fsanitize=address,undefined
endif

ifeq ($(ENABLE_WARNINGS_AS_ERRORS),1)
	CFLAGS += -Werror
endif

CFLAGS += $(CVERSION) $(EXTRA_CFLAGS) -Iinclude $(call expand_includes,$(EXTRA_INCLUDES))

# --------------------------------------------------------------------------
# Target Generator
# --------------------------------------------------------------------------

define DEFINE_TARGET

$(1)_DIR ?= src
$(1)_TYPE ?= executable
$(1)_LIBS ?=
$(1)_LIBS_PATH ?=

$(1)_SRC_FILES := $$(call rwildcard,$$($(1)_DIR),*.c)
$(1)_OBJ_FILES := $$(patsubst %.c,$$(OBJ_PATH)/$(1)/%.o,$$(patsubst $$($(1)_DIR)/%,%,$$($(1)_SRC_FILES)))
$(1)_LDFLAGS := $$(call expand_libs_path,$$($(1)_LIBS_PATH)) $$(call expand_libs,$$($(1)_LIBS))

ifeq ($$($(1)_TYPE),executable)

$(1): $$(BIN_PATH)/$(1)

$$(BIN_PATH)/$(1): $$($(1)_OBJ_FILES)
	@$(call MKDIR,$$(dir $$@))
	@$$(PRE_BUILD)
	@echo $$(CC) $(1)
	@$$(CC) $$(CFLAGS) $$^ -o $$@ $$($(1)_LDFLAGS)
	@$$(POST_BUILD)

endif

ifeq ($$($(1)_TYPE),static)

$(1): $$(LIB_PATH)/lib$(1).a

$$(LIB_PATH)/lib$(1).a: $$($(1)_OBJ_FILES)
	@$(call MKDIR,$$(dir $$@))
	@$$(PRE_BUILD)
	@echo $$(AR) rcs lib$(1).a
	@$$(AR) rcs $$@ $$^
	@$$(POST_BUILD)

endif

$$(OBJ_PATH)/$(1)/%.o: $$($(1)_DIR)/%.c
	@$$(call MKDIR,$$(dir $$@))
	@echo $$(CC) $$<
	@$$(CC) $$(CFLAGS) -c $$< -o $$@

-include $$($(1)_OBJ_FILES:.o=.d)

endef

# --------------------------------------------------------------------------
# Test Generator
# --------------------------------------------------------------------------

define DEFINE_TEST

test_$(1)_LIBS ?=
test_$(1)_LIBS_PATH ?=

TEST_$(1)_LDFLAGS	:= $$(call expand_libs_path,$$(TESTS_LIBS_PATH) $$(test_$(1)_LIBS_PATH)) $$(call expand_libs,$$(TESTS_LIBS) $$(test_$(1)_LIBS))
TEST_$(1)_INCLUDES 	:= $$(call expand_includes,$$(TESTS_INCLUDES))

$$(BIN_PATH)/$$(TESTS_FOLDER)/$(1): $$(OBJ_PATH)/$$(TESTS_FOLDER)/$(1).o $$(TARGETS)
	@$$(call MKDIR,$$(dir $$@))
	@echo $$(CC) $$(TESTS_FOLDER)/$(1)
	@$$(CC) $$(CFLAGS) $$< -o $$@ $$(TEST_$(1)_LDFLAGS)

$$(OBJ_PATH)/$$(TESTS_FOLDER)/$(1).o: $$(TESTS_FOLDER)/$(1).c
	@$$(call MKDIR,$$(dir $$@))
	@$$(CC) $$(CFLAGS) $$(TEST_$(1)_INCLUDES) -c $$< -o $$@

endef

# --------------------------------------------------------------------------
# Targets
# --------------------------------------------------------------------------

include targets.mk

.PHONY: all clean debug tests tests-debug

all: $(TARGETS)

clean:
	@$(call RMDIR,$(OBJ_FOLDER))
	@$(call RMDIR,$(BIN_FOLDER))
	@$(call RMDIR,$(LIB_FOLDER))
	@$(call RMDIR,$(DEBUG_FOLDER))

debug:
	@$(MAKE) MODE=debug all

tests: $(addprefix $(BIN_PATH)/$(TESTS_FOLDER)/,$(TESTS))

tests-debug:
	@$(MAKE) MODE=debug tests

$(foreach test,$(TESTS),$(eval $(call DEFINE_TEST,$(test))))
$(foreach target,$(TARGETS),$(eval $(call DEFINE_TARGET,$(target))))