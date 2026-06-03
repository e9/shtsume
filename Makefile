########################################################################
# Makefile for shtsume
# このMakefileは以下の環境でのコンパイル用のMakefileです。
# 動作確認環境
# OS: macOS
# OS: Windows10 home edition
# mingw w64(64bit:gcc)
########################################################################

# Compiler settings - Can be customized.
CC = gcc
CXXFLAGS = -std=c11 -Wall -O3
LDFLAGS = -lpthread
EMCC = emcc
EMCFLAGS = -s MODULARIZE=1 -s EXPORT_NAME="Shtsume" -s ENVIRONMENT=worker -s EXPORTED_RUNTIME_METHODS='["ccall"]' -s EXIT_RUNTIME=0 -s FILESYSTEM=0 -s ALLOW_MEMORY_GROWTH=1 -s IMPORTED_MEMORY=1 -s INVOKE_RUN=0 -s STACK_SIZE=1MB -s INITIAL_MEMORY=268435456 --pre-js source/wasm_pre.js

# Makefile settings - Can be customized.
APPNAME = shtsume
EXT = .c
SRCDIR = ./source
OBJDIR = .

############## Do not change anything from here downwards! #############
SRC = $(wildcard $(SRCDIR)/*$(EXT))
OBJ = $(SRC:$(SRCDIR)/%$(EXT)=$(OBJDIR)/%.o)
DEP = $(OBJ:$(OBJDIR)/%.o=%.d)
# UNIX-based OS variables & settings
RM = rm
DELOBJ = $(OBJ)
# Windows OS variables & settings
DEL = del
EXE = .exe
WDELOBJ = $(SRC:$(SRCDIR)/%$(EXT)=$(OBJDIR)\\%.o)

########################################################################
####################### Targets beginning here #########################
########################################################################

all: $(APPNAME)

# Builds the app
$(APPNAME): $(OBJ)
	$(CC) $(CXXFLAGS) -o $@ $^ $(LDFLAGS)

# Builds wasm (worker)
.PHONY: wasm
wasm:
	mkdir -p dist
	$(EMCC) $(CXXFLAGS) $(EMCFLAGS) -o dist/shtsume.js $(SRC)

# Builds wasm with debug helpers (assertions + safe heap + symbols)
.PHONY: wasm_debug
wasm_debug:
	mkdir -p dist
	$(EMCC) $(CXXFLAGS) $(EMCFLAGS) -s ASSERTIONS=2 -s SAFE_HEAP=1 -g -o dist/shtsume.js $(SRC)

# Creates the dependecy rules
%.d: $(SRCDIR)/%$(EXT)
	@$(CPP) $(CFLAGS) $< -MM -MT $(@:%.d=$(OBJDIR)/%.o) >$@

# Includes all .h files
-include $(DEP)

# Building rule for .o files and its .c/.cpp in combination with all .h
$(OBJDIR)/%.o: $(SRCDIR)/%$(EXT)
	$(CC) $(CXXFLAGS) -o $@ -c $<

################### Cleaning rules for Unix-based OS ###################
# Cleans complete project
.PHONY: clean
clean:
	$(RM) $(DELOBJ) $(DEP) $(APPNAME)

# Cleans only all files with the extension .d
.PHONY: cleandep
cleandep:
	$(RM) $(DEP)

#################### Cleaning rules for Windows OS #####################
# Cleans complete project
.PHONY: cleanw
cleanw:
	$(DEL) $(WDELOBJ) $(DEP) $(APPNAME)$(EXE)

# Cleans only all files with the extension .d
.PHONY: cleandepw
cleandepw:
	$(DEL) $(DEP)
