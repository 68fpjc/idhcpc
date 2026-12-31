# インチキ DHCP クライアント idhcpc

## これはなに？

Human68k で動作する DHCP クライアントです。

低機能・不安定・奇ッ怪な仕様と、あまりいいところがありませんが、ないよりはマシ、ということで。

## インストール

idhcpc.x を、環境変数 `path` の指すディレクトリへコピーしてください。

## 使い方

```
@>idhcpc --help
idhcpc - インチキ DHCP クライアント - version 0.xx.x https://github.com/68fpjc
Usage: idhcpc [options] [インタフェース名]
Options:
        -h, --hostname NAME     DHCP に通知するホスト名
        -r, --release           コンフィギュレーション情報を破棄する
        -l, --print-lease-time  残りリース期間を表示する
        -v, --verbose           詳細表示モード
```

Neptune-X / Nereid 等の LAN ボードが正しく動作している必要があります。

また、あらかじめ TCP/IP ドライバ ([inetd.x](http://retropc.net/x68000/software/internet/kg/tcppacka/) / [hinetd.x](http://retropc.net/x68000/software/internet/tcpip/hinetd/) / [xip.x](http://retropc.net/x68000/software/internet/tcpip/xip/) 等) を常駐させておいてください。

```
idhcpc
```

ネットワーク上から DHCP サーバを探し、見つかった場合はサーバからコンフィギュレーション情報を取得し、IP アドレス・サブネットマスク等の設定を行い、メモリに常駐します。

DHCP サーバからの応答がない場合はリトライを 4 回行い、それでも応答がない場合はエラー終了します。

コマンドライン引数でインタフェースを指定できます。省略時は `en0` が指定されたものと見做します。

```
idhcpc --hostname x68000
```

`--hostname` (`-h`) を指定すると、DHCPDISCOVER と DHCPREQUEST にホスト名を通知します。
ホスト名は 255 バイト以内で指定してください。常駐解除時の DHCPRELEASE ではホスト名を
通知しません。`--release` または `--print-lease-time` と同時には指定できません。

```
idhcpc -l
```

残りリース期間を表示します。

```
idhcpc -r
```

コンフィギュレーション情報を破棄し、常駐解除します。

```
idhcpc -v
```

```
idhcpc -v -r
```

常駐時 / 常駐解除時に DHCP サーバとの通信内容を表示します (気休め用) 。

### 例

```
@>xip                   ★ TCP/IP ドライバの常駐
X680x0 IP driver xip.x β5 Modified by K.Shirakata.

@>ifconfig lp0 up       ★ これは idhcpc とは関係ない

@>idhcpc                ★ idhcpc の常駐
idhcpc - インチキ DHCP クライアント - version 0.xx.x  https://github.com/68fpjc/idhcpc
en0: コンフィギュレーションが完了しました.
en0: 残りリース期間は 72 時間 0 分 0 秒 です.

@>ifconfig en0          ★ 情報表示には ifconfig.x や inetdconf.x を使ってください
en0: flags=1b<UP,RUNNING,NOTRAILERS,BROADCAST>
        inet 192.168.0.2 netmask 0xffffff00 broadcast 192.168.0.255

@>inetdconf             ★ 同上
default router:         192.168.0.1
rip           :         On
domain name servers:    192.168.0.1
domain name:            igarashi.net

        :
        :

@>idhcpc -l             ★ 残りリース期間の表示
idhcpc - インチキ DHCP クライアント - version 0.xx.x  https://github.com/68fpjc/idhcpc
en0: 残りリース期間は 70 時間 31 分 40 秒 です.

        :
        :

@>idhcpc -r             ★ idhcpc の常駐解除
idhcpc - インチキ DHCP クライアント - version 0.xx.x  https://github.com/68fpjc/idhcpc
en0: コンフィギュレーション情報を破棄しました.
```

## 注意

-   本来、DHCP クライアントは、IP アドレスのリース期間終了を監視し、終了が近づいた場合にはリース期間の延長をサーバに要求したりといった処理をしなければなりません。が、 idhcpc はこのあたりの処理をまったく行いません。なので、ユーザが残りリース期間を常に意識し、リース期間の終了前に idhcpc を常駐解除し、もう一度常駐させる、という操作を「手動で」行う必要があります。

-   動作テストが不十分です。

## ソースコードからのビルド

X68000 ではビルドできません。 [elf2x68k](https://github.com/yunkya2/elf2x68k) と Python、 curl が必要です。 [libtsr-x68k](https://github.com/yunkya2/libtsr-x68k) をサブモジュールとして使用するため、初回だけ以下を実行してください。

```sh
git submodule update --init --recursive
```

その後、makefile のあるディレクトリで `make` を実行してください。

## ライセンス

0BSD ライセンスです。詳細は [LICENSE](LICENSE) を参照してください。サブモジュールの libtsr-x68k は MIT License です。

### 参考文献

-   Network Working Group Request For Comments: 2131 (rfc2131)
-   Network Working Group Request For Comments: 2132 (rfc2132)

## 連絡先

https://github.com/68fpjc/idhcpc
