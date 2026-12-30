PROGRAM = idhcpc
VERSION = 0.12.1

# ビルド成果物の設定
TARGET = $(PROGRAM).x
MAP = $(PROGRAM).map
BUILD_DIR = _build/idhcpc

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

UNLHA = unlha.py
X68K2ELF = x68k2elf.py
CLANG_FORMAT = clang-format

# コンパイルオプション
CFLAGS_COMMON = -m68000 -Wall -Wextra -MMD -MP -D_GNU_SOURCE \
	-DVERSION=\"$(VERSION)\" \
	-I$(TCPPACKB_INCLUDE_DIR)
ifdef RELEASE_BUILD
  CFLAGS = $(CFLAGS_COMMON) -O3
else
  CFLAGS = $(CFLAGS_COMMON) -O0 -g
endif
ASFLAGS = -m68000 -I.
LDFLAGS = -m68000 -Wl,-Map,$(MAP) -L$(TCPPACKB_LIB_DIR)
SOURCES = tsrarea.c idhcpc.c dhcp.c nwsub.c main.c keepchk.s __keepchk.s
OBJS = $(patsubst %.c,$(BUILD_DIR)/%.o,$(filter %.c,$(SOURCES))) \
	$(patsubst %.s,$(BUILD_DIR)/%.o,$(filter %.s,$(SOURCES)))
C_OBJS = $(patsubst %.c,$(BUILD_DIR)/%.o,$(filter %.c,$(SOURCES)))
LDLIBS = -lsocket $(TCPPACKB_ELF_LIB)
DEPS = $(patsubst %.o,%.d,$(OBJS))
FORMAT_SOURCES = $(wildcard *.c *.h)

# ターゲット定義
.PHONY: all extra_headers clean format veryclean

# デフォルトターゲット : 実行ファイルのビルド
all: extra_headers $(TARGET)

# 実行ファイルのリンク
$(TARGET): $(OBJS) | $(TCPPACKB_ELF_LIB)
	$(LD) $(LDFLAGS) $^ $(LDLIBS) -o $@

# Cソースは network.h を必要とする
$(C_OBJS): | $(TCPPACKB_INCLUDE_DIR)/network.h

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
