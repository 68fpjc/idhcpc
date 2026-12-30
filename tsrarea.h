/* SPDX-License-Identifier: 0BSD */

#ifndef TSRAREA_H
#define TSRAREA_H

#include <time.h>

/* idhcpc ワーク */
typedef struct {
  time_t startat;                 /* DHCP クライアント起動日時 */
  time_t dhcpackat;               /* DHCPACK 受信日時 */
  unsigned long leasetime;        /* リース期間 (秒) */
  unsigned long renewtime;        /* 更新開始タイマ (秒) */
  unsigned long rebindtime;       /* 再結合開始タイマ (秒) */
  unsigned long me;               /* 自分の IP アドレス */
  unsigned long server;           /* DHCP サーバ IP アドレス */
  unsigned long gateway;          /* デフォルトゲートウェイ */
  unsigned long dns[256 / 4 - 1]; /* DNS サーバアドレス */
  char ifname[8];                 /* インタフェース名 */
  char magic[64];                 /* 常駐チェック用文字列 */
} idhcpcinfo;

#endif /* TSRAREA_H */
