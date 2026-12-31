PROGRAM = idhcpc
VERSION = 0.13.0

# ビルド成果物の設定
TARGET = $(PROGRAM).x
MAP = $(PROGRAM).map
BUILD_DIR = _build/idhcpc
DISTDIR = dist
ARCHIVE = $(PROGRAM)-$(VERSION).zip

# クロスコンパイル環境の設定
CROSS = m68k-xelf-
CC = $(CROSS)gcc
AS = $(CROSS)as
LD = $(CROSS)gcc

# TCPPACKB の設定
TCPPACKB_URL = http://retropc.net/x68000/software/internet/kg/tcppackb/TCPPACKB.LZH
TCPPACKB_DIR = _build/tcppackb
TCPPACKB_ARCHIVE = $(TCPPACKB_DIR)/TCPPACKB.LZH
TCPPACKB_INCLUDE_DIR = $(TCPPACKB_DIR)/include
TCPPACKB_LIB_DIR = $(TCPPACKB_DIR)/lib
TCPPACKB_LIB = $(TCPPACKB_LIB_DIR)/libnetwork.a
TCPPACKB_ELF_LIB = $(TCPPACKB_LIB_DIR)/libnetwork.elf.a

LIBTSR_DIR = libtsr-x68k
LIBTSR_INCLUDE_DIR = $(LIBTSR_DIR)/include
LIBTSR_LIB = $(LIBTSR_DIR)/lib/libx68ktsr.a
TSRGEN = $(LIBTSR_DIR)/bin/m68k-xelf-tsrgen

UNLHA = unlha.py
X68K2ELF = x68k2elf.py
CLANG_FORMAT = clang-format

# コンパイルオプション
CFLAGS_COMMON = -m68000 -Wall -Wextra -MMD -MP -D_GNU_SOURCE \
	-DVERSION=\"$(VERSION)\" \
	-I$(TCPPACKB_INCLUDE_DIR) -I$(LIBTSR_INCLUDE_DIR) \
	-D__DOS_INLINE__
ifdef RELEASE_BUILD
  CFLAGS = $(CFLAGS_COMMON) -O3
else
  CFLAGS = $(CFLAGS_COMMON) -O0 -g
endif
ASFLAGS = -m68000 -I. -I$(LIBTSR_INCLUDE_DIR)
LDFLAGS = -m68000 -Wl,-Map,$(MAP) -L$(TCPPACKB_LIB_DIR) -L$(LIBTSR_DIR)/lib
C_SOURCES = idhcpc.c dhcp.c nwsub.c main.c
C_OBJS = $(patsubst %.c,$(BUILD_DIR)/%.o,$(C_SOURCES))
RESIDENT_RAW_OBJ = $(BUILD_DIR)/tsrarea.o
RESIDENT_OBJ = $(BUILD_DIR)/tsrarea.tsr.o
OBJS = $(C_OBJS) $(RESIDENT_OBJ)
LDLIBS = -lx68ktsr -lsocket $(TCPPACKB_ELF_LIB)
DEPS = $(patsubst %.o,%.d,$(C_OBJS)) $(RESIDENT_RAW_OBJ:.o=.d)
FORMAT_SOURCES = $(wildcard *.c *.h)

# ターゲット定義
.PHONY: all extra_headers clean format veryclean release bump-version

# デフォルトターゲット : 実行ファイルのビルド
all: extra_headers $(LIBTSR_LIB) $(TARGET)

# 実行ファイルのリンク
$(TARGET): $(OBJS) | $(TCPPACKB_ELF_LIB)
	$(LD) $(LDFLAGS) $^ $(LDLIBS) -o $@

# Cソースは network.h を必要とする
$(C_OBJS): | $(TCPPACKB_INCLUDE_DIR)/network.h

$(RESIDENT_RAW_OBJ): | $(LIBTSR_LIB)

$(RESIDENT_OBJ): $(RESIDENT_RAW_OBJ) $(LIBTSR_LIB)
	mkdir -p $(@D)
	$(TSRGEN) -o $(abspath $@) $(abspath $<)

$(LIBTSR_LIB):
	$(MAKE) -C $(LIBTSR_DIR)

# TCPPACKB のヘッダと ELF ライブラリ
extra_headers: $(TCPPACKB_INCLUDE_DIR)/network.h $(TCPPACKB_ELF_LIB)

$(TCPPACKB_INCLUDE_DIR)/network.h: | $(TCPPACKB_LIB)

# TCPPACKB を展開する
$(TCPPACKB_LIB): | $(TCPPACKB_ARCHIVE)
	cd $(TCPPACKB_DIR) && $(UNLHA) x TCPPACKB.LZH

# TCPPACKB をダウンロードする
$(TCPPACKB_ARCHIVE):
	mkdir -p $(TCPPACKB_DIR)
	curl -L --fail --silent --show-error -o $@ $(TCPPACKB_URL)

# X68000 形式ライブラリを ELF 形式へ変換する
$(TCPPACKB_ELF_LIB): $(TCPPACKB_LIB)
	$(X68K2ELF) $< $@

# Cソースのコンパイル
$(BUILD_DIR)/%.o: %.c
	mkdir -p $(@D)
	$(CC) $(CFLAGS) -c -o $@ $<

# アセンブリソースのアセンブル
$(BUILD_DIR)/%.o: %.s
	mkdir -p $(@D)
	$(AS) $(ASFLAGS) --MD $(@:.o=.d) -o $@ $<

# 依存関係ファイルの取り込み
-include $(DEPS)

# 手動フォーマット
format:
	$(CLANG_FORMAT) -i $(FORMAT_SOURCES)

# 中間ファイルの削除
clean:
	-rm -f $(TARGET) $(TARGET).elf $(MAP)
	-rm -rf $(BUILD_DIR)

# TCPPACKB を含む完全クリーン
veryclean: clean
	-rm -rf $(TCPPACKB_DIR)

# 配布アーカイブの作成
release: clean
	$(MAKE) RELEASE_BUILD=yes
	mkdir -p $(DISTDIR)
	cp $(TARGET) $(DISTDIR)/$(PROGRAM).x
	cp LICENSE $(DISTDIR)/LICENSE
	pandoc -f markdown -t plain README.md | iconv -f UTF-8 -t CP932 > $(DISTDIR)/README.txt
	rm -f $(DISTDIR)/$(ARCHIVE)
	cd $(DISTDIR) && 7z a -tzip $(ARCHIVE) $(PROGRAM).x LICENSE README.txt
	$(MAKE) clean

# Makefile のバージョンを更新
bump-version:
	@printf "Current version: %s\nNew version: " "$(VERSION)"; \
	read new_version; \
	if test -z "$$new_version"; then \
		echo "Version must not be empty." >&2; \
		exit 1; \
	fi; \
	sed -i -E "s/^VERSION = .*/VERSION = $$new_version/" makefile
